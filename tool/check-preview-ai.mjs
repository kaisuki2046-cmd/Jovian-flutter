// Opt-in integration check with synthetic input and an in-memory task store.
import { previewKey } from './preview-key.mjs';
import { createReadingTaskService } from '../backend/src/features/divination/server/reading-tasks.mjs';
import { understandWithModel } from '../backend/src/features/divination/server/question-model.mjs';
import { generateProReport } from '../backend/src/features/divination/server/pro-report.mjs';
import { generateGuideFollowUp } from '../backend/src/features/divination/server/combined-report.mjs';

const apiKey = previewKey();
const transport = async (url, init) => {
  if (url !== 'https://api.deepseek.com/chat/completions') throw Error('Unexpected provider');
  const response = await fetch(url, { ...init, redirect: 'error' });
  console.log(JSON.parse(init.body).model, response.status);
  return response;
};
const options = { provider: 'deepseek', apiKey, model: 'deepseek-flash', transport };
const svc = createReadingTaskService(':memory:', {
  understand: (question, signal, guide) => understandWithModel(question, { ...options, signal }, guide),
  generatePro: (task, signal) => generateProReport(task, { ...options, signal }),
  generateFollowUp: (task, question, signal) => generateGuideFollowUp(task, question, { ...options, signal }),
});
try {
  const question = '周末和朋友去公园画画，怎么安排更顺利？';
  const parsed = await svc.understandQuestion({ question, requireModel: true });
  if (parsed.source !== 'model' || !parsed.proof) throw Error('Incomplete response');
  console.log('Question understood');
  const { token, task } = svc.start({ method: 'combined', profile: 'three-methods-v1', question,
    focus: parsed.focus, proof: parsed.proof, automatic: true });
  console.log('Cards:', task.draw.cards.length, 'Stage:', task.stage);
  if (process.argv.includes('--report')) {
    const { proReport } = await svc.report(token);
    console.log('Report sections:', Object.keys(proReport));
    const answer = await svc.followUp(token, { step: 0, question: '出发前最该先确认什么？' });
    console.log('Follow-up count:', answer.followUps.length);
  }
} finally {
  svc.close();
}
