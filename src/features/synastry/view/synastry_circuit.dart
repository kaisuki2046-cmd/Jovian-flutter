import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';
import 'synastry_dial_shape.dart';
import 'synastry_light.dart';

/// The dial and its markers share the same orbit as the four hit targets.
const synastryOrbit = .70;
const synastrySatellite = .296;
const _restingSatellite = .28;

class SynastryCircuit extends CustomPainter {
  const SynastryCircuit(this.dark, this.shape, this.selection, this.accent);

  final SynastryRelationship? selection;
  final bool dark;
  final SynastryDialShape shape;
  final Color? accent;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final iris = synastryIris(dark);
    final silver = dark ? const Color(0xffdee4e7) : const Color(0xff7f8c93);
    final pearl = dark ? const Color(0xb3292d31) : const Color(0xc4ffffff);
    final line = iris.withValues(alpha: dark ? .52 : .39);
    final paint = Paint();
    // The clipped backdrop behind the dial stays visible through this frost.
    final glass = Offset.zero & size;
    final tint = accent ?? iris;
    late final rim = shape.outline(c, radius);
    if (accent == null) {
      canvas.drawPath(
        rim,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [
                    Color(0x38ffffff),
                    Color(0x18262b2f),
                    Color(0x28d5e2ea),
                  ]
                : const [
                    Color(0xc4ffffff),
                    Color(0x30c8d4da),
                    Color(0x75ffffff),
                    Color(0x52c8d4da),
                  ],
          ).createShader(glass),
      );
    }
    void contour(double ratio, Color color, double weight) => canvas.drawPath(
      shape.outline(c, radius * ratio),
      synastryConnectionStroke(color, weight),
    );
    canvas.save();
    canvas.clipPath(_dialSockets(size));
    if (accent == null) {
      canvas.drawPath(
        rim,
        synastryConnectionStroke(tint.withValues(alpha: .26), 1.2),
      );
      contour(.985, Colors.white.withValues(alpha: dark ? .26 : .92), 1.4);
      contour(.79, line, .95);
    }

    for (var i = 0; i < 4; i++) {
      final tick = 15 + i * 30;
      final angle = math.pi * tick / 60 - math.pi / 2;
      final v = Offset.fromDirection(angle);
      final reach = radius * shape.radiusAt(tick);
      final star = c + v * reach * .79;
      canvas.drawCircle(star, reach * .093, paint..color = pearl);
      paintSynastryStar(canvas, star, reach * .082, tint);
      if (accent != null) continue;
      canvas.drawCircle(c + v * reach, 2.0, paint..color = silver);
      for (final side in [-1, 1]) {
        canvas.drawCircle(
          c +
              Offset.fromDirection(
                angle + side * math.pi / 20,
                radius * shape.radiusAt(tick + side * 3) * .79,
              ),
          1.25,
          paint..color = iris.withValues(alpha: .73),
        );
      }
    }

    canvas.restore();

    // A pearl bezel gives each option a visible tap target, even before
    // the first selection.
    for (var i = 0; i < 4; i++) {
      // The selected disc owns its bezel while resting and during a drag.
      if (selection?.index == (i + 1) % 4) continue;
      final point =
          c + Offset.fromDirection(i * math.pi / 2, radius * synastryOrbit);
      final r = radius * _restingSatellite;
      final bounds = Rect.fromCircle(center: point, radius: r);
      canvas.drawCircle(
        point.translate(0, 3),
        r * .98,
        Paint()
          ..color = (dark ? Colors.black : iris).withValues(alpha: .16)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      // Keep the rays below the glass labels.
      if (accent != null) {
        final base = dark ? const Color(0xff262c32) : const Color(0xfff7fafc);
        canvas.drawCircle(
          point,
          r,
          paint..color = Color.lerp(base, tint, .09)!,
        );
      }
      canvas.drawCircle(
        point,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [Color(0xca3d4347), Color(0xb3272c31)]
                : const [Color(0xefffffff), Color(0xaee8edf0)],
          ).createShader(bounds),
      );
      canvas.drawCircle(point, r - .6, synastryConnectionStroke(line, 1));
      canvas.drawCircle(
        point,
        r - 3,
        synastryConnectionStroke(iris.withValues(alpha: .13), .8),
      );
    }
  }

  @override
  bool shouldRepaint(SynastryCircuit old) =>
      old.dark != dark ||
      old.shape != shape ||
      old.selection != selection ||
      old.accent != accent;
}

