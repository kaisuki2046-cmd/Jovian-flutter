import 'dart:math' as math;

import 'package:flutter/widgets.dart';

typedef FanCardPose = ({
  Offset center,
  double width,
  double angle,
  double lift,
});

/// Card IDs are permanent. Each ring has a single pitch for its remaining
/// cards. The centre ornament is purely decorative.
class TarotFanV2Layout {
  const TarotFanV2Layout._(this.safe, this.capacity);
  factory TarotFanV2Layout.fit(
    Size size, {
    required int capacity,
    EdgeInsets padding = EdgeInsets.zero,
    int seed = 0,
  }) {
    assert(capacity >= 0);
    return TarotFanV2Layout._(
      Rect.fromLTWH(
        padding.left,
        padding.top,
        math.max(0, size.width - padding.horizontal),
        math.max(0, size.height - padding.vertical),
      ),
      capacity,
    );
  }

  static const _turn = math.pi * 2;
  static const cardAspectRatio = .086 / .139;

  final int capacity;
  final Rect safe;
  Offset get center => safe.center;
  double get diameter => safe.shortestSide;
  int get outerCount => (capacity * 48 / 78).round();
  int get innerStart => outerCount;
  int get innerCount => capacity - innerStart;
  bool contains(int slot) => slot >= 0 && slot < capacity;
  bool isOuter(int slot) => slot >= 0 && slot < innerStart;
  double get outerRadius => diameter * .411;
  double get innerRadius => diameter * .247;
  double get width => diameter * .086;
  double get height => heightForWidth(width);
  static double heightForWidth(double width) => width / cardAspectRatio;

  // Centre the redistribution around each vacancy, including a vacancy at
  // twelve o'clock. Each neighbour moves about half a pitch, not a full step.
  double _phase(int slot, Set<int> held) {
    final outer = isOuter(slot);
    final start = outer ? 0 : innerStart;
    final count = outer ? outerCount : innerCount;
    int rank = slot - start, remaining = count;
    double correction = 0;
    for (final removed in held) {
      if (removed < start || removed >= start + count) continue;
      if (removed < slot) rank--;
      remaining--;
      correction += ((count - 1) * .5 - (removed - start)) / count;
    }
    if (remaining <= 0) return 0;
    return (rank + correction) * _turn / remaining;
  }

  FanCardPose pose(
    int slot, {
    double outerAngle = 0,
    double innerAngle = 0,
    Set<int> held = const {},
    Map<int, double>? from,
    double progress = 1,
  }) {
    assert(contains(slot));
    final outer = isOuter(slot);
    double phase = _phase(slot, held);
    final initial = from?[slot];
    if (initial != null && progress < 1) {
      final delta = (phase - initial + math.pi) % _turn - math.pi;
      phase = initial + delta * progress;
    }
    phase += outer ? outerAngle : innerAngle;
    final angle = (phase + math.pi) % _turn - math.pi;
    final radius = outer ? outerRadius : innerRadius;
    return (
      center: center + Offset(math.sin(angle), -math.cos(angle)) * radius,
      width: width,
      angle: angle,
      lift: 0.0,
    );
  }

  Offset exposedPoint(
    int slot, {
    double outerAngle = 0,
    double innerAngle = 0,
    Set<int> held = const {},
  }) {
    final card = pose(
      slot,
      outerAngle: outerAngle,
      innerAngle: innerAngle,
      held: held,
    );
    return exposedCenter(slot, card);
  }

  Offset exposedCenter(int slot, FanCardPose card) =>
      card.center - Offset.fromDirection(card.angle, diameter * .016);

  List<int> visibleSlots({
    double outerAngle = 0,
    double innerAngle = 0,
    Set<int> held = const {},
  }) => [
    for (int slot = 0; slot < capacity; slot++)
      if (!held.contains(slot)) slot,
  ];

  int closestSlot(
    double angle, {
    required bool outer,
    required double phase,
    Set<int> held = const {},
  }) {
    final start = outer ? 0 : innerStart;
    final end = outer ? innerStart : capacity;
    double best = double.infinity;
    int slot = -1;
    for (int i = start; i < end; i++) {
      if (held.contains(i)) continue;
      final distance =
          ((_phase(i, held) + phase - angle + math.pi) % _turn - math.pi).abs();
      if (distance < best) {
        best = distance;
        slot = i;
      }
    }
    return slot;
  }

  /// Choose the clockwise-most covering card, not the nearest centre.
  /// This is the same local paint order on both sides of the ring seam.
  int? hit(
    Offset point, {
    double outerAngle = 0,
    double innerAngle = 0,
    Set<int> held = const {},
    Map<int, double>? from,
    double progress = 1,
    double Function(int slot)? displayedAngle,
  }) {
    if (capacity == 0 || diameter <= 0) return null;
    final delta = point - center;
    final distance = delta.distance;
    final outer = distance > (outerRadius + innerRadius) / 2;
    final radius = outer ? outerRadius : innerRadius;
    if ((radius - distance).abs() > height / 2 + math.min(5, diameter * .016))
      return null;
    final start = outer ? 0 : innerStart;
    final end = outer ? innerStart : capacity;
    final bearing = math.atan2(delta.dx, -delta.dy);
    int? winner;
    double best = double.negativeInfinity;
    final shape = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      Radius.circular(width * .08),
    );
    for (int slot = start; slot < end; slot++) {
      if (held.contains(slot)) continue;
      final angle =
          displayedAngle?.call(slot) ??
          pose(
            slot,
            outerAngle: outerAngle,
            innerAngle: innerAngle,
            held: held,
            from: from,
            progress: progress,
          ).angle;
      final relative = (angle - bearing + math.pi) % _turn - math.pi;
      if (relative <= best || relative.abs() > .36) continue;
      final local = Offset(
        -math.sin(relative) * distance,
        radius - math.cos(relative) * distance,
      );
      if (!shape.contains(local)) continue;
      winner = slot;
      best = relative;
    }
    return winner;
  }

  static Rect bounds(FanCardPose card) {
    final c = math.cos(card.angle).abs(), s = math.sin(card.angle).abs();
    final h = heightForWidth(card.width);
    return Rect.fromCenter(
      center: card.center,
      width: card.width * c + h * s,
      height: card.width * s + h * c,
    );
  }

  static bool overlap(FanCardPose a, FanCardPose b) {
    if (!bounds(a).overlaps(bounds(b))) return false;
    final aTangent = Offset.fromDirection(a.angle);
    final bTangent = Offset.fromDirection(b.angle);
    Offset normal(Offset v) => Offset(-v.dy, v.dx);
    final aNormal = normal(aTangent), bNormal = normal(bTangent);
    final delta = a.center - b.center;
    double dot(Offset x, Offset y) => x.dx * y.dx + x.dy * y.dy;
    for (final axis in [aTangent, aNormal, bTangent, bNormal]) {
      final span =
          dot(axis, aTangent).abs() * a.width +
          dot(axis, aNormal).abs() * heightForWidth(a.width) +
          dot(axis, bTangent).abs() * b.width +
          dot(axis, bNormal).abs() * heightForWidth(b.width);
      if (2 * dot(delta, axis).abs() >= span) return false;
    }
    return true;
  }
}
