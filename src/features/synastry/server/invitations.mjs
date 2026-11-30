import { timingSafeEqual } from 'node:crypto';
import { ModelPermissionError } from '../../account/server-entry.mjs';
import { InvitationError } from '../control/invitations.mjs';

const root = '/synastry/invitations';
const purpose = 'synastry.cloud_interpretation';
const actions = new Set(['accept', 'approve', 'cancel', 'decline', 'chart', 'authorize', 'generate', 'revoke']);

export function isInvitationRoute(path) {
  return path === root || path.startsWith(root + '/');
}

async function readJson(request) {
  if (request.headers['content-type']?.split(';')[0].trim() !== 'application/json') {
    throw new InvitationError(415, 'invite_json_required');
  }
  const chunks = [];
  let size = 0;
  for await (const chunk of request) {
    size += chunk.length;
    if (size > 128 * 1024) throw new InvitationError(413, 'invite_request_too_large');
    chunks.push(chunk);
  }
  let body;
  try { body = JSON.parse(Buffer.concat(chunks).toString('utf8')); } catch { /* Invalid JSON. */ }
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    throw new InvitationError(400, 'invalid_invite_request');
  }
  return body;
}

export function createInviteDirectory({ baseUrl, key, transport = fetch }) {
  if (typeof key !== 'string' || key.length < 32 || /\s/u.test(key)) {
    throw new Error('SYNASTRY_INVITE_ACCOUNT_KEY must be at least 32 non-whitespace characters');
  }
  const endpoint = new URL('/account/internal/synastry-invite-eligibility', baseUrl);
  return async (body) => {
    try {
      const response = await transport(endpoint, {
        method: 'POST', redirect: 'error', signal: AbortSignal.timeout(4000),
        headers: { Authorization: 'Bearer ' + key, 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
      });
      if (response.ok) return await response.json();
    } catch { /* Account service unavailable. */ }
    throw new InvitationError(503, 'invite_account_unavailable');
  };
}

export async function handleInvitations(request, response, url, send, { service, readPermission, internalKey }) {
  if (!service || !readPermission) return send(503, { error: 'invites_unavailable' });
  if (request.method === 'OPTIONS') {
    response.writeHead(204, { 'Access-Control-Allow-Methods': 'GET, POST',
      'Access-Control-Allow-Headers': 'Content-Type, X-Account-Session, X-Synastry-Member' });
    return response.end();
  }
  const [part, action, ...extra] = url.pathname.slice(root.length + 1).split('/');
  try {
    if (part === 'internal' && action === 'account-deleted' && !extra.length && request.method === 'POST') {
      const provided = Buffer.from(request.headers.authorization ?? '');
      const secret = Buffer.from('Bearer ' + (internalKey ?? ''));
      if (!internalKey || request.headers.origin || provided.length !== secret.length
          || !timingSafeEqual(provided, secret)) throw new InvitationError(403, 'invite_internal_only');
      service.accountDeleted((await readJson(request)).member);
      return send(200, {});
    }
    const { identity } = await readPermission(request.headers, purpose);
    if (identity.kind !== 'member') throw new InvitationError(401, 'account_session_required');
    const actor = identity.id;
    if (request.headers['x-synastry-member'] !== actor) throw new InvitationError(401, 'account_changed');
    if (request.method === 'GET' && !action && !extra.length) {
      const value = part
        ? await service.access(actor, { id: part }, 'detail', null, { withReport: url.searchParams.get('stateOnly') !== '1' })
        : await service.list(actor, url.searchParams.get('cursor'));
      return send(200, value);
    }
    if (request.method === 'POST' && !extra.length) {
      if (!part) return send(201, await service.create(actor, await readJson(request)));
      if (part === 'link' && ['detail', 'claim', 'decline'].includes(action)) {
        const { token, stateOnly } = await readJson(request);
        const native = !request.headers.origin && typeof request.headers['x-account-session'] === 'string';
        return send(200, await service.access(actor, { token }, action, null, { native, withReport: stateOnly !== true }));
      }
      if (actions.has(action)) {
        return send(200, await service.access(actor, { id: part }, action, await readJson(request)));
      }
    }
    return send(404, { error: 'invite_not_found' });
  } catch (error) {
    const known = error instanceof InvitationError || error instanceof ModelPermissionError;
    return send(known ? error.status : 503, { error: known ? error.message : 'invite_service_unavailable' });
  }
}
