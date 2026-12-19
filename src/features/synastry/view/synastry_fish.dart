part of 'synastry_night_scene.dart';

/// Shares the pond's centre and clock, even when the controls scroll or the
/// phone rotates. Only the water extends beyond the portrait column.
class SynastryFishSchool extends StatelessWidget {
  const SynastryFishSchool({
    super.key,
    required this.clock,
    required this.radius,
    required this.paired,
  });

  final Animation<double> clock;
  final double radius;
  final bool paired;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return IgnorePointer(
      child: OverflowBox(
        minWidth: width,
        maxWidth: width,
        child: RepaintBoundary(
          child: CustomPaint(
            key: const ValueKey('synastry-swimmers'),
            painter: _Shoal(clock, radius, paired),
            willChange: true,
          ),
        ),
      ),
    );
  }
}

class _Shoal extends CustomPainter {
  _Shoal(this.clock, this.radius, this.paired) : super(repaint: clock);
  final Animation<double> clock;
  final double radius;
  final bool paired;

  // Distance behind the leader, lateral separation and length. The smaller
  // silhouettes are painted first so that the foreground shoal passes over them.
  static const _formation = [
    (159.0, 7.0, .22),
    (36.0, 39.0, .23),
    (130.0, -30.0, .24),
    (99.0, 14.0, .26),
    (77.0, -39.0, .27),
    (42.0, -7.0, .29),
    (144.0, 24.0, .30),
    (61.0, 30.0, .32),
    (108.0, -37.0, .34),
    (122.0, 34.0, .36),
    (17.0, 16.0, .38),
    (45.0, -34.0, .41),
    (141.0, -6.0, .44),
    (93.0, -14.0, .50),
    (67.0, 2.0, .54),
    (57.0, -19.0, .57),
    (112.0, 2.0, .64),
    (24.0, -17.0, .72),
    (82.0, 28.0, .81),
    (39.0, 13.0, .93),
    (0.0, 0.0, 1.22),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.width * .5;
    final room = size.height * .5 - radius;
    if (size.isEmpty || room < 12) return;
    final scale = (size.width / 390).clamp(.8, 1.18);
    final length = math.min(scale, room / 61);
    final unit = math.min(scale, room / 144);
    // Allow the last sparks to leave the viewport before a fish re-enters.
    final span = size.width + 174 * length;
    final phase = clock.value * _tau;
    final gold = _Gold();
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(half, size.height * .5);

    for (final above in [true, false]) {
      final direction = above ? 1.0 : -1.0;
      final lift = above && paired ? math.min(18.0, room * .19) : 0.0;
      // Allow a wider fan of small fish towards the outside of the water.
      // Compress the inner edge as it approaches the raised portrait.
      double course(double x, double bend, double lane) {
        final edge = _ramp(2 * radius + 6 * unit, half + 18 * unit, x.abs());
        final wave = 13 * math.sin(x / 54 + bend) + 4 * math.sin(x / 32 - bend);
        final gap = math.max(14.0, (above ? 66 : 56) + lane + wave);
        return -direction *
            (radius + lift + gap * unit - edge * (radius + 18 * unit));
      }

      canvas.save();
      canvas.scale(direction, 1);
      final school = <(_FishPose, double)>[];
      for (var group = 0; group < 2; group++) {
        final alternate = (group == 0) == above;
        final start = (above ? .60 : .83) + group * .5;
        for (final (lag, offset, factor) in _formation) {
          final seed = lag * .73 + start * _tau;
          double progress(double angle) {
            final bend = 2 * angle + (above ? 0 : 2.3);
            final current = angle / math.pi + start + .024 * math.sin(bend);
            final spacing =
                (alternate ? .39 : .35) + .014 * math.sin(bend + seed);
            return current - lag / 159 * spacing;
          }

          // Use the same crossing for the fish and its earlier tail positions.
          // Otherwise a wrap at either edge draws a line across the screen.
          final crossing = progress(phase).floor();
          _FishPose at(double angle) {
            final bend = 2 * angle + (above ? 0 : 2.3);
            final x = (progress(angle) - crossing - .5) * span;
            final drift = math.sin(angle * 4 + seed);
            final lane = (alternate ? offset : -offset) + 3.5 * drift;
            final y = course(x, bend, lane);
            final heading = math.atan2(
              course(x + 2, bend, lane) - course(x - 2, bend, lane),
              4,
            );
            final beat = angle * (factor < .48 ? 37 : 27) + seed;
            final depth = .5 + .5 * math.cos(angle * 3 + seed);
            return _FishPose(
              Offset(x, y),
              heading * .88 + .049 * math.sin(beat),
              length * factor * (alternate ? 1.0 : .89) * (.94 + .1 * depth),
              beat,
              depth,
            );
          }

          final fish = at(phase);
          if (fish.center.dx < -half - 37 * length) continue;
          school.add((fish, factor));
          if (clock is! AlwaysStoppedAnimation<double>) {
            final age = math.min(
              .34,
              math.pi * (12 * length + 49 * fish.scale) / span,
            );
            gold.trail(
              canvas,
              fish,
              at(phase - age * .32).tail,
              at(phase - age * .67).tail,
              at(phase - age).tail,
              phase,
              seed,
              factor,
            );
          }
        }
      }
      // Keep the silhouettes sharp even when several wakes overlap.
      for (final (fish, factor) in school) {
        canvas.save();
        canvas.translate(fish.center.dx, fish.center.dy);
        canvas.rotate(fish.heading);
        canvas.scale(fish.scale);
        gold.paint(canvas, fish.beat, factor, fish.depth);
        canvas.restore();
      }
      canvas.restore();
    }
    canvas.restore();
    gold.dispose();
  }

