import { createHmac, randomUUID, timingSafeEqual } from 'node:crypto';
import { projectInvitationChart } from '../model/invitation-chart.mjs';

const idPattern = /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/u;
const tokenPattern = /^[A-Za-z0-9_-]{43}$/u;
const open = new Set(['pending', 'active', 'generating']);
const settings = ['family', 'friendship', 'romance', 'collaboration'];
const inviteDuration = 24 * 60 * 60 * 1000;
const generationTimeout = 120_000;

export class InvitationError extends Error {
  constructor(status, code) {
    super(code);
    this.status = status;
  }
}

function fail(status, code) {
  throw new InvitationError(status, code);
}

function requireId(id) {
  if (typeof id !== 'string' || !idPattern.test(id)) fail(404, 'invite_not_found');
  return id;
}

function relevant(row, member) {
  return row.owner === member || row.recipient === member;
}

function next(row, state) {
  return {
    id: row.id, owner: row.owner, recipient: row.recipient,
    revision: row.revision, expiresAt: row.expiresAt, channel: row.channel, state,
  };
}

function projected(chart, now) {
  try {
    return projectInvitationChart(chart, now);
  } catch {
    fail(422, 'complete_chart_required');
  }
}

function reportFrom(output) {
  const report = {};
  for (const key of settings) {
    const chapter = output?.[key];
    if (typeof chapter !== 'string' || !chapter.trim() || chapter.length > 24_000) {
      throw new Error('Invalid invitation report');
    }
    report[key] = chapter.trim();
  }
  return report;
}

