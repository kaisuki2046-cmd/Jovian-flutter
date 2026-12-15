import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

enum FortunePaperTone {
  peach(0xffeacdb1, 0xff4b3d36, 0xff654936, 0xffecd2bc),
  sage(0xffccd5bf, 0xff353f36, 0xff495743, 0xffd8e1cd),
  blue(0xffcbd6e1, 0xff343e4b, 0xff44556a, 0xffd8e3ee),
  lilac(0xffd7cedd, 0xff423a48, 0xff5b4d65, 0xffe3d8e9);

  static FortunePaperTone forPeriod(FortunePeriod period) => switch (period) {
    FortunePeriod.day => peach,
    FortunePeriod.week => sage,
    FortunePeriod.month => blue,
    FortunePeriod.year => lilac,
  };

  const FortunePaperTone(
    this._light,
    this._dark,
    this._lightInk,
    this._darkInk,
  );

  final int _light;
  final int _dark;
  final int _lightInk;
  final int _darkInk;

  Color paper(bool dark) => Color(dark ? _dark : _light);
  Color ink(bool dark) => Color(dark ? _darkInk : _lightInk);
  Color get noteInk => Color(switch (this) {
    sage => 0xff28624b,
    peach => 0xff8b405b,
    blue || lilac => _lightInk,
  });
  Color get accent => Color(switch (this) {
    peach => 0xffa75370,
    sage => 0xff46785f,
    blue => 0xff426d99,
    lilac => 0xff73598f,
  });
  Color get notePaper => Color(switch (this) {
    peach => 0xffffd9e6,
    sage => 0xffd1f2df,
    blue => 0xffd9eafa,
    lilac => 0xffecdef8,
  });
}

typedef FortuneOutingAdvice = ({
  String favorable,
  String unfavorable,
  String detail,
});

typedef FortuneSampleTip = ({String summary, String detail});

typedef FortunePeriodSample = ({
  String summary,
  String reading,
  String advice,
  FortuneOutingAdvice outing,
  FortuneSampleTip romance,
  FortuneSampleTip finances,
});

typedef FortuneLuckyColor = ({String label, Color color});

enum FortuneNoteTopic {
  daily('出行建议', FortunePaperTone.sage),
  outfit('幸运色', FortunePaperTone.lilac),
  wealth('财运', FortunePaperTone.blue),
  romance('桃花运', FortunePaperTone.peach);

  const FortuneNoteTopic(this.label, this.tone);

  final String label;
  final FortunePaperTone tone;
}

int fortuneDayOrdinal(DateTime date) => DateTime.utc(
  date.year,
  date.month,
  date.day,
).difference(DateTime.utc(1970)).inDays;

const _sage = (label: '鼠尾草绿', color: Color(0xffa2b395));
const _pearl = (label: '珍珠白', color: Color(0xfff4eee3));
const _mistBlue = (label: '雾霾蓝', color: Color(0xff85a5c4));
const _lilac = (label: '淡紫色', color: Color(0xffc2afd8));
const _rouge = (label: '胭红粉', color: Color(0xffdfa9ba));
const _oat = (label: '燕麦色', color: Color(0xffd7c5aa));
const _warmYellow = (label: '暖黄色', color: Color(0xffdcc48c));
const fortuneSkyBlue = (label: '天蓝', color: Color(0xff80b9e5));
const fortuneCreamYellow = (label: '奶黄', color: Color(0xfffcd675));

const _dailyLuckyColorPalettes = <List<FortuneLuckyColor>>[
  [_lilac, fortuneSkyBlue, fortuneCreamYellow],
  [_mistBlue, _oat],
  [_rouge, fortuneSkyBlue, _pearl],
  [_warmYellow, _lilac],
  [_sage, fortuneCreamYellow],
  [_rouge, _oat],
  [_mistBlue, fortuneCreamYellow],
  [_sage, _pearl],
];

List<FortuneLuckyColor> fortuneLuckyColorsForDate(DateTime date) =>
    _dailyLuckyColorPalettes[fortuneDayOrdinal(date) %
        _dailyLuckyColorPalettes.length];

