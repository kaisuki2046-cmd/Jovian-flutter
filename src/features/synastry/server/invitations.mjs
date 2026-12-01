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

export async function handleInvitations(request, url, send, { service, readPermission, internalKey }) {
  if (!service || !readPermission) return send(503, { error: 'invites_unavailable' });
  const [part, action, ...extra] = url.pathname.slice(root.length + 1).split('/');
  try {
    if (part === 'internal' && ['account-deleted', 'guest-ended'].includes(action) && !extra.length && request.method === 'POST') {
      const provided = Buffer.from(request.headers.authorization ?? '');
      const secret = Buffer.from('Bearer ' + (internalKey ?? ''));
      if (!internalKey || request.headers.origin !== undefined
          || !['127.0.0.1', '::1', '::ffff:127.0.0.1'].includes(request.socket.remoteAddress)
          || provided.length !== secret.length
          || !timingSafeEqual(provided, secret)) throw new InvitationError(403, 'invite_internal_only');
      const body = await readJson(request);
      if (action === 'guest-ended') service.guestEnded(body.guest);
      else service.accountDeleted(body.member);
      return send(200, {});
    }
    if (request.headers.origin !== undefined || request.method === 'OPTIONS') throw new InvitationError(403, 'invite_android_required');
    if (typeof request.headers['x-account-session'] !== 'string') throw new InvitationError(401, 'account_session_required');
    const { identity } = await readPermission(request.headers, purpose);
    const actor = identity.id;
    const guest = identity.kind === 'guest';
    if (request.headers['x-synastry-actor'] !== identity.kind + ':' + actor) throw new InvitationError(401, 'account_changed');
    if (request.method === 'GET' && !action && !extra.length) {
      const value = part
        ? await service.access(actor, { id: part }, 'detail', null, { guest, withReport: url.searchParams.get('stateOnly') !== '1' })
        : await service.list(actor, url.searchParams.get('cursor'), { guest });
      return send(200, value);
    }
    if (request.method === 'POST' && !extra.length) {
      if (!part) {
        if (guest) throw new InvitationError(403, 'invite_members_only');
        return send(201, await service.create(actor, await readJson(request)));
      }
      if (part === 'link' && ['detail', 'claim', 'decline'].includes(action)) {
        const { token, stateOnly, ...fields } = await readJson(request);
        return send(200, await service.access(actor, { token }, action, fields, { guest, withReport: stateOnly !== true }));
      }
      if (actions.has(action)) {
        return send(200, await service.access(actor, { id: part }, action, await readJson(request), { guest }));
      }
    }
    return send(404, { error: 'invite_not_found' });
  } catch (error) {
    const known = error instanceof InvitationError || error instanceof ModelPermissionError;
    return send(known ? error.status : 503, { error: known ? error.message : 'invite_service_unavailable' });
  }
}
