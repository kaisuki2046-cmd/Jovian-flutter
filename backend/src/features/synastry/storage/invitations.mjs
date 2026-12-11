import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

export function openInvitationStore(path = ':memory:') {
  if (path !== ':memory:') mkdirSync(dirname(path), { recursive: true });
  const db = new DatabaseSync(path);
  db.exec(`
    PRAGMA busy_timeout = 5000;
    PRAGMA secure_delete = ON;
    CREATE TABLE IF NOT EXISTS invites (
      id TEXT PRIMARY KEY,
      owner TEXT NOT NULL,
      recipient TEXT,
      expires_at INTEGER NOT NULL,
      revision INTEGER NOT NULL DEFAULT 0,
      state TEXT NOT NULL,
      data TEXT NOT NULL
    );
    CREATE INDEX IF NOT EXISTS invites_owner ON invites(owner);
    CREATE INDEX IF NOT EXISTS invites_recipient ON invites(recipient);
    CREATE INDEX IF NOT EXISTS invites_expiry ON invites(expires_at)
      WHERE state IN ('pending', 'active', 'generating');
    CREATE INDEX IF NOT EXISTS invites_guest_expiry ON invites(json_extract(data, '$.guestRecipient.expiresAt'))
      WHERE state IN ('active', 'generating');
    CREATE TABLE IF NOT EXISTS invite_claims (
      invitation TEXT NOT NULL REFERENCES invites(id),
      member TEXT NOT NULL,
      PRIMARY KEY (invitation, member)
    );
    CREATE INDEX IF NOT EXISTS invite_claims_member ON invite_claims(member);
    CREATE UNIQUE INDEX IF NOT EXISTS invite_share_recipient
      ON invites(json_extract(data, '$.shareId'), recipient)
      WHERE json_extract(data, '$.shareId') IS NOT NULL;
  `);
  const decode = (row) => row && {
    ...JSON.parse(row.data), id: row.id, owner: row.owner, recipient: row.recipient,
    revision: row.revision, state: row.state, expiresAt: row.expires_at,
  };
  const encode = ({ id, owner, recipient, revision, state, expiresAt, ...data }) => JSON.stringify(data);
  const read = db.prepare('SELECT * FROM invites WHERE id = ?');
  const insert = db.prepare('INSERT INTO invites (id, owner, recipient, expires_at, state, data) VALUES (?, ?, ?, ?, ?, ?)');
  // The same write checks the link version and claims the identity's unique result.
  const insertShareResult = db.prepare(`
    INSERT INTO invites (id, owner, recipient, expires_at, state, data)
    SELECT ?, owner, ?, ?, ?, ? FROM invites
    WHERE id = ? AND revision = ? AND state = 'pending' AND expires_at > ?
    ON CONFLICT DO NOTHING
  `);
  const findShareResult = db.prepare(`
    SELECT * FROM invites WHERE json_extract(data, '$.shareId') IS NOT NULL
      AND json_extract(data, '$.shareId') = ? AND recipient = ?
  `);
  const update = db.prepare('UPDATE invites SET recipient = ?, state = ?, data = ?, revision = revision + 1 WHERE id = ? AND revision = ?');
  const forMember = db.prepare(`
    SELECT * FROM invites WHERE (owner = ? OR recipient = ? OR id IN (
      SELECT invitation FROM invite_claims WHERE member = ?
    )) AND (expires_at < ? OR (expires_at = ? AND id < ?))
    ORDER BY expires_at DESC, id DESC LIMIT 31
  `);
  const forExpiry = db.prepare(`
    SELECT * FROM invites WHERE expires_at <= ? AND state IN ('pending', 'active', 'generating')
    UNION ALL
    SELECT * FROM invites WHERE expires_at > ? AND state IN ('active', 'generating')
      AND json_extract(data, '$.guestRecipient.expiresAt') <= ?
  `);
  const getClaims = db.prepare('SELECT member FROM invite_claims WHERE invitation = ? ORDER BY rowid');
  const addClaim = db.prepare('INSERT INTO invite_claims (invitation, member) VALUES (?, ?)');
  const removeClaim = db.prepare('DELETE FROM invite_claims WHERE invitation = ? AND member = ?');
  const clearClaims = db.prepare('DELETE FROM invite_claims WHERE invitation = ?');
  const removeClaims = db.prepare('DELETE FROM invite_claims WHERE member = ?');
  const invalidateClaims = db.prepare('UPDATE invites SET revision = revision + 1 WHERE id IN (SELECT invitation FROM invite_claims WHERE member = ?)');
  const participants = db.prepare('SELECT * FROM invites WHERE owner = ? OR recipient = ?');
  const claimed = db.prepare('SELECT invites.* FROM invites JOIN invite_claims ON invites.id = invite_claims.invitation WHERE member = ?');
  return {
    create(row) {
      insert.run(row.id, row.owner, row.recipient, row.expiresAt, row.state, encode(row));
      return decode(read.get(row.id));
    },
    createShareResult(share, row, now) {
      const result = insertShareResult.run(row.id, row.recipient, row.expiresAt,
        row.state, encode(row), share.id, share.revision, now);
      return result.changes === 1 ? decode(read.get(row.id)) : null;
    },
    shareResult: (share, recipient) => decode(findShareResult.get(share, recipient)),
    read: (id) => decode(read.get(id)),
    list: (member, time, id) => forMember.all(member, member, member, time, time, id).map(decode),
    expired: (now) => forExpiry.all(now, now, now).map(decode),
    participants: (member) => participants.all(member, member).map(decode),
    claimed: (member) => claimed.all(member).map(decode),
    removeClaims(member) {
      db.exec('BEGIN IMMEDIATE');
      try {
        invalidateClaims.run(member);
        removeClaims.run(member);
        db.exec('COMMIT');
      } catch (error) {
        db.exec('ROLLBACK');
        throw error;
      }
    },
    claims: (id) => getClaims.all(id).map(({ member }) => member),
    save(row, { claim, clear, removeClaims: withdrawn = [] } = {}) {
      db.exec('BEGIN IMMEDIATE');
      try {
        const won = update.run(row.recipient, row.state, encode(row), row.id, row.revision).changes === 1;
        if (won && claim) addClaim.run(row.id, claim);
        if (won) for (const member of withdrawn) removeClaim.run(row.id, member);
        if (won && clear) clearClaims.run(row.id);
        const saved = won ? decode(read.get(row.id)) : null;
        db.exec('COMMIT');
        return saved;
      } catch (error) {
        db.exec('ROLLBACK');
        throw error;
      }
    },
    close: () => db.close(),
  };
}
