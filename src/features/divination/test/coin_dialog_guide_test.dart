import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../view/ritual/coin_cast_dialog.dart';
import '../view/ritual/coin_cast_ritual.dart';
import '../view/ritual/coin_shake.dart';

void main() {
  testWidgets('empty coin dialogs replay only in preview without claiming', (
    tester,
  ) async {
    const repeat = bool.fromEnvironment('JOVIAN_REPEAT_COIN_GUIDE');
    var claims = 0;
    var tosses = 0;
    final guide = find.byKey(const ValueKey('coin-ritual-gesture'));
    Future<void> open({bool started = false}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CoinCastDialog(
            key: UniqueKey(),
            tosses: started
                ? const [
                    [2, 3, 3],
                  ]
                : const [],
            onToss: () => tosses++,
            onSettled: (_) {},
            onClose: () {},
            claimCoinGuide: () async {
              claims++;
              return false;
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    for (var visit = 0; visit < 2; visit++) {
      await open();
      expect(guide, repeat ? findsOneWidget : findsNothing);
      await tester.pump(const Duration(seconds: 12));
      expect(guide, repeat ? findsOneWidget : findsNothing);
      if (repeat) {
        final layers = find.descendant(
          of: guide,
          matching: find.byType(Opacity),
        );
        expect(tester.widget<Opacity>(layers.first).opacity, 1);
        final phone = find.byKey(const ValueKey('coin-guide-phone'));
        final position = tester.getCenter(phone);
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.getCenter(phone), position);
      }
      expect(tosses, visit);
      await tester.tap(find.byKey(const ValueKey('coin-ritual-toss-button')));
      await tester.pump();
      expect(guide, findsNothing);
      expect(tosses, visit + 1);
    }
    await open(started: true);
    expect(guide, findsNothing);
    expect(claims, repeat ? 0 : 2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('preview survives interruptions and dismisses on a valid shake', (
    tester,
  ) async {
    final samples = StreamController<AccelerometerEvent>.broadcast(sync: true);
    addTearDown(samples.close);
    final guide = find.byKey(const ValueKey('coin-ritual-gesture'));
    var tosses = 0;
    Widget stage({bool pending = false}) => MaterialApp(
      home: Scaffold(
        body: CoinCastRitual(
          tosses: const [],
          onToss: () => tosses++,
          pending: pending,
          keepGuideUntilToss: true,
          reducedMotion: true,
          motionSamples: samples.stream,
        ),
      ),
    );
    await tester.pumpWidget(stage());
    expect(guide, findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(guide, findsOneWidget);
    await tester.pumpWidget(stage(pending: true));
    await tester.pumpWidget(stage());
    await tester.pump(const Duration(seconds: 12));
    expect(guide, findsOneWidget);
    void sample(int ms, double x) => samples.add(
      AccelerometerEvent(x, 0, 9.81, DateTime.fromMillisecondsSinceEpoch(ms)),
    );
    sample(0, 0);
    sample(150, 0);
    sample(300, 12);
    await tester.pump();
    expect(guide, findsOneWidget);
    expect(tosses, 0);
    sample(400, -12);
    sample(500, 12);
    await tester.pump();
    expect(tosses, 1);
    expect(guide, findsNothing);
    await tester.pumpWidget(stage());
    expect(guide, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
