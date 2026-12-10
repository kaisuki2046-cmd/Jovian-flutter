import { randomUUID } from 'node:crypto';
import { fail } from '../../control/account-failure.mjs';

const categories = new Set(['problem', 'suggestion', 'ai_content']);

export function createFeedbackControl({ store, agreements, limit, now }) {
  return async function submit({ token, ip, readInput }) {
    const identity = store.getArchiveIdentity(token, now());
    if (!identity) fail(401);
    if (!agreements.isConfirmed(identity)) fail(428);
    const { kind, detail, expectedScope } = await readInput();
    // Web cookies can change in another tab while the draft is open.
    if (expectedScope !== identity.kind + ':' + identity.id) fail(401);
    const time = now();
    if (store.getArchiveIdentity(token, time)?.id !== identity.id) fail(401);
    if (!agreements.isConfirmed(identity)) fail(428);
    if (!categories.has(kind) || typeof detail !== 'string' ||
        !detail.trim() || [...detail].length > 600) fail(400);
    limit('feedback-ip:' + ip, 60);
    limit('feedback:' + expectedScope, 5);
    const id = randomUUID();
    // Guest feedback never stores the guest ID or a report reference.
    store.feedback.submit(id, identity.kind === 'member' ? identity.id : null, kind, detail.trim(), time);
    return { id };
  };
}
