import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../requests/guide_forecast.dart';

part 'guide_cloudscape.dart';
part 'guide_cumulus.dart';
part 'guide_sky_light.dart';
part 'guide_snowfall.dart';
part 'guide_thunderstorm.dart';

const _white = Color(0xffffffff);
const _turn = math.pi * 2;

/// A full-bleed sky. The weather picker reuses a still frame of each scene.
class GuideWeatherPainter extends CustomPainter {
  GuideWeatherPainter(
    GuideSky sky, {
    GuidePeriod? period,
    required this.dark,
    this.clock,
    this.windy = false,
    this.showGrid = false,
    this.lightningEnabled = true,
  }) : period =
           period ??
           (sky == GuideSky.moon ? GuidePeriod.night : GuidePeriod.day),
       sky = period == null ? sky : sky.at(period),
       super(repaint: clock);

  final GuidePeriod period;
  bool get _dim => dark || period == GuidePeriod.night;
  bool get usesLightInk =>
      _dim || sky.deepSky || period == GuidePeriod.afterglow;

  bool get frostComposer =>
      (sky == GuideSky.sun || sky == GuideSky.clouds) &&
      (period == GuidePeriod.sunrise ||
          period == GuidePeriod.day ||
          period == GuidePeriod.dusk);

  final GuideSky sky;
  final bool dark, windy, lightningEnabled, showGrid;
  final Animation<double>? clock;

  static final _samples = List.generate(460, (i) {
    final random = math.Random(i * 79 + 173);
    return (
      x: random.nextDouble(),
      y: random.nextDouble(),
      z: random.nextDouble(),
    );
  });

