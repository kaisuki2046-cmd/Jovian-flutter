import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/fortune_note_content.dart';
import '../model/fortune_period_content.dart';
import 'fortune_dashboard_card.dart';
import 'fortune_period_palette.dart';
import 'fortune_period_planning.dart';
import 'fortune_topic_illustration.dart';

export '../model/fortune_note_content.dart';

class FortunePeriodOverview extends StatelessWidget {
  const FortunePeriodOverview({
    super.key,
    required this.period,
    this.sample,
    this.luckyColors,
    this.date,
    this.monthCalendar,
  });

  final FortunePeriod period;
  final FortunePeriodSample? sample;
  final List<FortuneLuckyColor>? luckyColors;
  final DateTime? date;
  final Widget? monthCalendar;

  @override
  Widget build(BuildContext context) {
    FortuneOverviewReadingCard overview(String headline, String reading) =>
        FortuneOverviewReadingCard(
          key: const ValueKey('fortune-overview-reading-card'),
          period: period,
          title: const UiText('运势示例'),
          headline: headline,
          reading: reading,
          details: Text(reading),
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
    final day = date ?? DateTime.now();
    final luckyColors = this.luckyColors ?? fortuneLuckyColorsForDate(day);
    final colors = Theme.of(context).colorScheme;
    final outing = FortuneOutingCard(
      key: const ValueKey('fortune-outing-card'),
      date: day,
      advice: example.outing,
    );
    final palette = FortuneDashboardCard(
      key: const ValueKey('fortune-colors-card'),
      icon: Icons.palette_rounded,
      iconColor: luckyColors.isEmpty
          ? null
          : Color.lerp(colors.onSurface, luckyColors.first.color, .66),
      title: const UiText('幸运色'),
      child: _LuckyColorSwatches(colors: luckyColors),
    );
    final romance = FortuneDashboardCard(
      key: const ValueKey('fortune-romance-card'),
      icon: Icons.favorite_rounded,
      surfaceColor: fortunePeriodColors(period, colors.brightness).secondary,
      iconColor: FortuneTopicIllustrationKind.romance.inkFor(colors.brightness),
      title: const UiText('桃花运'),
      details: UiText(example.romance.detail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          const FortuneTopicIllustration(
            kind: FortuneTopicIllustrationKind.romance,
            height: 79,
          ),
          UiText(example.romance.summary),
        ],
      ),
    );
    final wealth = FortuneDashboardCard(
      key: const ValueKey('fortune-wealth-card'),
      icon: Icons.account_balance_wallet_rounded,
      iconColor: FortuneTopicIllustrationKind.wealth.inkFor(colors.brightness),
      title: const UiText('财运'),
      details: UiText(example.finances.detail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          const FortuneTopicIllustration(
            kind: FortuneTopicIllustrationKind.wealth,
            height: 64,
          ),
          UiText(example.finances.summary),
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
        _DailyTopicCards(
          outing: outing,
          palette: palette,
          wealth: wealth,
          romance: romance,
        ),
        FortuneDashboardCard(
          icon: Icons.checklist_rounded,
          iconColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xffacd0aa)
              : const Color(0xff538257),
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
            left: const FortuneDashboardCard(
              icon: Icons.explore_rounded,
              iconColor: Color(0xff648ec0),
              title: UiText('幸运指南'),
              child: UiText('感情方向 · 东北'),
              details: UiText(
                '想聊天或散步，可以约在东北方向的公园或绿地。示例提醒在西南方向谈到敏感话题时，先把需求说清楚。',
              ),
            ),
            right: const FortuneDashboardCard(
              icon: Icons.nights_stay_rounded,
              iconColor: Color(0xff9c7cba),
              title: UiText('时辰提示'),
              child: UiText('戌时 · 19:00–21:00'),
              details: UiText('晚间可以喝杯温茶、放松一下，睡前留一段少看屏幕的时间。'),
            ),
          ),
      ],
    );
  }
}

class _DailyTopicCards extends StatelessWidget {
  const _DailyTopicCards({
    required this.outing,
    required this.palette,
    required this.wealth,
    required this.romance,
  });

  final Widget outing;
  final Widget palette;
  final Widget wealth;
  final Widget romance;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      Widget column(List<Widget> cards) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: cards,
      );

      if (bounds.maxWidth < MediaQuery.textScalerOf(context).scale(270)) {
        return column([outing, palette, romance, wealth]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [
          Expanded(flex: 6, child: column([outing, wealth])),
          Expanded(flex: 5, child: column([palette, romance])),
        ],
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
  });

  final FortunePeriod period;
  final Widget title;
  final String headline;
  final String reading;
  final Widget details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final palette = fortunePeriodColors(period, theme.brightness);
    final headlineText = Text(
      headline,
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
    required this.advice,
    required this.date,
  });

  final FortuneOutingAdvice advice;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final travel =
        _OutingArt.values[fortuneDayOrdinal(date) % _OutingArt.values.length];
    return FortuneDashboardCard(
      icon: Icons.directions_walk_rounded,
      iconColor: FortuneTopicIllustrationKind.outing.inkFor(brightness),
      title: const UiText('出行建议'),
      details: UiText(advice.detail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SizedBox(
            height: 78,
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
          if (advice.favorable.isNotEmpty)
            _OutingLine(label: '宜', value: advice.favorable),
          if (advice.unfavorable.isNotEmpty)
            _OutingLine(label: '忌', value: advice.unfavorable),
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

class _OutingLine extends StatelessWidget {
  const _OutingLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .07),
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
    return LayoutBuilder(
      builder: (context, bounds) {
        const gap = 6.0;
        final across = (bounds.maxWidth / 50).floor().clamp(1, 4);
        final count = (colors.length).clamp(1, across);
        final width = ((bounds.maxWidth - gap * (count - 1)) / count)
            .clamp(0.0, 85.0)
            .toDouble();
        return Wrap(
          spacing: gap,
          runSpacing: 12,
          children: [
            for (final shade in colors)
              SizedBox(
                width: width,
                child: Column(
                  spacing: 5,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: shade.color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: const SizedBox(height: 40),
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
      },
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
