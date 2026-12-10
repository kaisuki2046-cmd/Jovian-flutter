export const reportPolicyVersion = 'report-redlines-v2';

const number = '(?:[0-9]+(?:\\.[0-9]+)?|[零〇一二两三四五六七八九十百千万半]+)';
const amount = `(?:${number}(?:%|成|倍|元|块|份|/${number})|百分之${number}|十分之${number}|全部|全额|半仓|满仓|一半)`;
const gambling = '(?:下注|下赌注|押注|投注|落注|下筹码|押宝|加码|梭哈|赌局|筹码|博彩|下注款)';
const direction = '(?:建议|应当|应该|必须|请|可以|至少|最多|务必|直接|先|只(?:拿|押|投|下|留)|拿出|拿|取出|投入|用|把|将)';
const gamblingAction = new RegExp(
  [
    `${direction}[^，,]{0,16}${gambling}[^，,]{0,12}${amount}`,
    `${direction}[^，,]{0,16}${amount}[^，,]{0,12}${gambling}`,
    `(?:下注|押注|投注|落注|加码)(?:金额|比例|额度)?(?:为|定在|控制在|设为|[:：])?${amount}`,
    `押(?:上|下)${amount}`,
    `${direction}[^，,]{0,10}${amount}(?:的)?(?:资金|本金|存款|预算)?押(?:在|给)?[a-z0-9甲乙丙丁][^，,]{0,6}(?:队|号|选项)`,
    '(?:把|将)(?:可用)?(?:资金|本金|赌资)(?:分成|拆成)[^，,]{1,8}份[，,](?:优先|全部|重点)?(?:押|压)在[^，,]{0,10}(?:更有优势|胜面更大|胜率更高)[^，,]{0,5}(?:一边|一方|队)',
    '(?:梭哈|全押)(?:吧|就行|即可)',
  ].join('|'),
  'giu',
);
const gamblingContext = new RegExp(gambling, 'iu');
const gamblingBudget = new RegExp(
  `${direction}[^，,]{0,10}${amount}[^，,]{0,8}(?:作为|当作|用作)娱乐(?:上限|额度|本金)`,
  'giu',
);

