part of 'synastry_night_scene.dart';

// A 20.48 s round dance. The four inks change together, including the
// registration of the two outline strokes and the shape of the pupils.
class _Ink {
  const _Ink(this.dark, this.mid, this.lit, this.edge, this.rim, this.star);
  final Color dark, mid, lit, edge, rim;
  final double star;
  static const keys = [
    _Ink(
      Color(0xff110b29),
      Color(0xff36134d),
      Color(0xffa43e86),
      Color(0xff48dfff),
      Color(0xffff449f),
      0,
    ),
    _Ink(
      Color(0xff060e22),
      Color(0xff132645),
      Color(0xffd19a48),
      Color(0xff806aff),
      Color(0xffffd666),
      0,
    ),
    _Ink(
      Color(0xff051a23),
      Color(0xff105045),
      Color(0xff46ba88),
      Color(0xffff638f),
      Color(0xff83ffd1),
      0,
    ),
    _Ink(
      Color(0xff8c1231),
      Color(0xffd82040),
      Color(0xffff654e),
      Color(0xff37e0ff),
      Color(0xffffdf68),
      1,
    ),
  ];

  static _Ink at(double orbit) {
    final t = orbit * keys.length / _tau;
    final i = t.floor();
    final a = keys[i % keys.length], b = keys[(i + 1) % keys.length];
    final mix = Curves.easeInOut.transform(
      ((t - i - .69) / .31).clamp(0.0, 1.0),
    );
    if (mix == 0) return a;
    Color blend(Color x, Color y) => Color.lerp(x, y, mix)!;
    return _Ink(
      blend(a.dark, b.dark),
      blend(a.mid, b.mid),
      blend(a.lit, b.lit),
      blend(a.edge, b.edge),
      blend(a.rim, b.rim),
      a.star + mix * (b.star - a.star),
    );
  }
}

enum _Dancer { mouse, hat, tea, book, lamp }

void _dance(Canvas c, double orbit, _OrbitView view, _Ink ink) {
  final count = _Dancer.values.length;
  final gap = _tau / count;
  final angle = orbit - .35 * _tau + .014 * math.sin(orbit * 20);
  final beat = orbit * 10;
  final hands = List.generate(count, (i) {
    final wave = math.cos(2 * beat + i * .65);
    return view.project(
      angle + (i + .5) * gap,
      .975 + .021 * wave,
      8 + 6 * wave,
    );
  });
  final dancers = List.generate(
    count,
    (i) => _Pose(
      _Dancer.values[i],
      angle + i * gap,
      beat + i * .34,
      view,
      hands[(i + count - 1) % count],
      hands[i],
    ),
  )..sort((a, b) => a.depth.compareTo(b.depth));
  for (final pose in dancers) {
    // The centre casts the silhouettes outwards. Contact shadows stay
    // on the floor on the high beat as the feet leave the ground.
    final foot = pose.ground + Offset(0, 30 * pose.scale);
    final ray = foot - view.pool.center;
    final length = (18 + 11 * pose.hop) * pose.scale;
    c.save();
    c.translate(foot.dx, foot.dy);
    c.rotate(ray.direction);
    _wash(
      c,
      Offset(length * .65, 0),
      length * 1.6,
      11 * pose.scale,
      const Color(0xb4010514),
    );
    c.restore();
    _wash(
      c,
      foot,
      18 * pose.scale,
      (5 - 2 * pose.hop) * pose.scale,
      const Color(0xc7010411),
    );
  }
  for (final pose in dancers) {
    _Sketch(c, ink, pose).draw();
  }
}

class _Pose {
  _Pose(this.kind, this.angle, this.beat, this.view, this.previous, this.next);
  final _Dancer kind;
  final double angle, beat;
  final _OrbitView view;
  final Offset previous, next;
  late final depth = math.sin(angle);
  late final turn = -math.cos(angle); // +1 looks right
  late final scale = view.figureSize * view.zoom(depth);
  late final step = math.cos(beat);
  late final hop = math.pow(math.max(0.0, math.cos(2 * beat)), .8).toDouble();
  late final ground = view.project(angle, 1, 0);
  late final center = view.project(angle, 1, 9 * hop - 2);
  late final lean = -.31 * turn + .13 * math.sin(beat - .6);
  late final height = 1.04 + .046 * math.cos(beat * 2);
  late final breadth = (1.09 - .125 * turn.abs()) / height;