  List<Color> get _dayColors => switch (sky) {
    GuideSky.sun => const [
      Color(0xff94cef6),
      Color(0xffbde4fb),
      Color(0xffe7f3ff),
      Color(0xfff3eff9),
    ],
    GuideSky.moon => _nightColors,
    GuideSky.overcast => const [
      Color(0xff727c90),
      Color(0xff9da8ba),
      Color(0xffcbd1de),
      Color(0xffe2e4ed),
    ],
    GuideSky.clouds => const [
      Color(0xffb8cae1),
      Color(0xffdae4f0),
      Color(0xfff3edf0),
      Color(0xffdce0ee),
    ],
    GuideSky.rain => const [
      Color(0xff929fba),
      Color(0xffc7d2e3),
      Color(0xffd6e0ed),
      Color(0xffbdc9de),
    ],
    GuideSky.storm => const [
      Color(0xff35394e),
      Color(0xff5e6a84),
      Color(0xffa0adc5),
      Color(0xffcdd6e7),
    ],
    GuideSky.snow => const [
      Color(0xffadb8db),
      Color(0xffcdd2eb),
      Color(0xffe9eaf6),
      Color(0xffd6dcef),
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final h = size.height;
    final t = (clock?.value ?? 0) * 3600;
    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipRect(bounds);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          _skyColors,
          const [0, .31, .67, 1],
        ),
    );
    if (period == GuidePeriod.night) {
      _moonlight(canvas, size, t);
    } else if (period != GuidePeriod.day) {
      _horizon(canvas, size, t);
    }
    _cloudscape(canvas, size, t * (windy ? 1.6 : 1));
    if (sky == GuideSky.snow) {
      _snowfield(canvas, size);
      _fallingSnow(canvas, size, t);
    } else {
      if (sky == GuideSky.sun && period == GuidePeriod.day)
        _sunlight(canvas, size, t);
      if (sky == GuideSky.overcast) _breeze(canvas, size, t);
      if (sky == GuideSky.storm && lightningEnabled)
        _lightning(canvas, size, t);
      if (sky == GuideSky.rain || sky == GuideSky.storm) {
        _rain(canvas, size, t);
      }
    }
    if (showGrid) {
      // Compare curved samples against straight stripes on the same navy
      // backdrop in both themes. Leave the toolbar and dock on their sky.
      final end = Offset(0, h);
      Paint band(Color color) => Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          end,
          [color.withAlpha(0), color, color, color.withAlpha(0)],
          const [.07, .16, .52, .84],
        );
      canvas.drawRect(bounds, band(const Color(0xff111c2e)));
      final ink = band(const Color(0xff2b405f))..strokeWidth = 13;
      final bright = band(const Color(0xadf5faff))..strokeWidth = 3;
      for (double x = -h; x < size.width; x += 38) {
        canvas.drawLine(Offset(x, 0), Offset(x + h, h), ink);
      }
      for (double x = -h; x < size.width; x += 152) {
        canvas.drawLine(Offset(x + 10, 0), Offset(x + 10 + h, h), bright);
      }
    }
    canvas.restore();
  }

  // Broad light from beyond the top-right corner. Soft edges continue all
  // the way to the portrait so the light has no visible point of origin.
  void _sunlight(Canvas c, Size s, double t) {
    final w = s.width, h = s.height;
    final warmth = dark ? .22 : .74;
    final sway = math.sin(t * .38);
    final origin = Offset(w * .98, h * .015);
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.radial(
          origin,
          math.min(w * .84, h * .62),
          [
            const Color(0xfffffdf1).withValues(alpha: warmth),
            const Color(0xffffe6a4).withValues(alpha: warmth * .61),
            const Color(0x00fff4d4),
          ],
          const [0, .37, 1],
        ),
    );
    c.save();
    c.translate(w * .73, h * .32);
    c.rotate(.42 + .028 * sway);
    c.scale(math.min(w, h), h);
    final light = Paint();
    for (final (x, width, intensity) in const [
      (-.27, .106, .31),
      (-.045, .218, .54),
      (.168, .06, .27),
    ]) {
      c.save();
      c.translate(x, 0);
      c.scale(width, .65);
      light.shader = ui.Gradient.radial(Offset.zero, 1, [
        const Color(
          0xfffff3cb,
        ).withValues(alpha: warmth * intensity * (.92 + .08 * sway)),
        const Color(0x00fff7de),
      ]);
      c.drawCircle(Offset.zero, 1, light);
      c.restore();
    }
    c.restore();
  }

  void _rain(Canvas c, Size s, double t) {
    final unit = (math.min(s.width, s.height) / 390).clamp(.23, 1.5);
    final heavy = sky == GuideSky.storm;
    final tilt = heavy ? .22 : .14;
    final ink = Paint()..strokeCap = StrokeCap.round;
    final count = (s.width * s.height / (heavy ? 905 : 1760)).round().clamp(
      heavy ? 40 : 24,
      heavy ? _samples.length : 238,
    );
    for (var i = 0; i < count; i++) {
      final p = _samples[i];
      final depth = p.z;
      final length = (heavy ? 12 + 30 * depth : 8 + 24 * depth) * unit;
      final speed = (heavy ? 465 + 635 * depth : 318 + 498 * depth) * unit;
      final y = (p.y * (s.height + length) + t * speed) % (s.height + length);
      final x = (p.x * s.width - tilt * y) % (s.width + 6) - 3;
      final bottom = Offset(x, y);
      final top = bottom + Offset(tilt * length, -length);
      // Leave a softer, clear area behind the title and the question field.
      final side = ((x / s.width - .5).abs() * 4 - .76).clamp(0.0, 1.0);
      final field = ((y / s.height - .23).abs() * 8 - .45).clamp(0.0, 1.0);
      final fade =
          (.17 + .83 * math.max(side, field)) *
          (.4 + .6 * (y / (s.height * .13)).clamp(0.0, 1.0)) *
          (1 - .74 * ((y / s.height - .78) * 7).clamp(0.0, 1.0));
      final alpha =
          (.19 + .63 * depth) * fade * (period == GuidePeriod.night ? .62 : 1);
      final width = (heavy ? .92 + 2.05 * depth : .75 + 1.65 * depth) * unit;
      ink
        ..strokeWidth = width
        ..color = _white.withValues(alpha: alpha * (heavy ? .66 : .83));
      c.drawLine(top, bottom, ink);
      if (depth > .62) {
        c.drawOval(
          Rect.fromCenter(
            center: bottom,
            width: width * 1.66,
            height: width * 2.14,
          ),
          ink..color = _white.withValues(alpha: alpha),
        );
      }
    }
    ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit;
    for (var i = 0; i < (heavy ? 36 : 22); i++) {
      final p = _samples[i];
      final f = (p.x + t * ((heavy ? 1.04 : .7) + p.z * .45)) % 1;
      final at = Offset(s.width * p.x, s.height * (.79 + .16 * p.y));
      c.drawOval(
        Rect.fromCenter(
          center: at,
          width: unit * 54 * f,
          height: unit * 11 * f,
        ),
        ink..color = _white.withValues(alpha: .77 * (1 - f)),
      );
    }
  }

  @override
  bool shouldRepaint(GuideWeatherPainter old) =>
      sky != old.sky ||
      period != old.period ||
      showGrid != old.showGrid ||
      lightningEnabled != old.lightningEnabled ||
      windy != old.windy ||
      dark != old.dark ||
      clock != old.clock;
}