// The pin, rays and button border follow the same alternating strong and soft beats.
(double, double) _dialBeat(double clock, {double delay = 0}) {
  final beat = clock * 12 - delay;
  return (beat % 1, beat.floor().isEven ? 1.0 : .68);
}

double _pulse(double clock) {
  final (t, strength) = _dialBeat(clock);
  final impulse = t < .08
      ? math.pow(math.sin(t / .08 * math.pi / 2), 2).toDouble()
      : math.exp(-5.4 * (t - .08)) * (1 - t) / .92;
  return impulse * strength;
}

// Both the star and its bezel use this exact envelope, including the slow swell.
double _sparkAmplitude(double clock) {
  final swell = .5 + .5 * math.sin(12 * math.pi * clock);
  return (swell + 2 * _pulse(clock)) / 3;
}

Path _dialSockets(Size size) {
  final c = size.center(Offset.zero);
  final radius = size.shortestSide / 2;
  // Do not let the changing rim show through the four glass labels.
  final sockets = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size);
  for (var i = 0; i < 4; i++) {
    sockets.addOval(
      Rect.fromCircle(
        center:
            c + Offset.fromDirection(i * math.pi / 2, radius * synastryOrbit),
        radius: radius * _restingSatellite,
      ),
    );
  }
  return sockets;
}

// One centre impulse reaches the inner and outer edges in succession. The
// slower return lets the two original contours separate without crossing.
class SynastryRimWave extends CustomPainter {
  SynastryRimWave(this.shape, this.tint, this.light) : super(repaint: light);

  final SynastryDialShape shape;
  final Color tint;
  final Animation<double>? light;

  double _wave(double delay) {
    final (phase, strength) = _dialBeat(light!.value, delay: delay);
    const crest = .205;
    final progress = phase < crest ? phase / crest : (1 - phase) / (1 - crest);
    return strength * (.5 - .5 * math.cos(math.pi * progress));
  }

  // Keep the peak inside the smallest dial, including the stroke width.
  double get outerScale => light == null ? 1 : .975 + .055 * _wave(.065);
  double get innerScale => light == null ? .965 : .933 + .046 * _wave(0);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.save();
    canvas.clipPath(_dialSockets(size));
    canvas.drawPath(
      shape.outline(center, radius * outerScale),
      synastryConnectionStroke(tint.withValues(alpha: .47), 1.05),
    );
    canvas.drawPath(
      shape.outline(center, radius * innerScale),
      synastryConnectionStroke(tint.withValues(alpha: .32), .88),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(SynastryRimWave old) =>
      old.shape != shape || old.tint != tint || old.light != light;
}

// Clip the frost and rays to the moving edge, leaving no fixed third outline.
class SynastryGlassClip extends CustomClipper<Path> {
  SynastryGlassClip(this.shape, this.rim) : super(reclip: rim);

  final SynastryDialShape shape;
  final SynastryRimWave? rim;

  @override
  Path getClip(Size size) => shape.outline(
    size.center(Offset.zero),
    size.shortestSide / 2 * (rim?.outerScale ?? 1),
  );

  @override
  bool shouldReclip(SynastryGlassClip old) =>
      shape != old.shape || rim?.light != old.rim?.light;
}

/// The rays and the two dial edges share the star's clock.
class SynastryRadiance extends CustomPainter {
  SynastryRadiance(this.light, this.ink, this.glow, this.dark)
    : super(repaint: light);