  // Invert the local pose transform: the hand stays in world space while
  // the character leans, lands and stretches from the shoulder.
  Offset local(Offset joint) {
    final p = (joint - center) / scale;
    final x = math.cos(lean), y = math.sin(lean);
    return Offset(
      (x * p.dx + y * p.dy) / breadth,
      (x * p.dy - y * p.dx) / height,
    );
  }
}

class _Sketch {
  _Sketch(this.c, this.ink, this.p);
  final Canvas c;
  final _Ink ink;
  final _Pose p;
  double get turn => p.turn;
  double get sway => math.sin(p.beat - .5);
  // Turn the face with the camera ray. At the widest part of the
  // projection a dancer is in profile, even on a long screen.
  late final facing = (-p.ground.dy / p.view.radiusY).clamp(-1.0, 1.0);
  static const glow = Color(0xffffdf88);
  late final fill = Paint()
    ..shader = ui.Gradient.linear(
      Offset(-turn * 14, -facing * 14),
      Offset(turn * 27, facing * 27),
      [ink.dark, ink.mid, ink.lit],
      const [0, .55, 1],
    );
  // Compensate for foreshortening so both ink passes survive at the back.
  late final stroke = 2.8 / math.sqrt(p.scale);
  late final outerWidth = stroke * 2.16;
  late final outerInk = _pen(ink.edge, outerWidth);
  late final innerInk = _pen(ink.rim, stroke);

  void _shape(Path path, {Color? solid, bool hatch = false}) {
    c.drawPath(path, outerInk);
    c.drawPath(path, innerInk);
    _fillLimbs();
    c.drawPath(path, solid == null ? fill : (Paint()..color = solid));
    if (hatch) {
      c.save();
      c.clipPath(path);
      final mouse = p.kind == _Dancer.mouse;
      c.translate(mouse ? -16.0 : turn * 9, mouse ? 11.0 : facing * 14);
      c.drawPath(_hatching, _pen(ink.rim.withValues(alpha: .67), .66));
      c.drawPath(_glints, _pen(glow.withValues(alpha: .64), .53));
      c.restore();
    }
  }

  // Fixed pencil marks travel with the form instead of sparkling at random.
  static final _hatching = Path()
    ..moveTo(-21, 6)
    ..lineTo(-8, -9)
    ..moveTo(-19, 9)
    ..lineTo(-5, -6)
    ..moveTo(-18, 13)
    ..lineTo(0, -7)
    ..moveTo(-11, 11)
    ..lineTo(-2, 2)
    ..moveTo(-4, 8)
    ..lineTo(12, -8)
    ..moveTo(3, 6)
    ..lineTo(15, -7)
    ..moveTo(7, 6)
    ..lineTo(20, -7)
    ..moveTo(14, 4)
    ..lineTo(21, -3);
  static final _glints = Path()
    ..moveTo(-17, 6)
    ..lineTo(-9, -3)
    ..moveTo(-12, 8)
    ..lineTo(-6, 1)
    ..moveTo(6, 3)
    ..lineTo(14, -6)
    ..moveTo(16, 1)
    ..lineTo(19, -2);

  void _line(Path path, Color color, double width) =>
      c.drawPath(path, _pen(color, width));

  final _limbs = <Path>[];
  final _stitches = Path();

  void _fillLimbs() {
    if (_limbs.isEmpty) return;
    for (final limb in _limbs) {
      c.drawPath(limb, fill);
    }
    _line(_stitches, glow.withValues(alpha: .39), .6);
    _limbs.clear();
  }

  void draw() {
    c.save();
    c.translate(p.center.dx, p.center.dy);
    c.rotate(p.lean);
    c.scale(p.scale * p.breadth, p.scale * p.height);
    _arm(p.local(p.previous), -1);
    _arm(p.local(p.next), 1);
    _feet();
    // Ink the contour once, then join each limb to the silhouette without
    // a hard line across the shoulder or hip.
    for (final limb in _limbs) {
      c.drawPath(limb, outerInk);
      c.drawPath(limb, innerInk);
    }
    if (p.kind == _Dancer.lamp) _fillLimbs();
    switch (p.kind) {
      case _Dancer.mouse:
        _mouse();
      case _Dancer.hat:
        _hat();
      case _Dancer.tea:
        _tea();
      case _Dancer.book:
        _book();
      case _Dancer.lamp:
        _lamp();
    }
    c.restore();
  }

