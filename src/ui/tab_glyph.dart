import 'package:material_ui/material_ui.dart';

enum TabGlyphShape { chart, match, oracle, message, profile }

class TabGlyph extends StatelessWidget {
  const TabGlyph(this.shape, {super.key, this.selected = false});

  final TabGlyphShape shape;
  final bool selected;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(24),
    painter: artwork(Theme.of(context).brightness),
  );

  CustomPainter artwork(
    Brightness brightness, {
    bool? filled,
    Offset Function(Offset)? refract,
  }) {
    final dark = brightness == Brightness.dark;
    final selected = filled ?? this.selected;
    final color = selected
        ? (dark ? const Color(0xff73b3ff) : const Color(0xff176ce4))
        : (dark ? const Color(0xffaeb0b7) : const Color(0xff61666c));
    return _TabGlyphPainter(shape, color, selected, refract);
  }
}

class _TabGlyphPainter extends CustomPainter {
  const _TabGlyphPainter(this.shape, this.color, this.selected, this.refract);

  final TabGlyphShape shape;
  final Color color;
  final bool selected;
  final Offset Function(Offset)? refract;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final fill = Paint()..color = color;
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final highlight = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final detail = selected ? highlight : outline;
    final mapPoint = refract;
    void draw(Path path, Paint paint) => canvas.drawPath(
      mapPoint == null ? path : _refractPath(path, mapPoint),
      paint,
    );
    void circle(Offset center, double radius, Paint paint) => draw(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      paint,
    );
    void line(Offset from, Offset to, Paint paint) => draw(
      Path()
        ..moveTo(from.dx, from.dy)
        ..lineTo(to.dx, to.dy),
      paint,
    );
    switch (shape) {
      case TabGlyphShape.chart:
        circle(
          const Offset(12, 12),
          selected ? 10 : 8.6,
          selected ? fill : outline,
        );
        draw(_spark(12, 12, selected ? 5.8 : 4.4), detail);
        if (!selected) {
          line(const Offset(12, 1.8), const Offset(12, 4.6), outline);
          line(const Offset(12, 19.4), const Offset(12, 22.2), outline);
          line(const Offset(1.8, 12), const Offset(4.6, 12), outline);
          line(const Offset(19.4, 12), const Offset(22.2, 12), outline);
        }
      case TabGlyphShape.match:
        const left = Offset(9.5, 12);
        const right = Offset(14.5, 12);
        circle(left, 6.5, selected ? fill : outline);
        circle(right, 6.5, selected ? fill : outline);
        if (selected) {
          draw(
            Path()
              ..addArc(Rect.fromCircle(center: right, radius: 6.5), 1.96, 2.36),
            highlight,
          );
        }
      case TabGlyphShape.oracle:
        final body = RRect.fromRectAndRadius(
          selected
              ? const Rect.fromLTRB(4.5, 2, 19.5, 22)
              : const Rect.fromLTRB(5.5, 2.8, 18.5, 21.2),
          Radius.circular(selected ? 2.5 : 2),
        );
        draw(Path()..addRRect(body), selected ? fill : outline);
        line(const Offset(8.5, 8.4), const Offset(15.5, 8.4), detail);
        line(const Offset(8.5, 12), Offset(selected ? 15.5 : 10.5, 12), detail);
        if (!selected)
          line(const Offset(13.5, 12), const Offset(15.5, 12), detail);
        line(
          const Offset(8.5, 15.6),
          Offset(selected ? 13.5 : 15.5, 15.6),
          detail,
        );
      case TabGlyphShape.message:
        final bubble = Path()
          ..moveTo(12, 3.4)
          ..cubicTo(16.8, 3.4, 20.6, 6.7, 20.6, 10.9)
          ..cubicTo(20.6, 15.2, 16.7, 18.4, 12, 18.4)
          ..cubicTo(10.9, 18.4, 9.8, 18.2, 8.8, 17.8)
          ..lineTo(4.5, 19.4)
          ..lineTo(5.5, 15.7)
          ..quadraticBezierTo(3.4, 13.6, 3.4, 10.9)
          ..cubicTo(3.4, 6.7, 7.3, 3.4, 12, 3.4)
          ..close();
        draw(bubble, selected ? fill : outline);
        if (selected) {
          for (final x in [8.2, 12.0, 15.8]) {
            line(Offset(x, 11), Offset(x + 0.1, 11), highlight);
          }
        } else {
          draw(_spark(12, 11, 3.6), outline);
        }
      case TabGlyphShape.profile:
        circle(
          Offset(selected ? 12 : 10.9, 8.2),
          selected ? 4.1 : 3.6,
          selected ? fill : outline,
        );
        final shoulders = Path()
          ..moveTo(3.6, 20)
          ..cubicTo(4.8, 13.3, 16.4, 10.5, 18.2, 20);
        if (selected) {
          shoulders.reset();
          shoulders.moveTo(3.5, 19.8);
          shoulders.cubicTo(3.5, 16, 7.3, 13.2, 12, 13.2);
          shoulders.cubicTo(16.7, 13.2, 20.5, 16, 20.5, 19.8);
          shoulders.quadraticBezierTo(20.5, 20.9, 19.4, 20.9);
          shoulders.lineTo(4.6, 20.9);
          shoulders.quadraticBezierTo(3.5, 20.9, 3.5, 19.8);
          shoulders.close();
        } else {
          draw(_spark(19.3, 6.2, 3), outline);
        }
        draw(shoulders, selected ? fill : outline);
    }
  }

  Path _refractPath(Path source, Offset Function(Offset) mapPoint) {
    final path = Path()..fillType = source.fillType;
    for (final contour in source.computeMetrics()) {
      // Sample even straight strokes so they can bend across the rim.
      final steps = (contour.length / .75).ceil();
      final start = mapPoint(contour.getTangentForOffset(0)!.position);
      path.moveTo(start.dx, start.dy);
      for (var step = 1; step <= steps; step++) {
        final sample = contour.getTangentForOffset(
          contour.length * step / steps,
        )!;
        final point = mapPoint(sample.position);
        path.lineTo(point.dx, point.dy);
      }
      if (contour.isClosed) path.close();
    }
    return path;
  }

  Path _spark(double x, double y, double radius) {
    final bend = radius * 0.17;
    return Path()
      ..moveTo(x, y - radius)
      ..quadraticBezierTo(x + bend, y - bend, x + radius, y)
      ..quadraticBezierTo(x + bend, y + bend, x, y + radius)
      ..quadraticBezierTo(x - bend, y + bend, x - radius, y)
      ..quadraticBezierTo(x - bend, y - bend, x, y - radius)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _TabGlyphPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.color != color ||
      oldDelegate.selected != selected ||
      oldDelegate.refract != refract;
}
