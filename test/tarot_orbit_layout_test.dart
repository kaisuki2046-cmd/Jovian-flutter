import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/tarot_fan_v2_layout.dart';

void main() {
  test(
    'the two neighbours close a vacancy along the shortest arc, even at twelve',
    () {
      final layout = TarotFanV2Layout.fit(const Size.square(390), capacity: 78);
      for (final index in [0, 23, 47, 48, 61, 77]) {
        final outer = index < 48;
        final ring = List.generate(
          outer ? 48 : 30,
          (i) => i + (outer ? 0 : 48),
        );
        final at = ring.indexOf(index);
        final left = ring[(at - 1) % ring.length];
        final right = ring[(at + 1) % ring.length];
        final initial = {
          for (final slot in ring) slot: layout.pose(slot).angle,
        };
        final step = math.pi * 2 / ring.length;
        var previousGap = step * 2;
        for (final t in [0.0, .1, .25, .5, .75, .9, 1.0]) {
          FanCardPose pose(int slot) =>
              layout.pose(slot, held: {index}, from: initial, progress: t);
          final gap = (pose(right).angle - pose(left).angle) % (2 * math.pi);
          expect(gap, lessThanOrEqualTo(previousGap + 1e-8));
          expect(gap, greaterThanOrEqualTo(step));
          previousGap = gap;
          for (final slot in ring.where((i) => i != index)) {
            final drift =
                (pose(slot).angle - initial[slot]! + math.pi) % (2 * math.pi) -
                math.pi;
            expect(drift.abs(), lessThanOrEqualTo(step * .5 * t + 1e-8));
            if (t > 0 && slot == left) expect(drift, greaterThan(0));
            if (t > 0 && slot == right) expect(drift, lessThan(0));
          }
        }
        expect(previousGap, closeTo(2 * math.pi / (ring.length - 1), 1e-8));
      }
    },
  );

  test('78 separate cards meet at both seams with every face reachable', () {
    for (final size in const [
      Size(248, 400),
      Size(320, 320),
      Size(390, 470),
      Size(430, 490),
      Size(685, 210),
    ]) {
      final layout = TarotFanV2Layout.fit(size, capacity: 78);
      expect(layout.outerCount, 48);
      expect(layout.innerCount, 30);
      expect(layout.outerCount + layout.innerCount, layout.capacity);
      final d = layout.diameter;
      expect(layout.width, closeTo(.086 * d, .01));
      expect(layout.height, closeTo(.139 * d, .01));
      expect(layout.outerRadius, closeTo(.411 * d, .01));
      expect(layout.innerRadius, closeTo(.247 * d, .01));
      expect(layout.hit(layout.center), isNull);
      for (int bearing = 0; bearing < 16; bearing++) {
        final point =
            layout.center +
            Offset.fromDirection(bearing * math.pi / 8, d * .15);
        expect(layout.hit(point), isNull);
        expect(layout.hit(point, held: const {0, 48, 77}), isNull);
      }
      for (var phase = 0; phase < 24; phase++) {
        final outer = phase * math.pi / 12;
        final inner = -phase * math.pi / 9;
        final held = switch (phase % 6) {
          1 => const {0},
          2 => const {48, 77},
          3 => const {0, 47, 48},
          4 => const {12, 13, 14},
          5 => const {37, 68, 77},
          _ => const <int>{},
        };
        final cards = {
          for (int slot = 0; slot < 78; slot++)
            if (!held.contains(slot))
              slot: layout.pose(
                slot,
                outerAngle: outer,
                innerAngle: inner,
                held: held,
              ),
        };
        final outside = cards.keys.where((i) => i < 48).toList();
        final inside = cards.keys.where((i) => i >= 48).toList();
        expect(cards.length, 78 - held.length);
        for (final ring in [outside, inside]) {
          final step = math.pi * 2 / ring.length;
          final radius = ring == outside
              ? layout.outerRadius
              : layout.innerRadius;
          if (held.isEmpty) {
            expect(
              1 - step * radius / layout.width,
              closeTo(ring == outside ? .375 : .40, .005),
            );
          }
          for (final (index, slot) in ring.indexed) {
            final reason = '$size, slot $slot, phase $phase, held $held';
            final card = cards[slot]!;
            final nextSlot = ring[(index + 1) % ring.length];
            final next = cards[nextSlot]!;
            final tangent = Offset.fromDirection(card.angle);
            final radial = Offset(tangent.dy, -tangent.dx);
            expect(card.width, closeTo(layout.width, .001), reason: reason);
            expect(
              (next.angle - card.angle) % (2 * math.pi),
              closeTo(step, .0001),
              reason: reason,
            );
            expect(
              (card.center - layout.center).distance,
              closeTo(radius, .001),
              reason: reason,
            );
            expect(
              TarotFanV2Layout.overlap(card, next),
              isTrue,
              reason: reason,
            );
            final bounds = TarotFanV2Layout.bounds(card);
            expect(
              bounds.intersect(Offset.zero & size),
              bounds,
              reason: reason,
            );
            expect(
              (card.center - layout.center).distance - layout.height * .5,
              greaterThan(.17 * d),
              reason: reason,
            );
            if (ring == outside) {
              expect(
                inside.any((id) => TarotFanV2Layout.overlap(card, cards[id]!)),
                isFalse,
                reason: reason,
              );
            }
            final visible = layout.exposedPoint(
              slot,
              outerAngle: outer,
              innerAngle: inner,
              held: held,
            );
            // At this point the next card overlaps the first. The tap
            // must land on the top card, even for the last-to-first join.
            final covered = card.center + tangent * (.027 * d);
            expect(
              _paintedOnTop(covered, ring, index, cards, layout.height),
              nextSlot,
              reason: reason,
            );
            expect(
              layout.hit(
                covered,
                outerAngle: outer,
                innerAngle: inner,
                held: held,
              ),
              nextSlot,
              reason: reason,
            );
            for (final dx in [-.009, 0.0, .009]) {
              for (final dy in [-.024, 0.0, .024]) {
                final at = visible + tangent * (dx * d) + radial * (dy * d);
                final message = '$reason offset $dx,$dy';
                expect(
                  _paintedOnTop(at, ring, index, cards, layout.height),
                  slot,
                  reason: message,
                );
                expect(
                  layout.hit(
                    at,
                    outerAngle: outer,
                    innerAngle: inner,
                    held: held,
                  ),
                  slot,
                  reason: message,
                );
              }
            }
          }
        }
      }
    }
  });
}

// Reconstruct the circular painter order from the opposite half of the
// ring. Walking it backwards finds the topmost physical card at this point.
int? _paintedOnTop(
  Offset point,
  List<int> order,
  int index,
  Map<int, FanCardPose> poses,
  double height,
) {
  for (var i = 0; i < order.length; i++) {
    final slot = order[(index + order.length ~/ 2 - i) % order.length];
    final card = poses[slot]!;
    final v = point - card.center;
    if (v.distanceSquared > card.width * card.width + height * height) continue;
    final c = math.cos(card.angle), s = math.sin(card.angle);
    final x = v.dx * c + v.dy * s;
    final y = v.dy * c - v.dx * s;
    if (x.abs() > card.width / 2 || y.abs() > height / 2) continue;
    return slot;
  }
  return null;
}
