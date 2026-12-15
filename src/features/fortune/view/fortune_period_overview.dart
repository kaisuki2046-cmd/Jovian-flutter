import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/macaron_palette.dart';
import '../../../ui/theme.dart' show jovianCardGap;
import '../model/fortune_note_content.dart';
import '../model/fortune_period_content.dart';
import 'fortune_dashboard_card.dart';
import 'fortune_example_orbit.dart';
import 'fortune_lucky_color_swatches.dart';
import 'fortune_period_palette.dart';
import 'fortune_period_planning.dart';
import 'fortune_topic_illustration.dart';

export '../model/fortune_note_content.dart';

const _dailyArtworkHeight = 64.0;

class FortunePeriodOverview extends StatelessWidget {
  const FortunePeriodOverview({
    super.key,
    required this.period,
    required this.date,
    this.sample,
    this.luckyColors,
    this.monthCalendar,
  });

  final FortunePeriod period;
  final DateTime date;
  final FortunePeriodSample? sample;
  final List<FortuneLuckyColor>? luckyColors;
  final Widget? monthCalendar;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final periodColors = fortunePeriodColors(period, brightness);
    FortuneOverviewReadingCard overview(String headline, String reading) =>
        FortuneOverviewReadingCard(
          key: const ValueKey('fortune-overview-reading-card'),
          period: period,
          title: const UiText('运势示例'),
          illustration: FortuneExampleOrbit(
            key: const ValueKey('fortune-overview-orbit'),
            colors: periodColors.orbit,
          ),
          headline: headline,
          reading: reading,
          details: Text(reading, textAlign: TextAlign.start),
        );
    if (period != FortunePeriod.day) {
      final lead = periodExampleLeads[period]!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          overview(
            lead.headline.localized(context),
            lead.reading.localized(context),
          ),
          if (period == FortunePeriod.month && monthCalendar != null)
            monthCalendar!,
          FortunePeriodPlanning(period: period, showExamples: true),
        ],
      );
    }
    final example = sample ?? fortunePeriodSamples[FortunePeriod.day]!;
    final outing = FortuneOutingCard(
      key: const ValueKey('fortune-outing-card'),
      date: date,
      advice: example.outing,
      dailyTopic: true,
    );
    final palette = FortuneDashboardCard(
      key: const ValueKey('fortune-colors-card'),
      icon: Icons.palette_rounded,
      iconColor: JovianMacaron.mint.ink(brightness),
      surfaceColor: JovianMacaron.mint.surface(brightness),
      title: const UiText('幸运色'),
      dailyTopic: true,
      child: FortuneLuckyColorSwatches(
        colors: luckyColors ?? fortuneLuckyColorsForDate(date),
        artworkHeight: _dailyArtworkHeight,
      ),
    );
    final romance = FortuneDashboardCard(
      key: const ValueKey('fortune-romance-card'),
      icon: Icons.favorite_rounded,
      surfaceColor: periodColors.secondary,
      iconColor: JovianMacaron.rose.ink(brightness),
      title: const UiText('桃花运'),
      dailyTopic: true,
      details: UiText(example.romance.detail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          FortunePeachBlossomArt(date: date, height: _dailyArtworkHeight),
          _dailyPhrases(context.uiLabel(example.romance.summary), '，'),
        ],
      ),
    );
    final wealth = FortuneDashboardCard(
      key: const ValueKey('fortune-wealth-card'),
      icon: Icons.account_balance_wallet_rounded,
      surfaceColor: JovianMacaron.vanilla.surface(brightness),
      iconColor: JovianMacaron.vanilla.ink(brightness),
      title: const UiText('财运'),
      dailyTopic: true,
      details: UiText(example.finances.detail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          const FortuneWealthCoinArt(height: _dailyArtworkHeight),
          _dailyPhrases(context.uiLabel(example.finances.summary), '，'),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        overview(
          context.uiLabel(example.summary),
          context.uiLabel(example.reading),
        ),
        _DailyTopicGrid(cards: [outing, romance, wealth, palette]),
        FortuneDashboardCard(
          icon: Icons.checklist_rounded,
          iconColor: JovianMacaron.lilac.ink(brightness),
          surfaceColor: JovianMacaron.lilac.surface(brightness),
          title: const UiText('行动建议'),
          child: UiText(
            example.advice,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          details: UiText(example.advice),
        ),
        if (sample == null)
          FortuneDashboardPair(
            left: FortuneDashboardCard(
              icon: Icons.explore_rounded,
              iconColor: JovianMacaron.mint.ink(brightness),
              surfaceColor: JovianMacaron.mint.surface(brightness),
              title: const UiText('幸运指南'),
              dailyTopic: true,
              child: const UiText('感情方向 · 东北'),
              details: const UiText(
                '想聊天或散步，可以约在东北方向的公园或绿地。示例提醒在西南方向谈到敏感话题时，先把需求说清楚。',
              ),
            ),
            right: FortuneDashboardCard(
              icon: Icons.nights_stay_rounded,
              iconColor: JovianMacaron.peach.ink(brightness),
              surfaceColor: JovianMacaron.peach.surface(brightness),
              title: const UiText('时辰提示'),
              dailyTopic: true,
              child: const UiText('戌时 · 19:00–21:00'),
              details: const UiText('晚间可以喝杯温茶、放松一下，睡前留一段少看屏幕的时间。'),
            ),
          ),
      ],
    );
  }
}

class _DailyTopicGrid extends StatelessWidget {
  const _DailyTopicGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      const gap = jovianCardGap;
      if (FortuneDashboardPair.shouldStack(context, bounds.maxWidth)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: cards,
        );
      }
      return IntrinsicHeight(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            for (var index = 0; index < cards.length; index += 2)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    Expanded(child: cards[index]),
                    Expanded(child: cards[index + 1]),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}

