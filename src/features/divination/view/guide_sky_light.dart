part of 'guide_weather_painter.dart';

extension _SkyLight on GuideWeatherPainter {
  List<Color> get _nightColors => switch (sky) {
    GuideSky.sun || GuideSky.moon => const [
      Color(0xff101937),
      Color(0xff283d71),
      Color(0xff697dc0),
      Color(0xff414f87),
    ],
    GuideSky.clouds => const [
      Color(0xff172344),
      Color(0xff354773),
      Color(0xff827eaa),
      Color(0xff394f74),
    ],
    GuideSky.overcast => const [
      Color(0xff172135),
      Color(0xff34425c),
      Color(0xff616e87),
      Color(0xff35435e),
    ],
    GuideSky.rain => const [
      Color(0xff102138),
      Color(0xff284762),
      Color(0xff537c96),
      Color(0xff233d60),
    ],
    GuideSky.storm => const [
      Color(0xff0d1027),
      Color(0xff292846),
      Color(0xff555583),
      Color(0xff1d2646),
    ],
    GuideSky.snow => const [
      Color(0xff1c2854),
      Color(0xff425488),
      Color(0xff8692c8),
      Color(0xff7086b7),
    ],
  };

  double get _cover => switch (sky) {
    GuideSky.sun || GuideSky.moon => 0,
    GuideSky.clouds => .17,
    GuideSky.snow => .36,
    GuideSky.rain => .46,
    GuideSky.overcast => .58,
    GuideSky.storm => .72,
  };

  List<Color> get _skyColors {
    if (period == GuidePeriod.night) return _nightColors;
    final day = _dayColors;
    final light = switch (period) {
      GuidePeriod.sunrise => const [
        Color(0xff80b8db),
        Color(0xfff8c5c0),
        Color(0xffffe5bc),
        Color(0xffb6d3ee),
      ],
      GuidePeriod.dusk => const [
        Color(0xff958fc0),
        Color(0xffffbc86),
        Color(0xffffd499),
        Color(0xffcb98a6),
      ],
      GuidePeriod.afterglow => const [
        Color(0xff272450),
        Color(0xff865c99),
        Color(0xffff898f),
        Color(0xff776ca5),
      ],
      _ => day,
    };
    final shade = dark ? (period == GuidePeriod.day ? .78 : .49) : 0.0;
    return List.generate(4, (i) {
      final base = period == GuidePeriod.day
          ? day[i]
          : Color.lerp(
              light[i],
              period == GuidePeriod.afterglow ? _nightColors[i] : day[i],
              _cover,
            )!;
      return Color.lerp(base, const Color(0xff08132b), shade)!;
    });
  }

  Color get _cloudTint => switch (period) {
    GuidePeriod.day => dark ? const Color(0xffaabbde) : _white,
    GuidePeriod.sunrise => const Color(0xfffff1df),
    GuidePeriod.dusk => const Color(0xffffd5ad),
    GuidePeriod.afterglow => const Color(0xffffa4b7),
    GuidePeriod.night => const Color(0xff9cafe5),
  };

  void _bloom(
    Canvas c,
    Offset center,
    double radius,
    Color color,
    double opacity,
  ) {
    c.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            color.withValues(alpha: opacity),
            color.withValues(alpha: opacity * .36),
            color.withAlpha(0),
          ],
          const [0, .45, 1],
        ),
    );
  }

  void _stars(Canvas c, Size s, double t, {bool early = false}) {
    final ink = Paint();
    final scale = (s.shortestSide / 390).clamp(.3, 1.25);
    for (var i = 0; i < (early ? 26 : 105); i++) {
      final p = GuideWeatherPainter._samples[i];
      final at = Offset(s.width * p.x, s.height * p.y * (early ? .36 : .81));
      final r = (.45 + 1.1 * p.z) * scale;
      final glow =
          (.58 + .29 * math.sin(t * .83 + i)) *
          (1 - p.y * .68) *
          (1 - _cover * 3);
      ink.color = _white.withValues(alpha: glow);
      c.drawCircle(at, r, ink);
      if (p.z > .93) {
        _bloom(c, at, r * 6, _white, glow * .44);
        ink.strokeWidth = r * .55;
        c.drawLine(at - Offset(0, r * 3), at + Offset(0, r * 3), ink);
        c.drawLine(at - Offset(r * 2, 0), at + Offset(r * 2, 0), ink);
      }
    }
  }

  void _moonlight(Canvas c, Size s, double t) {
    final r = math.min(s.width * .069, s.height * .043);
    final center = Offset(s.width * .823, s.height * .395);
    _bloom(c, center, r * 10, const Color(0xffa6cbff), .39 * (1 - _cover));
    if (_cover > .2) return;
    _stars(c, s, t);
    _bloom(
      c,
      center,
      r * (3.5 + .1 * math.sin(t)),
      const Color(0xffedeaff),
      .67,
    );
    c.drawCircle(
      center,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          center + Offset(r * .52, r * .22),
          r * 1.55,
          const [Color(0xffcfdbff), Color(0xfff4f1ff), Color(0xfffffbdf)],
          const [0, .67, 1],
        ),
    );
  }

  void _horizon(Canvas c, Size s, double t) {
    final morning = period == GuidePeriod.sunrise;
    final late = period == GuidePeriod.afterglow;
    final center = Offset(
      s.width * (morning ? .186 : .805),
      s.height *
          (late
              ? .54
              : morning
              ? .421
              : .456),
    );
    final r = math.min(s.width * .078, s.height * .048);
    final power = (1 - _cover) * (dark ? .65 : 1);
    final light = late
        ? const Color(0xffff926b)
        : morning
        ? const Color(0xfffff1b4)
        : const Color(0xffffab4d);
    _bloom(c, center, r * 10, light, power * .84);
    _bloom(
      c,
      center,
      r * 4.8,
      late ? const Color(0xffffc28b) : const Color(0xfffff2b1),
      power * .94,
    );
    if (!late && _cover < .3) {
      c.drawCircle(
        center,
        r,
        Paint()
          ..shader = ui.Gradient.linear(
            center - Offset(0, r),
            center + Offset(0, r),
            const [Color(0xfffffff4), Color(0xffffedb4)],
          ),
      );
    }
    if (late && _cover < .2) _stars(c, s, t, early: true);

    // Thin banks of backlit cloud skim the low sun at different speeds.
    for (var i = 0; i < 16; i++) {
      final p = GuideWeatherPainter._samples[i + 8];
      final width = s.width * (.16 + .44 * p.z);
      final x =
          (p.x * (s.width + width * 2) + t * (3 + 5 * p.z)) %
              (s.width + width * 2) -
          width;
      final y = center.dy + (.34 * p.y - .19) * s.height;
      c.save();
      c.translate(x, y);
      c.scale(width, s.height * (.009 + .032 * p.z));
      final tint = late ? const Color(0xffffad8f) : const Color(0xfffff6de);
      c.drawPath(
        _Cloudscape._cloud,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, -.69),
            const Offset(0, .17),
            [
              tint.withAlpha(0),
              tint.withValues(alpha: (late ? .58 : .42) * power),
              _cloudTint.withAlpha(0),
            ],
            const [0, .73, 1],
          ),
      );
      c.restore();
    }
  }
}
