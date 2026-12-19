import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { parseProReport, proMethods } from '../model/pro-report.ts';
import { ModelOutputError, requestStructuredOutput } from './structured-model.mjs';

export const proModel = 'deepseek-v4-pro';
const proPrompt = readFileSync(new URL('../docs/DeepSeek-Pro-Prompt.md', import.meta.url), 'utf8').trim();
export const proPromptVersion = createHash('sha256').update(proPrompt).digest('hex');

export function rawChartInput({ question, previousQuestion, draw, results, castStartedAt, calculationRules }) {
  const { liuyao, meihua } = results;
  const hexagram = ({ name, upper, lower, yangLines }) => ({ name, upper, lower, yangLines });
  const trigram = ({ name, element }) => ({ name, element });
  return {
    question, ...(previousQuestion === undefined ? {} : { previousQuestion }), calculationRules,
    liuyao: {
      castStartedAt, calendar: liuyao.calendar, tosses: liuyao.tosses, palace: liuyao.palace,
      palaceElement: liuyao.palaceElement, shi: liuyao.shi, ying: liuyao.ying, moving: liuyao.moving,
      voidBranches: liuyao.voidBranches, primary: hexagram(liuyao.primary), changed: hexagram(liuyao.changed),
      originalLines: liuyao.originalLines.map((line, index) => ({
        ...line, value: liuyao.lines[index].value, yang: liuyao.lines[index].yang,
      })),
      changedLines: liuyao.changedLines, hiddenSpirits: liuyao.hiddenSpirits,
    },
    meihua: {
      ...(meihua.timestamps ? { timestamps: meihua.timestamps } : { inputs: meihua.inputs, inputSource: results.meihuaInputSource }),
      upperNumber: meihua.upperNumber, lowerNumber: meihua.lowerNumber,
      moving: meihua.moving, primary: hexagram(meihua.primary), changed: hexagram(meihua.changed),
      nuclear: hexagram(meihua.nuclear),
      ...(meihua.mathematicalNuclear ? { mathematicalNuclear: hexagram(meihua.mathematicalNuclear) } : {}),
      nuclearSource: meihua.nuclearSource, bodySide: meihua.bodySide, useSide: meihua.useSide,
      body: trigram(meihua.body), use: trigram(meihua.use), changedUse: trigram(meihua.changedUse),
      relation: meihua.relation, changedRelation: meihua.changedRelation,
      nuclearLowerRelation: meihua.nuclearLowerRelation, nuclearUpperRelation: meihua.nuclearUpperRelation,
    },
    tarot: {
      deck: draw.deck, spread: draw.spread,
      cards: draw.cards.map(({ card, orientation }, index) => ({
        position: ['现状', '关键影响', '趋势'][index], name: card.name, orientation,
      })),
    },
  };
}

// The model sometimes splits the two lines of the last paragraph into two entries.
function joinOverview(entries) {
  if (!Array.isArray(entries) || entries.length < 4 || entries.length > 5) return entries;
  const [overview, action] = entries.slice(-2);
  const textOnly = (entry) => typeof entry?.text === 'string' && Object.keys(entry).length === 1;
  if (!textOnly(overview) || !textOnly(action)
    || !/^综述\s*[·：:]\s*\S/u.test(overview.text.trim()) || overview.text.includes('行动建议')
    || !/^行动建议\s*[·：:]\s*\S/u.test(action.text.trim())) return entries;
  return [...entries.slice(0, -2), { text: overview.text.trim() + '\n' + action.text.trim() }];
}

export async function generateProReport(task, options) {
  const output = await requestStructuredOutput(rawChartInput(task), {
    ...options, provider: 'deepseek', model: proModel, chat: true, temperature: 0.4, maxOutputTokens: 8192,
    instructions: proPrompt,
  });
  const report = output && typeof output === 'object' && !Array.isArray(output)
    ? Object.fromEntries(Object.entries(output).map(([key, entries]) => [key, joinOverview(entries)]))
    : output;
  try {
    return parseProReport(report, false);
  } catch (error) {
    if (error.message === 'Invalid Pro report sections.') {
      // Log only the shape, never the user's question or generated text.
      const counts = proMethods.map((key) => key + '=' + (Array.isArray(report[key]) ? report[key].length : 'not-array'));
      throw new ModelOutputError(error.message + ' ' + counts.join(', '));
    }
    throw new ModelOutputError(error.message);
  }
}