  final Animation<double> light;
  final Color ink;
  final Color glow;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final pearl = Color.lerp(glow, Colors.white, .78)!;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 240);
    canvas.drawPaint(
      Paint()
        ..shader = RadialGradient(
          colors: [
            pearl.withValues(alpha: dark ? .5 : .88),
            glow.withValues(alpha: dark ? .31 : .46),
            glow.withValues(alpha: dark ? .22 : .29),
            glow.withValues(alpha: .12),
          ],
          stops: const [0, .26, .55, 1],
        ).createShader(const Rect.fromLTRB(-120, -120, 120, 120)),
    );
    _glints(canvas, light.value * math.pi * 6, _pulse(light.value));
    canvas.restore();
  }

  // Tapered glints of unequal length with a coloured edge and a hot spine.
  // Their directions stay fixed while the strongest pair flares on the beat.
  void _glints(Canvas canvas, double phase, double pulse) {
    final rays = Path(), spines = Path(), flecks = Path();
    for (final (angle, length) in const [
      (-2.72, 46.0),
      (-2.55, 60.0),
      (-2.26, 38.0),
      (-2.04, 61.0),
      (-1.28, 44.0),
      (-1.036, 110.0),
      (-.88, 58.0),
      (-.52, 62.0),
      (.38, 42.0),
      (.59, 70.0),
      (.96, 60.0),
      (1.27, 43.0),
      (2.105, 102.0),
      (2.22, 57.0),
      (2.53, 68.0),
      (2.77, 44.0),
    ]) {
      final direction = Offset.fromDirection(angle);
      final normal = Offset(-direction.dy, direction.dx);
      final shimmer = math.sin(3 * phase + 5 * angle);
      final long = length > 85;
      final start = long ? 15.0 : 20 + 5 * shimmer;
      final reach = length * (.80 + .12 * shimmer + (long ? .23 : .32) * pulse);
      final width = (long ? 1.75 : 1.05 + .28 * shimmer) * (1 + .35 * pulse);
      void ray(Path path, double start, double end, double halfWidth) {
        final p = direction * start;
        final q = direction * end;
        final v = normal * halfWidth;
        path.moveTo(p.dx - v.dx, p.dy - v.dy);
        path.lineTo(q.dx, q.dy);
        path.lineTo(p.dx + v.dx, p.dy + v.dy);
        path.close();
      }

      ray(rays, start, reach, width);
      ray(spines, start, reach * .93, width * .60);
      if (!long && length < 55) {
        final point = direction * (reach + 5 + 5 * pulse);
        flecks.addOval(Rect.fromCircle(center: point, radius: .86 + pulse));
      }
    }
    final tint = Color.lerp(ink, glow, .34)!;
    canvas.drawPath(
      rays,
      Paint()
        ..color = glow.withValues(alpha: .84)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.3),
    );
    canvas.drawPath(
      rays,
      synastryConnectionStroke(tint.withValues(alpha: .60 + .24 * pulse), .9),
    );
    canvas.drawPath(flecks, Paint()..color = tint.withValues(alpha: .66));
    canvas.drawPath(rays, Paint()..color = glow);
    canvas.drawPath(spines, Paint()..color = const Color(0xfffffce6));
  }

  @override
  bool shouldRepaint(SynastryRadiance old) =>
      old.light != light ||
      old.ink != ink ||
      old.glow != glow ||
      old.dark != dark;
}

/// The extra paint margin leaves space for the brightest beat without changing
/// the button's tap target or the size of the underlying compass.
class SynastryCompassBorder extends CustomPainter {
  SynastryCompassBorder(this.ink, this.glow, this.light, this.selected)
    : super(repaint: light);

  static const margin = 14.0;
  final Color ink;
  final Color glow;
  final Animation<double> light;
  final bool selected;

