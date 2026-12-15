import 'package:flutter/foundation.dart' show ValueKey;
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../src/features/divination/view/ritual/tarot_fan_v2.dart';

Offset tarotCenter(WidgetTester tester) {
  final fan = find.byType(TarotRitualFanV2);
  return tester.getTopLeft(fan) +
      tester.widget<TarotRitualFanV2>(fan).layout.center;
}

Offset tarotPoint(WidgetTester tester, int slot) {
  final fan = find.byType(TarotRitualFanV2);
  final picker = tester.widget<TarotRitualFanV2>(fan);
  final state = tester.state<TarotRitualFanV2State>(fan);
  expect(slot, inInclusiveRange(0, picker.layout.capacity - 1));
  expect(picker.held, isNot(contains(slot)));
  return tester.getTopLeft(fan) + state.exposedPoint(slot);
}

Offset tarotCardCenter(WidgetTester tester, int slot) {
  final fan = find.byType(TarotRitualFanV2);
  final state = tester.state<TarotRitualFanV2State>(fan);
  return tester.getTopLeft(fan) + state.poseOf(slot).center;
}

Future<void> dragTarotCard(WidgetTester tester, int slot) async {
  final center = tarotCenter(tester);
  final point = tarotPoint(tester, slot);
  final drag = await tester.startGesture(point);
  await drag.moveBy(Offset.fromDirection((center - point).direction, 44));
  await tester.pump();
  await drag.up();
  await tester.pump();
}

Future<void> revealRemainingTarot(
  WidgetTester tester, {
  bool english = false,
}) async {
  for (int i = 0; i < 6; i++) {
    final label = find.text(english ? 'View reading' : '查看解读');
    if (label.evaluate().isNotEmpty) break;
    final button = find.byKey(const ValueKey('tarot-next'));
    if (button.evaluate().isEmpty) break;
    await tester.tap(button);
    await tester.pumpAndSettle();
  }
}

Future<void> continueTarotWithKeyboard(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

Future<void> prepareTarot(WidgetTester tester) async {
  final shuffle = find.byKey(const ValueKey('tarot-shuffle'));
  final next = find.byKey(const ValueKey('tarot-next'));
  final r = tester.getRect(shuffle);
  final center = r.topLeft + Offset(r.width * .5, r.height * .534);
  final radius = r.shortestSide * .2;
  final gesture = await tester.startGesture(center + Offset(radius, 0));
  for (int i = 1; i <= 20; i++) {
    await gesture.moveTo(
      center + Offset.fromDirection(i * math.pi / 10, radius),
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pumpAndSettle();
  await tester.tap(next);
  await tester.pumpAndSettle();
  final cut = find.byKey(const ValueKey('tarot-cut'));
  await tester.drag(cut, Offset(r.width * .12, 0));
  await tester.pumpAndSettle();
  await tester.tap(next);
  await tester.pumpAndSettle();
  if (next.evaluate().isNotEmpty) {
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
  }
  expect(find.byKey(const ValueKey('tarot-wheel')), findsOneWidget);
}

Future<Offset> wheelPoint(WidgetTester tester, int slot) async {
  final f = find.byKey(ValueKey('tarot-slot-$slot'));
  final r = tester.getRect(find.byKey(const ValueKey('tarot-wheel')));
  for (int i = 0; i < 79; i++) {
    if (f.evaluate().isNotEmpty &&
        r.deflate(12).contains(tester.getCenter(f))) {
      return tester.getCenter(f);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
  }
  throw StateError('Slot $slot never became visible');
}

Future<void> confirmTarot(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final button = find.byKey(const ValueKey('tarot-next'));
  expect(find.byKey(const ValueKey('tarot-replace')), findsOneWidget);
  await tester.tap(button);
  await tester.pumpAndSettle();
}
