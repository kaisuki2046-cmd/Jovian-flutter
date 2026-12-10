import { withSignInAgreement } from './sign-in-fixture.mjs';
import assert from 'node:assert/strict';
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Readable } from 'node:stream';
import test from 'node:test';
import { openAccountStore } from '../storage/account-store.mjs';
import { createAccountHandler } from './handler.mjs';
import { tokenHash } from '../auth/model/session-secret.mjs';

function request(store, options = {}) {
  const handler = createAccountHandler({ store, webOrigin: 'http://localhost:8084', now: Date.now,
    authProvider: { namespace: 'archive-test', async exchangeSocial({ authorizationCode }) {
      return { subject: authorizationCode, displayName: '虚构测试账号' };
    } }, ...options });
  return async (path, token, body, method = body === undefined ? 'GET' : 'POST') => {
    const input = Object.assign(Readable.from(body === undefined ? [] : [Buffer.from(JSON.stringify(withSignInAgreement(path, body)))]), {
      url: '/account' + path, method, socket: { remoteAddress: '127.0.0.1' },
      headers: { 'x-app-client': 'native', authorization: 'Bearer ' + token, 'content-type': 'application/json' },
    });
    let status, result;
    await handler(input, { setHeader() {}, writeHead(code) { status = code; return this; }, end(value) { result = value ? JSON.parse(value) : undefined; } });
    return { status, body: result };
  };
}

test('guest report retention verifies ownership and commits only the selected archives', async () => {
  const store = openAccountStore(':memory:', { trackSynastryGuestEnds: true });
  try {
    const send = request(store, { allowUnverifiedRegistration: true });
    const credentials = { email: 'member@example.test', password: 'test password 123', displayName: '目标会员' };
    const created = await send('/auth/register', '', credentials);
    assert.equal(created.status, 201);
    const member = created.body;
    const other = (await send('/auth/guest', '', {})).body;
    const guest = (await send('/auth/guest', '', {})).body;
    const save = (data, owner) => send('/reading-history', owner.token, {
      expectedOwnerId: owner.id ?? owner.user.id, report: data,
    });
    const original = (await save(report('fortune'), member)).body;
    const duplicate = (await save(report('fortune'), guest)).body;
    const selected = (await save(report('synastry'), guest)).body;
    const omitted = (await save(report('fortune', 1), guest)).body;
    const foreign = (await save(report('fortune', 2), other)).body;
    const destiny = { version: 1, calculatedAt: new Date().toISOString(), overview: '本人命理档案',
      chartSnapshot: { bazi: { fixture: true } } };
    const destinyId = 'd'.repeat(64);
    store.saveDestinyArchive({ id: guest.id, kind: 'guest' }, tokenHash(guest.token), Date.now(),
      destinyId, destiny, JSON.stringify(destiny));

    const selection = {
      guestId: guest.id,
      reports: [
        { kind: 'fortune', id: duplicate.id },
        { kind: 'synastry', id: selected.id },
        { kind: 'destiny', id: destinyId },
      ],
    };
    const login = (keep = selection, password = credentials.password, token = guest.token) =>
      send('/auth/retain-reports/login', token, {
        email: credentials.email, password, retainGuestReports: keep,
      });
    assert.equal((await login(selection, 'wrong password')).status, 401);
    assert.equal((await login(selection, credentials.password, other.token)).body.code, 'GUEST_REPORT_SELECTION_STALE');
    assert.equal((await login({
      ...selection, reports: [...selection.reports, { kind: 'fortune', id: foreign.id }],
    })).body.code, 'GUEST_REPORT_SELECTION_STALE');
    assert.equal((await send('/auth/guest', guest.token)).status, 200);
    const upgraded = await login();
    assert.equal(upgraded.status, 200);
    assert.equal(upgraded.body.user.id, member.user.id);
    assert.equal((await send('/auth/guest', guest.token)).status, 401);
    assert.equal((await send('/auth/guest', other.token)).status, 200);
    assert.deepEqual(store.pendingSynastryGuestEnds(), [guest.id]);

    const owner = { kind: 'member', id: member.user.id };
    assert.deepEqual(store.getReadingArchive(owner, 'fortune', original.id), original);
    assert.deepEqual(store.getReadingArchive(owner, 'synastry', selected.id), selected);
    assert.equal(store.getReadingArchive(owner, 'fortune', omitted.id), undefined);
    assert.equal(store.getReadingArchive(owner, 'fortune', foreign.id), undefined);
    assert.deepEqual(store.getDestinyArchive(owner, destinyId).report, destiny);

    const registeringGuest = (await send('/auth/guest', '', {})).body;
    const chosen = (await save(report('fortune', 3), registeringGuest)).body;
    const signup = () => send('/auth/retain-reports/register', registeringGuest.token, {
      email: 'new@example.test', password: credentials.password, displayName: '新会员',
      retainGuestReports: { guestId: registeringGuest.id, reports: [{ kind: 'fortune', id: chosen.id }] },
    });
    const originalSaveDecisions = store.saveAgreementDecisions;
    // Force a member-side write failure to verify that both the registration and
    // deletion of the guest data roll back together.
    store.saveAgreementDecisions = () => { throw new Error('fixture'); };
    assert.equal((await signup()).status, 500);
    store.saveAgreementDecisions = originalSaveDecisions;
    assert.equal(store.getByEmail('new@example.test'), undefined);
    assert.equal((await send('/auth/guest', registeringGuest.token)).status, 200);
    const registered = await signup();
    assert.equal(registered.status, 201);
    assert.deepEqual(store.getReadingArchive({ kind: 'member', id: registered.body.user.id }, 'fortune', chosen.id), chosen);
    assert.equal((await send('/auth/guest', registeringGuest.token)).status, 401);
  } finally {
    store.close();
  }
});
function report(kind, index = 0) {
  const keys = kind === 'fortune' ? ['overall', 'wealth', 'romance'] : ['family', 'friendship', 'romance', 'collaboration'];
  return { version: 1, kind, title: '完整解读 ' + index, contextKey: 'test-context:' + index,
    calculatedAt: new Date(Date.UTC(2026, 10, 18, 0, index)).toISOString(),
    sections: keys.map(id => ({ id, title: id, body: '原始解读正文包含全部内容。'.repeat(50) })),
    context: kind === 'fortune' ? { snapshotId: 'a'.repeat(64), reportId: 'b'.repeat(64), calculationRunId: 'c'.repeat(64),
      periodType: 'month', displayTimezone: 'Asia/Shanghai', windowStart: 1, windowEnd: 2 } : {} };
}

