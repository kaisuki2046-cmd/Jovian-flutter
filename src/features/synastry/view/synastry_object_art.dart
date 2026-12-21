part of 'synastry_object_stage.dart';

void _star(Canvas canvas, Offset p, double r, Color color) {
  final path = Path()..moveTo(p.dx, p.dy - r);
  for (final (dx, dy) in const [(1, 0), (0, 1), (-1, 0), (0, -1)]) {
    path.quadraticBezierTo(p.dx, p.dy, p.dx + r * dx, p.dy + r * dy);
  }
  canvas.drawPath(path, Paint()..color = color);
}

Widget synastryKeepsake(Companion item, {double phase = .26}) =>
    CustomPaint(painter: _Keepsake(item, phase));

class _Keepsake extends CustomPainter {
  const _Keepsake(this.item, this.phase);
  final double phase;
  final Companion item;

  @override
  void paint(Canvas canvas, Size size) {
    final mouse = item == Companion.mouse;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / (mouse ? 162 : 132));
    if (mouse) canvas.translate(0, 25);
    const edge = Color(0xff442f48);
    const pearl = Color(0xfffffaf0);
    const pink = Color(0xffe7788c);
    final pen = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final fill = Paint();
    void glaze(Path shape, List<Color> colors) {
      canvas.drawPath(
        shape.shift(const Offset(2, 4)),
        Paint()
          ..color = edge.withValues(alpha: .21)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawPath(
        shape,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ).createShader(shape.getBounds()),
      );
      canvas.drawPath(shape, pen);
    }

    Path capsule(double x, double y, double w, double h, double radius) =>
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            Radius.circular(radius),
          ),
        );
    void stroke(Path p, double width, Color color) => canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    const rose = [pearl, Color(0xffffbec9), pink, Color(0xffb4597a)];
    const china = [Colors.white, pearl, Color(0xffdaceef)];
    const violet = [Color(0xff856ab6), Color(0xffdec6ff), Color(0xff9a84c2)];

    switch (item) {
      case Companion.mouse:
        final flex = 10 * math.sin(phase * 2 * math.pi - .6);
        canvas.rotate(-.19);
        final wire = Path()
          ..moveTo(0, -33)
          ..cubicTo(-3, -60, 32 + flex, -49, 27 + flex, -70)
          ..cubicTo(23 + flex, -82, 10 + flex, -73, 17 + flex, -65)
          ..cubicTo(27 + flex, -51, 48 + flex, -78, 35 + flex * .5, -92);
        stroke(wire, 3.6, edge);
        stroke(wire, 1.5, pearl);
        final shell = Path()
          ..moveTo(0, -40)
          ..cubicTo(24, -40, 30, -23, 30, 9)
          ..cubicTo(30, 33, 18, 43, 0, 43)
          ..cubicTo(-18, 43, -30, 33, -30, 9)
          ..cubicTo(-30, -23, -24, -40, 0, -40)
          ..close();
        glaze(shell, rose);
        final buttons = Path()
          ..moveTo(-29, -6)
          ..quadraticBezierTo(0, -12, 29, -6)
          ..cubicTo(28, -33, 16, -40, 0, -40)
          ..cubicTo(-16, -40, -28, -33, -29, -6)
          ..close();
        glaze(buttons, china);
        canvas.drawLine(const Offset(0, -40), const Offset(0, -10), pen);
        glaze(capsule(-4.5, -31, 9, 18, 4.5), rose);
        final tick = -25 + 6 * _beat(phase);
        stroke(
          Path()
            ..moveTo(-2, tick)
            ..lineTo(2, tick),
          1.8,
          pearl,
        );
        stroke(
          Path()
            ..moveTo(-25, 4)
            ..quadraticBezierTo(-26, 26, -15, 30),
          2.6,
          pearl,
        );
        _star(canvas, const Offset(0, 16), 9 + 6 * _beat(phase), pearl);
        _star(canvas, const Offset(9, 7), 3, pearl);

      case Companion.headphones:
        canvas.rotate(.16);
        final hoop = Path()
          ..moveTo(-38, 9)
          ..cubicTo(-44, -60, 44, -60, 38, 9);
        stroke(hoop, 13, edge);
        stroke(hoop, 10, violet[1]);
        stroke(hoop, 3, pearl);
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(side, 1);
          canvas.rotate(-.18);
          glaze(capsule(24, -1, 22, 39, 10), violet);
          glaze(capsule(16, -2, 16, 44, 8), china);
          _star(canvas, const Offset(38, 18), 6, pearl);
          canvas.restore();
        }
      case Companion.coffee:
        canvas.rotate(.12);
        final handle = Path()
          ..moveTo(23, -7)
          ..cubicTo(54, -22, 54, 19, 22, 20);
        stroke(handle, 11, edge);
        stroke(handle, 8, pearl);
        for (final dx in [-13.0, 1.0, 15.0]) {
          stroke(
            Path()
              ..moveTo(dx, -28)
              ..cubicTo(dx + 8, -37, dx - 12, -43, dx, -53),
            3.4,
            Colors.white,
          );
        }
        final cup = Path()
          ..moveTo(-37, -12)
          ..quadraticBezierTo(-37, 37, -5, 37)
          ..quadraticBezierTo(27, 37, 27, -12)
          ..close();
        glaze(cup, china);
        final rim = Rect.fromCenter(
          center: const Offset(-5, -12),
          width: 64,
          height: 20,
        );
        canvas.drawOval(rim, fill..color = const Color(0xff995450));
        canvas.drawOval(rim, pen);
        canvas.drawOval(
          rim.deflate(3),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xffebac7d),
        );
        _star(canvas, const Offset(-6, 15), 11, pink);
      case Companion.camera:
        canvas.rotate(-.14);
        glaze(capsule(-16, -36, 32, 20, 5), china);
        glaze(capsule(-42, -26, 84, 58, 10), china);
        glaze(capsule(-42, -10, 84, 31, 4), [
          const Color(0xff46859c),
          const Color(0xff93b9d6),
        ]);
        glaze(
          Path()
            ..addOval(Rect.fromCircle(center: const Offset(4, 4), radius: 22)),
          china,
        );
        canvas.drawCircle(const Offset(4, 4), 16, fill..color = edge);
        canvas.drawCircle(const Offset(6, 6), 10, fill..color = violet.first);
        _star(canvas, const Offset(1, 0), 8, pearl);
        canvas.drawCircle(const Offset(-30, -18), 4, fill..color = pink);
      case Companion.custom:
        canvas.rotate(-.1);
        glaze(capsule(-32, -18, 64, 55, 6), violet);
        for (final side in [-1.0, 1.0]) {
          final loop = Path()
            ..moveTo(0, -20)
            ..cubicTo(11 * side, -55, 51 * side, -29, 0, -20);
          stroke(loop, 8, edge);
          stroke(loop, 5, pink);
        }
        glaze(capsule(-37, -21, 74, 18, 5), china);
        glaze(capsule(-7, -22, 14, 59, 3), rose);
        _star(canvas, const Offset(20, 14), 9, pearl);
    }
  }

  @override
  bool shouldRepaint(_Keepsake old) =>
      old.item != item || (item == Companion.mouse && old.phase != phase);
}