export function createInvitations({ store, directory, tokenKey, externalBase, generate, clock = Date.now }) {
  const jobs = new Map();
  let stopping = false;
  const external = externalBase && new URL(externalBase);
  if (external && (external.protocol !== 'https:' || external.pathname !== '/'
      || external.search || external.hash || external.username || external.password
      || typeof tokenKey !== 'string' || tokenKey.length < 32)) {
    throw new Error('Synastry external invites require an HTTPS origin and a 32-character signing key');
  }

  function tokenFor(id) {
    const bytes = Buffer.from(id.replaceAll('-', ''), 'hex');
    const mac = createHmac('sha256', tokenKey).update('synastry-invite-v1:').update(bytes).digest().subarray(0, 16);
    return Buffer.concat([bytes, mac]).toString('base64url');
  }

  function tokenId(token) {
    if (!external || typeof token !== 'string' || !tokenPattern.test(token)) fail(404, 'invite_not_found');
    const hex = Buffer.from(token, 'base64url').subarray(0, 16).toString('hex');
    const id = hex.replace(/^(.{8})(.{4})(.{4})(.{4})(.{12})$/u, '$1-$2-$3-$4-$5');
    if (!timingSafeEqual(Buffer.from(token), Buffer.from(tokenFor(id)))) fail(404, 'invite_not_found');
    return id;
  }

  async function lookup(ids, { archive, relationship } = {}) {
    const requests = [...new Set(ids.filter(Boolean))].map((id) => ({
      id, ...(archive?.member === id && { archive: archive.reference }),
    }));
    const response = await directory({ members: requests, ...(relationship && { relationship }) });
    const members = new Map(response?.members?.map((member) => [member.id, member]));
    if (requests.some(({ id }) => {
      const member = members.get(id);
      return typeof member?.exists !== 'boolean' || typeof member.eligible !== 'boolean'
        || typeof member.aiAllowed !== 'boolean';
    }) || (relationship && (typeof response.relationship?.following !== 'boolean'
      || typeof response.relationship.blocked !== 'boolean'))) fail(503, 'invite_account_unavailable');
    return { members, relationship: response.relationship };
  }

  function eligible(members, member) {
    if (!members.get(member)?.eligible || !members.get(member).exists) fail(403, 'invite_account_ineligible');
  }

  function terminate(row, state) {
    const changed = store.save(next(row, state), { clear: true });
    if (changed) jobs.get(row.id)?.abort();
    return changed;
  }

  function current(id) {
    let row = store.read(id);
    while (row && open.has(row.state) && row.expiresAt <= clock()) {
      row = terminate(row, 'expired') ?? store.read(id);
    }
    if (row?.state === 'generating' && row.lease <= clock()) {
      const { operation, lease, ...rest } = row;
      row = store.save({ ...rest, state: 'active', generationFailed: true }) ?? store.read(id);
    }
    return row;
  }

  async function checked(id, actor, { candidate, viaToken = false } = {}) {
    for (;;) {
      const row = current(id);
      if (!row) fail(404, 'invite_not_found');
      const isParticipant = relevant(row, actor);
      const claims = row.state === 'pending' ? store.claims(id) : [];
      if (!isParticipant && !claims.includes(actor) && !viaToken) fail(404, 'invite_not_found');
      const ids = [actor, row.owner, row.recipient, candidate, ...(row.owner === actor ? claims : [])];
      const { members } = await lookup(ids);
      if (stopping) fail(503, 'invite_account_unavailable');
      eligible(members, actor);
      if (store.read(id)?.revision !== row.revision || (open.has(row.state) && row.expiresAt <= clock())) continue;
      if ((open.has(row.state) || row.state === 'ready') && [row.owner, row.recipient].filter(Boolean).some((id) => {
        const member = members.get(id);
        return !member.exists || (row.ai?.[id] && !member.aiAllowed);
      })) {
        terminate(row, 'revoked');
        continue;
      }
      return { row, members, claims };
    }
  }

  function view(row, actor, members, claims, viaToken = false, withReport = true) {
    const owner = row.owner === actor;
    const participant = relevant(row, actor);
    const counterpart = members.get(owner ? row.recipient : row.owner);
    // A forwarded link has no participant access and reveals no selected claimant.
    if (!participant && viaToken && row.state !== 'pending') {
      return { role: 'visitor', channel: 'external', state: row.state === 'expired' ? 'expired' : 'closed' };
    }
    return {
      ...(participant || claims.includes(actor) ? { id: row.id } : {}),
      channel: row.channel, state: row.state,
      role: owner ? 'owner' : participant ? 'recipient' : claims.includes(actor) ? 'applicant' : 'visitor',
      expiresAt: new Date(row.expiresAt).toISOString(),
      ...(counterpart?.displayName && { counterpart: counterpart.displayName }),
      ...(participant && {
        ownChart: Boolean(row.charts?.[actor]), otherChart: Boolean(row.charts?.[owner ? row.recipient : row.owner]),
        ownAi: Boolean(row.ai?.[actor]), otherAi: Boolean(row.ai?.[owner ? row.recipient : row.owner]),
        aiAvailable: members.get(actor)?.aiAllowed === true,
        ...(row.state === 'ready' && withReport && { report: row.report, basis: row.basis }),
        ...(row.generationFailed && { generationFailed: true }),
      }),
      ...(owner && row.channel === 'direct' && row.state === 'pending' && { directRecipient: row.recipient }),
      ...(owner && row.channel === 'external' && row.state === 'pending' && {
        ...(external && { link: new URL('/invites/synastry/' + tokenFor(row.id), external).href }),
        applicants: claims.filter((id) => members.get(id)?.eligible && members.get(id).exists)
          .map((id) => ({ id, name: members.get(id).displayName || '木星环用户' })),
      }),
    };
  }

  async function selection(input, actor) {
    if (input?.consent !== true) fail(400, 'chart_consent_required');
    if (input.type === 'manual') return projected(input.chart, clock());
    const { archiveId, snapshotId } = input;
    if (input.type !== 'archive' || typeof archiveId !== 'string' || !archiveId
        || archiveId.length > 128 || !/^[a-f0-9]{64}$/u.test(snapshotId ?? '')) fail(422, 'complete_chart_required');
    const { members } = await lookup([actor], { archive: { member: actor, reference: { archiveId, snapshotId } } });
    eligible(members, actor);
    const match = members.get(actor).archive;
    if (match?.archiveId !== archiveId || match.snapshotId !== snapshotId) fail(422, 'archive_version_unavailable');
    return projected(match.chart, clock());
  }

  async function run(row, controller) {
    try {
      const signal = AbortSignal.any([controller.signal, AbortSignal.timeout(generationTimeout)]);
      const assertion = async () => {
        signal.throwIfAborted();
        const fresh = await checked(row.id, row.owner);
        signal.throwIfAborted();
        if (fresh.row.state !== 'generating' || fresh.row.operation !== row.operation) fail(409, 'invite_state_changed');
        for (const member of [row.owner, row.recipient]) {
          eligible(fresh.members, member);
          if (!fresh.members.get(member).aiAllowed) fail(428, 'invite_ai_required');
        }
        return fresh.row;
      };
      await assertion();
      const generated = await generate(row.charts[row.owner], row.charts[row.recipient], signal, assertion);
      const report = reportFrom(generated.report);
      const live = await assertion();
      store.save({ ...next(live, 'ready'), ai: live.ai, report, basis: generated.basis });
    } catch {
      if (stopping) return;
      const live = current(row.id);
      if (live?.state === 'generating' && live.operation === row.operation) {
        const { operation, lease, ...rest } = live;
        store.save({ ...rest, state: 'active', generationFailed: true });
      }
    } finally {
      if (jobs.get(row.id) === controller) jobs.delete(row.id);
    }
  }

  const expiry = setInterval(() => {
    for (const row of store.expired(clock())) current(row.id);
  }, 60_000);
  expiry.unref();

  return {
    async create(actor, input) {
      const channel = input?.channel;
      if (channel !== 'direct' && channel !== 'external') fail(400, 'invalid_invite_channel');
      if (channel === 'external' && !external) fail(503, 'external_invites_disabled');
      const recipient = channel === 'direct' ? requireId(input.recipient) : null;
      if (actor === recipient) fail(422, 'invite_self');
      const chart = await selection(input.chart, actor);
      const { members, relationship } = await lookup([actor, recipient], {
        ...(recipient && { relationship: { from: actor, to: recipient } }),
      });
      eligible(members, actor);
      if (recipient && (!members.get(recipient)?.eligible || !members.get(recipient).exists
          || !relationship.following || relationship.blocked)) fail(403, 'invite_following_required');
      const row = store.create({
        id: randomUUID(), owner: actor, recipient, expiresAt: clock() + inviteDuration,
        state: 'pending', channel, charts: { [actor]: chart }, ai: {},
      });
      return view(row, actor, members, []);
    },
    async list(actor, cursor) {
      let time = Number.MAX_SAFE_INTEGER;
      let id = '~';
      if (cursor) {
        const [rawTime, rawId] = cursor.split('.');
        time = Number(rawTime);
        if (!Number.isSafeInteger(time) || !idPattern.test(rawId ?? '')) fail(400, 'invalid_invite_cursor');
        id = rawId;
      }
      eligible((await lookup([actor])).members, actor);
      const rows = store.list(actor, time, id);
      const items = [];
      for (const row of rows.slice(0, 30)) {
        const fresh = current(row.id);
        const claims = fresh.state === 'pending' ? store.claims(row.id) : [];
        if (relevant(fresh, actor) || claims.includes(actor)) {
          items.push({
            id: fresh.id, channel: fresh.channel, state: fresh.state,
            role: fresh.owner === actor ? 'owner' : fresh.recipient === actor ? 'recipient' : 'applicant',
            expiresAt: new Date(fresh.expiresAt).toISOString(),
          });
        }
      }
      const last = rows[29];
      return { items, ...(rows.length > 30 && { nextCursor: last.expiresAt + '.' + last.id }) };
    },
    async access(actor, locator, action, input, { native = false, withReport = true } = {}) {
      const viaToken = locator.token !== undefined;
      const id = viaToken ? tokenId(locator.token) : requireId(locator.id);
      if (viaToken && !['detail', 'claim', 'decline'].includes(action)) fail(404, 'invite_not_found');
      const chart = action === 'chart' ? await selection(input, actor) : null;
      const candidate = action === 'approve' ? requireId(input?.candidate) : null;
      for (;;) {
        const { row, members, claims } = await checked(id, actor, { viaToken, candidate });
        const render = (value = row, applicants = claims) => view(value, actor, members, applicants, viaToken, withReport);
        const owner = row.owner === actor;
        const participant = relevant(row, actor);
        if (viaToken && row.channel !== 'external') fail(404, 'invite_not_found');
        if (action === 'detail') return render();
        if (action === 'generate' && owner && ['generating', 'ready'].includes(row.state)) return render();
        if (action === 'revoke' && participant && row.state === 'revoked') return render();
        if (action === 'claim' && viaToken && native && claims.includes(actor)) return render();
        if (action === 'accept' && row.channel === 'direct' && row.recipient === actor && row.state === 'active') return render();
        if (action === 'approve' && owner && row.recipient === candidate && row.state === 'active') return render();
        let saved;
        if (action === 'claim' && viaToken && native && row.state === 'pending' && !owner) {
          if (claims.length >= 24) fail(409, 'invite_applications_full');
          saved = store.save(row, { claim: actor });
          if (saved) return render(saved, [...claims, actor]);
        } else if (action === 'decline' && !participant && claims.includes(actor) && row.state === 'pending') {
          saved = store.save(row, { removeClaim: actor });
          if (saved) return { role: 'visitor', channel: row.channel, state: 'declined' };
        } else if (action === 'accept' && row.channel === 'direct' && row.state === 'pending' && row.recipient === actor) {
          saved = store.save({ ...row, state: 'active' });
        } else if (action === 'approve' && owner && row.channel === 'external' && row.state === 'pending'
            && claims.includes(candidate)) {
          eligible(members, candidate);
          saved = store.save({ ...row, state: 'active', recipient: candidate }, { clear: true });
        } else if (action === 'cancel' && owner && open.has(row.state)) {
          saved = terminate(row, 'cancelled');
        } else if (action === 'decline' && row.recipient === actor && row.state === 'pending') {
          saved = terminate(row, 'declined');
        } else if (action === 'revoke' && participant && (open.has(row.state) || row.state === 'ready')) {
          saved = terminate(row, 'revoked');
        } else if (action === 'chart' && participant && (row.state === 'active' || (owner && row.state === 'pending'))) {
          saved = store.save({ ...row, charts: { ...row.charts, [actor]: chart } });
        } else if (action === 'authorize' && participant && (row.state === 'active' || (owner && row.state === 'pending'))) {
          if (input?.consent !== true || !members.get(actor).aiAllowed) fail(428, 'invite_ai_required');
          saved = store.save({ ...row, ai: { ...row.ai, [actor]: true } });
        } else if (action === 'generate' && owner && row.state === 'active') {
          if (!generate || stopping) fail(503, 'invite_generation_unavailable');
          for (const member of [row.owner, row.recipient]) {
            eligible(members, member);
            if (!row.charts[member]) fail(422, 'complete_chart_required');
            if (!row.ai[member] || !members.get(member).aiAllowed) fail(428, 'invite_ai_required');
          }
          saved = store.save({ ...row, state: 'generating', generationFailed: false,
            operation: randomUUID(), lease: clock() + generationTimeout + 15_000 });
          if (saved) {
            const controller = new AbortController();
            jobs.set(id, controller);
            void run(saved, controller);
          }
        } else {
          if (action === 'claim' && !native) fail(403, 'invite_android_required');
          fail(409, 'invite_state_changed');
        }
        if (saved) return render(saved, saved.state === 'pending' ? claims : []);
      }
    },
    accountDeleted(member) {
      requireId(member);
      for (const record of store.participants(member)) {
        let row = record;
        while (open.has(row.state) || row.state === 'ready') {
          if (terminate(row, 'revoked')) break;
          row = store.read(row.id);
        }
      }
      store.removeClaims(member);
    },
    close() {
      stopping = true;
      clearInterval(expiry);
      for (const [id, job] of jobs) {
        job.abort();
        const row = store.read(id);
        if (row?.state === 'generating') {
          const { operation, lease, ...rest } = row;
          store.save({ ...rest, state: 'active', generationFailed: true });
        }
      }
      store.close();
    },
  };
}
