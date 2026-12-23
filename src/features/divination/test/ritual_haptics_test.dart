import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../view/ritual/local_tarot.dart';
import '../view/ritual/ritual_haptics.dart';
import '../view/ritual/tarot_cut_stage.dart';

const _channel = MethodChannel('jovian/ritual_haptics');

List<String> _record(WidgetTester tester, {Future<bool>? support}) {
  final events = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, (call) async {
    events.add(call.method);
    if (call.method == 'startShuffle' && support != null) return await support;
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
    expect(events, ['startShuffle']);
    await tester.pump(const Duration(milliseconds: 55));
    expect(events, ['startShuffle', 'stopShuffle']);
    events.clear();
    await hand.moveBy(const Offset(5, 6));
    await hand.up();
    expect(events, ['startShuffle', 'stopShuffle']);
    await tester.pumpAndSettle();
    final repeat = find.byKey(const ValueKey('tarot-repeat'));
    events.clear();
    await tester.tap(repeat);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(events, ['startShuffle']);
    await tester.pumpAndSettle();
    expect(events, ['startShuffle', 'stopShuffle']);
    events.clear();
    await tester.tap(repeat);
    await tester.pump();
    await tester.tap(find.byTooltip('暂停仪式'));
    expect(events, ['startShuffle', 'stopShuffle']);
    await tester.pumpAndSettle();
  });

  testWidgets('each split vibrates once, aiming and cancelling are silent', (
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
    await hand.moveBy(const Offset(0, 24));
    await hand.cancel();
    expect(events, isEmpty);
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

  testWidgets('unsupported continuous feedback pulses only in foreground', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final events = _record(tester, support: Future.value(false));
    final shuffle = ShuffleHaptics();
    shuffle.start();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(events, [
      'startShuffle',
      ...List.filled(3, 'HapticFeedbackType.lightImpact'),
    ]);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 1));
    expect(events.last, 'stopShuffle');
    expect(events, hasLength(5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(events, hasLength(5));
  });

  testWidgets('late fallback cannot restart a released gesture', (
    tester,
  ) async {
    final response = Completer<bool>();
    final events = _record(tester, support: response.future);
    ShuffleHaptics()
      ..start()
      ..stop();
    response.complete(false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(events, ['startShuffle', 'stopShuffle']);
  });

  testWidgets('iPhone requests continuous shuffle and single impacts', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final events = _record(tester);
    final shuffle = ShuffleHaptics();
    shuffle.start();
    await tester.pump();
    shuffle.stop();
    ritualImpact();
    await tester.pump();
    expect(events, [
      'startShuffle',
      'stopShuffle',
      'HapticFeedbackType.mediumImpact',
    ]);
  });
}