  // The frosted face and metal edge expand together. Leave enough room at
  // the trough for the needle, and at the peak for the four choices.
  double get scale => selected ? .92 + .38 * _sparkAmplitude(light.value) : .96;

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.shortestSide / 2 - margin;
    if (half <= 0) return;
    final radius = half * scale;
    final center = size.center(Offset.zero);
    final edge = Color.lerp(ink, glow, selected ? .28 : .54)!;
    final highlight = Color.lerp(glow, const Color(0xfffff8da), .72)!;
    // A soft white reflection just inside the moving bevel.
    if (selected && radius > 2.3) {
      canvas.drawCircle(
        center,
        radius - 2.3,
        synastryConnectionStroke(const Color(0xcaffffff), 1.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .65),
      );
    }
    canvas.drawCircle(
      center,
      radius,
      synastryConnectionStroke(edge, selected ? 2.5 : 1.9)
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [edge, highlight, glow, edge, highlight, edge],
          stops: const [.08, .22, .34, .67, .81, .94],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(SynastryCompassBorder old) =>
      old.light != light ||
      old.ink != ink ||
      old.glow != glow ||
      old.selected != selected;
}

/// A brief single tap at the lower-right edge leaves the star itself visible.
class SynastryTapCue extends CustomPainter {
  SynastryTapCue(this.ink, this.light, this.origin, this.still)
    : super(repaint: light);

  final Color ink;
  final Animation<double> light;
  final double origin;
  final bool still;

