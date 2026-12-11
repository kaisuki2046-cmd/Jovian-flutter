import assert from 'node:assert/strict';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Readable } from 'node:stream';
import test from 'node:test';
import { ModelPermissionError } from '../../account/server-entry.mjs';
import { createInvitations, InvitationError } from '../control/invitations.mjs';
import { openInvitationStore } from '../storage/invitations.mjs';
import { handleInvitations } from './invitations.mjs';

const [owner, recipient, forwarded, visitor] = [1, 2, 3, 4].map((i) => '00000000-0000-4000-8000-00000000000' + i);
const internalKey = 'test-internal-service-key-for-synastry-2026';
const archiveId = 'a'.repeat(64);
const reply = {
  report: { family: '亲情报告', friendship: '友情报告', romance: '爱情报告', collaboration: '合作报告' },
  basis: { family: [{ id: 4, interpretation: '亲情依据' }] },
};

function testChart() {
  const version = { status: 'complete', engineName: 'test', engineVersion: '1', rulesetVersion: 'test' };
  const branches = [...'子丑寅卯辰巳午未申酉戌亥'];
  return {
    birthContext: { address: 'raw-address' },
    bazi: { ...version, luckContext: { birthday: 'raw-date' }, pillars: ['year', 'month', 'day', 'hour'].map((position) =>
      ({ position, stem: '甲', branch: '子', hiddenStems: ['癸'], shenSha: [], shenShaComplete: true })) },
    ziwei: { ...version, lifePalaceBranch: '子', bodyPalaceBranch: '丑',
      palaces: ['命宫', '兄弟', '夫妻', '子女', '财帛', '疾厄', '迁移', '仆役', '官禄', '田宅', '福德', '父母']
        .map((name, index) => ({ name, earthlyBranch: branches[index], majorStars: [], minorStars: [], adjectiveStars: [] })) },
    western: { ...version, zodiac: 'tropical', houseSystem: 'whole-sign', ascendant: 13, midheaven: 24,
      houses: branches.map((_, index) => index * 30),
      positions: ['Sun', 'Moon', 'Mercury', 'Venus', 'Mars', 'Jupiter', 'Saturn', 'Uranus', 'Neptune', 'Pluto']
        .map((planet, index) => ({ planet, longitude: index * 25 })) },
  };
}

const manual = () => ({ type: 'manual', consent: true, chart: testChart() });
const archive = { type: 'archive', consent: true, archiveId, snapshotId: archiveId };

async function setup(t, run = async () => reply, databasePath) {
  const members = new Map([owner, recipient, forwarded].map((id, index) =>
    [id, { id, exists: true, eligible: true, aiAllowed: true, displayName: ['甲', '乙', '丙'][index] }]));
  let now = 1760000000000;
  members.set(visitor, { id: visitor, exists: true, eligible: true, aiAllowed: true, expiresAt: now + 60 * 60 * 1000 });
  let calls = 0;
  const store = openInvitationStore(databasePath);
  const service = createInvitations({
    store, clock: () => now, externalBase: 'https://invites.example.test',
    tokenKey: 'test-invitation-public-token-signing-key-2026',
    directory: async ({ members: wanted, relationship }) => ({
      members: wanted.map(({ id, kind, archive: reference }) => ({
        ...((id === visitor) !== (kind === 'guest') ? { exists: false, eligible: false, aiAllowed: false }
          : members.get(id)),
        id,
        ...(id === owner && reference?.archiveId === archiveId && {
          archive: { archiveId, snapshotId: archiveId, chart: testChart() },
        }),
      })),
      ...(relationship && { relationship: { following: relationship.to === recipient, blocked: false } }),
    }),
    generate: async (a, b, signal, assertAllowed) => {
      calls++;
      assert.doesNotMatch(JSON.stringify([a, b]), /raw-address|raw-date|birthContext|luckContext/u);
      await assertAllowed();
      return run(signal, b);
    },
  });
  t.after(() => service.close());
  const base = 'http://localhost/synastry/invitations';
  async function request(actor, path = '', body, { web = false, key, expected = actor } = {}) {
    const input = Object.assign(Readable.from(body === undefined ? [] : [Buffer.from(JSON.stringify(body))]), {
      method: body === undefined ? 'GET' : 'POST',
      socket: { remoteAddress: '127.0.0.1' },
      headers: {
        ...(actor && (web ? { cookie: actor, origin: 'http://localhost:8000' } : { 'x-account-session': actor })),
        ...(expected && { 'x-synastry-actor': (expected === visitor ? 'guest:' : 'member:') + expected }),
        ...(key && { authorization: 'Bearer ' + key }),
        ...(body !== undefined && { 'content-type': 'application/json' }),
      },
    });
    return handleInvitations(input, new URL(base + path), (status, value) => ({
      status, value: JSON.parse(JSON.stringify(value)),
    }), {
      service, internalKey,
      readPermission: async (headers) => {
        const id = headers['x-account-session'] ?? headers.cookie;
        if (!members.get(id)?.exists || members.get(id).expiresAt <= now) throw new ModelPermissionError(401);
        return { identity: { kind: id === visitor ? 'guest' : 'member', id }, allowed: members.get(id).aiAllowed };
      },
    });
  }
  return { request, store, members, advance: (ms) => { now += ms; }, calls: () => calls };
}

