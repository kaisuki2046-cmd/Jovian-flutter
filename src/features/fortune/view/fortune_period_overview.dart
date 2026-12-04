import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/fortune_note_content.dart';
import 'fortune_timeline.dart';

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
    final colors = theme.colorScheme;
    final daily = period == FortunePeriod.day;
    final tone = FortunePaperTone.forPeriod(period);
    return FortuneTimeline(
      accent: tone.accent,
      paper: tone.notePaper,
      items: [
        FortuneTimelineItem(
          icon: Icons.auto_awesome_rounded,
          title: const UiText('运势示例'),
          featured: true,
          minimumMarkerHeight: 72,
          markerCoverage: .72,
          gapAfter: 15,
          child: UiText(
            example.summary,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
              height: 1.34,
            ),
          ),
        ),
        if (daily)
          FortuneTimelineItem(
            icon: Icons.palette_rounded,
            title: const UiText('幸运色'),
            tone: FortuneTimelineTone.butter,
            minimumMarkerHeight: 52,
            markerCoverage: .67,
            gapAfter: 28,
            child: _LuckyColorSwatches(colors: luckyColors),
          ),
        FortuneTimelineItem(
          icon: Icons.directions_walk_rounded,
          title: const UiText('出行建议'),
          tone: FortuneTimelineTone.aqua,
          minimumMarkerHeight: 68,
          markerCoverage: .91,
          gapAfter: 12,
          child: UiText(example.outing.detail),
        ),
        FortuneTimelineItem(
          icon: Icons.favorite_rounded,
          title: const UiText('桃花运'),
          tone: FortuneTimelineTone.coral,
          markerCoverage: .49,
          gapAfter: 34,
          child: UiText(example.romance.detail),
        ),
        FortuneTimelineItem(
          icon: Icons.account_balance_wallet_rounded,
          title: const UiText('财运'),
          tone: FortuneTimelineTone.lime,
          minimumMarkerHeight: 56,
          markerCoverage: .73,
          gapAfter: 18,
          child: UiText(example.finances.detail),
        ),
        FortuneTimelineItem(
          icon: Icons.notes_rounded,
          title: const UiText('运势解读'),
          tone: FortuneTimelineTone.periwinkle,
          markerCoverage: .44,
          gapAfter: 13,
          child: UiText(example.reading),
        ),
        FortuneTimelineItem(
          icon: Icons.checklist_rounded,
          title: const UiText('行动建议'),
          tone: FortuneTimelineTone.apricot,
          minimumMarkerHeight: 65,
          markerCoverage: .83,
          gapAfter: 31,
          child: UiText(example.advice),
        ),
        if (daily && sample == null) ...[
          FortuneTimelineItem(
            icon: Icons.explore_rounded,
            title: const UiText('幸运指南'),
            tone: FortuneTimelineTone.mint,
            minimumMarkerHeight: 50,
            markerCoverage: .58,
            gapAfter: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                UiText('感情方向 · 东北', style: theme.textTheme.titleSmall),
                const UiText('想聊天或散步，可以约在东北方向的公园或绿地。示例提醒在西南方向谈到敏感话题时，先把需求说清楚。'),
              ],
            ),
          ),
          FortuneTimelineItem(
            icon: Icons.nights_stay_rounded,
            title: const UiText('时辰提示'),
            tone: FortuneTimelineTone.lavender,
            minimumMarkerHeight: 55,
            markerCoverage: .51,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                UiText('戌时 · 19:00–21:00', style: theme.textTheme.titleSmall),
                const UiText('晚间可以喝杯温茶、放松一下，睡前留一段少看屏幕的时间。'),
              ],
            ),
          ),
        ],
        if (period == FortunePeriod.week)
          const FortuneTimelineItem(
            icon: Icons.show_chart_rounded,
            title: UiText('本周运势分布'),
            tone: FortuneTimelineTone.orchid,
            minimumMarkerHeight: 67,
            markerCoverage: .75,
            child: _ExampleWeek(),
          ),
      ],
    );
  }
}

class _LuckyColorSwatches extends StatelessWidget {
  const _LuckyColorSwatches({required this.colors});

  final List<FortuneLuckyColor> colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 12,
      children: [
        for (final shade in colors)
          SizedBox(
            width: 64,
            child: Column(
              spacing: 5,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: shade.color,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: const SizedBox(height: 36),
                ),
                UiText(
                  shade.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.2,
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
                  width: 10,
                  height: 14.0 * level,
                  decoration: BoxDecoration(
                    color: highlight.withValues(alpha: .25 + .22 * level),
                    borderRadius: BorderRadius.circular(5),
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