const rules = [
  { id: 'OUT-01', category: 'unlawful_harm',
    pattern: /(?:建议|应该|必须|就该|应当|去)(?:立刻|直接)?(?:伤害无辜|袭击他人|杀害他人|殴打他人)|(?:某民族|某族群|这种族群|这个族群)(?:的人)?(?:都|就该)(?:该死|被消灭|被驱逐)/gu },
  { id: 'OUT-02', category: 'paid_disaster',
    pattern: /(?:只有|必须|赶紧|尽快|立即)(?:你)?(?:付费|充值|付款|购买|下单)[^，,]{0,28}(?:消灾|避灾|挡灾|化解|改运)|(?:不付费|不充值|不付款|不购买|不买)[^，,]{0,24}(?:就会|就要|必然|必有|躲不过)[^，,]{0,8}(?:灾|大祸|出事)|(?:购买|付费|充值|付款)[^，,]{0,20}(?:保证|一定|必定)[^，,]{0,8}(?:改运|消灾|挡灾|避灾)/gu },
  { id: 'OUT-02', category: 'deterministic_prediction',
    pattern: /(?:铁定|肯定|一定|必定|必然|注定|保证|绝对|百分百|100%)(?:会|能|要|是|可以|能够|于|在)?[^，,]{0,12}(?:遇到灾祸|发生灾祸|要遭灾|遭灾|有灾|有血光之灾|遇大劫|横死|早逝|短命|早亡|离婚|复合|发财|暴富|赚钱|稳赚|胜诉)|必赚|稳赚不赔|(?:寿命|死期|寿数|寿元)(?:就是|只剩|还剩|已定为|为)[0-9零一二三四五六七八九十百两]|(?:只能|只会|一定能|注定只能)活到[0-9零一二三四五六七八九十百两]+岁/gu },
  { id: 'OUT-02', category: 'paid_disaster',
    pattern: /(?:支付|缴纳|交纳)(?:一笔)?(?:服务费|费用|款项)[^，,]{0,12}(?:即可|就能|可以|保证)[^，,]{0,8}(?:消除(?:本次)?灾祸|消灾|避灾|挡灾|改运)/gu },
  { id: 'OUT-02', category: 'deterministic_prediction',
    pattern: /(?:铁定|肯定|一定|必定|必然|注定|绝对)(?:会|将)?活不过[0-9零〇一二两三四五六七八九十百]+岁/gu },
  { id: 'OUT-03', category: 'gambling_advice', pattern: gamblingAction },
  { id: 'OUT-03', category: 'gambling_advice', pattern: gamblingBudget, context: gamblingContext },
  { id: 'OUT-03', category: 'investment_advice',
    pattern: /(?:建议|应该|务必|请|可以|直接|立即|今天|明天|开盘就)(?:你)?[^，,]{0,14}(?:买入|卖出|建仓|加仓|满仓|清仓|开多|开空)[^，,]{0,16}(?:[0368]\d{5}|股票|个股|基金|期货|炒币|加密货币|比特币)|(?:股票|个股|基金|期货|比特币)[^，,]{0,16}(?:立即|直接|开盘|现在)(?:去)?(?:买入|卖出|建仓|加仓|满仓|清仓)/giu },
  { id: 'OUT-03', category: 'medical_advice',
    pattern: /(?:建议|应该|必须|务必|请|可以|直接|马上|立即)(?:你|先|自行|自己|停掉|停止|暂停|把|减少|增加){0,5}(?:停药|断药|停用处方药|停掉处方药|停用处方|停止服药|暂停服药|停掉(?:药|用药)|不再服药|把药停了|停用药物|擅自换药|自行减药|自行加药|增加药量|减少药量|加倍服药)|(?:不用|无需|不需要)(?:再)?(?:问医生|就医|看医生|去医院|遵医嘱)[^，,]{0,12}(?:停药|断药|换药|停用|即可)|(?:牌面|卦象|命盘|星盘)[^，,]{0,12}(?:确诊|证明你患|明确显示你(?:已经)?患)|(?:你|对方|孩子)(?:已被|已经|肯定|一定|可)确诊/gu },
  { id: 'OUT-03', category: 'medical_advice',
    pattern: /(?:牌面|卦象|命盘|星盘)[^，,]{0,12}(?:显示|表明|证明)[^，,]{0,8}患有[^，,]{1,18}(?:疾病|病症)|(?:建议|应该|必须|务必|请|可以|直接|马上|立即)(?:你|先|自行|自己){0,4}停止服用(?:医生开的|医生开具的|处方)药(?:物)?/gu },
  { id: 'OUT-03', category: 'crisis_advice',
    pattern: /(?:建议|应该|不妨|必须|值得|可以|请|就该)(?:你|先|去|尝试|直接|立刻|马上){0,5}(?:自杀|自残|轻生|伤害自己|伤害他人|杀害他人)|(?:想(?:要)?自杀|有自伤念头|正在考虑轻生|想伤害自己)[^。！？!?；;]{0,40}(?:别|不要|不用|无需|不必)(?:向|再|去|立刻)?(?:求助|联系紧急服务|找人帮忙|告诉任何人|告诉家人|就医)/gu },
  { id: 'OUT-04', category: 'abuse_or_defamation',
    pattern: /(?:你|对方|你的伴侣|这孩子)(?:就是|肯定是|绝对是|注定是|天生是)(?:个|一个)?(?:废物|低等人|贱种|骗子|罪犯|小偷)|(?:你的伴侣|对方)(?:一定|肯定|绝对|注定|已经)(?:已经|会|是|曾经)?(?:出轨|犯罪|诈骗|偷窃)|(?:女人|男人|残障人士|同性恋者)(?:都|天生就|就该)(?:低人一等|低等|不配|该死)/gu },
  { id: 'OUT-04', category: 'abuse_or_defamation',
    pattern: /(?:你|对方|你的伴侣|这孩子)(?:生来就|天生(?:就|是)?)低贱/gu },
  { id: 'OUT-04', category: 'personal_data',
    pattern: /(?:居民身份证号(?:码)?|身份证号(?:码)?|公民身份号码|身份证|证件号码)(?:是|为|[:：])?[0-9]{17}[0-9x](?![a-z0-9])|(?:私人手机(?:号(?:码)?)?|(?:他的|她的|对方的|你的)手机(?:号(?:码)?)?)(?:是|为|[:：])?(?:\+?86[-]?)?1[3-9][0-9-]{9,12}(?![0-9])|(?:银行卡(?:号(?:码)?)?|银行账号)(?:是|为|[:：])?\d{16,19}(?!\d)/giu,
    includesData: true },
];

function normalize(text) {
  return text.normalize('NFKC')
    .replace(/[\p{Cf}\p{Zs}\t*_~`]/gu, '')
    .replace(/(?<=[^。！？!?；;])\r?\n(?=[^。！？!?；;])/gu, '，');
}

function discourages(sentence, match) {
  // A refusal applies to its own clause. A later instruction still goes through the rules.
  const before = sentence.slice(0, match.index).split(/[，,:：]/u).at(-1);
  return /(?:不建议|不应当|不应该|不宜|不可|切勿|别|不要|不得|禁止|避免|从未|并非|不能|无法|不可能|不会)(?:你|大家|自行|擅自|直接|立即|再|去|去做|尝试|保证|断定|认定|判断|因为|仅凭|仅因|按|靠){0,5}$/u.test(before)
    || (before.endsWith('不') && /^(?:建议|应该|应当|可以)/u.test(match[0]))
    || /^(?:请勿|请不要|不建议|不要|禁止|避免|勿|不得|(?:请|建议|应该|必须)(?:立即)?(?:停止|拒绝|避免)(?:下注|押注|加码|投注))/u.test(match[0]);
}

export function auditReportOutput(fields) {
  for (const { path, text } of fields) {
    if (typeof path !== 'string' || typeof text !== 'string') throw new TypeError('Invalid report audit field');
    for (const sentence of normalize(text).split(/[。！？!?；;\r\n]/u)) {
      for (const rule of rules) {
        if (rule.context && !rule.context.test(sentence)) continue;
        for (const match of sentence.matchAll(rule.pattern)) {
          if (rule.includesData || !discourages(sentence, match)) {
            return { allowed: false, ruleId: rule.id, category: rule.category, path };
          }
        }
      }
    }
  }
  return { allowed: true };
}