  @override
  bool shouldRepaint(_Shoal old) =>
      clock != old.clock || radius != old.radius || paired != old.paired;
}

class _FishPose {
  const _FishPose(this.center, this.heading, this.scale, this.beat, this.depth);
  final Offset center;
  final double heading, scale, beat, depth;

  // The notch between the two lobes of the tail, in the school's coordinates.
  Offset get tail {
    final flex = _tailSwing(beat);
    final c = math.cos(heading), s = math.sin(heading);
    return center + Offset(-16 * c - flex * s, -16 * s + flex * c) * scale;
  }
}

double _tailSwing(double beat) => 4.2 * math.sin(beat - 2.16);

// Reuse the colour ramps for the entire school. Fine flecks ride the fish,
// while the loose gold behind them follows the path of the tail.
class _Gold {
  final _light = ui.Gradient.radial(
    Offset.zero,
    1,
    const [
      Color(0xe0fff99b),
      Color(0x99ffde12),
      Color(0x40ffae00),
      Color(0x00ffb300),
    ],
    const [0, .31, .62, 1],
  );
  final _metal = ui.Gradient.linear(
    const Offset(-1, -4.5),
    const Offset(1, 4.5),
    const [
      Color(0xffffb300),
      Color(0xffffe42d),
      Color(0xffffce03),
      Color(0xffffa300),
    ],
    const [0, .35, .72, 1],
  );
  final _wake = ui.Gradient.linear(
    Offset.zero,
    const Offset(-1, 0),
    const [
      Color(0xfffff4ca),
      Color(0xfaf9dc94),
      Color(0xbbe3b777),
      Color(0x00e3b777),
    ],
    const [0, .22, .54, 1],
  );
  final _fill = Paint();
  final _rim = _pen(const Color(0xffd48000), .48);
  final _streak = _pen(Colors.white, 1);
  final _dust = Paint()..strokeCap = StrokeCap.round;

  static final _grain = _goldLeaf();
  static List<Offset> _goldLeaf() {
    final r = math.Random(2046).nextDouble;
    return List.generate(46, (_) {
      final x = r() * 2 - 1;
      return Offset(2 + x * 12, (r() * 2 - 1) * (1 - x * x) * 3.5);
    });
  }

  void dispose() {
    _light.dispose();
    _metal.dispose();
    _wake.dispose();
  }

