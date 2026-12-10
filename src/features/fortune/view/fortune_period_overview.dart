import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/fortune_note_content.dart';
import 'fortune_dashboard_card.dart';
import 'fortune_topic_illustration.dart';

export '../model/fortune_note_content.dart';

class FortunePeriodOverview extends StatelessWidget {
  const FortunePeriodOverview({
    super.key,
    required this.period,
    this.sample,
    this.luckyColors = dailyFortuneColors,
  });

  final FortunePeriod period;
  final FortunePeriodSample? sample;
  final List<FortuneLuckyColor> luckyColors;

  @override
  Widget build(BuildContext context) {
    final example = sample ?? fortunePeriodSamples[period]!;
    final theme = Theme.of(context);
    final daily = period == FortunePeriod.day;
    final tone = FortunePaperTone.forPeriod(period);
    final outing = FortuneOutingCard(
      key: const ValueKey('fortune-outing-card'),
      advice: example.outing,
      period: period,
    );
    final palette = FortuneDashboardCard(
      key: const ValueKey('fortune-colors-card'),
      icon: Icons.palette_rounded,
      title: const UiText('幸运色'),
      tone: FortuneCardTone.butter,
      child: _LuckyColorSwatches(colors: luckyColors),
    );
    final romance = FortuneDashboardCard(
      icon: Icons.favorite_rounded,
      title: const UiText('桃花运'),
      tone: FortuneCardTone.coral,
      details: UiText(example.romance.detail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          FortuneTopicIllustration(
            kind: FortuneTopicIllustrationKind.romance,
            color: FortuneCardTone.coral.ink,
            height: 95,
          ),
          UiText(example.romance.summary),
        ],
      ),
    );
    final wealth = FortuneDashboardCard(
      icon: Icons.account_balance_wallet_rounded,
      title: const UiText('财运'),
      tone: FortuneCardTone.lime,
      details: UiText(example.finances.detail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          FortuneTopicIllustration(
            kind: FortuneTopicIllustrationKind.wealth,
            color: FortuneCardTone.lime.ink,
            height: 64,
          ),
          UiText(example.finances.summary),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        FortuneDashboardCard(
          icon: Icons.auto_awesome_rounded,
          title: const UiText('运势示例'),
          accent: tone.accent,
          paper: tone.notePaper,
          featured: true,
          child: UiText(
            example.summary,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 24,
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              height: 1.24,
            ),
          ),
        ),
        if (period == FortunePeriod.week)
          const FortuneDashboardCard(
            icon: Icons.bar_chart_rounded,
            title: UiText('本周运势分布'),
            tone: FortuneCardTone.orchid,
            child: _ExampleWeek(),
          ),
        if (daily)
          FortuneDashboardPair(
            staggered: true,
            left: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [outing, wealth],
            ),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [palette, romance],
            ),
          )
        else ...[
          outing,
          FortuneDashboardPair(staggered: true, left: romance, right: wealth),
        ],
        FortuneDashboardCard(
          icon: Icons.auto_stories_outlined,
          title: const UiText('运势解读'),
          tone: FortuneCardTone.periwinkle,
          child: UiText(
            example.reading,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          details: UiText(example.reading),
        ),
        FortuneDashboardCard(
          icon: Icons.checklist_rounded,
          title: const UiText('行动建议'),
          tone: FortuneCardTone.apricot,
          child: UiText(
            example.advice,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          details: UiText(example.advice),
        ),
        if (daily && sample == null)
          FortuneDashboardPair(
            left: const FortuneDashboardCard(
              icon: Icons.explore_rounded,
              title: UiText('幸运指南'),
              tone: FortuneCardTone.mint,
              child: UiText('感情方向 · 东北'),
              details: UiText(
                '想聊天或散步，可以约在东北方向的公园或绿地。示例提醒在西南方向谈到敏感话题时，先把需求说清楚。',
              ),
            ),
            right: const FortuneDashboardCard(
              icon: Icons.nights_stay_rounded,
              title: UiText('时辰提示'),
              tone: FortuneCardTone.lavender,
              child: UiText('戌时 · 19:00–21:00'),
              details: UiText('晚间可以喝杯温茶、放松一下，睡前留一段少看屏幕的时间。'),
            ),
          ),
      ],
    );
  }
}

class FortuneOutingCard extends StatelessWidget {
  const FortuneOutingCard({
    super.key,
    required this.advice,
    required this.period,
  });

  final FortuneOutingAdvice advice;
  final FortunePeriod period;

  @override
  Widget build(BuildContext context) {
    final tone = FortunePaperTone.forPeriod(period);
    return FortuneDashboardCard(
      icon: Icons.directions_walk_rounded,
      title: const UiText('出行建议'),
      tone: FortuneCardTone.aqua,
      details: UiText(advice.detail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          FortuneTopicIllustration(
            kind: FortuneTopicIllustrationKind.outing,
            color: FortuneCardTone.aqua.ink,
            height: period == FortunePeriod.day ? 78 : 86,
          ),
          if (advice.favorable.isNotEmpty)
            _OutingLine(label: '宜', value: advice.favorable, tone: tone),
          if (advice.unfavorable.isNotEmpty)
            _OutingLine(label: '忌', value: advice.unfavorable, tone: tone),
        ],
      ),
    );
  }
}

class _OutingLine extends StatelessWidget {
  const _OutingLine({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final FortunePaperTone tone;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: tone.accent.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          child: Text(
            context.uiLanguage == InterfaceLanguage.english
                ? (label == '宜' ? 'Do' : 'Avoid')
                : label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
          ),
        ),
      ),
      Expanded(child: UiText(value, style: const TextStyle(fontSize: 12))),
    ],
  );
}

class _LuckyColorSwatches extends StatelessWidget {
  const _LuckyColorSwatches({required this.colors});

  final List<FortuneLuckyColor> colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 12,
      children: [
        for (final shade in colors)
          SizedBox(
            width: 48,
            child: Column(
              spacing: 5,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: shade.color,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: const SizedBox(height: 30),
                ),
                UiText(
                  shade.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.2,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class FortuneColorDot extends StatelessWidget {
  const FortuneColorDot({super.key, required this.color, required this.border});

  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(color: border),
    ),
    child: const SizedBox.square(dimension: 11),
  );
}

class _ExampleWeek extends StatelessWidget {
  const _ExampleWeek();

  @override
  Widget build(BuildContext context) {
    const levels = [1, 1, 2, 3, 3, 2, 3];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = FortunePaperTone.sage.accent;
    final highlight = theme.brightness == Brightness.dark
        ? Color.lerp(accent, Colors.white, .45)!
        : accent;
    final format = MaterialLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, level) in levels.indexed)
          Expanded(
            child: Column(
              spacing: 5,
              children: [
                Container(
                  width: 20,
                  height: 20.0 * level,
                  decoration: BoxDecoration(
                    color: highlight.withValues(alpha: .25 + .22 * level),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Text(
                  format.narrowWeekdays[(index + 1) % 7],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
