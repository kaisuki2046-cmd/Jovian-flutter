import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';

typedef _Curve = (Offset, Offset, Offset);
typedef _Contour = (Offset, List<_Curve>);

/// Shared geometry for the glass surface and the two illuminated routes.
class SynastryRelationshipRim {
  const SynastryRelationshipRim(this.bounds, this.relationship);

  final Rect bounds;
  final SynastryRelationship? relationship;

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

  _Contour? get _contour => _contours[relationship];

  Offset _project(Offset point, double side) => Offset(
    bounds.center.dx + point.dx * bounds.width * side,
    bounds.top + point.dy * bounds.height,
  );

  Offset get top => switch (_contour) {
    (final start, _) => _project(start, 1),
    null => bounds.topCenter,
  };

  Offset get bottom => switch (_contour) {
    (_, final curves) => _project(curves.last.$3, 1),
    null => bounds.bottomCenter,
  };

  void _append(Path path, _Curve curve, double side) {
    final a = _project(curve.$1, side);
    final b = _project(curve.$2, side);
    final end = _project(curve.$3, side);
    path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
  }

  Path half(double side) {
    final contour = _contour;
    if (contour == null) {
      return Path()..arcTo(bounds, -math.pi / 2, side * math.pi, true);
    }
    final path = Path()..moveTo(top.dx, top.dy);
    for (final curve in contour.$2) {
      _append(path, curve, side);
    }
    return path;
  }

  Path outline() {
    final contour = _contour;
    if (contour == null) return Path()..addOval(bounds);
    final (start, curves) = contour;
    final path = half(1);
    for (var i = curves.length - 1; i >= 0; i--) {
      final (a, b, _) = curves[i];
      _append(path, (b, a, i == 0 ? start : curves[i - 1].$3), -1);
    }
    return path..close();
  }
}