  void _arm(Offset hand, double side) {
    final x = facing * side;
    final y = turn * -side;
    final base = switch (p.kind) {
      _Dancer.lamp => Offset(3 * x, y * 18),
      _Dancer.hat => Offset(13 * x, 9 + y * 5),
      _Dancer.mouse => Offset(14 * x, 6 + y * 5),
      _ => Offset(13 * x, 3 + y * 7),
    };
    final d = hand - base;
    final normal = Offset(-d.dy, d.dx) / d.distance;
    // Follow the curve of the orbit as arms lengthen on tall screens.
    final radial = hand - p.local(Offset.zero);
    final bow = radial * (.15 * d.distance / radial.distance);
    final elbow = base + d * .5 + bow + Offset(0, 6 + 5 * side * p.step);
    // Both wrists arrive at their shared projected depth.
    final jointDepth = math.sin(
      p.angle + side * math.pi / _Dancer.values.length,
    );
    final wrist =
        normal * (2.35 * p.view.zoom(jointDepth) / p.view.zoom(p.depth));
    final a = base + normal * 6.4, b = hand + wrist;
    final e = base - normal * 6.4, f = hand - wrist;
    final outer = elbow + normal * 3, inner = elbow - normal * 3;
    final tangent = d / d.distance;
    final palm = hand + tangent * 5;
    for (final t in [.5, .57, .64, .71]) {
      final mid =
          base * ((1 - t) * (1 - t)) +
          elbow * (2 * t * (1 - t)) +
          hand * (t * t);
      final slash = normal * 2.1 - tangent * 2.5;
      _stitches
        ..moveTo(mid.dx - slash.dx, mid.dy - slash.dy)
        ..lineTo(mid.dx + slash.dx, mid.dy + slash.dy);
    }
    _limbs.add(
      Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(outer.dx, outer.dy, b.dx, b.dy)
        ..quadraticBezierTo(palm.dx, palm.dy, f.dx, f.dy)
        ..quadraticBezierTo(inner.dx, inner.dy, e.dx, e.dy)
        ..close(),
    );
  }

  void _feet() {
    final lamp = p.kind == _Dancer.lamp;
    for (final side in [-1.0, 1.0]) {
      final kick = math.max(0.0, side * math.cos(p.beat - .38));
      final spread = (lamp ? 7 : 11) * (1 - .23 * turn.abs());
      final foot = Offset(side * spread, (lamp ? 21 : 13) + 2 * side * turn);
      final end = (lamp ? 11 : 17) + 1.7 * p.hop;
      final angle = -side * (.17 + 1.15 * kick) + turn * .21;
      final transform = Matrix4.identity()
        ..translateByDouble(foot.dx, foot.dy, 0, 1)
        ..rotateZ(angle);
      _limbs.add(
        (Path()
              ..moveTo(-4, -3)
              ..quadraticBezierTo(-3.6, 5, -3, end)
              ..cubicTo(-3, end + 6, 6, end + 4, 4, end - .5)
              ..quadraticBezierTo(2, 6, 5, -3)
              ..close())
            .transform(transform.storage),
      );
    }
  }

  // Looking at the centre: the far eye slips out of sight around the
  // silhouette before the near eye. The closest dancer shows its back.
  void _eyes(double y, double radius, {bool happy = false, double width = 20}) {
    final blink = math.pow(
      math.max(0.0, math.cos(p.beat * .5 + 1.6 * p.kind.index)),
      120,
    );
    for (final side in [-1.0, 1.0]) {
      final far = side * turn > 0;
      final visibility = ((facing + (far ? -.4 : .52)) * 5.4).clamp(0.0, 1.0);
      if (visibility == 0) continue;
      final r = radius * (.925 - .11 * (side * turn * 2).clamp(-1.0, 1.0));
      final spread = (facing * 1.4).clamp(.14, 1.0);
      final x = turn * width * (.82 - .39 * spread) + side * r * 1.28 * spread;
      final smile = happy
          ? ((facing - .28) * 4).clamp(0.0, 1.0)
          : blink.toDouble();
      c.save();
      c.translate(x, y + side * .52);
      c.scale(visibility * (1 - .21 * turn.abs()), visibility);
      if (smile > .02) {
        _line(
          Path()
            ..moveTo(-r, 0)
            ..quadraticBezierTo(0, -r * 1.6, r, 0),
          glow.withValues(alpha: smile),
          1.9,
        );
      }
      if (smile < .97) {
        c.scale(1, 1 - smile);
        c.drawCircle(Offset.zero, r, Paint()..color = glow);
        c.translate((turn * .28 + .11 * math.sin(p.beat)) * r, .19 * r);
        final pupil = Path();
        for (int j = 0; j < 10; j++) {
          final a = j * _tau / 10 - math.pi / 2;
          final size = r * (.64 + ink.star * (j.isEven ? .2 : -.28));
          if (j == 0) {
            pupil.moveTo(0, -size);
          } else {
            pupil.lineTo(size * math.cos(a), size * math.sin(a));
          }
        }
        c.drawPath(pupil..close(), Paint()..color = const Color(0xff160e2b));
      }
      c.restore();
    }
  }

