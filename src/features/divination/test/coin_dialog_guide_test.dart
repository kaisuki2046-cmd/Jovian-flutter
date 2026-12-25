import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../view/ritual/coin_cast_dialog.dart';
import '../view/ritual/coin_cast_ritual.dart';
import '../view/ritual/coin_shake.dart';

void main() {
  testWidgets('every new cast shows the guide until the first toss', (
    tester,
  ) async {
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
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    for (var visit = 0; visit < 2; visit++) {
      await open();
      expect(guide, findsOneWidget);
      await tester.pump(const Duration(seconds: 12));
      expect(guide, findsOneWidget);
      final phone = find.byKey(const ValueKey('coin-guide-phone'));
      final position = tester.getCenter(phone);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getCenter(phone), position);
      expect(tosses, visit);
      await tester.tap(find.byKey(const ValueKey('coin-ritual-toss-button')));
      await tester.pump();
      expect(guide, findsNothing);
      expect(tosses, visit + 1);
    }
    await open(started: true);
    expect(guide, findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the guide survives interruptions and dismisses on a valid shake',
    (tester) async {
      final samples = StreamController<AccelerometerEvent>.broadcast(
        sync: true,
      );
      addTearDown(samples.close);
      final guide = find.byKey(const ValueKey('coin-ritual-gesture'));
      var tosses = 0;
      Widget stage({bool pending = false}) => MaterialApp(
        home: Scaffold(
          body: CoinCastRitual(
            tosses: const [],
            onToss: () => tosses++,
            pending: pending,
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
    },
  );
}
