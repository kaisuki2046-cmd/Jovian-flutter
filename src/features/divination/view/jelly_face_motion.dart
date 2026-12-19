part of 'jelly_assistant.dart';

// A quick close, a short pause and a slower opening on the existing 12s clock.
double _blinkAt(double idle) {
  final ms = idle * 12000;
  for (final start in const [2360, 6910, 10200]) {
    final t = ms - start;
    if (t < 0 || t >= 225) continue;
    if (t < 74) return Curves.easeIn.transform(t / 74);
    if (t < 109) return 1;
    return 1 - Curves.easeOut.transform((t - 109) / 116);
  }
  return 0;
}

// Tight bounds on the 640px portrait, excluding blush, symbols and the mouth.
const _eyes = {
  JellyExpression.laugh: [
    Rect.fromLTRB(212, 363, 266, 420),
    Rect.fromLTRB(370, 363, 423, 420),
  ],
  JellyExpression.wink: [Rect.fromLTRB(220, 364, 271, 418)],
  JellyExpression.surprise: [
    Rect.fromLTRB(219, 368, 271, 422),
    Rect.fromLTRB(367, 368, 417, 422),
  ],
  JellyExpression.puzzled: [
    Rect.fromLTRB(208, 359, 266, 422),
    Rect.fromLTRB(364, 321, 422, 384),
  ],
  JellyExpression.love: [
    Rect.fromLTRB(200, 343, 270, 418),
    Rect.fromLTRB(370, 343, 441, 418),
  ],
  JellyExpression.excited: [
    Rect.fromLTRB(213, 362, 265, 419),
    Rect.fromLTRB(375, 362, 426, 419),
  ],
};

void _drawBlink(
  Canvas c,
  Rect portrait,
  ui.Image image,
  JellyExpression face,
  _JellyFrame state,
) {
  final eyes = _eyes[face];
  if (eyes == null) return;
  final closed = state.blink;
  c.save();
  c.translate(portrait.left, portrait.top + portrait.height * state.breath);
  c.scale(portrait.width / 640);
  final paint = Paint()..filterQuality = FilterQuality.medium;
  for (final eye in eyes) {
    final left = eye.center.dx < 320;
    final skin = Paint()
      ..shader = ui.Gradient.linear(
        eye.topCenter,
        eye.bottomCenter,
        left
            ? const [Color(0xfff5f1fa), Color(0xfff0ecf7)]
            : const [Color(0xfff1edf8), Color(0xffece8f5)],
      );
    c.drawRRect(
      RRect.fromRectAndRadius(eye, Radius.circular(eye.width * .32)),
      skin,
    );
    final y = eye.center.dy + closed * eye.height * .08;
    if (closed < .97) {
      c.drawImageRect(
        image,
        eye,
        Rect.fromCenter(
          center: Offset(eye.center.dx, y),
          width: eye.width,
          height: eye.height * (1 - closed),
        ),
        paint,
      );
    }
    if (closed > .73) {
      final lid = Path()
        ..moveTo(eye.left + 4, y - 5)
        ..quadraticBezierTo(eye.center.dx, y + 12, eye.right - 4, y - 5);
      c.drawPath(
        lid,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 7
          ..color = const Color(
            0xff241f26,
          ).withValues(alpha: (closed - .73) / .27),
      );
    }
  }
  c.restore();
}

void _drawCryingMouth(Canvas c, Rect portrait, _JellyFrame state) {
  final t = state.effect;
  final envelope = math.min(t, 1 - t) * 8;
  final sob = envelope.clamp(0.0, 1.0) * (.73 + .27 * math.sin(t * _turn * 5));
  if (sob < .01) return;
  final mouth = _project(state.project(const Offset(.497, .625)), portrait);
  c.save();
  c.translate(mouth.dx, mouth.dy);
  c.scale(portrait.width / 640);
  // Replace the original frown, keeping its corners fixed as the lip opens.
  const center = Offset(0, 6);
  c.drawCircle(
    center,
    35,
    Paint()
      ..shader = ui.Gradient.radial(
        center,
        35,
        const [Color(0xfff3eef8), Color(0xfff3eef8), Color(0x00f3eef8)],
        const [0, .73, 1],
      ),
  );
  final lower = -4 + 37 * sob;
  final lip = Path()
    ..moveTo(-16, 11)
    ..cubicTo(-10, -4, 10, -4, 16, 11)
    ..cubicTo(13, lower, -13, lower, -16, 11)
    ..close();
  c.drawPath(lip, Paint()..color = const Color(0xff762f46));
  c.save();
  c.clipPath(lip);
  c.drawOval(
    const Rect.fromLTWH(-15, 10, 30, 22),
    Paint()..color = const Color(0xffff9db3),
  );
  c.restore();
  c.drawPath(
    lip,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 6
      ..color = const Color(0xff261e26),
  );
  c.restore();
}