async function ready(request, id) {
  for (let attempt = 0; attempt < 25; attempt++) {
    const response = await request(owner, '/' + id);
    if (response.value.state === 'ready') return response.value;
    await new Promise((resolve) => setTimeout(resolve, 10));
  }
  assert.fail('Expected ready invitation');
}

const guestApplication = () => ({ nickname: '游客乙', chart: manual() });

async function prepareGuest(request) {
  const invite = (await request(owner, '', { channel: 'external', chart: manual() })).value;
  const token = new URL(invite.link).pathname.split('/').at(-1);
  const path = '/' + invite.id;
  assert.equal((await request(visitor, '/link/claim', { token, ...guestApplication() })).value.role, 'applicant');
  const applied = (await request(owner, path)).value;
  assert.deepEqual(applied.applicants, [{ id: visitor, name: '游客乙' }]);
  assert.equal(applied.otherChart, false);
  assert.equal((await request(owner, path + '/approve', { candidate: visitor })).value.otherChart, true);
  assert.equal((await request(owner, path + '/authorize', { consent: true })).value.ownAi, true);
  assert.equal((await request(visitor, path + '/authorize', { consent: true })).status, 428);
  assert.equal((await request(visitor, path + '/authorize', { consent: true, retainForOwner: true })).value.ownAi, true);
  return { id: invite.id, path, token };
}

test('guest application requires a nickname and chart and cannot create or enter a direct invite', async (t) => {
  const { request, store } = await setup(t);
  const direct = (await request(owner, '', { channel: 'direct', recipient, chart: manual() })).value;
  assert.equal((await request(visitor, '/' + direct.id)).status, 404);
  assert.equal((await request(visitor, '', { channel: 'external', chart: manual() })).status, 403);
  const invite = (await request(owner, '', { channel: 'external', chart: manual() })).value;
  const token = new URL(invite.link).pathname.split('/').at(-1);
  assert.equal((await request(visitor, '/link/claim', { token, chart: manual() })).value.error,
    'invite_guest_nickname_required');
  assert.equal((await request(visitor, '/link/claim', { token, nickname: '游客乙', chart: archive })).value.error,
    'complete_chart_required');
  assert.equal((await request(visitor, '/link/claim', {
    token, nickname: '游客乙', chart: { ...manual(), consent: false },
  })).value.error, 'chart_consent_required');
  assert.equal((await request(visitor, '/link/claim', { token, ...guestApplication() })).status, 200);
  assert.equal((await request(recipient, '/link/claim', { token })).status, 200);
  assert.equal((await request(owner, '/' + invite.id + '/approve', { candidate: recipient })).status, 200);
  assert.equal(store.read(invite.id).guestClaims, undefined);
  assert.equal((await request(visitor, '/link/detail', { token })).value.state, 'closed');
});

