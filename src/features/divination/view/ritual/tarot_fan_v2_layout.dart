import 'dart:math' as math;
import 'dart:ui' show PathMetric, Tangent;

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
    required PathMetric track,
    required this.width,
    required this.capacity,
    required this.safe,
    required bool compact,
  }) : _track = track,
       _compact = compact;

  factory TarotFanV2Layout.fit(
    Size size, {
    required int capacity,
    EdgeInsets padding = EdgeInsets.zero,
    int seed = 0,
  }) {
    final left = padding.left + 4;
    final safe = Rect.fromLTRB(
      left,
      padding.top + 4,
      math.max(left + 1, size.width - padding.right - 4),
      math.max(padding.top + 5, size.height - padding.bottom - 4),
    );
    final compact = safe.width <= 340;
    final width = math.min(
      84.0,
      math.min(safe.width * (compact ? .166 : .18), safe.height * .12),
    );
    final clearance =
        Offset(width / 2, width / (2 * cardAspectRatio)).distance + 2;
    final lateralRoom = math.max(1.0, safe.width - 2 * clearance);
    final availableHeight = math.max(1.0, safe.height - 2 * clearance);
    final trackHeight = compact
        ? math.min(availableHeight, lateralRoom * 2.48)
        : availableHeight;
    final trackWidth = math.max(1.0, math.min(lateralRoom, trackHeight * .72));
    final frame = Rect.fromCenter(
      center: Offset(safe.right - clearance - trackWidth / 2, safe.center.dy),
      width: trackWidth,
      height: trackHeight,
    );
    final random = math.Random(seed);
    final upper = .17 + random.nextDouble() * .035;
    final lower = .91 + random.nextDouble() * .03;
    final waist = .39 + random.nextDouble() * .025;
    double x(double unit) => frame.left + unit * frame.width;
    double y(double unit) => frame.top + unit * frame.height;

    // In a narrow fan, open the ends and carry the curves through the waist
    // so the long card edges have room inside both turns.
    final path = compact
        ? (Path()
            ..moveTo(x(.89), y(.028))
            ..cubicTo(x(.58), y(.035), x(upper), y(.120), x(upper), y(.244))
            ..cubicTo(x(upper), y(.368), x(.32), y(.432), x(.49), y(.493))
            ..cubicTo(x(.66), y(.554), x(lower), y(.635), x(lower), y(.757))
            ..cubicTo(x(lower), y(.879), x(.45), y(.959), x(.105), y(.969)))
        : (Path()
            ..moveTo(x(.84), y(.145))
            ..cubicTo(x(.765), y(.065), x(.62), y(.017), x(.475), y(.038))
            ..cubicTo(
              x(.33),
              y(.059),
              x(upper + .01),
              y(.135),
              x(upper),
              y(.24),
            )
            ..cubicTo(
              x(upper - .01),
              y(.345),
              x(waist - .12),
              y(.414),
              x(waist),
              y(.459),
            )
            ..cubicTo(
              x(waist + .12),
              y(.504),
              x(lower - .207),
              y(.534),
              x(lower - .096),
              y(.602),
            )
            ..cubicTo(
              x(lower + .015),
              y(.670),
              x(lower + .01),
              y(.766),
              x(lower - .057),
              y(.845),
            )
            ..cubicTo(
              x(lower - .124),
              y(.924),
              x(.61),
              y(.973),
              x(.484),
              y(.961),
            )
            ..cubicTo(x(.358), y(.949), x(.215), y(.894), x(.101), y(.818)));

    return TarotFanV2Layout._(
      track: path.computeMetrics().single,
      width: width,
      capacity: capacity,
      safe: safe,
      compact: compact,
    );
  }

  final PathMetric _track;
  final double width;
  final int capacity;
  final Rect safe;
  final bool _compact;

  static const cardAspectRatio = tarotAspectRatio / 1.32;

  double get height => heightForWidth(width);

  static double heightForWidth(double width) => width / cardAspectRatio;

  Tangent _at(double unit) =>
      _track.getTangentForOffset(_track.length * unit.clamp(0.0, 1.0))!;

  Offset pointAt(double unit) => _at(unit).position;

  static Offset _normal(Offset tangent) => Offset(-tangent.dy, tangent.dx);

  Offset outward(double unit) => _normal(_at(unit).vector);

  static double _bell(double distance) =>
      math.exp(-distance * distance / (2 * 1.8 * 1.8));

  List<double> units(int count, double focus, double amount) {
    if (count <= 1) return List.filled(count, .5);
    final gaps = count - 1;
    if (amount == 0) {
      return [for (var i = 0; i <= gaps; i++) i / gaps];
    }
    final extra = [
      for (var i = 0; i < gaps; i++)
        1.9 * amount * _bell((i + .5 - focus) * 1.24),
    ];
    final share = extra.fold<double>(0, (sum, n) => sum + n) / gaps;
    final strength = share == 0 ? 1.0 : math.min(1.0, .42 / share);
    var used = 0.0;
    return [
      0,
      for (var i = 0; i < gaps - 1; i++)
        used += (1 + (extra[i] - share) * strength) / gaps,
      1,
    ];
  }

  FanCardPose pose(int index, double unit, double focus, double amount) {
    final distance = index - focus;
    final weight = _bell(distance) * amount;
    final tangent = _at(unit);
    final vector = tangent.vector;
    final heading = math.atan2(vector.dy, vector.dx);
    final continuousHeading = heading < -math.pi / 2
        ? heading + 2 * math.pi
        : heading;
    final base = _compact
        ? math.pi / 2 + (heading - math.pi / 2) * .82
        : continuousHeading;
    final angle = base + .028 * distance * weight;
    final tip = (2 * unit - 1).abs();
    final cardWidth = width * (1 - .08 * tip * tip * tip) * (1 + .10 * weight);
    var center = tangent.position + _normal(vector) * height * (.13 * weight);
    if (weight > 0) {
      final extent = _extent(cardWidth, angle);
      center = Offset(
        _keepInside(center.dx, safe.left + extent.dx, safe.right - extent.dx),
        _keepInside(center.dy, safe.top + extent.dy, safe.bottom - extent.dy),
      );
    }
    return (center: center, width: cardWidth, angle: angle, lift: weight);
  }

  static double _keepInside(double point, double start, double end) =>
      start <= end ? point.clamp(start, end) : (start + end) / 2;

  static Offset _extent(double width, double angle) {
    final c = math.cos(angle).abs(), s = math.sin(angle).abs();
    final height = heightForWidth(width);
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

  static bool overlap(FanCardPose a, FanCardPose b) {
    if (!bounds(a).overlaps(bounds(b))) return false;
    final aTangent = Offset.fromDirection(a.angle);
    final bTangent = Offset.fromDirection(b.angle);
    final aNormal = _normal(aTangent);
    final bNormal = _normal(bTangent);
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

  int? hit(
    Offset point,
    List<double> positions, {
    double focus = 0,
    double amount = 0,
  }) {
    // Match the paint order and test the rotated card rather than its bounds.
    for (var i = positions.length - 1; i >= 0; i--) {
      final card = pose(i, positions[i], focus, amount);
      final delta = point - card.center;
      final cos = math.cos(card.angle);
      final sin = math.sin(card.angle);
      if ((delta.dx * cos + delta.dy * sin).abs() <= card.width / 2 &&
          (-delta.dx * sin + delta.dy * cos).abs() <=
              heightForWidth(card.width) / 2) {
        return i;
      }
    }
    return null;
  }

  Offset exposedPoint(int index, List<double> units) {
    final card = pose(index, units[index], 0, 0);
    if (index == units.length - 1) return card.center;
    final tangent = Offset.fromDirection(card.angle);
    final delta = pointAt(units[index + 1]) - card.center;
    final pitch = delta.dx * tangent.dx + delta.dy * tangent.dy;
    final point = card.center - tangent * ((card.width - pitch) / 2);
    if (hit(point, units) == index) return point;
    final normal = _normal(tangent);
    final cardHeight = heightForWidth(card.width);
    for (final y in [0.0, -.25, .25, -.4, .4, -.49, .49]) {
      for (final x in [-.49, -.4, -.25, 0.0, .25, .4, .49]) {
        final candidate =
            card.center +
            tangent * (card.width * x) +
            normal * (cardHeight * y);
        if (hit(candidate, units) == index) return candidate;
      }
    }
    return point;
  }
}
