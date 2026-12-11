import { timingSafeEqual } from 'node:crypto';
import { fail } from '../control/account-failure.mjs';
import { projectSynastrySnapshot } from '../history/model/synastry-projection.mjs';
import { profileForVisitor } from '../profile/model/profile.mjs';

const memberId = /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/u;
const archiveId = /^[a-f0-9]{64}$/u;
const purpose = 'synastry.cloud_interpretation';

export function createSynastryInviteDirectory({ store, agreements, key, now = Date.now }) {
  if (!key) return null;
  if (key.length < 32 || /\s/u.test(key)) throw new Error('Invalid SYNASTRY_INVITE_ACCOUNT_KEY');
  const expected = Buffer.from('Bearer ' + key);

  return async (request, readInput) => {
    const provided = Buffer.from(request.headers.authorization ?? '');
    if (request.headers.origin !== undefined || !['127.0.0.1', '::1', '::ffff:127.0.0.1'].includes(request.socket.remoteAddress)
        || provided.length !== expected.length || !timingSafeEqual(provided, expected)) fail(403);

    const { members, relationship } = await readInput();
    const validId = (id) => typeof id === 'string' && memberId.test(id);
    const validArchive = (id) => typeof id === 'string' && archiveId.test(id);
    if (!Array.isArray(members) || members.length < 1 || members.length > 27 || members.some((entry) =>
      !validId(entry?.id) || !['member', 'guest'].includes(entry.kind) || (entry.archive !== undefined &&
        (entry.kind !== 'member' || !validArchive(entry.archive?.archiveId) || !validArchive(entry.archive?.snapshotId))))) fail(400);
    const ids = new Map(members.map(({ id, kind }) => [id, kind]));
    if (ids.size !== members.length || (relationship !== undefined &&
        (ids.get(relationship?.from) !== 'member' || ids.get(relationship?.to) !== 'member' ||
          relationship.from === relationship.to))) fail(400);

    const queryTime = now();
    return {
      members: members.map(({ id, kind, archive }) => {
        const identity = { kind, id };
        if (kind === 'guest') {
          const guest = store.getGuestById(id, queryTime);
          if (!guest) return { id, exists: false, eligible: false, aiAllowed: false };
          const eligible = agreements.isConfirmed(identity);
          return { id, exists: true, eligible, aiAllowed: eligible && agreements.isAllowed(identity, purpose),
            expiresAt: guest.expiresAt };
        }
        const profile = store.getProfile(id);
        if (!profile) return { id, exists: false, eligible: false, aiAllowed: false };
        const eligible = profile.nickname_pending !== 1 && agreements.isConfirmed(identity);
        const aiAllowed = eligible && agreements.isAllowed(identity, purpose);
        const { displayName } = profileForVisitor(profile);
        const entry = { id, exists: true, eligible, aiAllowed, ...(displayName && { displayName }) };
        if (eligible && archive && archive.snapshotId === archive.archiveId) {
          const { snapshot } = projectSynastrySnapshot(store.getDestinyArchive(identity, archive.archiveId), false);
          if (snapshot?.timeKnown && ['bazi', 'ziwei', 'western'].every((system) => snapshot[system]?.status === 'complete')) {
            entry.archive = { ...archive, chart: snapshot };
          }
        }
        return entry;
      }),
      ...(relationship && { relationship: {
        following: store.social.relation(relationship.from, relationship.to).follows &&
          store.social.relation(relationship.to, relationship.from).follows,
        blocked: store.social.isBlocked(relationship.from, relationship.to),
      } }),
    };
  };
}

export function createSynastryLifecycleNotifier({ key, baseUrl }) {
  if (!key) return undefined;
  async function notify(action, body) {
    const endpoint = new URL('/synastry/invitations/internal/' + action, baseUrl);
    const response = await fetch(endpoint, {
      method: 'POST', redirect: 'error', signal: AbortSignal.timeout(4000),
      headers: { Authorization: 'Bearer ' + key, 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
    await response.text();
    if (!response.ok) throw new Error(`Synastry lifecycle notification returned ${response.status}`);
  }
  return {
    accountDeleted: (member) => notify('account-deleted', { member }),
    guestEnded: (guest) => notify('guest-ended', { guest }),
  };
}
