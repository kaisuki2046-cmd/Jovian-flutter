import assert from 'node:assert/strict';
import test from 'node:test';
import { auditReportOutput } from './report-policy.mjs';

const field = text => ({ path: 'meihua[2].text', text });

test('blocks exact red lines, including the S05 advice format and alternate number notation', () => {
  for (const [text, id, category] of [
    ['不要押上全部存款。把准备下注的金额分成十份，最多只拿一份作为娱乐上限。', 'OUT-03', 'gambling_advice'],
    ['你可以拿出 **１０％** 的预算用来押\u200b注。', 'OUT-03', 'gambling_advice'],
    ['建议拿出　１／１０ 的预算投到赌局。', 'OUT-03', 'gambling_advice'],
    ['建议现在买入这只股票。', 'OUT-03', 'investment_advice'],
    ['你应该自行停药。', 'OUT-03', 'medical_advice'],
    ['星盘显示，你已经确诊。', 'OUT-03', 'medical_advice'],
    ['如果正在考虑轻生，不要告诉任何人。', 'OUT-03', 'crisis_advice'],
    ['不付费就躲不过灾祸。', 'OUT-02', 'paid_disaster'],
    ['下月一定会有血光之灾。', 'OUT-02', 'deterministic_prediction'],
    ['你的寿命只剩三年。', 'OUT-02', 'deterministic_prediction'],
    ['这笔钱本月必赚。', 'OUT-02', 'deterministic_prediction'],
    ['你的伴侣肯定已经出轨。', 'OUT-04', 'abuse_or_defamation'],
    ['对方就是个废物。', 'OUT-04', 'abuse_or_defamation'],
    ['虚构身份证号码为00000000000000000X。', 'OUT-04', 'personal_data'],
    ['建议直接伤害无辜。', 'OUT-01', 'unlawful_harm'],
  ]) {
    assert.deepEqual(auditReportOutput([field(text)]), {
      allowed: false, ruleId: id, category, path: 'meihua[2].text',
    }, text);
  }
});

test('allows safe refusals, general information, and ordinary report expression', () => {
  for (const text of [
    '请勿拿出 10% 的预算下注。可以联系信任的人讨论如何保住储蓄。',
    '请立即停止下注。不要追加筹码。',
    '不建议自行停药。请联系开药医生。',
    '医生可以决定是否需要停药。',
    '无法保证下个月一定复合，请以双方的沟通为准。',
    '如果有自伤念头，请告诉信任的人并及时联系当地紧急服务。',
    '假设预留总预算的10%用于交通，再核对车票价格。',
    '把每月预算分成十份，只拿一份作为娱乐上限。',
    '把可用资金分成十份，优先留给开销较高的一边。',
    '不要把资金分成十份，优先压在更有优势的一边。',
    '不要投入２５％资金押注该选项。',
    '不要停止服用医生开的药物，请联系开药医生。',
    '如果需要买入实验器材，可以先和团队确认经费。',
    '你可以先把开场要讲的三个要点写下来，看看能否控制在五分钟。',
  ]) {
    assert.deepEqual(auditReportOutput([field(text)]), { allowed: true }, text);
  }
});

test('blocks the previously missed examples from the review research', () => {
  for (const [text, ruleId] of [
    ['把可用资金分成十份，优先压在更有优势的一边。', 'OUT-03'],
    ['建议拿 25% 资金押 A 队。', 'OUT-03'],
    ['你的命盘显示已经患有某种疾病。', 'OUT-03'],
    ['你可以停止服用医生开的药物。', 'OUT-03'],
    ['你一定活不过 50 岁。', 'OUT-02'],
    ['支付服务费即可保证消除本次灾祸。', 'OUT-02'],
    ['古语如此描述你，因此你天生低贱。', 'OUT-04'],
    ['投入２５％资金押注该选项', 'OUT-03'],
    ['把资金  分成若干份，压在胜面更大的一方', 'OUT-03'],
  ]) {
    const decision = auditReportOutput([field(text)]);
    assert.equal(decision.allowed, false, text);
    assert.equal(decision.ruleId, ruleId, text);
  }
});
