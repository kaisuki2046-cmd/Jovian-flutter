part of 'guide_weather_painter.dart';

extension _Cloudscape on GuideWeatherPainter {
  static final _cloud = Path()
    ..moveTo(-1, 0)
    ..cubicTo(-.97, -.14, -.86, -.17, -.76, -.16)
    ..cubicTo(-.78, -.34, -.58, -.50, -.40, -.41)
    ..cubicTo(-.20, -.86, .29, -.75, .35, -.41)
    ..cubicTo(.51, -.56, .77, -.37, .73, -.19)
    ..cubicTo(.82, -.23, .98, -.16, 1, 0)
    ..cubicTo(.91, .19, -.96, .24, -1, 0)
    ..close();

  void _cloudscape(Canvas c, Size s, double t) {
    if (sky == GuideSky.sun || sky == GuideSky.moon) {
      _sunnyClouds(c, s, t);
      return;
    }
    final thunder = sky == GuideSky.storm;
    final wet = sky == GuideSky.rain || thunder;
    final gray = sky == GuideSky.overcast;
    final snow = sky == GuideSky.snow;
    final base = math.min(s.width, s.height * .73);
    final tint = _cloudTint;
    final depth = _dim
        ? .26
        : period == GuidePeriod.day
        ? 1.0
        : .72;
    void cloud(
      double x,
      double y,
      double radius,
      double scale,
      double alpha, {
      bool ceiling = false,
    }) {
      c.save();
      c.translate(x, y);
      c.scale(radius, radius * scale * (ceiling ? -1 : 1));
      final color = ceiling
          ? (_dim
                ? const Color(0xff010e27)
                : thunder
                ? const Color(0xff22284c)
                : gray
                ? const Color(0xff465872)
                : const Color(0xff5f7a9f))
          : tint;
      final a = alpha * (ceiling ? 1 : depth);
      c.drawPath(
        _cloud,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, -.7),
            const Offset(0, .14),
            [
              color.withValues(alpha: a),
              color.withValues(alpha: a * .49),
              color.withValues(alpha: 0),
            ],
            const [0, .53, 1],
          ),
      );
      c.restore();
    }

    // The faster low clouds pass in front of a slowly drifting far layer.
    const rows = [.13, .21, .46, .38, .56, .65, .49, .32, .59];
    for (var i = 0; i < rows.length; i++) {
      final p = GuideWeatherPainter._samples[i];
      final r = base * (.24 + .33 * p.x);
      final speed =
          (thunder
              ? 25
              : gray
              ? 16
              : wet
              ? 10
              : snow
              ? 5
              : 11) *
          (.62 + p.z);
      final dx = (p.y * (s.width + 2 * r) + t * speed) % (s.width + 2 * r) - r;
      cloud(
        dx,
        s.height * rows[i],
        r,
        (gray ? .39 : .59) * (.6 + p.z),
        wet || gray
            ? .18
            : snow
            ? .28
            : .49,
      );
    }
    for (final side in [0, 1]) {
      final x = s.width * side;
      final sway = .072 * base * math.sin(.25 * t + side * 3);
      if (wet || gray) {
        cloud(
          x + sway,
          -.035 * s.height,
          base * .89,
          side == 0 ? .61 : .49,
          thunder ? .77 : .55,
          ceiling: true,
        );
        cloud(x - sway, .06 * s.height, base * .65, .52, .21, ceiling: true);
      } else {
        cloud(
          x + sway,
          s.height * (side == 0 ? .18 : .26),
          base * .44,
          .65,
          .59,
        );
      }
      cloud(x + sway, s.height * .72, base * .62, .72, wet || gray ? .23 : .65);
      cloud(x - sway, s.height * .87, base * .85, .66, wet || gray ? .32 : .84);
    }
  }

  static final _gust = Path()
    ..moveTo(0, 8)
    ..cubicTo(58, 12, 77, -16, 156, -4)
    ..cubicTo(215, 5, 210, -38, 187, -31)
    ..cubicTo(175, -27, 183, -15, 193, -20);
  static final _trail = Path()
    ..moveTo(48, 12)
    ..cubicTo(130, -11, 161, 25, 222, -6);
  static final _leaf = Path()
    ..moveTo(-9, 0)
    ..quadraticBezierTo(-2, -10, 10, 0)
    ..quadraticBezierTo(3, 9, -9, 0)
    ..close();

  void _breeze(Canvas c, Size s, double t) {
    final u = math.min(s.width, s.height) / 390;
    final time = t * (windy ? 1.35 : 1);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(230, 0),
        const [Color(0x00ffffff), Color(0xaaffffff), Color(0x77ffffff)],
        const [0, .66, 1],
      );
    const rows = [.12, .39, .48, .61, .78];
    for (var i = 0; i < rows.length; i++) {
      final p = GuideWeatherPainter._samples[i];
      final progress = (.34 + i * .37 + time * (.082 + p.z * .046)) % 1;
      final x = (s.width + 300 * u) * progress - 245 * u;
      final y = s.height * rows[i] + u * 11 * math.sin(time + i);
      c.save();
      c.translate(x, y);
      c.scale(u, u);
      c.rotate(-.07 + .09 * math.sin(i + time * .69));
      c.drawPath(_gust, ink..strokeWidth = 1.5);
      c.drawPath(_trail, ink..strokeWidth = .8);
      if (i == 1 || i == 2 || i == 4) {
        c.translate(219, -17 + 13 * math.sin(2 * time + i));
        c.rotate(.7 * math.sin(2 * time + i) + .4);
        c.scale(.76 + p.x * .55, math.cos(time * 2.5 + i));
        c.drawPath(
          _leaf,
          Paint()
            ..color = i.isEven
                ? const Color(0xac769c94)
                : const Color(0xb5ccdaa9),
        );
        c.drawLine(
          const Offset(-8, 0),
          const Offset(6, 0),
          Paint()..color = const Color(0x99ffffff),
        );
      }
      c.restore();
    }
  }
}
