import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/coin_cast_ritual.dart';
import '../src/features/divination/view/ritual/coin_shake.dart';
import '../src/features/divination/view/ritual/coin_toss_motion.dart';

class _Phone {
  final stream = StreamController<AccelerometerEvent>.broadcast(sync: true);
  DateTime time = DateTime.utc(2026);

  Stream<AccelerometerEvent> listen() => stream.stream;

  void move(double x, {double y = 0, int ms = 100}) {
    time = time.add(Duration(milliseconds: ms));
    stream.add(AccelerometerEvent(x, y, 9.81, time));
  }

  void rest() {
    for (var i = 0; i < 10; i++) {
      move(0);
    }
  }

  void shake() {
    move(14);
    move(-14);
    move(14);
  }
}

void main() {
  test('lighter alternating strokes trigger once, a single bump does not', () {
    final phone = _Phone();
    addTearDown(phone.stream.close);
    final detector = CoinShakeDetector();
    var count = 0;
    phone.listen().listen((sample) {
      if (detector.add(sample)) count++;
    });
    phone.rest();
    phone.move(9);
    phone.rest();
    expect(count, 0);
    phone.move(9);
    phone.move(-9);
    expect(count, 0);
    phone.move(9);
    expect(count, 1);
  });

  test('alternating strokes can repeat without returning to rest', () async {
    final phone = _Phone();
    final detector = CoinShakeDetector();
    var count = 0;
    phone.listen().listen((sample) {
      if (detector.add(sample)) count++;
    });
    phone.shake(); // Still opening the page.
    phone.move(0, ms: 600);
    phone.rest();
    for (var i = 0; i < 10; i++) {
      phone.move(i.isEven ? -6 : 6);
    }
    phone.move(17);
    phone.move(-16, ms: 20);
    phone.move(15, ms: 20);
    phone.rest();
    phone.move(13);
    phone.move(-13);
    phone.rest();
    expect(count, 0);
    for (var i = 0; i < 9; i++) {
      phone.move(i.isEven ? 14 : -14);
    }
    expect(count, 3);
    phone.rest();
    for (final y in [-14.0, 14.0, -14.0]) {
      phone.move(0, y: y);
    }
    expect(count, 4);
    await phone.stream.close();
  });

  testWidgets('shake, tap and keyboard share one six-line limit', (
    tester,
  ) async {
    const frame = Duration(milliseconds: 20);
    final haptics = <String>[];
    const channel = MethodChannel('jovian/ritual_haptics');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      haptics.add(call.method);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final phone = _Phone();
    addTearDown(phone.stream.close);
    final lines = <List<int>>[];
    final settled = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (_, update) => CoinCastRitual(
                motionSamples: phone.stream.stream,
                tosses: lines,
                onToss: () => update(() => lines.add([2, 2, 3])),
                onSettled: settled.add,
              ),
            ),
          ),
        ),
      ),
    );
    phone.rest();
    await tester.pump();
    expect(find.text('也可以上下摇一摇手机'), findsOneWidget);
    final button = find.byKey(const ValueKey('coin-ritual-toss-button'));
    await tester.ensureVisible(button);
    phone.shake();
    await tester.tap(button);
    await tester.pump();
    phone.rest();
    phone.shake();
    expect(lines, hasLength(1));
    expect(settled, isEmpty);
    await tester.pump(coinTossDuration + frame);
    expect(settled, [1]);
    expect(haptics, ['impact']);
    phone.shake();
    phone.shake();
    expect(lines, hasLength(1));
    await tester.tap(button);
    await tester.pump();
    await tester.pump(coinTossDuration + frame);
    expect(lines, hasLength(2));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(coinTossDuration + frame);
    expect(lines, hasLength(3));
    for (var i = 4; i <= 6; i++) {
      await tester.pump(const Duration(milliseconds: 299));
      phone.shake();
      expect(lines, hasLength(i - 1));
      await tester.pump(const Duration(milliseconds: 1));
      phone.move(-14);
      phone.move(14);
      phone.move(-14);
      await tester.pump();
      expect(lines, hasLength(i));
      await tester.pump(coinTossDuration + frame);
    }
    expect(phone.stream.hasListener, isFalse);
    phone.rest();
    phone.shake();
    expect(lines, hasLength(6));
    expect(settled, [1, 2, 3, 4, 5, 6]);
    expect(haptics, List.filled(6, 'impact'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('continuous light shaking casts six lines, with no queued toss', (
    tester,
  ) async {
    final phone = _Phone();
    addTearDown(phone.stream.close);
    final lines = <List<int>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (_, update) => CoinCastRitual(
                motionSamples: phone.stream.stream,
                tosses: lines,
                onToss: () => update(() => lines.add([2, 3, 3])),
              ),
            ),
          ),
        ),
      ),
    );
    phone.rest();
    for (var i = 0; i < 32; i++) {
      phone.move(i.isEven ? 9 : -9);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(lines, hasLength(2));
    await tester.pump(const Duration(seconds: 2));
    expect(lines, hasLength(2));
    for (var i = 0; i < 85; i++) {
      phone.move(i.isEven ? 9 : -9);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(lines, hasLength(6));
    expect(phone.stream.hasListener, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('pause, covered route, pending request and sensor failure', (
    tester,
  ) async {
    final phone = _Phone();
    addTearDown(phone.stream.close);
    var requests = 0;
    Widget page({bool active = true, bool pending = false}) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: CoinCastRitual(
            motionSamples: phone.stream.stream,
            active: active,
            pending: pending,
            reducedMotion: true,
            tosses: const [],
            onToss: () => requests++,
          ),
        ),
      ),
    );
    await tester.pumpWidget(page(active: false));
    expect(phone.stream.hasListener, isFalse);
    await tester.pumpWidget(page(pending: true));
    phone.rest();
    phone.shake();
    expect(requests, 0);
    await tester.pumpWidget(page());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(phone.stream.hasListener, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    final navigator = Navigator.of(tester.element(find.byType(CoinCastRitual)));
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(CoinCastRitual)),
        builder: (_) => const AlertDialog(title: Text('暂停')),
      ),
    );
    await tester.pumpAndSettle();
    expect(phone.stream.hasListener, isFalse);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(phone.stream.hasListener, isTrue);
    phone.rest();
    phone.shake();
    phone.shake();
    await tester.pump();
    phone.shake();
    expect(requests, 1);
    phone.stream.addError(PlatformException(code: 'NO_SENSOR'));
    await tester.pump();
    expect(phone.stream.hasListener, isFalse);
    await tester.tap(find.byKey(const ValueKey('coin-ritual-toss-button')));
    expect(requests, 2);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