const fortunePeriodSamples = <FortunePeriod, FortunePeriodSample>{
  FortunePeriod.day: (
    summary: '适合整理思路、推进合作。',
    reading: '整体节奏平稳。容易有竞争或注意力分散，但适合梳理思路、展示长处。合作中的资源交接较顺畅，对外沟通时可以多核对一次关键信息。',
    advice: '先梳理手头项目，再和合作方确认分工、交付时间与待决定的细节。遇到分歧，把各自的预期说清楚，留出时间做调整。',
    outing: (
      favorable: '访友、散步、提前看路线',
      unfavorable: '匆忙赶路、行程排太满',
      detail: '宜访友、散步。出门前确认路线，给路上多留一点时间。\n忌临时赶行程，也别把要办的事排得太紧。',
    ),
    romance: (
      summary: '问候一句，约个见面。',
      detail: '可以先发个问候，或者约一次散步、喝咖啡。从彼此感兴趣的话题聊起，给对方留出回应的空间。',
    ),
    finances: (
      summary: '先核账单，缓一缓再买。',
      detail: '适合整理账单，看看是否有遗漏的费用或重复订阅。临时想买的东西先放进清单，等确认用得上再下单。',
    ),
  ),
  FortunePeriod.week: (
    summary: '平稳起步，渐入佳境。',
    reading: '周初节奏平稳，适合先处理手头事务。周中逐步转强，重点事项可以安排在周四、周五，周日适合梳理进展。',
    advice: '把本周目标拆成小步骤。周初先确认优先级，周中推进需要集中精力的工作，周末复盘并留出一点休息时间。',
    outing: (
      favorable: '周末短游、和朋友碰面',
      unfavorable: '高峰赶车、连续奔波',
      detail: '宜把短途游和见面安排在周末，先确认往返时间。\n忌在高峰期接连赶好几场约，行程之间留出空档。',
    ),
    romance: (
      summary: '挑个周末，好好聊聊。',
      detail: '本周可以挑一个双方都有空的下午见面。聊聊彼此最近的计划，少用猜测替代确认。',
    ),
    finances: (
      summary: '分好预算，再排开支。',
      detail: '周初列出本周固定开支，给聚餐和出行各留一笔预算。周末看看哪类支出超出了预期。',
    ),
  ),
  FortunePeriod.month: (
    summary: '先安排行程，再推进手头的事。',
    reading: '月初适合梳理约定和待办。月中集中处理最重要的一两件事，月底再回看哪些安排值得继续。',
    advice: '给每件大事定一个最晚确认日，提前约好需要参与的人。把可移动的安排放在同一天，给临时变动留余地。',
    outing: (
      favorable: '提前订票、留出周末',
      unfavorable: '临时改签、长途连轴转',
      detail: '宜提前确认车票、住宿和返程，把几件顺路的事安排在一起。\n忌连着安排长途，变更前先核对改签条件。',
    ),
    romance: (
      summary: '试个新地方，多些相处。',
      detail: '本月可以约一次两人都感兴趣的新活动。安排变动时说清楚原因，也问问对方更舒服的节奏。',
    ),
    finances: (
      summary: '检查订阅，留点余量。',
      detail: '月初把固定费用、临时支出和储蓄分开记录。月底检查重复订阅，再调整下月的预留金额。',
    ),
  ),
  FortunePeriod.year: (
    summary: '选定重点，把计划分到四季。',
    reading: '把精力放在少数能持续推进的目标上。每个季度留一次回顾，看看哪些计划还值得继续投入。',
    advice: '把旅行、学习和生活大事分到不同季度。提前确认假期和资源，给每个阶段预留可调整的时间。',
    outing: (
      favorable: '错峰旅行、早定假期',
      unfavorable: '扎堆长假、行程过紧',
      detail: '宜按季节和假期规划长途出行，提前检查证件和交通。\n忌把多次远行集中在同一段时间，给休息和改期留余地。',
    ),
    romance: (
      summary: '多创造见面和相处的机会。',
      detail: '给重要关系留出固定相处的时间。从共同感兴趣的活动开始，慢慢看看双方是否愿意持续投入。',
    ),
    finances: (
      summary: '计划大额开支，按季回顾。',
      detail: '把预计的大额开支写进全年计划，每季检查一次实际支出和储蓄进度，根据变化调整。',
    ),
  ),
};
