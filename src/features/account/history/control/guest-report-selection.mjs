import { fail } from '../../control/account-failure.mjs';
import { readingKinds } from '../model/reading-archive.mjs';

const archiveId = /^[a-f0-9]{64}$/;
const guestIdPattern = /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/;

export function parseGuestReportSelection(value) {
  if (value === undefined) return;
  const { guestId, reports } = value ?? {};
  if (typeof guestId !== 'string' || !guestIdPattern.test(guestId) ||
      !Array.isArray(reports) || reports.length < 1 || reports.length > 100) fail(400);

  const selected = new Map();
  for (const report of reports) {
    const { kind, id } = report ?? {};
    // Shared invitation reports are separate from these personal archives.
    if ((kind !== 'destiny' && !readingKinds.includes(kind)) ||
        typeof id !== 'string' || !archiveId.test(id)) fail(400);
    selected.set(kind + ':' + id, { kind, id });
  }
  return { guestId, reports: [...selected.values()] };
}
