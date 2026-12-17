import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';

typedef _Curve = (Offset, Offset, Offset);
typedef _Contour = (Offset, List<_Curve>);

/// Aligned polar samples keep the top, side and bottom anchors fixed during
/// a morph and keep the glass clip aligned with the outline.
class SynastryDialShape {
  SynastryDialShape._(this._right);

  static const ticks = 120;
  static const _half = ticks ~/ 2;
  final List<double> _right;
  static final circle = SynastryDialShape._(List.filled(_half + 1, .887));
  static final _shapes = _contours.map(
    (key, value) => MapEntry(key, _sample(value)),
  );

  static SynastryDialShape forRelationship(SynastryRelationship? choice) =>
      _shapes[choice] ?? circle;

  // Each outline is symmetric across the vertical axis, with a single
  // intersection along each ray. Sample each shape once, never during paint.
  static SynastryDialShape _sample(_Contour contour) {
    final (tip, curves) = contour;
    const scale = 1024.0;
    final half = Path()..moveTo(0, (tip.dy - .5) * scale);
    for (final (a, b, end) in curves) {
      half.cubicTo(
        a.dx * scale,
        (a.dy - .5) * scale,
        b.dx * scale,
        (b.dy - .5) * scale,
        end.dx * scale,
        (end.dy - .5) * scale,
      );
    }
    // Close beyond the axis so north and south are interior rays.
    half.lineTo(-scale, scale);
    half.lineTo(-scale, -scale);
    half.close();
    return SynastryDialShape._(
      List.generate(_half + 1, (i) {
        final ray = Offset.fromDirection(math.pi * i / _half - math.pi / 2);
        var lo = 0.0, hi = scale * .7;
        for (var n = 0; n < 13; n++) {
          final mid = (lo + hi) / 2;
          if (half.contains(ray * mid)) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        return 1.94 * lo / scale;
      }),
    );
  }

  double radiusAt(int tick) {
    final i = tick % ticks;
    return _right[i > _half ? ticks - i : i];
  }

  static final _directions = List.generate(
    ticks,
    (i) => Offset.fromDirection(math.pi * i / _half - math.pi / 2),
  );

  Path outline(Offset center, double radius) {
    Offset point(int i) {
      final tick = i % ticks;
      return center + _directions[tick] * (radiusAt(tick) * radius);
    }

    // Join adjacent midpoints to smooth the rounded corners. Keep the
    // symmetry-axis endpoints exact so the notch and tip of the heart stay crisp.
    final north = point(0);
    final path = Path()..moveTo(north.dx, north.dy);
    for (var i = 1; i < ticks; i++) {
      final vertex = point(i);
      final end = i == _half ? vertex : (vertex + point(i + 1)) / 2;
      path.quadraticBezierTo(vertex.dx, vertex.dy, end.dx, end.dy);
    }
    return path..close();
  }

  static const _contours = <SynastryRelationship, _Contour>{
    SynastryRelationship.romance: (
      Offset(0, .093),
      [
        (Offset(.075, .007), Offset(.200, -.015), Offset(.298, .034)),
        (Offset(.429, .078), Offset(.5, .187), Offset(.495, .333)),
        (Offset(.500, .532), Offset(.355, .695), Offset(.208, .820)),
        (Offset(.105, .910), Offset(.017, .973), Offset(0, .981)),
      ],
    ),
    SynastryRelationship.family: (
      Offset(0, .023),
      [
        (Offset(.032, .023), Offset(.055, .040), Offset(.093, .071)),
        (Offset(.178, .139), Offset(.323, .253), Offset(.424, .346)),
        (Offset(.484, .405), Offset(.483, .429), Offset(.483, .516)),
        (Offset(.483, .626), Offset(.477, .772), Offset(.465, .836)),
        (Offset(.449, .945), Offset(.377, .973), Offset(.278, .973)),
        (Offset(.190, .973), Offset(.090, .973), Offset(0, .973)),
      ],
    ),
    SynastryRelationship.friendship: (
      Offset(0, .018),
      [
        (Offset(.154, .018), Offset(.251, .092), Offset(.290, .217)),
        (Offset(.301, .252), Offset(.323, .263), Offset(.365, .281)),
        (Offset(.449, .317), Offset(.492, .398), Offset(.492, .500)),
        (Offset(.492, .602), Offset(.449, .683), Offset(.365, .719)),
        (Offset(.323, .737), Offset(.301, .748), Offset(.290, .783)),
        (Offset(.251, .908), Offset(.154, .982), Offset(0, .982)),
      ],
    ),
    SynastryRelationship.collaboration: (
      Offset(0, .025),
      [
        (Offset(.088, .025), Offset(.158, .025), Offset(.209, .025)),
        (Offset(.251, .025), Offset(.278, .039), Offset(.299, .078)),
        (Offset(.362, .192), Offset(.413, .317), Offset(.480, .449)),
        (Offset(.498, .487), Offset(.498, .513), Offset(.480, .551)),
        (Offset(.413, .683), Offset(.362, .808), Offset(.299, .922)),
        (Offset(.278, .961), Offset(.251, .975), Offset(.209, .975)),
        (Offset(.158, .975), Offset(.088, .975), Offset(0, .975)),
      ],
    ),
  };
}

class SynastryDialTween extends Tween<SynastryDialShape> {
  SynastryDialTween(SynastryDialShape target) : super(end: target);

  @override
  SynastryDialShape lerp(double t) {
    final a = begin!._right, b = end!._right;
    return SynastryDialShape._(
      List.generate(a.length, (i) => a[i] + (b[i] - a[i]) * t),
    );
  }
}
