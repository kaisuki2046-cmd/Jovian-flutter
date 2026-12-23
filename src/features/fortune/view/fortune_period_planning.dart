import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/macaron_palette.dart';
import '../../../ui/reading_theme.dart' show jovianCardGap;
import '../model/fortune_period_content.dart';
import 'fortune_dashboard_card.dart';
import 'fortune_period_palette.dart';

extension FortuneCopyText on FortuneCopy {
  String localized(BuildContext context) =>
      context.uiLanguage == InterfaceLanguage.english ? $2 : $1;
}

class FortunePeriodPlanning extends StatelessWidget {
  const FortunePeriodPlanning({
    super.key,
    required this.period,
    this.showExamples = false,
    this.moduleGap = jovianCardGap,
  });

  final FortunePeriod period;
  final bool showExamples;
  final double moduleGap;

  @override
  Widget build(BuildContext context) {
    if (period == FortunePeriod.day) return const SizedBox.shrink();
    final brightness = Theme.of(context).brightness;
    final palette = fortunePeriodColors(period, brightness);
    final (cardKey, label, reference, icon, stages, tone) = switch (period) {
      FortunePeriod.week => (
        'fortune-weekly-rhythm',
        ('一周节奏', 'Weekly rhythm'),
        ('本周规划参考', 'Weekly planning guide'),
        Icons.view_week_outlined,
        weeklyStages,
        JovianMacaron.lilac,
      ),
      FortunePeriod.month => (
        'fortune-monthly-checkpoints',
        ('本月关键节点', 'Monthly checkpoints'),
        ('本月规划参考', 'Monthly planning guide'),
        Icons.event_available_outlined,
        monthlyStages,
        null,
      ),
      FortunePeriod.year => (
        'fortune-annual-roadmap',
        ('四季路线图', 'Quarterly roadmap'),
        ('年度规划参考', 'Annual planning guide'),
        Icons.explore_outlined,
        annualStages,
        JovianMacaron.sky,
      ),
      FortunePeriod.day => throw StateError(
        'Daily fortune has no planning card.',
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: moduleGap,
      children: [
        FortuneDashboardCard(
          key: ValueKey(cardKey),
          title: Text((showExamples ? label : reference).localized(context)),
          icon: icon,
          iconColor: tone?.ink(brightness) ?? palette.secondaryInk,
          surfaceColor: tone?.surface(brightness) ?? palette.secondary,
          details: _StageDetails(stages: stages),
          child: _StagePreview(
            period: period,
            stages: stages,
            palette: palette,
            tone: tone,
          ),
        ),
        if (showExamples)
          for (final topic in _periodTopics[period]!)
            FortuneDashboardCard(
              icon: topic.icon,
              iconColor: topic.tone?.ink(brightness) ?? palette.secondaryInk,
              surfaceColor:
                  topic.tone?.surface(brightness) ?? palette.secondary,
              title: Text(topic.title.localized(context)),
              details: _StageDetails(stages: topic.items),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 7,
                children: [
                  for (final (i, item) in topic.items.indexed)
                    _StageTile(
                      index: i + 1,
                      stage: item,
                      palette: palette,
                      tone: topic.tone,
                    ),
                ],
              ),
            ),
      ],
    );
  }
}

typedef _PeriodTopic = ({
  FortuneCopy title,
  IconData icon,
  JovianMacaron? tone,
  List<FortuneStage> items,
});

