import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/view/personal_report_page.dart';

void main() {
  final art = find.byKey(const ValueKey('destiny-wish-bottle'));
  final bottle = find.byKey(const ValueKey('personal-report-ten-god-bottle'));

  void expectLabels(WidgetTester tester, {bool detail = false}) {
    final bounds = tester.getRect(art);
    expect(bounds.width, bounds.height);
    final unit = bounds.height / 800;
    final labels = find.descendant(of: bottle, matching: find.byType(Text));
    expect(labels, findsNWidgets(3));
    // 40 : 24 : 12 occupies 240, 144 and 72 units along the centerline.
    for (final (name, percent, top, bottom, amplitude) in [
      ('比肩', '40%', 233, 473, 20),
      ('食神', '24%', 473, 617, 20),
      ('劫财', '12%', 617, 689, 5),
    ]) {
      final label = find.descendant(
        of: bottle,
        matching: find.text(detail ? '$name $percent' : name),
      );
      final rect = tester.getRect(label);
      expect(rect.center.dx, closeTo(bounds.center.dx, .5));
      expect(
        rect.center.dy,
        closeTo(bounds.top + (top + bottom) * unit / 2, .5),
      );
      expect(rect.top, greaterThan(bounds.top + (top + amplitude) * unit));
      expect(rect.bottom, lessThan(bounds.top + (bottom - amplitude) * unit));
      expect(tester.widget<Text>(label).style!.color!.a, lessThan(1));
    }
  }

  Future<void> mount(
    WidgetTester tester, {
    bool reduce = false,
    bool embedded = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: Scaffold(
            body: PersonalReportPage(account: null, embedded: embedded),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'the wish bottle loops in eight seconds and respects reduced motion',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await mount(tester);
      await tester.ensureVisible(art);
      await tester.pump();

      void expectPhase(double phase) {
        final painter = tester.widget<CustomPaint>(art).painter!;
        // The curves are centered on zero before mapping them to each level.
        final mint = 956 * phase;
        final lilac = -1104 * phase;
        final ocean = 445 * phase;
        expect(
          (Canvas canvas) => painter.paint(canvas, const Size.square(800)),
          paints
            ..translate(x: mint, y: 233)
            ..scale(x: 1, y: 20 / 21)
            ..path(includes: [Offset(400 - mint, 22)])
            ..translate(x: lilac, y: 473)
            ..scale(x: 1, y: 20 / 21)
            ..path(
              includes: [Offset(400 - lilac, 22)],
              excludes: [Offset(400 - lilac, -22)],
            )
            ..translate(x: ocean, y: 617)
            ..scale(x: 1, y: 5 / 21)
            ..path(
              includes: [Offset(400 - ocean, 22)],
              excludes: [Offset(400 - ocean, -22)],
            ),
        );
      }

      expectPhase(0);
      for (var i = 1; i <= 32; i++) {
        await tester.pump(const Duration(milliseconds: 250));
        expectPhase((i % 32) / 32);
      }
      await mount(tester, reduce: true);
      await tester.pump(const Duration(seconds: 2));
      expectPhase(0);
      await mount(tester);
      await tester.pump(const Duration(seconds: 4));
      expectPhase(.5);
    },
  );

  testWidgets(
    'both report entries keep names and detail percentages inside their water layers',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 704));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await mount(tester, reduce: true);
      await tester.ensureVisible(art);
      await tester.pumpAndSettle();
      expectLabels(tester);
      await tester.tapAt(tester.getCenter(art));
      await tester.pumpAndSettle();
      expectLabels(tester, detail: true);
      expect(find.text('40%'), findsOneWidget);
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pumpAndSettle();
      expectLabels(tester);
      await mount(tester, embedded: false, reduce: true);
      await tester.ensureVisible(art);
      await tester.pumpAndSettle();
      expectLabels(tester);
      await tester.tapAt(tester.getCenter(art));
      await tester.pumpAndSettle();
      expectLabels(tester, detail: true);
      expect(tester.takeException(), isNull);
    },
  );
}