test('guest may revoke while live and owner keeps a separate completed report after guest expiry', async (t) => {
  const { request, advance, store } = await setup(t);
  const first = await prepareGuest(request);
  await request(owner, first.path + '/generate', {});
  await ready(request, first.id);
  assert.equal((await request(visitor, first.path + '/revoke', {})).value.state, 'revoked');
  const revoked = (await request(owner, first.path)).value;
  assert.equal(revoked.report, undefined);
  assert.equal(revoked.basis, undefined);

  const second = await prepareGuest(request);
  await request(owner, second.path + '/generate', {});
  await ready(request, second.id);
  assert.deepEqual((await request(visitor, second.path)).value.report, reply.report);
  assert.deepEqual((await request(visitor)).value.items.map(({ id }) => id).sort(), [first.id, second.id].sort());
  advance(60 * 60 * 1000);
  assert.equal((await request(visitor, second.path)).status, 401);
  assert.equal((await request(visitor, second.path + '/revoke', {})).status, 401);
  assert.deepEqual((await request(owner, second.path)).value.report, reply.report);
  assert.deepEqual((await request(owner, second.path)).value.basis, reply.basis);
  assert.equal((await request(null, '/internal/guest-ended', { guest: visitor }, { key: internalKey })).status, 200);
  assert.equal(store.read(second.id).state, 'ready');
});

test('guest session ending before publication closes the invite and aborts generation', async (t) => {
  let begin;
  let finish;
  const started = new Promise((resolve) => { begin = resolve; });
  const delayed = new Promise((resolve) => { finish = resolve; });
  const { request, members, store } = await setup(t, async (signal) => {
    begin(signal);
    await delayed;
    return reply;
  });
  const invite = await prepareGuest(request);
  await request(owner, invite.path + '/generate', {});
  const signal = await started;
  assert.equal((await request(null, '/internal/guest-ended', { guest: visitor })).status, 403);
  members.get(visitor).exists = false;
  assert.equal((await request(null, '/internal/guest-ended', { guest: visitor }, { key: internalKey })).status, 200);
  assert.equal(signal.aborted, true);
  finish();
  const closed = (await request(owner, invite.path)).value;
  assert.equal(closed.state, 'closed');
  assert.equal(closed.report, undefined);
  assert.equal(store.read(invite.id).charts, undefined);
});

test('direct invite binds the followed member and shares one authorized report', async (t) => {
  const app = await setup(t);
  const { request } = app;
  assert.equal((await request(null)).status, 401);
  assert.equal((await request(owner, '', { channel: 'direct', recipient: forwarded, chart: archive })).status, 403);
  assert.equal((await request(owner, '', {
    channel: 'direct', recipient, chart: { ...archive, snapshotId: 'b'.repeat(64) },
  })).value.error, 'archive_version_unavailable');
  const creation = await request(owner, '', { channel: 'direct', recipient, chart: archive });
  assert.equal(creation.status, 201);
  const { id } = creation.value;
  assert.equal(creation.value.link, undefined);
  const path = '/' + id;
  assert.equal((await request(forwarded, path + '/accept', {})).status, 404);
  assert.equal((await request(recipient, path + '/accept', {}, { expected: owner })).value.error, 'account_changed');
  assert.equal((await request(recipient, path + '/accept', {}, { web: true })).status, 403);
  assert.equal((await request(recipient, path + '/accept', {})).value.state, 'active');
  assert.equal((await request(recipient, path + '/chart', {
    ...manual(), consent: false,
  })).value.error, 'chart_consent_required');
  assert.equal((await request(recipient, path + '/chart', manual())).value.ownChart, true);
  assert.equal((await request(owner, path + '/generate', {})).status, 428);
  for (const actor of [owner, recipient]) {
    assert.equal((await request(actor, path + '/authorize', { consent: true })).value.ownAi, true);
  }
  await Promise.all([request(owner, path + '/generate', {}), request(owner, path + '/generate', {})]);
  const result = await ready(request, id);
  assert.deepEqual(result.report, reply.report);
  assert.deepEqual(result.basis, reply.basis);
  assert.equal(app.calls(), 1);
  app.advance(25 * 60 * 60 * 1000);
  assert.deepEqual((await request(recipient, path)).value.report, result.report);
  const stateOnly = (await request(recipient, path + '?stateOnly=1')).value;
  assert.equal(stateOnly.state, 'ready');
  assert.equal(stateOnly.report, undefined);
  assert.equal((await request(recipient)).value.items[0].report, undefined);
  assert.equal((await request(owner, path + '/generate', {})).value.state, 'ready');
  app.members.get(recipient).aiAllowed = false;
  const revoked = (await request(owner, path)).value;
  assert.equal(revoked.state, 'revoked');
  assert.equal(revoked.report, undefined);
  assert.equal(revoked.basis, undefined);
  assert.equal(app.store.read(id).report, undefined);
});