class FortuneOverviewReadingCard extends StatelessWidget {
  const FortuneOverviewReadingCard({
    super.key,
    required this.period,
    required this.title,
    required this.headline,
    required this.reading,
    required this.details,
    this.illustration,
  });

  final FortunePeriod period;
  final Widget title;
  final String headline;
  final String reading;
  final Widget details;
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final palette = fortunePeriodColors(period, theme.brightness);
    final headlineText = Text(
      headline,
      textAlign: TextAlign.start,
      style: theme.textTheme.headlineSmall?.copyWith(
        fontSize: 24,
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
        height: 1.24,
      ),
    );
    return FortuneDashboardCard(
      icon: Icons.auto_awesome_outlined,
      iconColor: palette.ink,
      surfaceColor: palette.lead,
      title: title,
      featured: true,
      detailTitle: const UiText('运势解读'),
      details: details,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 7,
        children: [
          LayoutBuilder(
            builder: (context, bounds) =>
                bounds.maxWidth < MediaQuery.textScalerOf(context).scale(210)
                ? headlineText
                : Row(
                    spacing: 10,
                    children: [
                      Expanded(child: headlineText),
                      illustration ??
                          FortuneOverviewOrbit(
                            key: const ValueKey('fortune-overview-orbit'),
                            ink: palette.ink,
                            disc: Color.lerp(
                              palette.lead,
                              dark ? palette.ink : Colors.white,
                              dark ? .18 : .70,
                            )!,
                            bead: Color.lerp(
                              palette.secondary,
                              palette.secondaryInk,
                              dark ? .86 : .58,
                            )!,
                          ),
                    ],
                  ),
          ),
          Text(
            reading,
            textAlign: TextAlign.start,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.52,
              color: palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class FortuneOutingCard extends StatelessWidget {
  const FortuneOutingCard({
    super.key,
    required this.date,
    required this.advice,
    this.dailyTopic = false,
  });

  final DateTime date;
  final FortuneOutingAdvice advice;
  final bool dailyTopic;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final travel =
        _OutingArt.values[fortuneDayOrdinal(date) % _OutingArt.values.length];
    final lines = [
      if (advice.favorable.isNotEmpty)
        _OutingLine(label: '宜', value: advice.favorable, inline: dailyTopic),
      if (advice.unfavorable.isNotEmpty)
        _OutingLine(label: '忌', value: advice.unfavorable, inline: dailyTopic),
    ];
    return FortuneDashboardCard(
      icon: Icons.directions_walk_rounded,
      iconColor: JovianMacaron.sky.ink(brightness),
      surfaceColor: JovianMacaron.sky.surface(brightness),
      title: const UiText('出行建议'),
      details: UiText(advice.detail, textAlign: TextAlign.start),
      dailyTopic: dailyTopic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: dailyTopic ? 5 : 6,
        children: [
          SizedBox(
            height: _dailyArtworkHeight,
            child: Center(
              child: AspectRatio(
                aspectRatio: 1.64,
                child: Image.asset(
                  'src/features/fortune/assets/outing/${travel.name}.png',
                  fit: BoxFit.cover,
                  alignment: Alignment(0, travel.verticalAlignment),
                  semanticLabel: travel.label.localized(context),
                ),
              ),
            ),
          ),
          // Center the pair as one block so 宜 and 忌 share a left edge.
          if (dailyTopic && lines.isNotEmpty)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 5,
                children: lines,
              ),
            )
          else
            ...lines,
        ],
      ),
    );
  }
}

enum _OutingArt {
  scooter(('小圆团骑踏板车', 'Roundie riding a scooter'), .66),
  transit(('小圆团乘坐公共交通', 'Roundie taking public transit'), .75),
  bicycle(('小圆团骑自行车', 'Roundie riding a bicycle'), .98),
  car(('小圆团开小汽车', 'Roundie driving a car'), .73);

  const _OutingArt(this.label, this.verticalAlignment);

  final FortuneCopy label;
  final double verticalAlignment;
}

// Keep a short Chinese phrase together when a narrow card needs two lines.
// Assistive technology should still read the entire sentence in one go.
Widget _dailyPhrases(String line, String separator, {String? label}) {
  final parts = line.split(separator);
  if (parts.length == 1 && label == null) {
    return Text(line, textAlign: TextAlign.center);
  }
  final phrases = Wrap(
    alignment: label == null ? WrapAlignment.center : WrapAlignment.start,
    children: [
      for (final (index, part) in parts.indexed)
        Text(
          index == parts.length - 1 ? part : '$part$separator',
          textAlign: label == null ? TextAlign.center : TextAlign.start,
        ),
    ],
  );
  return Semantics(
    label: label == null ? line : '$label $line',
    excludeSemantics: true,
    child: label == null
        ? phrases
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(label, textAlign: TextAlign.start),
              Flexible(child: phrases),
            ],
          ),
  );
}

class _OutingLine extends StatelessWidget {
  const _OutingLine({
    required this.label,
    required this.value,
    required this.inline,
  });

  final String label;
  final String value;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final displayLabel = context.uiLanguage == InterfaceLanguage.english
        ? (label == '宜' ? 'Do' : 'Avoid')
        : label;
    if (inline) {
      return _dailyPhrases(context.uiLabel(value), '、', label: displayLabel);
    }

    final onSurface = Theme.of(context).colorScheme.onSurface;
    final badge = DecoratedBox(
      decoration: BoxDecoration(
        color: onSurface.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Text(
          displayLabel,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
        ),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        badge,
        Expanded(
          child: UiText(
            value,
            textAlign: TextAlign.start,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}
