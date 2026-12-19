import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../src/features/fortune/view/fortune_example_orbit.dart';
import '../src/features/fortune/view/fortune_glass_glyph.dart';
import '../src/features/fortune/view/fortune_period_palette.dart';
import '../src/ui/tab_glyph.dart';

void main() {
  final day = fortunePeriodColors(FortunePeriod.day, Brightness.light).orbit;

  test('fortune and dock artwork share the tinted pane and light rim', () {
    for (final theme in Brightness.values) {
      final painters = {
        for (final motif in FortuneMotif.values)
          motif: FortuneGlyphPainter(motif, theme),
        for (final shape in TabGlyphShape.values)
          shape: TabGlyph(shape, selected: true).artwork(theme),
      };
      for (final entry in painters.entries) {
        expect(
          (Canvas canvas) => entry.value.paint(canvas, const Size.square(64)),
          paints
            ..path(hasMaskFilter: true) // Ground shadow
            ..path(hasMaskFilter: false) // Exposed back
            ..path(hasMaskFilter: false) // Back gradient
            ..path(hasMaskFilter: true) // Frosted overlap
            ..something((method, arguments) {
              if (method != #drawPath) return false;
              final paint = arguments.last as Paint;
              final color = paint.color;
              return paint.shader == null &&
                  paint.maskFilter == null &&
                  (color.r != color.g || color.r != color.b) &&
                  (color.a - (theme == Brightness.dark ? .62 : .47)).abs() <
                      .01;
            })
            ..path(hasMaskFilter: false) // Front gradient
            ..something((method, arguments) {
              if (method != #drawPath) return false;
              final paint = arguments.last as Paint;
              final rim = paint.color;
              final alpha = theme == Brightness.dark ? .68 : .84;
              return paint.shader == null &&
                  rim.r == 1 &&
                  rim.g == 1 &&
                  rim.b == 1 &&
                  (rim.a - alpha).abs() < .01;
            })
            ..restore(),
          reason: '${entry.key} in $theme',
        );
      }
    }
  });

  testWidgets('sample chart shares a seamless 12 s and reverse 6 s clock', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: FortuneExampleOrbit(colors: day)),
        ),
      ),
    );
    await tester.pump();
    expect(
      tester.getSize(find.byType(FortuneExampleOrbit)),
      const Size(76, 66),
    );
    final art = find.descendant(
      of: find.byType(FortuneExampleOrbit),
      matching: find.byType(Stack),
    );
    expect(tester.getSize(art), const Size.square(82));
    expect(
      tester.getCenter(art),
      tester.getCenter(find.byType(FortuneExampleOrbit)),
    );
    _expectTurns(tester, 0);
    await tester.pump(const Duration(seconds: 3));
    _expectTurns(tester, .25);
    await tester.pump(const Duration(seconds: 3));
    _expectTurns(tester, .5);
    await tester.pump(const Duration(seconds: 6));
    _expectTurns(tester, 0);
    await tester.pump(const Duration(seconds: 1));
    _expectTurns(tester, 1 / 12);
  });

  testWidgets(
    'sample chart pauses off screen, when inactive or with reduced motion',
    (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      Future<void> mount({bool reduce = false, bool enabled = true}) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                controller: scroll,
                child: Column(
                  children: [
                    TickerMode(
                      enabled: enabled,
                      child: MediaQuery(
                        data: MediaQueryData(disableAnimations: reduce),
                        child: FortuneExampleOrbit(colors: day),
                      ),
                    ),
                    const SizedBox(height: 1200),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
      }

      const step = Duration(seconds: 3);
      await mount(reduce: true);
      await tester.pump(step);
      _expectTurns(tester, 0);
      await mount();
      await tester.pump(step);
      _expectTurns(tester, .25);
      scroll.jumpTo(500);
      await tester.pump();
      await tester.pump(step);
      _expectTurns(tester, .25);
      scroll.jumpTo(0);
      await tester.pump();
      await tester.pump();
      await tester.pump(step);
      _expectTurns(tester, .5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(step);
      _expectTurns(tester, .5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(step);
      _expectTurns(tester, .75);
      await mount(enabled: false);
      await tester.pump(step);
      _expectTurns(tester, .75);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'changing period or theme repaints all layers without restarting the orbit',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final layers = find.descendant(
        of: find.byType(FortuneExampleOrbit),
        matching: find.byType(CustomPaint),
      );
      List<CustomPainter> painters() => tester
          .widgetList<CustomPaint>(layers)
          .map((paint) => paint.painter!)
          .toList();
      List<CustomPainter>? previous;
      for (final (period, brightness) in [
        (FortunePeriod.week, Brightness.light),
        (FortunePeriod.year, Brightness.light),
        (FortunePeriod.year, Brightness.dark),
      ]) {
        final colors = fortunePeriodColors(period, brightness).orbit;
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: FortuneExampleOrbit(colors: colors, period: period),
            ),
          ),
        );
        await tester.pump();
        final current = painters();
        expect(current, hasLength(4));
        if (previous == null) {
          await tester.pump(const Duration(seconds: 3));
        } else {
          for (final (i, layer) in current.indexed) {
            expect(layer.shouldRepaint(previous[i]), isTrue);
          }
        }
        _expectTurns(tester, .25);
        previous = current;
      }
    },
  );
}

void _expectTurns(WidgetTester tester, double outer) {
  final turns = tester
      .widgetList<RotationTransition>(
        find.descendant(
          of: find.byType(FortuneExampleOrbit),
          matching: find.byType(RotationTransition),
        ),
      )
      .map((track) => track.turns.value);
  expect(turns, [closeTo(outer, .0001), closeTo(-2 * outer, .0001)]);
}