test('forwarded link requires Android claim and atomic owner approval', async (t) => {
  const { request, advance } = await setup(t);
  const created = (await request(owner, '', { channel: 'external', chart: manual() })).value;
  const token = new URL(created.link).pathname.split('/').at(-1);
  assert.equal(token.length, 43);
  assert.equal(created.link.includes(created.id), false);
  assert.equal((await request(recipient, '/link/detail', { token })).value.id, undefined);
  assert.equal((await request(recipient, '/link/claim', { token }, { web: true })).status, 403);
  assert.equal((await request(recipient, '/link/claim', { token })).value.role, 'applicant');
  assert.equal((await request(forwarded, '/link/claim', { token })).value.role, 'applicant');
  assert.deepEqual((await request(owner, '/' + created.id)).value.applicants.map(({ name }) => name).sort(), ['丙', '乙']);
  const decisions = await Promise.all([recipient, forwarded].map((candidate) =>
    request(owner, '/' + created.id + '/approve', { candidate })));
  assert.deepEqual(decisions.map(({ status }) => status).sort(), [200, 409]);
  const loser = decisions[0].status === 200 ? forwarded : recipient;
  assert.equal((await request(loser, '/link/detail', { token })).value.state, 'closed');
  assert.equal((await request(loser, '/' + created.id)).status, 404);
  const direct = (await request(owner, '', { channel: 'direct', recipient, chart: manual() })).value;
  assert.equal((await request(recipient, '/' + direct.id + '/decline', {})).value.state, 'declined');
  advance(24 * 60 * 60 * 1000);
  assert.equal((await request(owner, '/' + created.id)).value.state, 'expired');
});

test('revocation aborts a running job and deletion erases durable report access', async (t) => {
  let start;
  let finish;
  let generationSignal;
  const started = new Promise((resolve) => { start = resolve; });
  const running = new Promise((resolve) => { finish = resolve; });
  const app = await setup(t, async (signal) => {
    generationSignal = signal;
    start();
    await running;
    return reply;
  });
  const { request } = app;
  async function startDirect() {
    const { id } = (await request(owner, '', { channel: 'direct', recipient, chart: manual() })).value;
    const path = '/' + id;
    await request(recipient, path + '/accept', {});
    await request(recipient, path + '/chart', manual());
    await request(owner, path + '/authorize', { consent: true });
    await request(recipient, path + '/authorize', { consent: true });
    assert.equal((await request(owner, path + '/generate', {})).value.state, 'generating');
    return id;
  }
  const first = await startDirect();
  await started;
  assert.equal((await request(recipient, '/' + first + '/revoke', {})).value.state, 'revoked');
  assert.equal(generationSignal.aborted, true);
  finish();
  assert.equal((await request(owner, '/' + first)).value.report, undefined);
  const second = await startDirect();
  await ready(request, second);
  assert.equal((await request(null, '/internal/account-deleted', { member: recipient })).status, 403);
  app.members.get(recipient).exists = false;
  assert.equal((await request(null, '/internal/account-deleted', { member: recipient }, { key: internalKey })).status, 200);
  assert.equal((await request(owner, '/' + second)).value.state, 'revoked');
  const persisted = app.store.read(second);
  assert.equal(persisted.report, undefined);
  assert.equal(persisted.basis, undefined);
  assert.equal(persisted.charts, undefined);
});