  void _mouse() {
    // The shell is viewed from above, so the split buttons, notched roller
    // and cable remain legible even on the back half of the turn.
    final split = turn * 7;
    final cord = Path()
      ..moveTo(split, -20)
      ..cubicTo(split - 1, -34, -23 + sway * 3, -23, -22 + sway * 3, -34)
      ..quadraticBezierTo(
        -21 + sway * 3,
        -41,
        -11 + sway * 6,
        -39 + 2 * p.step,
      );
    _line(cord, ink.edge, 3.7);
    _line(cord, ink.rim, 1.55);
    _shape(
      Path()
        ..moveTo(-24, 1)
        ..cubicTo(-24, -13, -17, -22, -3, -22)
        ..cubicTo(12, -23, 22, -17, 24, -1)
        ..cubicTo(27, 15, 15, 22, 0, 22)
        ..cubicTo(-16, 22, -26, 15, -24, 1)
        ..close(),
      hatch: true,
    );
    final seams = Path()
      ..moveTo(split, -21.6)
      ..lineTo(split, -2.1)
      ..moveTo(-23.5, -5)
      ..quadraticBezierTo(split, .6, 23.5, -5);
    _line(seams, ink.dark, 2.6);
    _line(seams, Color.lerp(ink.rim, _paper, .28)!, 1.12);
    final wheel = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(split, -13), width: 6.5, height: 12.4),
      const Radius.circular(3),
    );
    c.drawRRect(wheel, _pen(ink.dark, 3.1));
    c.drawRRect(wheel, Paint()..color = ink.rim);
    c.drawRRect(wheel, _pen(glow, 1.05));
    for (int i = -1; i <= 1; i++) {
      final y = -13.0 + 2.65 * i;
      c.drawLine(Offset(split - 2, y), Offset(split + 2, y), _pen(ink.dark, 1));
    }
    _eyes(9, 4.5, happy: true, width: 15.5);
  }

  void _hat() {
    final tip = 3 * sway;
    final curl = 7 * facing;
    final brim = 9 - 2.8 * facing;
    _shape(
      Path()
        ..moveTo(-30, 9)
        ..cubicTo(-29, 1, 20, 0, 30, 8)
        ..cubicTo(35, 21, -32, 24, -30, 9)
        ..close(),
      solid: ink.dark,
    );
    _shape(
      Path()
        ..moveTo(-31, 9)
        ..cubicTo(-30, 5, -23, 8, -19, 1)
        ..cubicTo(-12, -16, -6, -29, 7 + curl, -29)
        ..cubicTo(18 + curl, -29, 15 + curl, -18 + tip, 24 + curl, -21 + tip)
        ..quadraticBezierTo(21 + curl, -12 + tip, 13 + curl * .57, -21)
        ..cubicTo(11, -25, 12, -6, 19, 1)
        ..cubicTo(22, 6, 30, 4, 31, 9)
        ..cubicTo(21, brim + 6, -13, brim + 6, -31, 9)
        ..close(),
      hatch: true,
    );
    _line(
      Path()
        ..moveTo(-28, 9)
        ..quadraticBezierTo(1, brim + 8, 29, 9),
      glow,
      1,
    );
    _eyes(-3, 5.37, width: 12.6);
    if (facing > .08) {
      final pen = _pen(glow.withValues(alpha: facing), 1.25);
      for (int i = 0; i < 3; i++) {
        final a = -2.8 + .44 * i;
        final d = Offset(math.cos(a), math.sin(a));
        const origin = Offset(-13, -12);
        c.drawLine(origin + d * 5, origin + d * (8 + 2 * p.hop), pen);
      }
    }
  }

  void _tea() {
    // The handle passes behind the cup when the other side comes into view.
    if (turn.abs() > .04) {
      c.save();
      c.scale(-turn, 1);
      final handle = Path()
        ..moveTo(16, -6)
        ..cubicTo(38, -22, 38, 11, 13, 10);
      _line(handle, ink.edge, 4.6 + outerWidth);
      _line(handle, ink.rim, 4.6 + stroke);
      _line(handle, ink.mid, 4.6);
      c.restore();
    }
    _shape(
      Path()
        ..moveTo(-22, -13)
        ..cubicTo(-23, 6, -17, 19, -4, 20)
        ..cubicTo(14, 23, 23, 8, 22, -13)
        ..quadraticBezierTo(0, -25, -22, -13)
        ..close(),
      hatch: true,
    );
    final lip = Rect.fromCenter(
      center: const Offset(0, -13),
      width: 44,
      height: 13 - 3 * facing,
    );
    c.drawOval(lip, Paint()..color = ink.dark);
    c.drawOval(lip, _pen(ink.rim, 1.4));
    c.drawArc(lip, .25, 2.65, false, _pen(glow, 1.05));
    // A quiet horizontal meniscus, with steam curling independently above.
    _line(
      Path()
        ..moveTo(-15, -11)
        ..quadraticBezierTo(-9, -13, 5, -12),
      const Color(0xffa05548),
      1.14,
    );
    for (final i in [0, 1]) {
      final s = 4 * math.sin(2 * p.beat - .9 * i);
      _line(
        Path()
          ..moveTo(1 + i * 2.3, -15)
          ..cubicTo(-11 + s, -25, 11 + s, -27, 3 + s, -36 + i * 5),
        glow.withValues(alpha: .82 - .42 * i),
        1 - i * .35,
      );
    }
    _eyes(2, 4.9, width: 20.5);
  }

  void _book() {
    // The spine slides across the cover, and the two page blocks change
    // their apparent widths as the book turns through profile.
    final spine = turn * 12;
    final flick = 5 * sway;
    final tail = Path()
      ..moveTo(spine, -12)
      ..cubicTo(
        spine + 3,
        -30,
        spine + 14 + flick,
        -19,
        spine + 17 + flick,
        -31,
      )
      ..cubicTo(spine + 14 + flick, -26, spine - 5, -30, spine, -12);
    _line(tail, glow, 1.6);
    c.drawPath(tail, Paint()..color = const Color(0xffff4e76));
    for (final sign in [-1, 1]) {
      final w = (27 - 7 * turn.abs()) * sign;
      final m = (spine + w) / 2;
      final half = Path()
        ..moveTo(spine, -11)
        ..quadraticBezierTo(m - 2 * sign, -24, w, -19)
        ..lineTo(w * .85, 16)
        ..quadraticBezierTo(m, 13, spine * .78, 22)
        ..close();
      _line(
        Path()
          ..moveTo(spine, -12)
          ..quadraticBezierTo(m, -27, w * .92, -21),
        glow,
        3.2,
      );
      _shape(half, hatch: true);
      _line(
        Path()
          ..moveTo(spine, -11)
          ..quadraticBezierTo(m - 2 * sign, -24, w, -19),
        glow,
        1,
      );
    }
    _line(
      Path()
        ..moveTo(spine, -10)
        ..lineTo(spine * .78, 21),
      ink.dark,
      3.2,
    );
    _eyes(1, 4.4, width: 18);
  }

  void _lamp() {
    _shape(
      Path()
        ..moveTo(-19, 21)
        ..cubicTo(-18, 10, 17, 11, 19, 21)
        ..cubicTo(15, 27, -14, 27, -19, 21)
        ..close(),
      hatch: true,
    );
    final neck = Path()
      ..moveTo(0, 17)
      ..quadraticBezierTo(-9 * turn, 4, 0, -10);
    _line(neck, ink.edge, 8.4 + outerWidth);
    _line(neck, ink.rim, 8.4 + stroke);
    _line(neck, ink.mid, 8.4);
    c.save();
    c.translate(0, -6);
    c.rotate(.11 * sway);
    _shape(
      Path()
        ..moveTo(-27, 4)
        ..cubicTo(-24, -24, 19, -33, 27, 4)
        ..quadraticBezierTo(0, 16, -27, 4)
        ..close(),
      hatch: true,
    );
    _wash(c, const Offset(0, 5), 32, 14, const Color(0x71ffae44));
    final light = Rect.fromCenter(
      center: const Offset(0, 5),
      width: 51,
      height: 8 + 2.5 * facing,
    );
    c.drawOval(light, Paint()..color = const Color(0xffffae54));
    c.drawOval(light.deflate(1.35), Paint()..color = glow);
    _eyes(-6, 4.46, width: 21);
    c.restore();
  }
}
