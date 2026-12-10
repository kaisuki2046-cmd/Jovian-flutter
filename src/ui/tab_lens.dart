import 'dart:math' as math;
import 'dart:ui';

class TabLensPose {
  const TabLensPose(this.x, {this.press = 0, this.travel = 0});

  final double x;
  final double press;
  final double travel;

  static TabLensPose lerp(TabLensPose from, TabLensPose to, double t) =>
      TabLensPose(
        lerpDouble(from.x, to.x, t)!,
        press: lerpDouble(from.press, to.press, t)!,
        travel: lerpDouble(from.travel, to.travel, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is TabLensPose &&
      x == other.x &&
      press == other.press &&
      travel == other.travel;

  @override
  int get hashCode => Object.hash(x, press, travel);
}

class TabLensOutline {
  TabLensOutline._(this.bounds, this.points);

  final Rect bounds;
  final List<Offset> points;
  late final Path _surface = Path()..addPolygon(points, true);
  late final List<Offset> _edgeNormals = _buildEdgeNormals();

  // The configurable dock draws inner rims while refraction uses the outer surface.
  Path path({double inset = 0}) {
    if (inset == 0) return _surface;
    final scaleX = 1 - 2 * inset / bounds.width;
    final scaleY = 1 - 2 * inset / bounds.height;
    final center = bounds.size.center(Offset.zero);
    return Path()..addPolygon([
      for (final point in points)
        center +
            Offset(
              (point.dx - center.dx) * scaleX,
              (point.dy - center.dy) * scaleY,
            ),
    ], true);
  }

  List<Offset> _buildEdgeNormals() {
    final center = bounds.size.center(Offset.zero);
    final normals = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final start = points[i] - center;
      final edge = points[(i + 1) % points.length] - points[i];
      final normal = Offset(edge.dy, -edge.dx);
      final support = normal.dx * start.dx + normal.dy * start.dy;
      if (support > 0) normals.add(normal / support);
    }
    return normals;
  }

  Offset refract(Offset point, double lift) {
    if (lift == 0 || !bounds.contains(point)) return point;
    final relative = point - bounds.center;
    // Each supporting edge reaches 1 at the surface. This keeps the
    // displacement aligned with the moving capsule, including its flat sides.
    var radius = 0.0;
    for (final normal in _edgeNormals) {
      radius = math.max(
        radius,
        relative.dx * normal.dx + relative.dy * normal.dy,
      );
    }
    if (radius >= 1) return point;

    final squared = radius * radius;
    final core = 1 - squared;
    final edge = squared * squared * (1 - radius);
    return point + relative * (lift * (.38 * core * core - 1.85 * edge));
  }
}

TabLensOutline tabLensOutline({
  required TabLensPose pose,
  required Size tray,
  required Size resting,
}) {
  const clearance = 2.0;
  final radius = resting.shortestSide / 2;
  final horizontal = resting.width / 2 - radius;
  final vertical = resting.height / 2 - radius;
  final rim = <Offset>[
    for (var quadrant = 0; quadrant < 4; quadrant++)
      for (var step = 0; step <= 10; step++)
        Offset(
          math.cos((quadrant * 10 + step) * math.pi / 20) * radius +
              (quadrant == 0 || quadrant == 3 ? horizontal : -horizontal),
          math.sin((quadrant * 10 + step) * math.pi / 20) * radius +
              (quadrant < 2 ? vertical : -vertical),
        ),
  ];
  final speed = pose.travel.clamp(-1.0, 1.0);
  final stretch = 1 + lerpDouble(.32, .14, pose.press)! * speed.abs();
  final rx = resting.width * stretch / 2;
  final ry = resting.height / stretch / 2;
  final deformed = rim.map((point) {
    final nx = point.dx * 2 / resting.width;
    final ny = point.dy * 2 / resting.height;
    return Offset(
      rx * (nx - .17 * speed * (1 - nx * nx) - .09 * speed * ny),
      ry * ny * (1 + .19 * speed * nx),
    );
  }).toList();
  final correction = math.sqrt(_area(rim) / _area(deformed));
  final pressWidth = 1 + .24 * pose.press;
  final points = deformed
      .map(
        (point) =>
            Offset(point.dx * correction * pressWidth, point.dy * correction),
      )
      .toList();
  final minX = points.map((point) => point.dx).reduce(math.min);
  final maxX = points.map((point) => point.dx).reduce(math.max);
  final minY = points.map((point) => point.dy).reduce(math.min);
  final maxY = points.map((point) => point.dy).reduce(math.max);
  final width = math.min(maxX - minX, tray.width - 2 * clearance);
  final lift = math.min(20.0, resting.height * .49);
  final height = math.min(
    lerpDouble(maxY - minY, resting.height + lift, pose.press)!,
    tray.height - 2 * clearance,
  );
  final left = (pose.x - width / 2).clamp(
    clearance,
    tray.width - clearance - width,
  );
  return TabLensOutline._(
    Rect.fromLTWH(left, (tray.height - height) / 2, width, height),
    [
      for (final point in points)
        Offset(
          (point.dx - minX) * width / (maxX - minX),
          (point.dy - minY) * height / (maxY - minY),
        ),
    ],
  );
}

double _area(List<Offset> points) {
  var twiceArea = 0.0;
  for (var i = 0; i < points.length; i++) {
    final a = points[i];
    final b = points[(i + 1) % points.length];
    twiceArea += a.dx * b.dy - a.dy * b.dx;
  }
  return twiceArea.abs() / 2;
}
