import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/view/personal_report_page.dart';
import '../src/ui/orbit_dial.dart';

void main() {
  final dial = find.byType(OrbitDial);
  final orbit = find.byKey(const ValueKey('personal-report-zodiac-orbit'));
  final detailDial = find.descendant(of: orbit, matching: dial);

  for (final embedded in [true, false]) {
    final entry = embedded ? 'destiny' : 'account';
    testWidgets('$entry matches the orbit to all twelve zodiac cards', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 704));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: embedded ? Brightness.dark : Brightness.light,
          ),
          home: Scaffold(
            body: PersonalReportPage(account: null, embedded: embedded),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('星座'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('星座'));
      await tester.pumpAndSettle();

      void expectDial(ZodiacOrbit sign) {
        expect(tester.widget<OrbitDial>(detailDial).zodiac, sign);
        final size = tester.getSize(detailDial);
        expect(size.width, size.height);
        expect(
          tester.getRect(orbit).contains(tester.getCenter(detailDial)),
          isTrue,
        );
      }

      expectDial(ZodiacOrbit.aries);
      for (final (label, sign) in [
        ('狮子座', ZodiacOrbit.leo),
        ('处女座', ZodiacOrbit.virgo),
        ('双鱼座', ZodiacOrbit.venusPisces),
        ('双子座', ZodiacOrbit.gemini),
        ('巨蟹座', ZodiacOrbit.cancer),
        ('金牛座', ZodiacOrbit.taurus),
        ('天秤座', ZodiacOrbit.libra),
        ('天蝎座', ZodiacOrbit.scorpio),
        ('射手座', ZodiacOrbit.sagittarius),
        ('摩羯座', ZodiacOrbit.capricorn),
        ('水瓶座', ZodiacOrbit.aquarius),
      ]) {
        await tester.tap(find.byTooltip(label));
        await tester.pumpAndSettle();
        expectDial(sign);
        if (sign == ZodiacOrbit.venusPisces) {
          await tester.tap(find.text('水星').hitTestable());
          await tester.pumpAndSettle();
          expectDial(ZodiacOrbit.mercuryPisces);
          expect(find.text('水星双鱼'), findsOneWidget);
          await tester.tap(find.text('金星').hitTestable());
          await tester.pumpAndSettle();
          expectDial(ZodiacOrbit.venusPisces);
        }
      }
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('report tracks keep phase across blur, scrolling and new cards', (
    tester,
  ) async {
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    addTearDown(() {
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Future<void> show(ZodiacOrbit sign) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                SizedBox.square(
                  dimension: 134,
                  child: OrbitDial.zodiac(sign, key: ValueKey(sign)),
                ),
                const SizedBox(height: 1500),
              ],
            ),
          ),
        ),
      );
    }

    double outer() => tester
        .widgetList<RotationTransition>(
          find.descendant(of: dial, matching: find.byType(RotationTransition)),
        )
        .first.turns.value;

    await show(ZodiacOrbit.aries);
    await tester.pump();
    final start = outer();
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 3));
    expect(outer(), closeTo((start + .25) % 1, .0001));
    scroll.jumpTo(800);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    scroll.jumpTo(0);
    await tester.pump();
    expect(outer(), closeTo((start + .5) % 1, .0001));
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await show(ZodiacOrbit.leo);
    expect(outer(), closeTo((start + .5) % 1, .0001));
    await tester.pump(const Duration(seconds: 9));
    expect(outer(), closeTo((start + .25) % 1, .0001));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Pisces changes palette without restarting either orbit', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    Future<void> show(ZodiacOrbit sign) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox.square(
              dimension: 256,
              child: OrbitDial.zodiac(sign),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    void expectTurns(double outer) {
      final tracks = tester.widgetList<RotationTransition>(
        find.descendant(of: dial, matching: find.byType(RotationTransition)),
      );
      expect(tracks.map((t) => t.turns.value), [
        closeTo(outer, .0001),
        closeTo(-2 * outer, .0001),
      ]);
    }

    final layers = find.descendant(
      of: dial,
      matching: find.byType(CustomPaint),
    );
    await show(ZodiacOrbit.venusPisces);
    final silver = tester.widgetList<CustomPaint>(layers).toList();
    expect(silver, hasLength(4));
    await tester.pump(const Duration(seconds: 3));
    expectTurns(.25);
    await show(ZodiacOrbit.mercuryPisces);
    expectTurns(.25);
    for (final (i, layer) in tester.widgetList<CustomPaint>(layers).indexed) {
      expect(layer.painter!.shouldRepaint(silver[i].painter!), isTrue);
    }
    await tester.pump(const Duration(seconds: 3));
    expectTurns(.5);
    await tester.pump(const Duration(seconds: 6));
    expectTurns(0);
  });
}
