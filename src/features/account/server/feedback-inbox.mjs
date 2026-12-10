import { resolve } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

// The inbox is only available to operators with read access to the account database.
const db = new DatabaseSync(resolve(process.env.APP_ACCOUNT_DB ?? '.local/account.sqlite'), { readOnly: true });
try {
  const items = db.prepare(`
    SELECT id, user_id, kind, detail, created_at FROM account_support_feedback
    ORDER BY created_at DESC, rowid DESC LIMIT 50
  `).all();
  console.log(JSON.stringify(items, null, 2));
} finally {
  db.close();
}
