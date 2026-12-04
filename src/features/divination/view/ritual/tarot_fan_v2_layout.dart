import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tarot_deck.dart';

typedef FanCardPose = ({
  Offset center,
  double width,
  double angle,
  double lift,
});

class TarotFanV2Layout {
  TarotFanV2Layout._({
    required this.center,
    required this.radii,
    required this.width,
    required this.capacity,
    required this.safe,
  });

  factory TarotFanV2Layout.fit(
    Size size, {
    required int capacity,
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    final centerX = size.width / 2;
    final top = math.min(size.height * .65, padding.top);
    final side = math.max(
      0.0,
      centerX - math.max(padding.left, padding.right) - 4,
    );
    final safe = Rect.fromLTRB(
      centerX - side,
      top,
      centerX + side,
      math.max(top + 1, size.height - padding.bottom),
    );
    final width = math.min(102.0, math.min(side * .41, safe.height * .34));
    final height = width / tarotAspectRatio;
    final topEdge = top + height * .22 + 2;
    final bottomEdge = safe.bottom - 5;
    final center = Offset(centerX, (topEdge + bottomEdge) / 2);
    final available = Offset(
      math.max(0.0, side - 4),
      math.max(0.0, (bottomEdge - topEdge) / 2),
    );
    var radii = Offset(
      math.max(.01, available.dx - height / 2),
      math.max(.01, available.dy - height / 2),
    );
    // Fit the rotated card corners as well as the ellipse through their centers.
    for (var pass = 0; pass < 4; pass++) {
      var reach = Offset.zero;
      for (var sample = 0; sample <= 64; sample++) {
        final theta = math.pi * sample / 128;
        final angle = _heading(radii, theta);
        final extent = _extent(width, angle);
        reach = Offset(
          math.max(reach.dx, radii.dx * math.sin(theta) + extent.dx),
          math.max(reach.dy, radii.dy * math.cos(theta) + extent.dy),
        );
      }
      radii = Offset(
        math.max(.01, radii.dx + (available.dx - reach.dx) * .9),
        math.max(.01, radii.dy + (available.dy - reach.dy) * .9),
      );
    }
    return TarotFanV2Layout._(
      center: center,
      radii: radii,
      width: width,
      capacity: capacity,
      safe: safe,
    );
  }

  final Offset center;
  final Offset radii;
  final double width;
  final int capacity;
  final Rect safe;

  double get height => width / tarotAspectRatio;
  Offset get apex => center - Offset(0, radii.dy);
  double get footerWidth =>
      (2 * radii.dx - height * 1.10 - 16).clamp(72.0, 210.0);

  static const _segments = 128;
  static const _joinTilt = 7 * math.pi / 180;
  late final _distances = _sampleHalf();
  late final _joinInset = _fitJoin();

  // Sample equal angles once and invert the accumulated distance when placing
  // cards. Pure angle steps would bunch them at the narrow ends of the ellipse.
  List<double> _sampleHalf() {
    final distances = [0.0];
    var previous = _ellipsePoint(0);
    for (var step = 1; step <= _segments; step++) {
      final point = _ellipsePoint(math.pi * step / _segments);
      distances.add(distances.last + (point - previous).distance);
      previous = point;
    }
    return distances;
  }

  double _theta(double unit) {
    final side = unit * 2 - 1;
    final distance = _distances.last * side.abs();
    var low = 0, high = _segments;
    while (high - low > 1) {
      final middle = (low + high) ~/ 2;
      if (_distances[middle] <= distance) {
        low = middle;
      } else {
        high = middle;
      }
    }
    final part =
        (distance - _distances[low]) / (_distances[high] - _distances[low]);
    return math.pi * (low + part) / _segments * side.sign;
  }

  Offset _ellipsePoint(double theta) =>
      Offset(radii.dx * math.sin(theta), -radii.dy * math.cos(theta));

  Offset pointAt(double unit) => center + _ellipsePoint(_theta(unit));

  Offset outward(double unit) => _normal(_heading(radii, _theta(unit)));

  static double _heading(Offset radii, double theta) =>
      math.atan2(radii.dy * math.sin(theta), radii.dx * math.cos(theta));

  static Offset _normal(double angle) =>
      Offset(math.sin(angle), -math.cos(angle));

  static final _gapFalloff = math.sqrt(1.55);

  static double _bell(double distance) =>
      math.exp(-distance * distance / (2 * 1.8 * 1.8));

  static double indexOffset(double distance, int count) =>
      (distance + count / 2) % count - count / 2;

  double _fitJoin() {
    final halfGap = math.min(_extent(width, _joinTilt).dx + .35, radii.dx * .8);
    var low = 0.0, high = .25;
    for (var pass = 0; pass < 14; pass++) {
      final unit = (low + high) / 2;
      if (_ellipsePoint(_theta(unit)).dx > -halfGap) {
        low = unit;
      } else {
        high = unit;
      }
    }
    return high;
  }

  double _cardAngle(double unit, double tangent) {
    // Ease from the shallow tilt at the join into the full ellipse tangent.
    final fromJoin = math.min(unit, 1 - unit) - _joinInset;
    final blend = (fromJoin * capacity / 4).clamp(0.0, 1.0);
    final joinAngle = (math.pi - _joinTilt) * tangent.sign;
    return joinAngle + (tangent - joinAngle) * blend * blend * (3 - 2 * blend);
  }

  /// Reserve a join at the bottom where the first and last cards can both be seen.
  /// Spreading the rest of the cards redistributes only the space between them.
  List<double> units(int count, double focus, double amount) {
    if (count <= 1) return List.filled(count, .5);
    final gapCount = count - 1;
    final span = 1 - _joinInset * 2;
    if (amount == 0) {
      return [for (var i = 0; i < count; i++) _joinInset + span * i / gapCount];
    }
    final extra = [
      for (var i = 0; i < gapCount; i++)
        1.9 * amount * _bell(indexOffset(i + .5 - focus, count) * _gapFalloff),
    ];
    final share = extra.fold<double>(0, (sum, n) => sum + n) / gapCount;
    final strength = share == 0 ? 1.0 : math.min(1.0, .42 / share);
    var used = _joinInset;
    return [
      _joinInset,
      for (var i = 0; i < gapCount - 1; i++)
        used += span * (1 + (extra[i] - share) * strength) / gapCount,
      1 - _joinInset,
    ];
  }

  FanCardPose pose(
    int index,
    int count,
    double unit,
    double focus,
    double amount,
  ) {
    final distance = indexOffset(index - focus, count);
    final weight = _bell(distance) * amount;
    final theta = _theta(unit);
    final heading = _heading(radii, theta);
    final angle = _cardAngle(unit, heading) + .028 * distance * weight;
    final cardWidth = width * (1 + .10 * weight);
    var center =
        this.center +
        _ellipsePoint(theta) +
        _normal(heading) * (height * .13 * weight);
    if (weight > 0) {
      final extent = _extent(cardWidth, angle);
      center = Offset(
        center.dx.clamp(safe.left + extent.dx, safe.right - extent.dx),
        center.dy.clamp(safe.top + extent.dy, safe.bottom - extent.dy),
      );
    }
    return (center: center, width: cardWidth, angle: angle, lift: weight);
  }

  static Offset _extent(double width, double angle) {
    final c = math.cos(angle).abs(), s = math.sin(angle).abs();
    final height = width / tarotAspectRatio;
    return Offset((width * c + height * s) / 2, (height * c + width * s) / 2);
  }

  static Rect bounds(FanCardPose pose) {
    final extent = _extent(pose.width, pose.angle);
    return Rect.fromCenter(
      center: pose.center,
      width: extent.dx * 2,
      height: extent.dy * 2,
    );
  }

  int cardAtLayer(int layer, int count) {
    // Keep both cards at the join above their adjacent stacks.
    if (layer == count - 1) return count - 1;
    if (layer == count - 2) return 0;
    return layer + 1;
  }

  int? hit(
    Offset point,
    List<double> positions, {
    double focus = 0,
    double amount = 0,
  }) {
    // Use the same stacking, lift, and rotation as the rendered cards.
    for (var layer = positions.length - 1; layer >= 0; layer--) {
      final i = cardAtLayer(layer, positions.length);
      final card = pose(i, positions.length, positions[i], focus, amount);
      final delta = point - card.center;
      final cos = math.cos(card.angle);
      final sin = math.sin(card.angle);
      if ((delta.dx * cos + delta.dy * sin).abs() <= card.width / 2 &&
          (-delta.dx * sin + delta.dy * cos).abs() <=
              card.width / (2 * tarotAspectRatio)) {
        return i;
      }
    }
    return null;
  }

  Offset exposedPoint(int index, List<double> units) {
    final card = pose(index, units.length, units[index], 0, 0);
    if (index == 0 || index + 1 == units.length) return card.center;
    final tangent = Offset.fromDirection(card.angle);
    final delta = pointAt(units[index + 1]) - card.center;
    final pitch = delta.dx * tangent.dx + delta.dy * tangent.dy;
    return card.center - tangent * ((card.width - pitch) / 2);
  }
}
