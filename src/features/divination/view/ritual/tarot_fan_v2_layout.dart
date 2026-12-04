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
  const TarotFanV2Layout._({
    required this.center,
    required this.radius,
    required this.start,
    required this.sweep,
    required this.width,
    required this.capacity,
    required this.scale,
    required this.safe,
  });

  factory TarotFanV2Layout.fit(
    Size size, {
    required int capacity,
    required double screenHeight,
    required double topInset,
    required double bottomInset,
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    final w = size.width;
    final h = size.height;
    final left = padding.left + w * .10;
    final top = math.min(h * .65, math.max(topInset, screenHeight * .06));
    final safe = Rect.fromLTRB(
      left,
      top,
      math.max(left + 1, w - padding.right - w * .04),
      math.max(
        top + 1,
        h - math.max(bottomInset, padding.bottom + screenHeight * .05),
      ),
    );
    final a = Offset(w * .27, h - bottomInset - screenHeight * .085);
    final b = Offset(
      w * .85,
      screenHeight * .11 + math.max(0.0, 96 - (screenHeight - h)),
    );
    final chord = b - a;
    final length = math.max(1.0, chord.distance);
    final convex = Offset(chord.dy, -chord.dx) / length;

    final inspection = [
      for (var count = math.max(1, capacity - 3); count <= capacity; count++)
        for (var twiceFocus = 0; twiceFocus <= (count - 1) * 2; twiceFocus++)
          (
            count: count,
            focus: twiceFocus / 2,
            units: _positions(count, twiceFocus / 2, 1),
          ),
    ];

    TarotFanV2Layout candidate(double sagRatio, double widthRatio) {
      final sag = length * sagRatio;
      final radius = length * length / (8 * sag) + sag / 2;
      final rawCenter = (a + b) / 2 - convex * (radius - sag);
      final arc = TarotFanV2Layout._(
        center: rawCenter,
        radius: radius,
        start: (a - rawCenter).direction,
        sweep: 4 * math.atan(2 * sagRatio),
        width: w * widthRatio,
        capacity: capacity,
        scale: 1,
        safe: safe,
      );
      final bounds = arc._motionEnvelope(inspection).inflate(.8);
      final k = math.min(
        1.0,
        math.min(safe.width / bounds.width, safe.height / bounds.height),
      );
      final naturalShift = rawCenter * (1 - k);
      final shift = Offset(
        naturalShift.dx.clamp(
          safe.left - bounds.left * k,
          math.max(safe.left - bounds.left * k, safe.right - bounds.right * k),
        ),
        naturalShift.dy.clamp(
          safe.top - bounds.top * k,
          math.max(safe.top - bounds.top * k, safe.bottom - bounds.bottom * k),
        ),
      );
      return TarotFanV2Layout._(
        center: rawCenter * k + shift,
        radius: radius * k,
        start: arc.start,
        sweep: arc.sweep,
        width: arc.width * k,
        capacity: capacity,
        scale: k,
        safe: safe,
      );
    }

    var best = candidate(.16, .21);
    if (best.pitch >= 8) return best;
    for (final ratio in [.21, .20, .19, .18, .17, .16, .15, .14]) {
      for (final sag in [.16, .175, .19, .205, .22, .235, .25, .26]) {
        // Fitting only reduces the radius, so this arc cannot beat the best.
        final unscaledPitch =
            length *
            (1 / (8 * sag) + sag / 2) *
            4 *
            math.atan(2 * sag) /
            math.max(1, capacity - 1);
        if (unscaledPitch <= best.pitch) continue;
        final option = candidate(sag, ratio);
        if (option.pitch >= 8) return option;
        if (option.pitch > best.pitch) best = option;
      }
    }
    return best;
  }

  final Offset center;
  final double radius, start, sweep, width, scale;
  final int capacity;
  final Rect safe;
  double get height => width / tarotAspectRatio;
  double get arcLength => radius * sweep;
  double get pitch => arcLength / math.max(1, capacity - 1);
  Offset outward(double unit) => Offset.fromDirection(start + sweep * unit);
  Offset rim(double unit) => center + outward(unit) * radius;

  static final _gapFalloff = math.sqrt(1.55);

  static double _bell(double distance) =>
      math.exp(-distance * distance / (2 * 1.8 * 1.8));

  /// Divide the same angle among the remaining cards. Subtract an equal share
  /// of the expansion from every gap, so the outside edges keep their anchors.
  List<double> units(int count, double focus, double amount) =>
      _positions(count, focus, amount);

  static List<double> _positions(int count, double focus, double amount) {
    if (count <= 1) return List.filled(count, .5);
    final gaps = count - 1;
    if (amount == 0) return [for (var i = 0; i < count; i++) i / gaps];
    final extra = [
      for (var i = 0; i < gaps; i++)
        1.9 * amount * _bell((i + .5 - focus) * _gapFalloff),
    ];
    final share = extra.fold<double>(0, (sum, n) => sum + n) / gaps;
    final strength = share == 0 ? 1.0 : math.min(1.0, .42 / share);
    var used = 0.0;
    return [
      0,
      for (var i = 0; i < gaps - 1; i++)
        (used += 1 + (extra[i] - share) * strength) / gaps,
      1,
    ];
  }

  double _lift(int index, int count, double weight) =>
      height *
      .13 *
      weight *
      (math.min(index, count - 1 - index) / 4).clamp(.35, 1.0);

  FanCardPose pose(
    int index,
    int count,
    double unit,
    double focus,
    double amount,
  ) {
    final distance = index - focus;
    final weight = _bell(distance) * amount;
    final ray = outward(unit);
    final pose = (
      center:
          center + ray * (radius - height / 2 + _lift(index, count, weight)),
      width: width * (1 + .10 * weight),
      angle: start + sweep * unit - 1.5 * math.pi + .028 * distance * weight,
      lift: weight,
    );
    return pose;
  }

  static Rect bounds(FanCardPose pose) {
    final c = math.cos(pose.angle).abs(), s = math.sin(pose.angle).abs();
    final h = pose.width / tarotAspectRatio;
    return Rect.fromCenter(
      center: pose.center,
      width: pose.width * c + h * s,
      height: h * c + pose.width * s,
    );
  }

  Rect _motionEnvelope(
    List<({int count, double focus, List<double> units})> inspection,
  ) {
    // First include all the unlifted corner extrema on the continuous arc.
    Rect? envelope;
    for (final r in [radius, radius - height]) {
      for (final x in [-width / 2, width / 2]) {
        final length = math.sqrt(r * r + x * x);
        final first = start + math.atan2(x, r);
        final last = first + sweep;
        for (final a in [
          first,
          last,
          for (
            var n = (first / (math.pi / 2)).ceil();
            n <= (last / (math.pi / 2)).floor();
            n++
          )
            n * math.pi / 2,
        ]) {
          final point = center + Offset.fromDirection(a, length);
          final corner = Rect.fromPoints(point, point);
          envelope = envelope == null
              ? corner
              : envelope.expandToInclude(corner);
        }
      }
    }
    var box = envelope!;
    // Score the end poses and every intermediate region. Reserving a small
    // subpixel buffer covers the unsampled distance between neighboring poses.
    for (final state in inspection) {
      final n = state.count;
      final focus = state.focus;
      for (
        var i = math.max(0, focus.floor() - 7);
        i <= math.min(n - 1, focus.ceil() + 7);
        i++
      ) {
        box = box.expandToInclude(bounds(pose(i, n, state.units[i], focus, 1)));
      }
    }
    return box;
  }

  /// Use the outer-edge angle and compensate for the angular width of a card
  /// at the actual radius of the pointer.
  double? pointerUnit(Offset point) {
    final delta = point - center;
    final distance = delta.distance;
    if (distance < radius - height * 1.10 - 5 ||
        distance > radius + height * .22 + 5)
      return null;
    final edge = math.asin(
      (width / (2 * math.max(1, distance))).clamp(0.0, 1.0),
    );
    final angle = math.atan2(
      math.sin(delta.direction - start),
      math.cos(delta.direction - start),
    );
    if (angle < -edge - .01 || angle > sweep + edge + .01) return null;
    return ((angle + edge) / sweep).clamp(0.0, 1.0);
  }

  int? hit(Offset point, List<double> positions) {
    if (positions.isEmpty) return null;
    final unit = pointerUnit(point);
    if (unit == null) return null;
    var lo = 0, hi = positions.length;
    while (lo < hi) {
      final middle = (lo + hi) ~/ 2;
      if (positions[middle] <= unit) {
        lo = middle + 1;
      } else {
        hi = middle;
      }
    }
    return (lo - 1).clamp(0, positions.length - 1);
  }

  Offset exposedPoint(int index, List<double> units) {
    final r = radius - height * .22;
    if (index == units.length - 1) return center + outward(units[index]) * r;
    final angularOffset = math.asin((width / (2 * r)).clamp(0.0, 1.0));
    return center +
        Offset.fromDirection(
          start + sweep * (units[index] + units[index + 1]) / 2 - angularOffset,
          r,
        );
  }
}
