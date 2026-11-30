import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'tab_lens.dart';

void main() {
  test('pressed lens enlarges its center and bends strokes near its edge', () {
    final lens = tabLensOutline(
      pose: const TabLensPose(110, press: 1),
      tray: const Size(220, 66),
      resting: const Size(72, 52),
    );
    final center = lens.bounds.center;
    final radius = lens.bounds.width / 2;
    final core = center.translate(radius * .2, 0);
    final innerEdge = center.translate(radius * .86, 0);
    final boundary = center.translate(-radius, 0);
    final outside = center.translate(-radius - 1, 0);

    expect(lens.refract(core, 1).dx - core.dx, greaterThan(2));
    expect(lens.refract(innerEdge, 1).dx - innerEdge.dx, lessThan(-2));
    expect(lens.refract(boundary, 1).dx, closeTo(boundary.dx, .001));
    expect(lens.refract(outside, 1), outside);
    expect(lens.refract(core, 0), core);
    final half = lens.refract(core, .5);
    expect(half.dx, closeTo((core.dx + lens.refract(core, 1).dx) / 2, .001));
    expect(half.dy, core.dy);
  });
}