async function createShare(request) {
  const created = await request(owner, '', { channel: 'share', aiConsent: true, chart: archive });
  assert.equal(created.status, 201);
  assert.equal(created.value.shareLink, true);
  return { id: created.value.id, token: new URL(created.value.link).pathname.split('/').at(-1) };
}

test('a share automatically generates one private result per session identity', async (t) => {
  const directory = mkdtempSync(join(tmpdir(), 'synastry-sharing-'));
  const databasePath = join(directory, 'invitations.sqlite');
  let release;
  const generation = new Promise((resolve) => { release = resolve; });
  const { request, store, calls } = await setup(t, async (_, chart) => {
    await generation;
    return { ...reply, report: { ...reply.report, family: `盘面 ${chart.western.ascendant}` } };
  }, databasePath);
  t.after(() => rmSync(directory, { recursive: true, force: true }));
  const { id, token } = await createShare(request);
  assert.equal((await request(forwarded, '/link/detail', { token })).value.shareLink, true);
  assert.equal(calls(), 0);

  // Several requests can pass the initial read before any one writes the pair.
  const submission = { token, chart: manual(), aiConsent: true };
  const requests = await Promise.all(Array.from({ length: 6 }, () => request(recipient, '/link/claim', submission)));
  assert.ok(requests.every(({ status, value }) => status === 200 && value.state === 'generating'));
  const first = requests[0].value.id;
  assert.deepEqual(new Set(requests.map(({ value }) => value.id)), new Set([first]));
  assert.equal((await request(recipient, '/link/detail', { token })).value.id, first);
  const secondChart = manual();
  secondChart.chart.western.ascendant = 14;
  const second = (await request(visitor, '/link/claim', {
    token, ...guestApplication(), chart: secondChart, aiConsent: true, retainForOwner: true,
  })).value.id;
  assert.ok(second && second !== first);
  assert.equal((await request(recipient, '/' + second)).status, 404);
  assert.equal((await request(visitor, '/' + first)).status, 404);
  assert.equal((await request(forwarded, '/link/detail', { token })).value.id, undefined);
  assert.equal((await request(owner, '/' + id + '/chart', manual())).status, 409);
  assert.equal((await request(recipient, '/' + first + '/chart', manual())).status, 409);
  assert.equal((await request(owner, '/' + id + '/cancel', {})).value.state, 'cancelled');
  assert.equal((await request(forwarded, '/link/claim', submission)).status, 409);

  release();
  assert.equal((await ready(request, first)).report.family, '盘面 13');
  assert.equal((await ready(request, second)).report.family, '盘面 14');
  assert.equal(store.read(first).charts, undefined);
  assert.equal(store.read(second).charts, undefined);
  assert.equal(store.read(id).charts, undefined);
  assert.equal((await request(recipient, '/link/claim', { token })).value.report.family, '盘面 13');
  assert.equal((await request(visitor, '/link/detail', { token })).value.report.family, '盘面 14');
  assert.equal((await request(visitor, '/link/detail', { token, stateOnly: true })).value.report, undefined);
  assert.deepEqual(new Map((await request(owner)).value.items.filter((item) => item.sharedPair)
    .map((item) => [item.id, item.counterpart])), new Map([[first, '乙'], [second, '游客乙']]));
  assert.equal(calls(), 2);
  const reopened = openInvitationStore(databasePath);
  try {
    assert.equal(reopened.shareResult(id, recipient).report.family, '盘面 13');
    assert.equal(reopened.shareResult(id, visitor).report.family, '盘面 14');
  } finally {
    reopened.close();
  }
});