  void trail(
    Canvas canvas,
    _FishPose fish,
    Offset a,
    Offset b,
    Offset end,
    double phase,
    double seed,
    double length,
  ) {
    final origin = fish.tail;
    final distance = origin.dx - end.dx;
    if (distance < .5) return;
    final p = (a - origin) / distance, q = (b - origin) / distance;
    final mid = (p + q) * .5, last = (end - origin) / distance;
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(p.dx, p.dy, mid.dx, mid.dy)
      ..quadraticBezierTo(q.dx, q.dy, last.dx, last.dy);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(distance);
    final width = fish.scale / distance;
    final strength = (.68 + .30 * fish.depth) * (length < .43 ? .62 : 1);
    _streak.shader = _wake;
    for (final (weight, alpha) in const [
      (13.0, .17),
      (6.2, .42),
      (2.35, 1.0),
    ]) {
      canvas.drawPath(
        path,
        _streak
          ..strokeWidth = weight * width
          ..color = Colors.white.withValues(alpha: strength * alpha),
      );
    }
    if (length >= .38) {
      // Sample the same two quadratic curves as the luminous wake. Drift
      // outwards with age and fade at the end, never teleport at a wrap.
      Offset along(double t) {
        final u = (2 * t) % 1;
        final v = 1 - u;
        return t < .5
            ? p * (2 * u * v) + mid * (u * u)
            : mid * (v * v) + q * (2 * u * v) + last * (u * u);
      }

      final dust = <Offset>[];
      final count = (10 + length * 28).round();
      final flow = phase / _tau * (length > .7 ? 17 : 27) + seed;
      for (var i = 0; i < count; i++) {
        final t = (flow + i * .618034) % 1;
        final side = math.sin(seed + i * 5.31 + t * 2.5);
        final spread =
            (2.2 + 8 * t) * (.4 + .6 * math.cos(i * 2.1 + seed).abs());
        dust.add(along(t).translate(0, side * width * spread));
      }
      canvas.drawPoints(
        ui.PointMode.points,
        dust,
        _dust
          ..shader = _wake
          ..color = Colors.white
          ..strokeWidth = 1.8 * width,
      );
      if (length > .62) {
        final t = flow % 1;
        _spark(
          canvas,
          along(t),
          3.2 * width * math.sin(math.pi * t),
          const Color(0xfffffbd6),
        );
      }
    }
    canvas.restore();
  }

  void paint(Canvas canvas, double beat, double length, double depth) {
    final glow = .50 + .32 * depth + .14 * length;
    final opacity = (.59 + .39 * length + .14 * depth).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(-2, 0);
    canvas.scale(28 + 3 * depth, 10 + 1.5 * depth);
    canvas.drawCircle(
      Offset.zero,
      1,
      _fill
        ..shader = _light
        ..color = Colors.white.withValues(alpha: glow),
    );
    canvas.restore();

    // Carry the widest part amidships. The narrow snout stays level as
    // the wave travels down the spine and out through the forked tail.
    final back = .36 * math.sin(beat);
    final joint = 1.8 * math.sin(beat - .97);
    final tail = _tailSwing(beat);
    final fork = joint * .3 + tail * .7;
    final spread = 6.2 + .55 * math.cos(beat - 1.64);
    final fish = Path()
      ..moveTo(16, 0)
      ..cubicTo(15.6, -1.4, 8.7, back - 4.2, 2.5, back - 4.2)
      ..cubicTo(-3.4, back - 4.2, -8.7, joint - 1.1, -12.6, joint - .86)
      ..cubicTo(-16.2, fork - 2.3, -19.8, tail - spread, -24, tail - spread)
      ..quadraticBezierTo(-20.8, tail - 1.65, -16, tail)
      ..quadraticBezierTo(-20.8, tail + 1.65, -24, tail + spread)
      ..cubicTo(-19.8, tail + spread, -16.2, fork + 2.3, -12.6, joint + .86)
      ..cubicTo(-8.7, joint + 1.1, -3.4, back + 4.2, 2.5, back + 4.2)
      ..cubicTo(8.7, back + 4.2, 15.6, 1.4, 16, 0)
      ..close();
    canvas.drawPath(
      fish,
      _rim..color = const Color(0xffd48000).withValues(alpha: .52 * opacity),
    );
    canvas.drawPath(
      fish,
      _fill
        ..shader = _metal
        ..color = Colors.white.withValues(alpha: opacity),
    );

    if (length >= .43) {
      _dust.shader = null;
      canvas.drawPoints(
        ui.PointMode.points,
        _grain,
        _dust
          ..color = const Color(0x8cfff7aa)
          ..strokeWidth = .8,
      );
      if (length >= .64) {
        final shine = .5 + .5 * math.sin(beat / 3 + 2 * depth);
        final point = Offset(-4 + 10 * depth, -.8 + back);
        _wash(
          canvas,
          point,
          8.5,
          2.2,
          const Color(0xfffffbc2).withValues(alpha: .72 * shine),
        );
      }
    }
  }
}