  // Local origin is the fingertip, so pressing never moves the contact point.
  static final _hand = Path()
    ..moveTo(-2, 11)
    ..lineTo(-2, 2)
    ..cubicTo(-2, -.7, 2, -.7, 2, 2)
    ..lineTo(2, 7)
    ..cubicTo(2.7, 5.5, 5.2, 5.7, 5.6, 7.5)
    ..cubicTo(6.6, 6.4, 9, 7.1, 9, 8.9)
    ..cubicTo(10.6, 8.2, 12.2, 9.3, 12, 11.4)
    ..lineTo(11.5, 15.4)
    ..quadraticBezierTo(11, 20, 7.4, 20)
    ..lineTo(1.4, 20)
    ..quadraticBezierTo(-.5, 20, -1.9, 18.4)
    ..lineTo(-7.7, 12)
    ..cubicTo(-9.4, 10, -7.2, 7.8, -5.3, 9)
    ..lineTo(-2, 11)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    // Share the 18 s light clock. Rest between taps and skip the dial morph.
    final t = still ? 1.5 : ((light.value - origin) * 18) % 6;
    if (t <= .38 || t >= 2.8) return;
    final opacity =
        ((t - .38) / .34).clamp(0.0, 1.0) *
        (1 - ((t - 2.3) / .5).clamp(0.0, 1.0));
    final press = Curves.easeInOut.transform(
      (1 - (t - 1.5).abs() / .47).clamp(0.0, 1.0),
    );
    final diameter = size.shortestSide - 2 * SynastryCompassBorder.margin;
    final offset = diameter * (.28 - .08 * press);
    final stroke = synastryConnectionStroke(
      ink.withValues(alpha: opacity),
      1.55,
    );
    canvas.save();
    canvas.translate(size.width / 2 + offset, size.height / 2 + offset);
    canvas.rotate(-math.pi / 5);
    canvas.scale((diameter / 60).clamp(.86, 1.22) * (1 - .08 * press));
    canvas.drawPath(
      _hand,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
    canvas.drawPath(_hand, stroke);
    if (press > 0) {
      stroke.color = ink.withValues(alpha: press);
      for (final angle in [-2.55, -math.pi / 2, -.59]) {
        final ray = Offset.fromDirection(angle);
        canvas.drawLine(ray * 3.5, ray * (3.5 + 2.8 * press), stroke);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SynastryTapCue old) =>
      old.ink != ink ||
      old.light != light ||
      old.origin != origin ||
      old.still != still;
}

/// A fixed rose in a 144-unit square. The needle rotates on a separate layer.
class SynastryCompass extends CustomPainter {
  const SynastryCompass(this.dark);

  final bool dark;
  static const diameterRatio = .56; // Fraction of the picker radius.

  @override
  void paint(Canvas canvas, Size size) {
    final ink = synastryIris(dark);
    final paint = Paint()..color = ink;
    final ray = Path()
      ..moveTo(0, -48)
      ..lineTo(5.5, -20)
      ..lineTo(-5.5, -20)
      ..close();
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 144);
    for (var i = 0; i < 8; i++) {
      canvas.drawPath(
        ray,
        paint..color = ink.withValues(alpha: i.isEven ? .55 : .42),
      );
      canvas.rotate(math.pi / 4);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SynastryCompass old) => dark != old.dark;
}

/// The solid end points up at zero rotation. The hollow end stays legible
/// against the glass even when the dial is small.
class SynastryCompassNeedle extends CustomPainter {
  SynastryCompassNeedle(
    this.dark,
    this.ink,
    this.glow,
    this.light,
    this.selected,
  ) : super(repaint: light);
  final Animation<double> light;
  final bool selected;

  final bool dark;
  final Color ink;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    const bounds = Rect.fromLTRB(-22, -65, 22, 65);
    final pearl = dark ? const Color(0xff252b30) : const Color(0xfffbfeff);
    final needle = Path()
      ..moveTo(0, -61)
      ..lineTo(17, 0)
      ..lineTo(0, 61)
      ..lineTo(-17, 0)
      ..close();
    final tail = Path()
      ..moveTo(-8, 14)
      ..lineTo(0, 41)
      ..lineTo(8, 14)
      ..close();
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 144);
    canvas.drawPath(
      needle,
      Paint()
        ..color = glow.withValues(alpha: .6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.saveLayer(bounds, Paint());
    canvas.drawPath(needle, Paint());
    canvas.drawCircle(Offset.zero, 17, Paint());
    paintSynastryLight(
      canvas,
      bounds,
      ink,
      glow,
      time: light.value,
      selected: selected,
      needle: true,
    );
    canvas.restore();
    canvas.drawPath(
      needle,
      synastryConnectionStroke(ink.withValues(alpha: .8), 1.9),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -57)
        ..lineTo(14, 0)
        ..lineTo(0, 0)
        ..close(),
      Paint()..color = const Color(0x73fff4d3),
    );
    canvas.drawPath(tail, Paint()..color = pearl);
    canvas.drawCircle(Offset.zero, 10.5, Paint()..color = ink);
    canvas.drawCircle(Offset.zero, 7.5, Paint()..color = pearl);
    if (selected) _spark(canvas);
    canvas.restore();
  }

  // Strong contrast at the fold of each point keeps the white star visible
  // on the small phone preview, even when the underlying needle is pale.
  void _spark(Canvas canvas) {
    final beat = _pulse(light.value);
    final swell = .5 + .5 * math.sin(12 * math.pi * light.value);
    final reach = 45 + 7 * swell + 8 * beat;
    final r = 27 + 12 * _sparkAmplitude(light.value);
    final tint = Color.lerp(glow, const Color(0xffffaa24), .52)!;
    canvas.drawCircle(
      Offset.zero,
      reach,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            const Color(0xfffff6ab),
            const Color(0xcaffca54),
            tint.withValues(alpha: .46),
            tint.withValues(alpha: 0),
          ],
          stops: const [0, .14, .29, .53, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: reach)),
    );
    canvas.save();
    canvas.rotate(math.pi / 4);
    paintSynastryStar(canvas, Offset.zero, r * .84, const Color(0xcaffad37));
    paintSynastryStar(canvas, Offset.zero, r * .66, const Color(0xfffff9be));
    canvas.restore();
    canvas.save();
    canvas.scale(1.22, .83);
    paintSynastryStar(canvas, Offset.zero, r * 1.24, const Color(0xffef982e));
    paintSynastryStar(canvas, Offset.zero, r * 1.11, const Color(0xffffee8e));
    paintSynastryStar(canvas, Offset.zero, r, Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(SynastryCompassNeedle old) =>
      dark != old.dark ||
      ink != old.ink ||
      glow != old.glow ||
      selected != old.selected ||
      light != old.light;
}
