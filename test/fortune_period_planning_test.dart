import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../src/features/fortune/view/fortune_dashboard_card.dart';
import '../src/features/fortune/view/fortune_period_overview.dart';
import '../src/features/fortune/view/fortune_period_pager.dart';
import '../src/features/fortune/view/fortune_period_palette.dart';
import '../src/features/fortune/view/fortune_period_planning.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'period cards and selector share four distinct palettes in $brightness',
      (tester) async {
        var selected = FortunePeriod.day;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, update) => FortunePeriodPager(
                  period: selected,
                  onSelect: (next) => update(() => selected = next),
                  content: SingleChildScrollView(
                    child: FortunePeriodOverview(period: selected),
                  ),
                  preview: (_) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );

        final leads = <Color>{};
        final secondary = <Color>{};
        for (final (period, supportingCard) in [
          (FortunePeriod.day, '桃花运'),
          (FortunePeriod.week, '工作与安排'),
          (FortunePeriod.month, '本月重点'),
          (FortunePeriod.year, '四季路线图'),
        ]) {
          if (period != selected) {
            await tester.tap(
              find.byKey(ValueKey(('fortune-period-tab', period))),
            );
            await tester.pumpAndSettle();
          }
          final colors = fortunePeriodColors(period, brightness);
          final hero = tester.widget<Material>(
            find
                .descendant(
                  of: find.byKey(
                    const ValueKey('fortune-overview-reading-card'),
                  ),
                  matching: find.byType(Material),
                )
                .first,
          );
          final thumb = tester.widget<DecoratedBox>(
            find.byKey(const ValueKey('fortune-period-thumb')),
          );
          final panel = tester.widget<FortuneDashboardCard>(
            find.ancestor(
              of: find.text(supportingCard),
              matching: find.byType(FortuneDashboardCard),
            ),
          );
          expect(hero.color, colors.lead);
          expect((thumb.decoration as BoxDecoration).color, hero.color);
          expect(panel.surfaceColor, colors.secondary);
          expect(contrast(colors.ink, colors.lead), greaterThanOrEqualTo(4.5));
          expect(
            contrast(colors.secondaryInk, colors.secondary),
            greaterThanOrEqualTo(4.5),
          );
          leads.add(hero.color!);
          secondary.add(panel.surfaceColor!);
        }
        expect(leads, hasLength(4));
        expect(secondary, hasLength(4));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'planning previews keep details behind the card on a narrow screen',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.6)),
                child: const SingleChildScrollView(
                  padding: EdgeInsets.all(14),
                  child: FortunePeriodPlanning(
                    period: FortunePeriod.year,
                    showExamples: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      const detail = '盘点时间、预算和已有积累，选出今年最值得投入的一个长期目标。';
      expect(find.text('第一季度'), findsOneWidget);
      expect(find.text('第四季度'), findsOneWidget);
      expect(find.text(detail), findsNothing);
      await tester.tap(find.text('四季路线图'));
      await tester.pumpAndSettle();
      expect(find.text(detail), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('published-report companion visibly labels prompts as a guide', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: FortunePeriodPlanning(period: FortunePeriod.week)),
      ),
    );
    expect(find.text('本周规划参考'), findsOneWidget);
    expect(find.text('周初'), findsOneWidget);
    expect(find.text('工作与安排'), findsNothing);
    expect(find.text('一周节奏'), findsNothing);
  });
}

double contrast(Color ink, Color paper) {
  final a = ink.computeLuminance() + .05;
  final b = paper.computeLuminance() + .05;
  return a > b ? a / b : b / a;
}
