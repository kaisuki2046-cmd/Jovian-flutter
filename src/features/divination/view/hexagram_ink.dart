part of 'hexagram_card.dart';

class _HexagramInkPainter extends CustomPainter {
  const _HexagramInkPainter({
    required this.style,
    required this.pattern,
    required this.moving,
    required this.dark,
    required this.progress,
  });

  final HexagramStyle style;
  final int pattern;
  final int moving;
  final bool dark;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final plum = style == HexagramStyle.meihua;
    final ink = plum
        ? (dark ? const Color(0xffc6e0d8) : const Color(0xff203c39))
        : (dark ? const Color(0xfff1e8d8) : const Color(0xff282420));
    final vermilion = dark ? const Color(0xffffa08c) : const Color(0xffb43f2d);
    canvas.save();
    canvas.scale(size.width / 100, size.height / 82);
    // In the chart, bit zero is the bottom line. Keep the brush texture fixed
    // as the ink is revealed, so dry fibers do not shimmer between frames.
    for (var line = 0; line < 6; line++) {
      final t = ((progress - line * .125) / .375).clamp(0.0, 1.0);
      if (t == 0) break;
      final y = 41 + (2.5 - line) * 12.7;
      final color = moving & (1 << line) != 0 ? vermilion : ink;
      final seed = pattern * 17 + line * 2 + (plum ? 101 : 0);
      canvas.save();
      if (t < 1) {
        canvas.clipRect(
          Rect.fromLTWH(0, 0, 100 * Curves.easeOut.transform(t), 82),
        );
      }
      if (pattern & (1 << line) != 0) {
        _stroke(canvas, 3, 97, y, seed, color, plum);
      } else {
        _stroke(canvas, 3, 43, y, seed, color, plum);
        _stroke(canvas, 57, 97, y, seed + 1, color, plum);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  void _stroke(
    Canvas canvas,
    double left,
    double right,
    double y,
    int seed,
    Color ink,
    bool plum,
  ) {
    final rng = math.Random(seed);
    double jitter() => rng.nextDouble() - .5;
    final length = right - left + jitter() * 1.6;
    final weight = (plum ? 2.8 : 3.45) + jitter() * .7;
    final rise = (plum ? -1.55 : -.7) + jitter() * 1.6;
    canvas.save();
    canvas.translate(left + jitter() * 1.6, y - rise / 2);
    canvas.rotate(math.atan2(rise, length));

    // The brush presses down at the heel, runs lighter through the middle
    // and turns at the tip. The two halves of a yin line get separate strokes.
    final bend = jitter() * 2;
    final heel = weight * (.84 + rng.nextDouble() * .45);
    final tip = weight * (.85 + rng.nextDouble() * .49);
    final waist = (plum ? .48 : .63) + rng.nextDouble() * .24;
    final taper = length * (.07 + rng.nextDouble() * .09);
    final body = Path()
      ..moveTo(-.5, -heel * .54)
      ..lineTo(2, -heel * .88)
      ..quadraticBezierTo(3, -heel * 1.19, taper, -weight * .86)
      ..cubicTo(
        length * .35,
        -weight * waist + bend,
        length * .65,
        -weight * waist,
        length - taper,
        -tip * .93,
      )
      ..quadraticBezierTo(length - 5, -tip * 1.45, length - 2, -tip * .42)
      ..lineTo(length + .25, tip * .49)
      ..quadraticBezierTo(length - 1, tip * 1.21, length - taper, tip * .86)
      ..cubicTo(
        length * .64,
        weight * waist - .42,
        length * .45,
        weight * waist + bend,
        taper,
        heel * .97,
      )
      ..quadraticBezierTo(2, heel * 1.4, 1.15, heel * .51)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          colors: [
            ink,
            ink.withValues(alpha: .89),
            ink.withValues(alpha: .98),
            ink,
          ],
          stops: const [0, .44, .84, 1],
        ).createShader(Rect.fromLTWH(0, -weight, length, weight * 2)),
    );
    final bristle = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < 21; i++) {
      final start = rng.nextDouble() * length * .58;
      final end = start + (length - start) * (.32 + rng.nextDouble() * .65);
      final edge = i < 9;
      final v = edge
          ? (i.isEven ? 1 : -1) * (weight * .91 + jitter() * 1.35)
          : jitter() * weight * 1.5;
      final fiber = Path()
        ..moveTo(start, v + jitter() * .81)
        ..quadraticBezierTo(
          (start + end) / 2,
          v * waist + bend,
          end,
          v + jitter() * .48,
        );
      bristle
        ..strokeWidth = .16 + rng.nextDouble() * .51
        ..color = edge
            ? ink.withValues(alpha: .38 + rng.nextDouble() * .32)
            : (dark ? Colors.black : Colors.white).withValues(
                alpha: .10 + rng.nextDouble() * .38,
              );
      canvas.drawPath(fiber, bristle);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HexagramInkPainter old) =>
      style != old.style ||
      pattern != old.pattern ||
      moving != old.moving ||
      dark != old.dark ||
      progress != old.progress;
}