test('private fortune and synastry archives survive restart, deduplicate, paginate, and retain full text', async () => {
  const directory = await mkdtemp(join(tmpdir(), 'app-reading-history-'));
  const path = join(directory, 'account.sqlite');
  let store = openAccountStore(path);
  try {
    let send = request(store);
    const member = (await send('/auth/social/qq', '', { authorizationCode: 'synthetic-owner' })).body;
    const other = (await send('/auth/social/qq', '', { authorizationCode: 'synthetic-other' })).body;
    const owner = member.user.id;
    const query = kind => '?expectedOwnerId=' + owner + '&kind=' + kind;
    const save = data => send('/reading-history', member.token, { expectedOwnerId: owner, report: data });
    assert.deepEqual(await send('/reading-history/latest' + query('fortune'), member.token), { status: 200, body: null });
    const fortune = report('fortune');
    const first = await save(fortune);
    assert.equal(first.status, 200);
    assert.deepEqual(first.body.report, fortune);
    assert.equal((await save(fortune)).body.id, first.body.id);
    for (let index = 1; index <= 21; index++) assert.equal((await save(report('fortune', index))).status, 200);
    const labeled = report('fortune', 1);
    labeled.context.generationMode = 'no_matching_knowledge';
    const withSource = await save(labeled);
    assert.equal(withSource.status, 200);
    assert.deepEqual(withSource.body.report, labeled);
    assert.equal((await save(labeled)).body.id, withSource.body.id);
    assert.equal((await save({ ...labeled, context: { ...labeled.context, generationMode: 'other' } })).status, 400);
    const synastry = await save(report('synastry'));
    assert.equal(synastry.status, 200);
    const page = (await send('/reading-history' + query('fortune'), member.token)).body;
    assert.equal(page.entries.length, 20);
    assert.ok(page.nextCursor);
    const next = (await send('/reading-history' + query('fortune') + '&before=' + page.nextCursor, member.token)).body;
    assert.equal(next.entries.length, 3);
    assert.equal((await send('/reading-history/' + first.body.id + query('fortune'), other.token)).status, 403);
    assert.equal((await send('/reading-history/' + first.body.id + '?kind=fortune&expectedOwnerId=' + other.user.id, other.token)).status, 404);
    assert.equal((await send('/reading-history/' + first.body.id + query('synastry'), member.token)).status, 404);
    assert.equal((await save({ ...fortune, sections: [] })).status, 400);
    store.close(); store = openAccountStore(path); send = request(store);
    assert.deepEqual((await send('/reading-history/latest' + query('fortune') + '&contextKey=test-context%3A0', member.token)).body.report, fortune);
    assert.deepEqual((await send('/reading-history/' + withSource.body.id + query('fortune'), member.token)).body.report, labeled);
    assert.deepEqual((await send('/reading-history/latest' + query('synastry'), member.token)).body.report, synastry.body.report);
    await send('/auth/logout', member.token, {});
    assert.equal((await send('/reading-history' + query('fortune'), member.token)).status, 401);
    const restored = (await send('/auth/social/qq', '', { authorizationCode: 'synthetic-owner' })).body;
    assert.equal((await send('/reading-history/' + first.body.id + query('fortune'), restored.token)).body.id, first.body.id);
    const synastryPath = '/reading-history/' + synastry.body.id;
    const remove = (path, token) => send(path, token, undefined, 'DELETE');
    assert.equal((await remove(synastryPath + query('synastry'), member.token)).status, 401);
    assert.equal((await remove(synastryPath + query('synastry'), other.token)).status, 403);
    await remove(synastryPath + '?kind=synastry&expectedOwnerId=' + other.user.id, other.token);
    assert.equal((await send(synastryPath + query('synastry'), restored.token)).status, 200);
    assert.equal((await remove('/reading-history/' + first.body.id + query('fortune'), restored.token)).status, 400);
    assert.deepEqual(await remove(synastryPath + query('synastry'), restored.token), {
      status: 200, body: { deleted: true },
    });
    assert.equal((await send(synastryPath + query('synastry'), restored.token)).status, 404);
    assert.deepEqual((await send('/reading-history' + query('synastry'), restored.token)).body.entries, []);
    assert.equal((await send('/reading-history/' + first.body.id + query('fortune'), restored.token)).status, 200);
    const guest = (await send('/auth/guest', '', {})).body;
    assert.equal((await send('/reading-history', guest.token, { expectedOwnerId: guest.id, report: fortune })).status, 200);
    await send('/auth/logout', guest.token, {});
    assert.equal((await send('/reading-history?kind=fortune&expectedOwnerId=' + guest.id, guest.token)).status, 401);
    assert.equal(store.getReadingArchive({ kind: 'guest', id: guest.id }, 'fortune', first.body.id), undefined);
  } finally { store.close(); await rm(directory, { recursive: true, force: true }); }
});
