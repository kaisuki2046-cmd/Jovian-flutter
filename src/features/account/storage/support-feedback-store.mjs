const retention = 90 * 24 * 60 * 60 * 1000;

export function createSupportFeedbackStore(db) {
  // Feedback stays in the account database. Member deletion cascades to its submissions.
  db.exec(`
    CREATE TABLE IF NOT EXISTS account_support_feedback (
      id TEXT PRIMARY KEY,
      user_id TEXT REFERENCES account_users(id) ON DELETE CASCADE,
      kind TEXT NOT NULL CHECK (kind IN ('problem', 'suggestion', 'ai_content')),
      detail TEXT NOT NULL,
      created_at INTEGER NOT NULL
    );
    CREATE INDEX IF NOT EXISTS account_support_feedback_by_time ON account_support_feedback(created_at);
    CREATE INDEX IF NOT EXISTS account_support_feedback_by_user ON account_support_feedback(user_id);
  `);
  const insert = db.prepare('INSERT INTO account_support_feedback VALUES (?, ?, ?, ?, ?)');
  const expire = db.prepare('DELETE FROM account_support_feedback WHERE created_at <= ?');
  return {
    submit: (id, userId, kind, detail, now) => insert.run(id, userId, kind, detail, now),
    purgeExpired: (now) => expire.run(now - retention),
  };
}
