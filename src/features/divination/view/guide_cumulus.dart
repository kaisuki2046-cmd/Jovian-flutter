part of 'guide_weather_painter.dart';

extension _Cumulus on GuideWeatherPainter {
  // Bake the finely broken edges once, then just slide the translucent layers
  // past each other. No per-frame blur, random noise or offscreen layers.
  static final _bank = _paintBank();

  static ui.Image _paintBank() {
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder)..scale(1.5);
    final rng = math.Random(704);
    const shade = Color(0xffd1e9fb);
    const halfLight = Color(0xfff2faff);
    const white = Color(0xfffffcef);
    final ink = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    // Each billow has a cooler shaded foot and an uneven sunlit rim.
    void puff(double x, double y, double r, {bool shadow = false}) {
      final center = Offset(x, y);
      final path = Path()
        ..addOval(Rect.fromCircle(center: center, radius: r * .95));
      for (var i = 0; i < 24; i++) {
        final angle = _turn * i / 24;
        final normal = Offset.fromDirection(angle);
        final radius = r * (.12 + .17 * rng.nextDouble());
        final edge =
            center + normal * (r * (.97 + .10 * rng.nextDouble()) - radius);
        path.addOval(Rect.fromCircle(center: edge, radius: radius));
        for (var j = 0; j < 4; j++) {
          final tip =
              edge +
              Offset.fromDirection(
                angle + rng.nextDouble() * 1.7 - .85,
                radius,
              );
          path.addOval(
            Rect.fromCircle(
              center: tip,
              radius: 1 + rng.nextDouble() * r * .063,
            ),
          );
        }
      }
      ink.shader = ui.Gradient.linear(
        center + Offset(r * .43, -r * .79),
        center + Offset(-r * .38, r * .82),
        [
          shadow ? halfLight : white,
          shadow ? shade : halfLight,
          const Color(0x82d7edfc),
          const Color(0x00d7edfc),
        ],
        const [0, .36, .76, 1],
      );
      c.drawPath(path, ink);
    }

    puff(201, 153, 99, shadow: true);
    puff(265, 104, 84);
    puff(333, 133, 43);
    puff(224, 138, 80, shadow: true);
    puff(143, 203, 62, shadow: true);
    puff(285, 205, 72);
    puff(191, 218, 67, shadow: true);
    puff(103, 250, 55);
    puff(53, 283, 38);
    puff(348, 251, 59);
    puff(403, 288, 51);
    puff(219, 270, 85, shadow: true);
    puff(288, 301, 56);
    puff(129, 303, 48, shadow: true);
    final picture = recorder.endRecording();
    try {
      return picture.toImageSync(720, 552);
    } finally {
      picture.dispose();
    }
  }

  void _sunnyClouds(Canvas c, Size s, double t) {
    final base = math.min(s.width, s.height * .61);
    final source = Rect.fromLTWH(
      0,
      0,
      _bank.width.toDouble(),
      _bank.height.toDouble(),
    );
    final ink = Paint()..filterQuality = FilterQuality.low;
    final day = period == GuidePeriod.day;
    if (!day) {
      ink.colorFilter = ui.ColorFilter.mode(_cloudTint, BlendMode.modulate);
    }
    // Repeat in pairs, so the tall crest and a lower, wider neighbour both
    // roll seamlessly through the edges even on a landscape screen.
    void layer(
      double y,
      double width,
      double height,
      double speed,
      double offset,
      double opacity,
    ) {
      final w = base * width;
      final step = w * .70;
      final shift = (base * (offset + t * speed)) % (2 * step);
      ink.color = _white.withValues(
        alpha:
            opacity *
            (_dim
                ? .21
                : day
                ? 1
                : .46),
      );
      for (var i = -3; i * step + shift - w * .5 < s.width; i++) {
        final x = i * step + shift;
        if (x + w * .5 <= 0) continue;
        final h = base * height * (i.isEven ? 1 : .76);
        final bottom =
            s.height * y + base * .013 * math.sin(t * .43 + (i.isEven ? 0 : 2));
        c.drawImageRect(
          _bank,
          source,
          Rect.fromLTWH(x - w * .5, bottom - h, w, h),
          ink,
        );
      }
    }

    // Keep the upper sky open and the warm cloud crests below the composer.
    layer(.22, 1.04, .23, .033, .04, .29);
    layer(.34, 1.20, .28, .046, .91, .27);
    layer(.70, 1.84, day ? .92 : .46, .077, .18, .97);
    layer(.78, 1.68, .78, .105, .92, .84);
    layer(.86, 1.94, .53, .12, .27, .44);
  }
}