void _drawTears(Canvas c, Rect portrait, _JellyFrame state) {
  final time = state.effect * 3.9;
  for (final side in [-1, 1]) {
    final origin = _project(
      state.project(Offset(side < 0 ? .346 : .646, .651)),
      portrait,
    );
    final blush = portrait.width * .067;
    c.drawCircle(
      origin,
      blush,
      Paint()
        ..shader = ui.Gradient.radial(origin, blush, [
          const Color(
            0xffff9fb2,
          ).withValues(alpha: .32 * math.sin(time / 3.9 * math.pi)),
          const Color(0x00ff9fb2),
        ]),
    );
    for (var i = 0; i < 4; i++) {
      final t = (time - i * .84 - (side < 0 ? 0 : .25)) / 1.03;
      if (t <= 0 || t >= 1) continue;
      final fall = t * t;
      final center =
          origin +
          Offset(side * .032 * math.sin(t * math.pi * .68), .29 * fall) *
              portrait.width;
      final alpha = (math.min(t * 6, (1 - t) * 4)).clamp(0.0, 1.0);
      final r = portrait.width * (i.isEven ? .022 : .018) * (.65 + .35 * alpha);
      c.save();
      c.translate(center.dx, center.dy);
      c.scale(r, r * (1 + .35 * t));
      final drop = Path()
        ..moveTo(0, -1.65)
        ..cubicTo(-.12, -.95, -1, -.55, -1, .13)
        ..cubicTo(-1, 1.42, 1, 1.42, 1, .13)
        ..cubicTo(1, -.55, .12, -.95, 0, -1.65);
      c.drawPath(
        drop,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(-.45, -1),
            const Offset(.4, 1),
            [
              const Color(0xffbdefff).withValues(alpha: alpha),
              const Color(0xff61b7fc).withValues(alpha: .94 * alpha),
              const Color(0xffc9ecff).withValues(alpha: alpha),
            ],
            const [0, .63, 1],
          ),
      );
      c.drawPath(
        drop,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .09
          ..color = Colors.white.withValues(alpha: .9 * alpha),
      );
      c.drawOval(
        const Rect.fromLTWH(-.64, -.41, .42, .64),
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
      c.restore();
    }
  }
}

// The glossy heart on the 640px love sheet. Trim a stray mark in its lower left.
const _heartTile = Rect.fromLTRB(394, 194, 478, 274);
final _heartClip = Path()
  ..moveTo(-42, -40)
  ..lineTo(42, -40)
  ..lineTo(42, 40)
  ..lineTo(-14, 40)
  ..lineTo(-42, 12)
  ..close();

void _drawHearts(Canvas c, Rect portrait, ui.Image sheet, _JellyFrame state) {
  final paint = Paint()..filterQuality = FilterQuality.medium;
  void heart(Offset point, double scale, double tilt, double opacity) {
    if (opacity <= 0 || scale <= 0) return;
    final center = _project(point, portrait);
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(tilt);
    c.scale(portrait.width / 640 * scale);
    c.clipPath(_heartClip);
    paint.color = Colors.white.withValues(alpha: opacity);
    c.drawImageRect(
      sheet,
      _heartTile,
      const Rect.fromLTRB(-42, -40, 42, 40),
      paint,
    );
    c.restore();
  }

  // Grow the original forehead heart into place. It stays when motion stops.
  final time = state.effect;
  final opening = (time * 7).clamp(0.0, 1.0);
  final pop = Curves.easeOutBack.transform(opening);
  final anchor = (_heartTile.center + JellyExpression.love.shift) / 640;
  heart(state.project(anchor) + Offset(0, .053 * (1 - pop)), pop, 0, opening);
  if (time >= 1) return;

  // Stagger the lift from alternate cheeks and keep the arcs below the bubble.
  for (final (delay, origin, endX, size) in const [
    (.06, Offset(.23, .54), .055, .68),
    (.18, Offset(.80, .54), .95, .52),
    (.31, Offset(.34, .45), .23, .48),
    (.45, Offset(.78, .54), .88, .76),
    (.59, Offset(.21, .54), .08, .58),
  ]) {
    final t = (time - delay) / .41;
    if (t <= 0 || t >= 1) continue;
    final side = origin.dx < .5 ? -1.0 : 1.0;
    final start = state.project(origin);
    final drift = math.sin(t * _turn);
    final point =
        Offset.lerp(start, Offset(endX, .11), t)! +
        Offset(side * .021 * drift, 0);
    final growth = Curves.easeOutBack.transform((t * 4).clamp(0.0, 1.0));
    final fade = math.min(t * 7, (1 - t) * 3.5).clamp(0.0, 1.0);
    heart(point, size * growth, side * .18 - .21 + drift * .16, fade);
  }
}
