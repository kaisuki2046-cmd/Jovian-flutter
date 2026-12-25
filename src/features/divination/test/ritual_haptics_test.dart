import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../view/ritual/local_tarot.dart';
import '../view/ritual/ritual_haptics.dart';
import '../view/ritual/tarot_cut_stage.dart';

const _channel = MethodChannel('jovian/ritual_haptics');
const _light = 'HapticFeedbackType.lightImpact';

List<String> _record(WidgetTester tester) {
  final events = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, (call) async {
    events.add(call.method);
    return true;
  });
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') {
      events.add(call.arguments as String);
    }
    return null;
  });
  addTearDown(() {
    messenger.setMockMethodCallHandler(_channel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });
  return events;
}

void main() {
  testWidgets('shuffling follows motion and stops on idle, lift and pause', (
    tester,
  ) async {
    final events = _record(tester);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LocalTarotEntry())),
    );
    await tester.tap(find.byKey(const ValueKey('try-tarot')));
    await tester.pumpAndSettle();
    final deck = find.byKey(const ValueKey('tarot-shuffle'));
    final hand = await tester.startGesture(tester.getCenter(deck));
    expect(events, isEmpty);
    await hand.moveBy(const Offset(10, 12));
    await tester.pump(const Duration(milliseconds: 90));
    await hand.moveBy(const Offset(-12, 10));
    await tester.pump(const Duration(milliseconds: 90));
    expect(events, List.filled(3, _light));
    await tester.pump(const Duration(milliseconds: 180));
    expect(events, List.filled(3, _light));
    events.clear();
    await hand.moveBy(const Offset(5, 6));
    await hand.up();
    await tester.pumpAndSettle();
    expect(events, [_light]);
    final repeat = find.byKey(const ValueKey('tarot-repeat'));
    events.clear();
    await tester.tap(repeat);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(events, List.filled(8, _light));
    await tester.pumpAndSettle();
    expect(events.length, greaterThan(8));
    expect(events, everyElement(_light));
    final completed = events.length;
    await tester.pump(const Duration(milliseconds: 300));
    expect(events, hasLength(completed));
    events.clear();
    await tester.tap(repeat);
    await tester.pump();
    await tester.tap(find.byTooltip('暂停仪式'));
    await tester.pumpAndSettle();
    expect(events, [_light]);
  });

  testWidgets('drag ticks are throttled and each split vibrates once', (
    tester,
  ) async {
    final events = _record(tester);
    final key = GlobalKey<TarotCutStageState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TarotCutStage(key: key)),
      ),
    );
    await tester.pumpAndSettle();
    final pile = find.byKey(const ValueKey('tarot-cut-pile'));
    final hand = await tester.startGesture(tester.getCenter(pile));
    expect(events, isEmpty);
    const tick = 'HapticFeedbackType.selectionClick';
    await hand.moveBy(const Offset(0, 12));
    await hand.moveBy(
      const Offset(0, 12),
      timeStamp: const Duration(milliseconds: 30),
    );
    expect(events, [tick]);
    await hand.moveBy(
      const Offset(0, -12),
      timeStamp: const Duration(milliseconds: 50),
    );
    await hand.cancel();
    expect(events, [tick, tick]);
    events.clear();
    await tester.pump();
    await tester.tap(pile);
    expect(events, ['impact']);
    await tester.pumpAndSettle();
    await tester.tap(pile);
    await tester.pumpAndSettle();
    expect(events, ['impact', 'impact']);
    events.clear();
    key.currentState!.autoCut();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(events, isEmpty);
    await tester.pump(const Duration(milliseconds: 40));
    expect(events, ['impact']);
    await tester.pumpAndSettle();
    expect(events, ['impact', 'impact']);
  });

  testWidgets('shuffle pulses stop in background and stay off on resume', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final events = _record(tester);
    final shuffle = ShuffleHaptics();
    shuffle.start();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(events, List.filled(3, _light));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 1));
    expect(events, hasLength(3));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(events, hasLength(3));
  });

  testWidgets('moving faster never stacks timers or restarts the beat', (
    tester,
  ) async {
    final events = _record(tester);
    final shuffle = ShuffleHaptics();
    shuffle.stroke();
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(milliseconds: 12));
      shuffle.stroke();
    }
    expect(events, [_light]);
    await tester.pump(const Duration(milliseconds: 1));
    expect(events, [_light, _light]);
    shuffle.stop();
    await tester.pump(const Duration(seconds: 1));
    expect(events, [_light, _light]);
  });

  testWidgets('iPhone uses light shuffle pulses and distinct single impacts', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final events = _record(tester);
    final shuffle = ShuffleHaptics();
    shuffle.start();
    await tester.pump(const Duration(milliseconds: 85));
    shuffle.stop();
    ritualImpact();
    await tester.pump();
    expect(events, [_light, _light, 'HapticFeedbackType.mediumImpact']);
  });
}
