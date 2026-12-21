part of 'jelly_assistant.dart';

/// Draw in the same 640px coordinate system as the original face sheets.
class _ExpressionEffects {
  _ExpressionEffects(this.c, this.sheet, this.frame);

  final Canvas c;
  final ui.Image sheet;
  final _JellyFrame frame;
  double get time => frame.effect;
  Offset _at(Offset point) => frame.project(point / 640) * 640;

  void paint(Rect portrait, JellyExpression face) {
    c.save();
    c.translate(portrait.left, portrait.top);
    c.scale(portrait.width / 640);
    switch (face) {
      case JellyExpression.laugh:
        _laugh();
      case JellyExpression.angry:
        _angry();
      case JellyExpression.sleepy:
        _sleepy();
      case JellyExpression.puzzled:
        _puzzled();
      case JellyExpression.listening:
        _listening();
      default:
        break;
    }
    c.restore();
  }

  void _stamp(
    Rect source,
    Offset at, {
    double scale = 1,
    double angle = 0,
    double opacity = 1,
  }) {
    if (scale <= 0 || opacity <= 0) return;
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    c.scale(scale);
    c.drawImageRect(
      sheet,
      source,
      source.shift(-source.center),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Colors.white.withValues(alpha: opacity),
    );
    c.restore();
  }

  void _glow(Offset center, double radius, Color color) {
    c.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(center, radius, [
          color,
          color.withAlpha(0),
        ]),
    );
  }

  void _laugh() {
    if (time >= 1) return;
    final beat = .5 - .5 * math.cos(time * _turn * 4);
    final strength = _pulse(time, 0, 1) * (.65 + .35 * beat);
    for (final side in [-1.0, 1.0]) {
      final cheek = _at(Offset(320 + side * 139, 426 - 9 * beat));
      _glow(
        cheek,
        53,
        const Color(0xffff759e).withValues(alpha: .6 * strength),
      );
      final ink = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7
        ..color = const Color(0xfff87d96).withValues(alpha: .8 * strength);
      for (final dx in [-12.0, 0.0, 12.0]) {
        c.drawLine(cheek + Offset(dx + 3, -6), cheek + Offset(dx - 3, 6), ink);
      }
    }
  }

  void _sleepy() {
    // One Z grows as it floats away, then the next one follows its trail.
    if (time >= 1) {
      const pair = Rect.fromLTRB(388, 219, 482, 324);
      _stamp(pair, _at(pair.center));
      return;
    }
    const z = Rect.fromLTRB(423, 220, 481, 279);
    for (var i = 0; i < 4; i++) {
      final t = (time - i * .165) / .505;
      if (t <= 0 || t >= 1) continue;
      final sway = math.sin(t * _turn);
      _stamp(
        z,
        _at(Offset(383 + t * 110 + 5 * sway, 346 - 186 * t)),
        scale: .40 + .60 * Curves.easeOut.transform(t),
        angle: .15 * sway,
        opacity: math.min(t * 5, (1 - t) * 3.6).clamp(0.0, 1.0),
      );
    }
  }

  void _puzzled() {
    const question = Rect.fromLTRB(395, 197, 473, 303);
    final tilt = math.sin(time * _turn * 2) * (1 - time);
    _stamp(
      question,
      _at(question.center + JellyExpression.puzzled.shift) +
          Offset(12 * tilt, -17 * tilt.abs()),
      angle: .43 * tilt,
    );
  }

  void _angry() {
    const mark = Rect.fromLTRB(397, 254, 472, 327);
    final center = _at(mark.center + JellyExpression.angry.shift);
    final beat = math.sin(time * math.pi * 4).abs() * (1 - time);
    _glow(center, 76, const Color(0xffff654e).withValues(alpha: .5 * beat));
    _stamp(mark, center, scale: 1 + .34 * beat, angle: .1 * beat);
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 2; i++) {
        final t = (time - .09 - i * .34 - side * .035) / .4;
        if (t <= 0 || t >= 1) continue;
        final at = _at(Offset(320 + side * (246 + 53 * t), 300 - 135 * t));
        final radius = 10 + 26 * t;
        final opacity = math.sin(t * math.pi);
        _glow(
          at,
          radius * 2.1,
          const Color(0xffcf8398).withValues(alpha: .54 * opacity),
        );
        final cloud = Paint()
          ..color = Colors.white.withValues(alpha: .92 * opacity);
        c.drawCircle(at, radius, cloud);
        c.drawCircle(
          at + Offset(side * radius * .72, -radius * .4),
          radius * .68,
          cloud,
        );
        c.drawCircle(at + Offset(-side * 16, 24), radius * .38, cloud);
      }
    }
  }

  void _listening() {
    // The notes live outside the headband, leaving the forehead clear.
    for (var i = 0; i < 4; i++) {
      final t = (time - i * .19) / .43;
      if (t <= 0 || t >= 1) continue;
      final side = i.isEven ? -1.0 : 1.0;
      final at = _at(
        Offset(320 + side * (268 + 24 * math.sin(t * math.pi)), 280 - 150 * t),
      );
      final opacity = math.sin(t * math.pi);
      final tone = i.isEven ? const Color(0xff9775d4) : const Color(0xff508fcf);
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(.18 + side * .28 * math.sin(t * _turn));
      c.scale(.55 + .55 * opacity);
      final ink = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7
        ..color = tone.withValues(alpha: opacity);
      final stem = Path()
        ..moveTo(5, 8)
        ..lineTo(5, -24)
        ..quadraticBezierTo(7, -17, 20, -14);
      c.drawPath(stem, ink);
      c.drawOval(
        const Rect.fromLTWH(-16, 2, 24, 18),
        ink..style = PaintingStyle.fill,
      );
      c.restore();
    }
  }
}