const _periodTopics = <FortunePeriod, List<_PeriodTopic>>{
  FortunePeriod.week: [
    (
      title: ('工作与安排', 'Work and schedule'),
      icon: Icons.work_outline_rounded,
      tone: JovianMacaron.sky,
      items: [
        (
          when: ('先确认', 'Agree on'),
          focus: ('分工与交付', 'Roles and handoffs'),
          detail: (
            '把本周的交付内容和截止时间发给相关的人，留一个时间确认进度。',
            'Share what is due this week and set a time to check progress.',
          ),
        ),
        (
          when: ('留余地', 'Leave room'),
          focus: ('预留改期时间', 'Time for changes'),
          detail: (
            '两件重要的事之间留出空档，方便临时改期或处理积压。',
            'Keep a gap between major commitments for changes or unfinished work.',
          ),
        ),
      ],
    ),
    (
      title: ('关系与休息', 'Relationships and rest'),
      icon: Icons.weekend_outlined,
      tone: JovianMacaron.peach,
      items: [
        (
          when: ('相处', 'Connect'),
          focus: ('约一段不赶时间的相处', 'Plan unhurried time together'),
          detail: (
            '提前问对方什么时候方便。留出完整的一段时间聊近况或做件小事。',
            'Ask when the other person is free and set aside time to catch up or do something together.',
          ),
        ),
        (
          when: ('休息', 'Recharge'),
          focus: ('保留一个空档', 'Keep one block free'),
          detail: (
            '在周末保留一段不做安排的时间，看看自己更需要独处还是出门。',
            'Leave one part of the weekend open and decide whether you need solitude or a change of scenery.',
          ),
        ),
      ],
    ),
  ],
  FortunePeriod.month: [
    (
      title: ('本月重点', 'Monthly priorities'),
      icon: Icons.flag_outlined,
      tone: null,
      items: [
        (
          when: ('事业与目标', 'Work and goals'),
          focus: ('交付一个阶段成果', 'Deliver one milestone'),
          detail: (
            '为最重要的项目定一个月底前能看到的成果，例如完成一版提案或交付一个可用版本。',
            'Choose a concrete outcome for your main project by month-end, such as a draft proposal or a usable release.',
          ),
        ),
        (
          when: ('关系与沟通', 'Relationships'),
          focus: ('对齐月内安排', 'Coordinate plans'),
          detail: (
            '提前聊清约会、家庭和工作安排。如果时间冲突，讨论哪些事情可以由双方分担。',
            'Discuss relationship, family, and work commitments early and share responsibilities where schedules conflict.',
          ),
        ),
        (
          when: ('预算与储蓄', 'Budget and savings'),
          focus: ('核对固定开支', 'Review recurring costs'),
          detail: (
            '区分固定费用、临时支出和储蓄，月底用实际账单调整下月预算。',
            'Separate recurring costs, one-off spending, and savings, then update next month’s budget using actual bills.',
          ),
        ),
      ],
    ),
  ],
  FortunePeriod.year: [
    (
      title: ('年度机会与挑战', 'Annual opportunities and challenges'),
      icon: Icons.alt_route_rounded,
      tone: JovianMacaron.lilac,
      items: [
        (
          when: ('机会', 'Opportunity'),
          focus: ('积累能复用的成果', 'Build something reusable'),
          detail: (
            '把已有经验逐步整理成作品、方法或流程，让这次投入在以后的项目里继续发挥作用。',
            'Turn your experience into work samples, methods, or processes that help with future projects.',
          ),
        ),
        (
          when: ('挑战', 'Challenge'),
          focus: ('避免目标过多', 'Limit competing goals'),
          detail: (
            '每季度检查一次承诺。遇到新机会，先看它会占用哪个既有目标的时间。',
            'Review commitments each quarter and check what an opportunity would displace before saying yes.',
          ),
        ),
      ],
    ),
    (
      title: ('年度主题', 'Themes for the year'),
      icon: Icons.interests_outlined,
      tone: JovianMacaron.mint,
      items: [
        (
          when: ('长期成长', 'Growth'),
          focus: ('练好一项能力', 'Develop one skill'),
          detail: (
            '为想培养的能力留出固定练习时间，每季度留一个例子记录进步。',
            'Block regular practice time and save one example of progress per quarter.',
          ),
        ),
        (
          when: ('重要关系', 'Relationships'),
          focus: ('维持固定联系', 'Stay in touch regularly'),
          detail: (
            '和重要的人约定可持续的相处频率，把可能影响彼此的长期安排提早说清楚。',
            'Agree on a sustainable way to stay in touch and discuss long-term changes early.',
          ),
        ),
        (
          when: ('财务与资源', 'Money and resources'),
          focus: ('为大额支出预留', 'Plan for large expenses'),
          detail: (
            '把可预见的大额支出写进年度计划，每季对照实际收支调整。',
            'Put expected major expenses into a yearly plan and update it against actual cash flow each quarter.',
          ),
        ),
      ],
    ),
  ],
};

class _StagePreview extends StatelessWidget {
  const _StagePreview({
    required this.period,
    required this.stages,
    required this.palette,
    required this.tone,
  });

  final FortunePeriod period;
  final List<FortuneStage> stages;
  final FortunePeriodColors palette;
  final JovianMacaron? tone;

  static const _seasonTones = [
    JovianMacaron.mint,
    JovianMacaron.peach,
    JovianMacaron.vanilla,
    JovianMacaron.lilac,
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      const gap = 7.0;
      final minimum = MediaQuery.textScalerOf(context).scale(90);
      final columns = switch (period) {
        FortunePeriod.week when bounds.maxWidth >= minimum * 3 + gap * 2 => 3,
        FortunePeriod.year when bounds.maxWidth >= minimum * 2 + gap => 2,
        _ => 1,
      };
      final width = (bounds.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (index, stage) in stages.indexed)
            SizedBox(
              width: width,
              child: _StageTile(
                index: index,
                stage: stage,
                palette: palette,
                tone: period == FortunePeriod.year
                    ? _seasonTones.elementAtOrNull(index) ?? tone
                    : tone,
                horizontal: period == FortunePeriod.month,
              ),
            ),
        ],
      );
    },
  );
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.index,
    required this.stage,
    required this.palette,
    required this.tone,
    this.horizontal = false,
  });

  final int index;
  final FortuneStage stage;
  final FortunePeriodColors palette;
  final JovianMacaron? tone;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink =
        tone?.ink(theme.brightness) ??
        (index.isEven ? palette.ink : palette.secondaryInk);
    final dark = theme.brightness == Brightness.dark;
    final label = Text(
      stage.when.localized(context),
      style: theme.textTheme.labelSmall?.copyWith(
        color: ink,
        fontWeight: FontWeight.w600,
      ),
    );
    final focus = Text(
      stage.focus.localized(context),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ink.withValues(
          alpha: (dark ? .10 : .06) + (tone == null ? .015 * index : 0),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        child: horizontal
            ? Wrap(
                alignment: WrapAlignment.start,
                spacing: 12,
                runSpacing: 3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [label, focus],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 3,
                children: [label, focus],
              ),
      ),
    );
  }
}

class _StageDetails extends StatelessWidget {
  const _StageDetails({required this.stages});

  final List<FortuneStage> stages;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      for (final stage in stages)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(
              '${stage.when.localized(context)} · ${stage.focus.localized(context)}',
              textAlign: TextAlign.start,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(stage.detail.localized(context), textAlign: TextAlign.start),
          ],
        ),
    ],
  );
}
