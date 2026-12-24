import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderCustomPaint;
import 'package:material_ui/material_ui.dart';

import '../../../ui/reading_glass.dart'
    show frostedGlassBlur, reportPopupGradient;
import '../../../ui/reading_theme.dart';

part 'synastry_fish.dart';
part 'synastry_garden.dart';
part 'synastry_report_garden.dart';
part 'synastry_orbit_items.dart';

const _tau = math.pi * 2;
const _light = Color(0xffffe5a3);
const _navy = Color(0xff091329);
const _paper = Color(0xfffff5d9);

final synastryNightTheme = _nightTheme();

ThemeData _nightTheme() {
  final base = jovianTheme(Brightness.dark);
  const velvet = Color(0xff14213c);
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      surface: velvet,
      onSurface: _paper,
      onSurfaceVariant: const Color(0xffc1cce1),
      primary: _light,
      onPrimary: _navy,
      primaryContainer: const Color(0xff384665),
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: velvet,
      modalBackgroundColor: velvet,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: const Color(0x77ffdf9c),
    ),
    listTileTheme: base.listTileTheme.copyWith(iconColor: _light),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(fillColor: _navy),
    iconTheme: base.iconTheme.copyWith(color: _light),
  );
}

Paint _pen(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round
  ..color = color;

void _wash(Canvas c, Offset at, double rx, double ry, Color color) {
  c.save();
  c.translate(at.dx, at.dy);
  c.scale(1, ry / rx);
  c.drawCircle(
    Offset.zero,
    rx,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        rx,
        [
          color,
          color.withValues(alpha: color.a * .62),
          color.withValues(alpha: 0),
        ],
        const [0, .42, 1],
      ),
  );
  c.restore();
}

void _spark(Canvas c, Offset at, double radius, Color color) {
  final star = Path()..moveTo(at.dx, at.dy - radius);
  for (final (x, y) in const [
    (.64, 0.0),
    (0.0, 1.0),
    (-.64, 0.0),
    (0.0, -1.0),
  ]) {
    star.quadraticBezierTo(
      at.dx,
      at.dy,
      at.dx + radius * x,
      at.dy + radius * y,
    );
  }
  c.drawPath(star, Paint()..color = color);
}

// Static fallback while the illustrated garden is decoding.
class SynastryNightSky extends CustomPainter {
  const SynastryNightSky();

  @override
  void paint(Canvas c, Size size) {
    final rect = Offset.zero & size;
    c.clipRect(rect);
    c.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff070f24),
            Color(0xff112140),
            Color(0xff111c37),
            Color(0xff080e24),
          ],
          stops: [0, .38, .66, 1],
        ).createShader(rect),
    );
    final w = size.width, h = size.height;
    final rand = math.Random(103);
    final r = rand.nextDouble;
    _wash(
      c,
      Offset(.86 * w, .26 * h),
      w * .72,
      h * .29,
      const Color(0x41245288),
    );
    _wash(
      c,
      Offset(.18 * w, .70 * h),
      w * .58,
      h * .29,
      const Color(0x38423c6f),
    );
    _wash(
      c,
      Offset(w * .49, h * .47),
      w * .64,
      h * .39,
      const Color(0x95040c22),
    );
    // Taper each stroke at both ends so the sky reads as washes of ink.
    for (int j = 0; j < 70; j++) {
      final x = w * (r() * 1.52 - .66),
          y = h * r(),
          len = w * (.35 + r() * .87);
      final dy = (r() - .87) * len * .30;
      final arc = (r() - .5) * len * .30;
      final ink = const [
        0xff03091d,
        0xff071127,
        0xff6888bb,
        0xff5476a1,
        0xff726292,
      ][j % 5];
      final stroke = Path();
      for (int n = 0; n < 14; n++) {
        final u = x + len * .27 * r(), v = y + 22 * r();
        final end = u + len * (.7 + .26 * r());
        final thickness = n == 0 ? 31 + 18 * r() : .5 + 4 * r();
        final mid = v + dy * .6 + arc + 4 * r();
        final x1 = u + .32 * len, x2 = u + .57 * len;
        stroke.moveTo(u, v);
        stroke.cubicTo(
          x1,
          mid + thickness,
          x2,
          mid + thickness * .7,
          end,
          v + dy,
        );
        stroke.cubicTo(x2, mid - .56 * thickness, x1, mid, u, v);
        stroke.close();
      }
      c.drawPath(
        stroke,
        Paint()..color = Color(ink).withValues(alpha: j % 5 < 2 ? .12 : .048),
      );
    }
    for (int i = 0; i < 4; i++) {
      final dots = List<Offset>.generate(2850, (_) => Offset(r() * w, r() * h));
      c.drawPoints(
        ui.PointMode.points,
        dots,
        _pen(
          i.isEven ? const Color(0x0afff4e1) : const Color(0x21010b1c),
          .6 + i * .21,
        ),
      );
    }
    for (int i = 0; i < 164; i++) {
      final p = Offset(w * r(), h * r());
      final bright = i % 11 == 0;
      final color = i % 3 == 0 ? _light : const Color(0xffa6caff);
      if (bright) {
        _wash(c, p, 8, 8, color.withValues(alpha: .14));
        _spark(c, p, 1.7 + r() * 2.9, color.withValues(alpha: .4 + r() * .5));
      } else {
        c.drawCircle(
          p,
          .28 + r() * .68,
          Paint()..color = color.withValues(alpha: .14 + r() * .48),
        );
      }
    }
  }

  @override
  bool shouldRepaint(SynastryNightSky old) => false;
}

