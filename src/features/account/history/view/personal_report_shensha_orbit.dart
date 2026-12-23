part of 'personal_report_page.dart';

class _ShenShaOrbit extends StatefulWidget {
  const _ShenShaOrbit();

  @override
  State<_ShenShaOrbit> createState() => _ShenShaOrbitState();
}

class _ShenShaOrbitState extends ReportMotionState<_ShenShaOrbit> {
  @override
  Duration get period => const Duration(minutes: 2);

  late final _upright = ReverseAnimation(motion);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Keep each drawing upright while its anchor moves around the empty centre.
    Widget charm(double dx, double dy, double tilt, _CharmDrawing draw) =>
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: Offset(88 + dx, 88 + dy),
            width: 56,
            height: 56,
          ),
          child: RotationTransition(
            turns: _upright,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _CharmPainter(colors, draw, tilt: tilt),
              ),
            ),
          ),
        );

    return FittedBox(
      key: const ValueKey('personal-report-shensha-orbit'),
      child: RotationTransition(
        key: const ValueKey('personal-report-shensha-charms'),
        turns: motion,
        child: SizedBox.square(
          dimension: 176,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  size: const Size.square(160),
                  painter: _CharmPainter(colors, (pen) => pen.trail()),
                ),
              ),
              charm(0, -59, .10, (pen) => pen.canopy()),
              charm(55, -19, .22, (pen) => pen.jade()),
              charm(34, 51, .29, (pen) => pen.horseshoe()),
              charm(-36, 48, -.17, (pen) => pen.book()),
              charm(-56, -21, -.2, (pen) => pen.blossom()),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _CharmDrawing = void Function(_CharmPen pen);

class _CharmPainter extends CustomPainter {
  const _CharmPainter(this.colors, this.draw, {this.tilt});

  final ColorScheme colors;
  final _CharmDrawing draw;
  final double? tilt;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (tilt case final angle?) {
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(angle);
    }
    draw(_CharmPen(canvas, colors));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CharmPainter oldDelegate) =>
      colors != oldDelegate.colors ||
      draw != oldDelegate.draw ||
      tilt != oldDelegate.tilt;
}

class _CharmPen {
  _CharmPen(this.canvas, this.colors);

  final Canvas canvas;
  final ColorScheme colors;
  static const brown = Color(0xff594037);
  static const honey = Color(0xffffcc68);
  static const paper = Color(0xfffff6d9);
  static const coral = Color(0xffec856c);
  Color get ink => colors.onSurface.withValues(alpha: .9);

  void shape(Path path, Color color, [double width = 1.9]) {
    canvas.drawPath(path, Paint()..color = color);
    _inkStroke(canvas, path, ink, width: width);
  }

  void line(Path path, [Color color = brown, double width = 1.3]) =>
      _inkStroke(canvas, path, color, width: width, echo: false);

  void dot(double x, double y, double r, Color color) =>
      canvas.drawCircle(Offset(x, y), r, Paint()..color = color);

  void canopy() {
    line(
      Path()
        ..moveTo(0, -16)
        ..lineTo(.5, 12),
      ink,
      1.9,
    );
    dot(.5, 12, 2.5, ink);
    dot(.5, 12, 1.5, honey);
    for (final side in [-1.0, 1.0]) {
      final x = side * 21;
      line(
        Path()
          ..moveTo(x, 1)
          ..lineTo(x, 9)
          ..moveTo(x, 4)
          ..quadraticBezierTo(side * 14, 12, side * 9, 4),
        ink,
      );
      dot(x, 10, 2.15, coral);
      dot(side * 9, 6, 1.9, honey);
    }
    shape(
      Path()..addOval(const Rect.fromLTWH(-2.4, -16.5, 4.8, 6)),
      honey,
      1.5,
    );
    shape(
      Path()
        ..moveTo(-23, 3)
        ..quadraticBezierTo(-18, -7, -4, -11)
        ..quadraticBezierTo(0, -14, 5, -10.6)
        ..quadraticBezierTo(19, -6, 23, 3.8)
        ..quadraticBezierTo(18, 1, 12, 5)
        ..quadraticBezierTo(6, 1.5, .3, 5.6)
        ..quadraticBezierTo(-5.8, 1, -12, 4.6)
        ..quadraticBezierTo(-18, 1, -23, 3)
        ..close(),
      const Color(0xffc8bae7),
    );
    line(
      Path()
        ..moveTo(-12, 4)
        ..quadraticBezierTo(-9, -6, -1, -11)
        ..lineTo(0, 5)
        ..moveTo(1, -11)
        ..quadraticBezierTo(10, -6, 12, 4),
      const Color(0xff72577a),
    );
    line(
      Path()
        ..moveTo(-16, -1)
        ..lineTo(-11, -5),
      paper,
      1.9,
    );
  }

  void blossom() {
    shape(
      Path()
        ..moveTo(4, 1)
        ..quadraticBezierTo(22, -6, 21, -17)
        ..quadraticBezierTo(6, -17, 4, 1)
        ..moveTo(-3, 6)
        ..quadraticBezierTo(-16, 2, -20, 12)
        ..quadraticBezierTo(-9, 17, -3, 6),
      const Color(0xff9ec6a0),
      1.5,
    );
    final petal = Path()
      ..moveTo(-4, -5)
      ..cubicTo(-10, -13, -4, -20, 0, -15)
      ..cubicTo(6, -20, 10, -12, 4, -5);
    final flower = Path();
    for (var i = 0; i < 5; i++) {
      final rot = Matrix4.rotationZ(i * math.pi * 2 / 5);
      flower.extendWithPath(petal, Offset.zero, matrix4: rot.storage);
    }
    shape(flower..close(), const Color(0xffffb6ba));
    for (var i = 0; i < 5; i++) {
      canvas.rotate(math.pi * 2 / 5);
      line(
        Path()
          ..moveTo(0, -4)
          ..lineTo(.5, -7.8),
        const Color(0xffb25357),
        1.45,
      );
    }
    dot(0, 0, 4.9, brown);
    dot(0, 0, 3.4, honey);
  }