test('share checks consent and expiry, then retries failures in place for the receiving session', async (t) => {
  let fail = true;
  const { request, store, members, advance, calls } = await setup(t, async () => {
    if (fail) throw new Error('Fixture model failure');
    return reply;
  });
  assert.equal((await request(owner, '', { channel: 'share', chart: archive })).status, 428);
  members.get(owner).aiAllowed = false;
  assert.equal((await request(owner, '', { channel: 'share', chart: archive, aiConsent: true })).status, 428);
  members.get(owner).aiAllowed = true;
  const { token } = await createShare(request);
  const guest = { token, ...guestApplication(), aiConsent: true, retainForOwner: true };
  assert.equal((await request(visitor, '/link/detail', { token: 'x'.repeat(43) })).status, 404);
  assert.equal((await request(visitor, '/link/claim', { ...guest, retainForOwner: false })).status, 428);
  assert.equal((await request(visitor, '/link/claim', { ...guest, chart: { ...guest.chart, consent: false } })).status, 400);
  members.get(visitor).aiAllowed = false;
  assert.equal((await request(visitor, '/link/detail', { token })).value.aiAvailable, false);
  assert.equal((await request(visitor, '/link/claim', guest)).status, 428);
  members.get(visitor).aiAllowed = true;
  assert.equal(calls(), 0);
  const { value: { id } } = await request(visitor, '/link/claim', guest);
  const path = '/' + id;
  const failed = (await request(visitor, '/link/detail', { token })).value;
  assert.equal(failed.id, id);
  assert.equal(failed.generationFailed, true);
  assert.equal((await request(owner, path + '/generate', {})).status, 409);
  assert.equal((await request(visitor, '/link/claim', guest)).value.state, 'active');
  assert.equal(calls(), 1);

  fail = false;
  await Promise.all([request(visitor, path + '/generate', {}), request(visitor, path + '/generate', {})]);
  await ready(request, id);
  assert.equal(calls(), 2);
  assert.equal((await request(visitor, path + '/revoke', {})).value.state, 'revoked');
  assert.equal((await request(visitor, '/link/claim', guest)).value.id, id);
  assert.equal(store.read(id).report, undefined);
  advance(24 * 60 * 60 * 1000);
  assert.equal((await request(recipient, '/link/detail', { token })).value.state, 'expired');
  assert.equal((await request(recipient, '/link/claim', { token, chart: manual(), aiConsent: true })).status, 409);
});

test('a busy generator keeps the submitted pair available for an explicit retry', async (t) => {
  let occupied = true;
  const { request, store, calls } = await setup(t, async () => {
    if (occupied) throw new InvitationError(429, 'invite_generation_busy');
    return reply;
  });
  const { token } = await createShare(request);
  const { value: { id } } = await request(recipient, '/link/claim', { token, chart: manual(), aiConsent: true });
  const preview = (await request(recipient, '/link/detail', { token })).value;
  assert.equal(preview.id, id);
  assert.equal(preview.generationFailed, true);
  assert.equal(preview.generationBusy, true);
  assert.ok(store.read(id).charts[recipient]);
  assert.equal((await request(recipient, '/link/detail', { token, stateOnly: true })).value.generationBusy, true);
  assert.equal(calls(), 1);

  occupied = false;
  const retry = (await request(recipient, '/' + id + '/generate', {})).value;
  assert.equal(retry.id, id);
  assert.equal(retry.generationBusy, undefined);
  const complete = await ready(request, id);
  assert.equal(complete.generationBusy, undefined);
  assert.equal(store.read(id).charts, undefined);
  assert.equal(calls(), 2);
});
