import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../src/features/divination/view/ritual/tarot_fan_v2.dart';
import '../../src/features/divination/view/ritual/tarot_fan_v2_layout.dart';

Offset completeTarotPull(
  TarotFanV2Layout layout,
  int index,
  List<double> units,
) {
  final fan = [
    for (final (i, unit) in units.indexed) layout.pose(i, unit, 0, 0),
  ];
  final normal = layout.outward(units[index]);
  for (var step = 6; step <= 32; step++) {
    for (final side in [1, -1]) {
      final delta = normal * (layout.height * step * .08 * side);
      final upright = (
        center: fan[index].center + delta,
        width: layout.width * 1.10,
        angle: 0.0,
        lift: 1.0,
      );
      if (!fan.any((card) => TarotFanV2Layout.overlap(upright, card)))
        return delta;
    }
  }
  throw StateError('No complete pull for card $index');
}

Future<void> dragTarotCard(WidgetTester tester, int slot) async {
  final fan = find.byType(TarotRitualFanV2);
  final picker = tester.widget<TarotRitualFanV2>(fan);
  final layout = picker.layout;
  final available = [
    for (var i = 0; i < layout.capacity; i++)
      if (!picker.held.contains(i)) i,
  ];
  final index = available.indexOf(slot);
  expect(index, isNonNegative);
  final units = layout.units(available.length, 0, 0);
  final point = tester.getTopLeft(fan) + layout.exposedPoint(index, units);
  final drag = await tester.startGesture(point);
  await drag.moveBy(completeTarotPull(layout, index, units));
  await drag.up();
  await tester.pump();
}

Future<void> revealRemainingTarot(
  WidgetTester tester, {
  bool english = false,
}) async {
  for (final label
      in english
          ? [
              'Reveal Present situation',
              'Reveal Key influence',
              'Reveal Direction',
            ]
          : ['翻开现状牌', '翻开关键影响牌', '翻开趋势牌']) {
    final back = find.bySemanticsLabel(label);
    if (back.evaluate().isEmpty) continue;
    await tester.ensureVisible(back);
    await tester.tap(back);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }
}

Future<void> continueTarotWithKeyboard(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}