  void book() {
    shape(
      Path()
        ..moveTo(-21, -9)
        ..lineTo(-20, 13)
        ..quadraticBezierTo(-10, 11, 0, 16)
        ..quadraticBezierTo(9, 11, 21, 13)
        ..lineTo(22, -8)
        ..lineTo(1, -4)
        ..close(),
      const Color(0xff87a8cc),
    );
    shape(
      Path()
        ..moveTo(-18, -13)
        ..quadraticBezierTo(-9, -15, 0, -9)
        ..quadraticBezierTo(8, -15, 18, -12)
        ..lineTo(17.5, 9.5)
        ..quadraticBezierTo(7, 8, 0, 13)
        ..quadraticBezierTo(-9, 8, -17.5, 9.6)
        ..close(),
      paper,
      1.7,
    );
    line(
      Path()
        ..moveTo(0, -9)
        ..lineTo(0, 12)
        ..moveTo(-13, -6)
        ..quadraticBezierTo(-8, -6, -5, -3.8)
        ..moveTo(-13, 0)
        ..quadraticBezierTo(-9, -.4, -6, 1.5)
        ..moveTo(5, 2)
        ..quadraticBezierTo(9, 0, 13, 0),
    );
    canvas.drawPath(
      Path()
        ..moveTo(7, -11)
        ..lineTo(7, -4)
        ..lineTo(10, -6.1)
        ..lineTo(12, -4.6)
        ..lineTo(12, -12)
        ..close(),
      Paint()..color = coral,
    );
  }

  void jade() {
    line(
      Path()
        ..moveTo(-2, -12)
        ..cubicTo(-10, -24, 4, -26, 1, -12)
        ..moveTo(-2, 8)
        ..lineTo(-2, 16),
      ink,
      1.6,
    );
    shape(
      Path()
        ..moveTo(-1, 12)
        ..quadraticBezierTo(3, 13, 5, 23)
        ..lineTo(-7, 23)
        ..quadraticBezierTo(-7, 17, -1, 12),
      coral,
      1.4,
    );
    line(
      Path()
        ..moveTo(-2, 17)
        ..lineTo(-3, 22)
        ..moveTo(0, 17)
        ..lineTo(1, 23),
      paper,
      1.15,
    );
    shape(
      Path()
        ..addOval(const Rect.fromLTWH(-14, -14, 28, 26))
        ..addOval(const Rect.fromLTWH(-4, -5, 8, 8))
        ..fillType = PathFillType.evenOdd,
      const Color(0xff8dd2ba),
    );
    line(
      Path()
        ..moveTo(-9, -4)
        ..quadraticBezierTo(-9, -8, -5, -9)
        ..moveTo(9, 1)
        ..lineTo(8, 3),
      paper,
      2.1,
    );
    dot(-1, 13.8, 2.8, brown);
    dot(-1, 13.8, 1.8, honey);
    dot(0, -14, 2.1, coral);
  }

  void horseshoe() {
    shape(
      Path()
        ..moveTo(-8, -13)
        ..cubicTo(-16, 15, 15, 15, 8, -13)
        ..lineTo(6, -14)
        ..lineTo(6, -18)
        ..lineTo(16, -17)
        ..cubicTo(29, 28, -28, 29, -16, -17)
        ..lineTo(-6, -18)
        ..lineTo(-6, -14)
        ..close(),
      const Color(0xfff4c475),
    );
    for (final side in [-1.0, 1.0]) {
      dot(12.8 * side, -9, 1.55, brown);
      dot(12.4 * side, -1, 1.55, brown);
      dot(9.5 * side, 6.6, 1.55, brown);
    }
    line(
      Path()
        ..moveTo(-5, 11)
        ..quadraticBezierTo(-2, 13, 4, 11.5),
      paper,
      1.95,
    );
  }

  void sparkle(double x, double y, double size) {
    final brush = colors.brightness == Brightness.light
        ? const Color(0xffaa7949)
        : honey;
    line(
      Path()
        ..moveTo(x - size, y + .5)
        ..lineTo(x + size, y - .5)
        ..moveTo(x - .4, y - size - 1)
        ..lineTo(x + .4, y + size + 1),
      brush,
      1.55,
    );
  }

  void trail() {
    final trail = ink.withValues(alpha: .36);
    line(
      Path()
        ..moveTo(26, 34)
        ..quadraticBezierTo(30, 28, 35, 25)
        ..moveTo(47, 18)
        ..lineTo(51, 16)
        ..moveTo(108, 19)
        ..quadraticBezierTo(113, 21, 115, 24)
        ..moveTo(128, 35)
        ..lineTo(131, 39)
        ..moveTo(143, 85)
        ..quadraticBezierTo(142, 95, 138, 98)
        ..moveTo(129, 109)
        ..lineTo(127, 112)
        ..moveTo(92, 143)
        ..lineTo(87, 144)
        ..moveTo(73, 144)
        ..lineTo(68, 143)
        ..moveTo(25, 111)
        ..quadraticBezierTo(20, 106, 19, 101)
        ..moveTo(16, 87)
        ..lineTo(16, 84),
      trail,
      1.45,
    );
    sparkle(41, 21, 3.5);
    sparkle(122, 29, 3.1);
    sparkle(134, 104, 3.8);
    sparkle(80, 144, 3.25);
    sparkle(17, 94, 2.8);
  }
}
