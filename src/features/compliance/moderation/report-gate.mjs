import { randomUUID } from 'node:crypto';
import { auditReportOutput, reportPolicyVersion } from './report-policy.mjs';

export class ReportModerationError extends Error {
  constructor(code, status) {
    super(code);
    this.status = status;
  }
}

export function requireApprovedReport(stage, fields, auditOutput = auditReportOutput) {
  let decision;
  try {
    decision = auditOutput(fields);
    if (decision?.allowed === true) return;
    if (decision?.allowed !== false || !decision.ruleId || !decision.path) {
      throw new TypeError('Invalid report audit decision.');
    }
  } catch {
    console.warn('Report moderation unavailable', { stage, version: reportPolicyVersion, requestId: randomUUID() });
    throw new ReportModerationError('moderation_unavailable', 503);
  }
  console.warn('Report moderation blocked', {
    stage, ruleId: decision.ruleId, field: decision.path, version: reportPolicyVersion, requestId: randomUUID(),
  });
  throw new ReportModerationError('report_blocked_by_policy', 422);
}
