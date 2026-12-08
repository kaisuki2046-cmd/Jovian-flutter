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
    ...(row.guestRecipient && { guestRecipient: row.guestRecipient }),
    // Retain the pair's lookup key even after withdrawal, so reopening cannot recreate it.
    ...(row.shareLink && { shareLink: true }),
    ...(row.shareId && { shareId: row.shareId }),
    ...(state === 'ready' && row.recipientName && { recipientName: row.recipientName }),
  };
}

function guestNickname(value) {
  const nickname = typeof value === 'string' ? value.trim() : '';
  if (!nickname || [...nickname].length > 40 || /[\p{Cc}\p{Cf}]/u.test(nickname)) {
    fail(422, 'invite_guest_nickname_required');
  }
  return nickname;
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
  if (external && (external.protocol !== 'https:' || external.port || external.pathname !== '/'
      || external.search || external.hash || external.username || external.password
      || typeof tokenKey !== 'string' || tokenKey.length < 32 || /\s/u.test(tokenKey))) {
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

  async function lookup(ids, { archive, relationship, guests = new Set() } = {}) {
    const requests = [...new Set(ids.filter(Boolean))].map((id) => ({
      id, kind: guests.has(id) ? 'guest' : 'member',
      ...(archive?.member === id && { archive: archive.reference }),
    }));
    const response = await directory({ members: requests, ...(relationship && { relationship }) });
    const members = new Map(response?.members?.map((member) => [member.id, member]));
    if (requests.some(({ id, kind }) => {
      const member = members.get(id);
      return typeof member?.exists !== 'boolean' || typeof member.eligible !== 'boolean'
        || typeof member.aiAllowed !== 'boolean'
        || (kind === 'guest' && member.exists && !Number.isSafeInteger(member.expiresAt));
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
    while (row && open.has(row.state)) {
      const now = clock();
      const state = row.expiresAt <= now ? 'expired' : row.guestRecipient?.expiresAt <= now ? 'closed' : null;
      if (!state) break;
      row = terminate(row, state) ?? store.read(id);
    }
    if (row?.state === 'generating' && row.lease <= clock()) {
      const { operation, lease, ...rest } = row;
      row = store.save({ ...rest, state: 'active', generationFailed: true }) ?? store.read(id);
    }
    return row;
  }

  async function checked(id, actor, { candidate, viaToken = false, guest = false } = {}) {
    for (;;) {
      const row = current(id);
      if (!row) fail(404, 'invite_not_found');
      if (guest && row.channel !== 'external') fail(404, 'invite_not_found');
      const isParticipant = relevant(row, actor);
      const claims = row.state === 'pending' ? store.claims(id) : [];
      if (!isParticipant && !claims.includes(actor) && !viaToken) fail(404, 'invite_not_found');
      const ids = [actor, row.owner, row.recipient, candidate, ...(row.owner === actor ? claims : [])];
      const guests = new Set(Object.keys(row.guestClaims ?? {}));
      if (row.guestRecipient) guests.add(row.recipient);
      if (guest) guests.add(actor);
      const { members } = await lookup(ids, { guests });
      if (stopping) fail(503, 'invite_account_unavailable');
      eligible(members, actor);
      if (guest && members.get(actor).expiresAt <= clock()) fail(401, 'account_session_required');
      if (store.read(id)?.revision !== row.revision || (open.has(row.state) && row.expiresAt <= clock())) continue;
      const guestRecipient = row.guestRecipient && members.get(row.recipient);
      const guestEnded = guestRecipient && (!guestRecipient.exists || guestRecipient.expiresAt <= clock());
      if (guestEnded && open.has(row.state)) {
        terminate(row, 'closed');
        continue;
      }
      const inactiveClaims = claims.filter((id) => row.guestClaims?.[id] && members.has(id)
        && (!members.get(id).exists || members.get(id).expiresAt <= clock()));
      if (inactiveClaims.length) {
        const guestClaims = { ...row.guestClaims };
        for (const id of inactiveClaims) delete guestClaims[id];
        store.save({ ...row, guestClaims }, { removeClaims: inactiveClaims });
        continue;
      }
      if ((open.has(row.state) || row.state === 'ready') && [row.owner, row.recipient].filter(Boolean).some((id) => {
        if (id === row.recipient && guestEnded) return false;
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
    const counterpart = owner && row.guestRecipient
      ? row.guestRecipient.nickname
      : members.get(owner ? row.recipient : row.owner)?.displayName || (owner && row.recipientName);
    // A forwarded link has no participant access and reveals no selected claimant.
    if (!participant && viaToken && row.state !== 'pending') {
      return { role: 'visitor', channel: 'external', state: row.state === 'expired' ? 'expired' : 'closed' };
    }
    return {
      ...(participant || claims.includes(actor) ? { id: row.id } : {}),
      channel: row.channel, state: row.state,
      role: owner ? 'owner' : participant ? 'recipient' : claims.includes(actor) ? 'applicant' : 'visitor',
      ...(row.shareLink && { shareLink: true }),
      ...(row.shareId && { sharedPair: true }),
      ...(row.shareLink && !participant && { aiAvailable: members.get(actor)?.aiAllowed === true }),
      expiresAt: new Date(row.expiresAt).toISOString(),
      ...(counterpart && { counterpart }),
      ...(participant && {
        ownChart: Boolean(row.charts?.[actor]), otherChart: Boolean(row.charts?.[owner ? row.recipient : row.owner]),
        ownAi: Boolean(row.ai?.[actor]), otherAi: Boolean(row.ai?.[owner ? row.recipient : row.owner]),
        aiAvailable: members.get(actor)?.aiAllowed === true,
        ...(row.state === 'ready' && withReport && { report: row.report, basis: row.basis }),
        ...(row.generationFailed && { generationFailed: true }),
        ...(row.generationBusy && { generationBusy: true }),
      }),
      ...(owner && row.channel === 'direct' && row.state === 'pending' && { directRecipient: row.recipient }),
      ...(owner && row.channel === 'external' && row.state === 'pending' && {
        ...(external && { link: new URL('/invites/synastry/' + tokenFor(row.id), external).href }),
        ...(!row.shareLink && { applicants: claims.filter((id) => members.get(id)?.eligible && members.get(id).exists)
          .map((id) => ({ id, name: row.guestClaims?.[id]?.nickname || members.get(id).displayName || '木星环用户' })) }),
      }),
    };
  }

  async function selection(input, actor, guest = false) {
    if (input?.consent !== true) fail(400, 'chart_consent_required');
    if (input.type === 'manual') return projected(input.chart, clock());
    const { archiveId, snapshotId } = input;
    if (guest || input.type !== 'archive' || typeof archiveId !== 'string' || !archiveId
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
    } catch (error) {
      if (stopping) return;
      const live = current(row.id);
      if (live?.state === 'generating' && live.operation === row.operation) {
        const { operation, lease, ...rest } = live;
        // Keep the pair ready to retry when all generation slots are occupied.
        const generationBusy = error instanceof InvitationError && error.message === 'invite_generation_busy';
        store.save({ ...rest, state: 'active', generationFailed: true, generationBusy });
      }
    } finally {
      if (jobs.get(row.id) === controller) jobs.delete(row.id);
    }
  }

  function generating(row, now = clock()) {
    if (!generate || stopping) fail(503, 'invite_generation_unavailable');
    return { ...row, state: 'generating', generationFailed: false,
      generationBusy: false,
      operation: randomUUID(), lease: now + generationTimeout + 15_000 };
  }

  function start(row) {
    const controller = new AbortController();
    jobs.set(row.id, controller);
    void run(row, controller);
  }

  async function accessShare(actor, id, action, input, { guest, withReport }) {
    for (;;) {
      // Resolve by session identity before the link's expiry or cancellation is checked.
      const existing = store.shareResult(id, actor);
      if (existing && (action === 'claim' || action === 'detail')) {
        const { row, members } = await checked(existing.id, actor, { guest });
        return view(row, actor, members, [], false, withReport);
      }
      const { row, members } = await checked(id, actor, { viaToken: true, guest });
      if (action === 'detail') return view(row, actor, members, [], true, withReport);
      if (action !== 'claim' || row.owner === actor) fail(409, 'invite_state_changed');
      if (store.shareResult(id, actor)) continue;
      if (row.state !== 'pending') fail(409, 'invite_state_changed');
      if (input?.aiConsent !== true || (guest && input.retainForOwner !== true)
          || !members.get(actor).aiAllowed) fail(428, 'invite_ai_required');
      const member = members.get(actor);
      const nickname = guest ? guestNickname(input.nickname) : member.displayName || '木星环用户';
      if (input.chart?.type !== 'manual') fail(422, 'complete_chart_required');
      const chart = await selection(input.chart, actor, guest);
      const now = clock();
      if (guest && member.expiresAt <= now) fail(401, 'account_session_required');
      const pair = store.createShareResult(row, generating({
        id: randomUUID(), shareId: id, owner: row.owner, recipient: actor, channel: 'external',
        expiresAt: now + inviteDuration,
        charts: { [row.owner]: row.charts[row.owner], [actor]: chart },
        ai: { [row.owner]: true, [actor]: true },
        recipientName: nickname,
        ...(guest && { guestRecipient: { nickname, expiresAt: member.expiresAt } }),
      }, now), now);
      if (pair) {
        start(pair);
        return view(pair, actor, members, [], false, withReport);
      }
    }
  }

  const expiry = setInterval(() => {
    for (const row of store.expired(clock())) current(row.id);
  }, 60_000);
  expiry.unref();

  return {
    async create(actor, input) {
      const shareLink = input?.channel === 'share';
      const channel = shareLink ? 'external' : input?.channel;
      if (channel !== 'direct' && channel !== 'external') fail(400, 'invalid_invite_channel');
      if (channel === 'external' && !external) fail(503, 'external_invites_disabled');
      const recipient = channel === 'direct' ? requireId(input.recipient) : null;
      if (actor === recipient) fail(422, 'invite_self');
      const chart = await selection(input.chart, actor);
      const { members, relationship } = await lookup([actor, recipient], {
        ...(recipient && { relationship: { from: actor, to: recipient } }),
      });
      eligible(members, actor);
      if (shareLink && (input.aiConsent !== true || !members.get(actor).aiAllowed)) fail(428, 'invite_ai_required');
      if (recipient && (!members.get(recipient)?.eligible || !members.get(recipient).exists
          || !relationship.following || relationship.blocked)) fail(403, 'invite_following_required');
      const row = store.create({
        id: randomUUID(), owner: actor, recipient, expiresAt: clock() + inviteDuration,
        state: 'pending', channel, charts: { [actor]: chart },
        ai: shareLink ? { [actor]: true } : {},
        ...(shareLink && { shareLink: true }),
      });
      return view(row, actor, members, []);
    },
    async list(actor, cursor, { guest = false } = {}) {
      let time = Number.MAX_SAFE_INTEGER;
      let id = '~';
      if (cursor) {
        const [rawTime, rawId] = cursor.split('.');
        time = Number(rawTime);
        if (!Number.isSafeInteger(time) || !idPattern.test(rawId ?? '')) fail(400, 'invalid_invite_cursor');
        id = rawId;
      }
      const { members } = await lookup([actor], { guests: new Set(guest ? [actor] : []) });
      eligible(members, actor);
      if (guest && members.get(actor).expiresAt <= clock()) fail(401, 'account_session_required');
      const rows = store.list(actor, time, id);
      const items = [];
      for (const row of rows.slice(0, 30)) {
        const fresh = current(row.id);
        const claims = fresh.state === 'pending' ? store.claims(row.id) : [];
        if ((!guest || fresh.channel === 'external') && (relevant(fresh, actor) || claims.includes(actor))) {
          items.push({
            id: fresh.id, channel: fresh.channel, state: fresh.state,
            role: fresh.owner === actor ? 'owner' : fresh.recipient === actor ? 'recipient' : 'applicant',
            expiresAt: new Date(fresh.expiresAt).toISOString(),
            ...(fresh.shareLink && { shareLink: true }),
            ...(fresh.shareId && { sharedPair: true }),
            ...(fresh.owner === actor && fresh.recipientName && { counterpart: fresh.recipientName }),
          });
        }
      }
      const last = rows[29];
      return { items, ...(rows.length > 30 && { nextCursor: last.expiresAt + '.' + last.id }) };
    },
    async access(actor, locator, action, input, { withReport = true, guest = false } = {}) {
      const viaToken = locator.token !== undefined;
      const id = viaToken ? tokenId(locator.token) : requireId(locator.id);
      if (viaToken && !['detail', 'claim', 'decline'].includes(action)) fail(404, 'invite_not_found');
      if (viaToken && store.read(id)?.shareLink) return accessShare(actor, id, action, input, { guest, withReport });
      if (guest && !['detail', 'claim', 'decline', 'chart', 'authorize', 'revoke', 'generate'].includes(action)) {
        fail(403, 'invite_members_only');
      }
      const chart = action === 'chart' ? await selection(input, actor, guest) : null;
      const candidate = action === 'approve' ? requireId(input?.candidate) : null;
      for (;;) {
        const { row, members, claims } = await checked(id, actor, { viaToken, candidate, guest });
        const render = (value = row, applicants = claims) => view(value, actor, members, applicants, viaToken, withReport);
        const owner = row.owner === actor;
        const participant = relevant(row, actor);
        if (viaToken && (row.channel !== 'external' || row.shareId)) fail(404, 'invite_not_found');
        if (guest && action === 'generate' && !row.shareId) fail(403, 'invite_members_only');
        // The share fixes the owner's chart. Each submitted pair fixes both charts and consents.
        if ((row.shareLink && !['detail', 'cancel'].includes(action))
            || (row.shareId && !['detail', 'revoke', 'generate'].includes(action))) fail(409, 'invite_state_changed');
        const canGenerate = row.shareId ? actor === row.recipient : owner;
        if (action === 'detail') return render();
        if (action === 'generate' && canGenerate && ['generating', 'ready'].includes(row.state)) return render();
        if (action === 'revoke' && participant && row.state === 'revoked') return render();
        if (action === 'claim' && viaToken && claims.includes(actor)) return render();
        if (action === 'accept' && row.channel === 'direct' && row.recipient === actor && row.state === 'active') return render();
        if (action === 'approve' && owner && row.recipient === candidate && row.state === 'active') return render();
        let saved;
        if (action === 'claim' && viaToken && row.state === 'pending' && !owner) {
          if (claims.length >= 24) fail(409, 'invite_applications_full');
          let application = row;
          if (guest) {
            const nickname = guestNickname(input?.nickname);
            const guestChart = await selection(input.chart, actor, true);
            const expiresAt = members.get(actor).expiresAt;
            if (expiresAt <= clock()) fail(401, 'account_session_required');
            application = { ...row, guestClaims: {
              ...row.guestClaims, [actor]: { nickname, chart: guestChart, expiresAt },
            } };
          }
          saved = store.save(application, { claim: actor });
          if (saved) return render(saved, [...claims, actor]);
        } else if (action === 'decline' && !participant && claims.includes(actor) && row.state === 'pending') {
          const guestClaims = { ...row.guestClaims };
          delete guestClaims[actor];
          saved = store.save({ ...row, guestClaims }, { removeClaims: [actor] });
          if (saved) return { role: 'visitor', channel: row.channel, state: 'declined' };
        } else if (action === 'accept' && row.channel === 'direct' && row.state === 'pending' && row.recipient === actor) {
          saved = store.save({ ...row, state: 'active' });
        } else if (action === 'approve' && owner && row.channel === 'external' && row.state === 'pending'
            && claims.includes(candidate)) {
          eligible(members, candidate);
          const { guestClaims, ...pending } = row;
          const selected = guestClaims?.[candidate];
          saved = store.save({ ...pending, state: 'active', recipient: candidate,
            ...(selected && {
              guestRecipient: { nickname: selected.nickname, expiresAt: selected.expiresAt },
              charts: { ...row.charts, [candidate]: selected.chart },
            }),
          }, { clear: true });
        } else if (action === 'cancel' && owner && open.has(row.state)) {
          saved = terminate(row, 'cancelled');
        } else if (action === 'decline' && row.recipient === actor && row.state === 'pending') {
          saved = terminate(row, 'declined');
        } else if (action === 'revoke' && participant && (open.has(row.state) || row.state === 'ready')) {
          saved = terminate(row, 'revoked');
        } else if (action === 'chart' && participant && (row.state === 'active' || (owner && row.state === 'pending'))) {
          saved = store.save({ ...row, charts: { ...row.charts, [actor]: chart } });
        } else if (action === 'authorize' && participant && (row.state === 'active' || (owner && row.state === 'pending'))) {
          if (input?.consent !== true || (guest && input.retainForOwner !== true) || !members.get(actor).aiAllowed) {
            fail(428, 'invite_ai_required');
          }
          saved = store.save({ ...row, ai: { ...row.ai, [actor]: true } });
        } else if (action === 'generate' && canGenerate && row.state === 'active') {
          for (const member of [row.owner, row.recipient]) {
            eligible(members, member);
            if (!row.charts[member]) fail(422, 'complete_chart_required');
            if (!row.ai[member] || !members.get(member).aiAllowed) fail(428, 'invite_ai_required');
          }
          saved = store.save(generating(row));
          if (saved) start(saved);
        } else {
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
    guestEnded(guest) {
      requireId(guest);
      for (const record of store.participants(guest)) {
        let row = record;
        while (row.recipient === guest && row.guestRecipient && open.has(row.state)) {
          if (terminate(row, 'closed')) break;
          row = store.read(row.id);
        }
      }
      for (const record of store.claimed(guest)) {
        let row = record;
        while (row.guestClaims?.[guest]) {
          const guestClaims = { ...row.guestClaims };
          delete guestClaims[guest];
          if (store.save({ ...row, guestClaims }, { removeClaims: [guest] })) break;
          row = store.read(row.id);
        }
      }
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