class SynastryNightOrbit extends StatelessWidget {
  const SynastryNightOrbit({
    super.key,
    required this.clock,
    required this.paired,
  });
  final Animation<double> clock;
  final bool paired;

  // Keep room for the name, controls and gaps on short screens. On a
  // tall phone spend the extra height on the orbit, not on empty padding.
  static Size fit(double width, double room) {
    const compactAspect = 384 / 336;
    final w = math.min(
      width,
      ((room - 12) * compactAspect).clamp(164.0, 466.0),
    );
    final h = (room - 24).clamp(w / compactAspect, w * 1.34);
    return Size(w, h);
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(
          child: CustomPaint(painter: _Shore(), isComplex: true),
        ),
        RepaintBoundary(
          child: CustomPaint(
            key: const ValueKey('synastry-night-orbit'),
            painter: _Orbit(clock, paired),
            willChange: true,
          ),
        ),
      ],
    ),
  );
}

// Project the pond and its ripples in a 384-unit-wide scene.
class _OrbitView {
  _OrbitView(Size size) : radiusY = size.height * 192 / size.width - 65;

  final double radiusY;
  static const lens = .34;
  double zoom(double z) => 1 / (1 - lens * z);

  // A circular wave on the pond projects to an ellipse whose centre
  // advances towards the viewer as it expands. The back edge is compressed.
  Rect wave(double radius) {
    final r = .82 * radius;
    final reach = radiusY * .47 * r;
    final far = 16 - reach * zoom(-r);
    final near = 16 + reach * zoom(r);
    final x = 137 * r * math.sqrt(zoom(r) * zoom(-r));
    return Rect.fromLTRB(-x, far, x, near);
  }

  late final pool = wave(1);
}

void _place(Canvas c, Size size) {
  c.translate(size.width * .5, size.height * .5);
  c.scale(size.width / 384);
}

class _Shore extends CustomPainter {
  const _Shore();
  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    _place(c, size);
    final view = _OrbitView(size);
    final lake = view.pool;
    final cy = lake.center.dy;
    final rx = lake.width / 2, ry = lake.height / 2;
    final r = math.Random(63).nextDouble;
    // The portraits and this pool of light share the same origin. The
    // halo stays circular even when the orbit flattens on a short phone.
    c.drawCircle(
      Offset.zero,
      172,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          172,
          const [
            Color(0xfffffff1),
            Color(0xfffff6d9),
            Color(0xcbffdecd),
            Color(0x76ffc3db),
            Color(0x009f89e3),
          ],
          const [0, .37, .59, .78, 1],
        ),
    );

    // Uneven banks: short hatching follows the tangent to the shoreline.
    for (int layer = 0; layer < 5; layer++) {
      final lines = Path();
      for (int i = 0; i < 330; i++) {
        final a = r() * _tau, ring = .88 + r() * .36;
        final x = math.cos(a) * rx * ring, y = cy + math.sin(a) * ry * ring;
        final l = 3 + r() * 16, skew = math.sin(a * 2) * .57 - .14;
        lines.moveTo(x - l * .5, y - l * skew * .5);
        lines.lineTo(x + l * .5, y + l * skew * .5 + r() * 1.5);
      }
      c.drawPath(
        lines,
        _pen(
          const [
            Color(0x29ffdb90),
            Color(0x33bf7b99),
            Color(0x34f7bf70),
            Color(0x36ffeaad),
            Color(0x367962b0),
          ][layer],
          .35 + .18 * layer,
        ),
      );
    }
    final bay = Path();
    for (int i = 0; i <= 108; i++) {
      final a = i * _tau / 108;
      final x = math.cos(a) * (rx + 1.8 * math.sin(6 * a)),
          y = cy + math.sin(a) * (ry + math.cos(7 * a)) + .8 * math.sin(14 * a);
      if (i == 0) {
        bay.moveTo(x, y);
      } else {
        bay.lineTo(x, y);
      }
    }
    bay.close();
    c.drawPath(
      bay,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x96ffe0ec),
            Color(0x66fff9d6),
            Color(0x73ffc7c5),
            Color(0x9bbc9bde),
          ],
        ).createShader(lake),
    );
    c.drawPath(bay, _pen(const Color(0xafeeba75), .7));
    c.save();
    c.clipPath(bay);
    for (int i = 0; i < 350; i++) {
      final x = lake.width * (r() - .5), y = lake.top + lake.height * r();
      c.drawLine(
        Offset(x, y),
        Offset(x + r() * 20, y + r() - .5),
        _pen(
          (i.isEven ? _light : const Color(0xff4389a7)).withValues(
            alpha: .04 + r() * .22,
          ),
          .45 + r() * .53,
        ),
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Shore old) => false;
}

