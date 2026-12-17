import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../src/features/synastry/view/playful_report.dart';
import '../src/features/synastry/view/synastry_page.dart';
import '../src/ui/reading_theme.dart';

void main() {
  testWidgets(
    'empty fun slot opens one report per start and alternates on return',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: SynastryPage(
              useSampleProfiles: true,
              loadPlaces: () async => [],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder item) async {
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      await tap(find.byKey(const ValueKey('synastry-items')));
      for (final index in [0, 1, 0]) {
        final s = playfulSamples[index];
        await tap(find.byKey(const ValueKey('synastry-item-start')));
        expect(find.byType(PlayfulReport), findsOneWidget);
        expect(find.text(s.title), findsOneWidget);
        expect(find.text(playfulSamples[1 - index].title), findsNothing);
        expect(find.text(s.lines.first), findsOneWidget);
        for (final line in s.lines.skip(1)) {
          await tap(find.byKey(const ValueKey('playful-illustration')));
          expect(find.text(line), findsOneWidget);
        }
        await tap(find.text('合盘解读'));
        expect(find.text(s.insight), findsOneWidget);
        await tap(find.text(s.outcomes.last.answer));
        await tap(find.text('收起解读').last);
        expect(find.text(s.outcomes.last.punch), findsOneWidget);
        await tap(find.text(s.cta));
        for (final r in s.replies) {
          await tap(find.text(r.label));
          expect(find.text(r.stamp), findsOneWidget);
          expect(find.text(r.footer), findsOneWidget);
          await tap(find.text(s.again));
        }
        await tap(find.byTooltip('关闭'));
        if (index == 1) {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        } else {
          await tap(find.text('返回趣味合盘'));
        }
        expect(find.text('开始合盘'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );
  for (final sample in playfulSamples) {
    testWidgets(sample.title + ' fits a narrow phone with larger text', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(1.45)),
            child: child!,
          ),
          home: PlayfulReport(report: sample),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text(sample.cta));
      await tester.tap(find.text(sample.cta));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(sample.replies.last.label));
      await tester.tap(find.text(sample.replies.last.label));
      await tester.pumpAndSettle();
      expect(find.text(sample.replies.last.footer), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