class _Orbit extends CustomPainter {
  _Orbit(this.clock, this.paired) : super(repaint: clock);
  final Animation<double> clock;
  final bool paired;

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    _place(c, size);
    final view = _OrbitView(size);
    final orbit = clock.value * _tau;
    final ink = _Ink.at(orbit);
    final highlight = Color.lerp(
      ink.rim,
      paired ? const Color(0xffffb8c6) : _light,
      .36,
    )!;
    _water(c, view, orbit * 4, ink, highlight);

    for (int i = 0; i < 32; i++) {
      final angle = i * 2.4 + orbit;
      final t = (orbit * 3 / _tau + i * .173) % 1;
      final strength = math.sin(t * math.pi);
      final point = Offset(
        math.cos(angle) * (73 + 105 * t),
        math.sin(angle) * view.radiusY * (.22 + .83 * t) - 9 * t,
      );
      final col = (i.isEven ? highlight : ink.edge).withValues(
        alpha: strength * .93,
      );
      if (i % 4 == 0) {
        _wash(c, point, 9, 9, col.withValues(alpha: .23 * strength));
        _spark(c, point, 5.6 * strength, col);
      } else {
        c.drawCircle(point, .6 + .74 * strength, Paint()..color = col);
      }
    }
  }

  @override
  bool shouldRepaint(_Orbit old) => clock != old.clock || paired != old.paired;
}

void _water(
  Canvas c,
  _OrbitView view,
  double phase,
  _Ink ink,
  Color highlight,
) {
  final lake = view.pool;
  final ry = lake.height * .5;
  final middle = lake.center;
  final light = math.sin(phase);
  // Colour from the two inks spills onto the banks and the water together.
  _wash(
    c,
    middle.translate(-34, -ry * .64),
    142,
    1.54 * ry,
    ink.edge.withValues(alpha: .27 + .05 * light),
  );
  _wash(
    c,
    middle.translate(32, ry * .39),
    130,
    ry * 1.22,
    ink.rim.withValues(alpha: .24 - .05 * light),
  );
  c.save();
  c.clipPath(Path()..addOval(lake));
  _wash(c, middle, 105, ry, _paper.withValues(alpha: .62));
  _wash(
    c,
    middle.translate(0, ry * .2),
    73,
    ry * .86,
    highlight.withValues(alpha: .31 + .05 * light),
  );

  // Broken arcs catch the light on the banks. Use the same projection as
  // the ripples, so a crest moves farther per frame as it approaches.
  for (int j = 0; j < 4; j++) {
    final t = (phase / _tau + j / 4) % 1;
    final ring = view.wave(.25 + .75 * t);
    final shine = math.sin(t * math.pi);
    final pen = _pen(ink.edge.withValues(alpha: .46 * shine), .72 + .6 * t);
    c.drawOval(ring, pen);
    for (int side = 0; side < 2; side++) {
      final angle =
          .5 + side * math.pi + .25 * math.sin(phase + j * math.pi / 2);
      c.drawArc(
        ring,
        angle,
        .95,
        false,
        _pen(highlight.withValues(alpha: .9 * shine), 1.1 + t * .46),
      );
    }
  }

  // The portrait rims stay fixed. Their mirrored light breaks into
  // shorter, heavier fragments towards the front of the pool.
  for (final side in [-1.0, 1.0]) {
    final tint = side < 0 ? ink.edge : ink.rim;
    final x = 37 * side;
    _wash(
      c,
      Offset(x, middle.dy + ry * .38),
      31,
      ry * .56,
      tint.withValues(alpha: .38),
    );
    for (int j = 0; j < 27; j++) {
      final t = j / 27;
      final y = 36 + (lake.bottom - 36) * t;
      final u = phase - 10 * t + side * .7;
      final mid = x * (1 + .16 * t) + 5 * math.sin(u) + 3 * math.cos(j * 1.82);
      final w = (21 - 14 * t) * (.85 + .47 * math.cos(u + j * 4.3));
      final shine = .5 + .5 * math.sin(u + j * 3.2);
      c.drawLine(
        Offset(mid - w, y),
        Offset(mid + w, y + .82 * math.cos(u)),
        _pen(
          Color.lerp(
            tint,
            _paper,
            shine * .83,
          )!.withValues(alpha: (.44 + .5 * shine) * (1 - t * t)),
          .75 + shine + .55 * t,
        ),
      );
    }
  }
  c.restore();
}
