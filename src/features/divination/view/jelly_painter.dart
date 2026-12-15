part of 'jelly_assistant.dart';

class _JellyFacePainter extends CustomPainter {
  _JellyFacePainter({
    required this.expression,
    required this.reaction,
    required this.blink,
    required this.still,
  }) : super(repaint: Listenable.merge([reaction, blink]));

  final _JellyExpression expression;
  final Animation<double> reaction;
  final Animation<double> blink;
  final bool still;

  static const _eyeInk = Color(0xff16151a);
  static const _mouthInk = Color(0xffa34e74);
  static const _cheekInk = Color(0xffd16e98);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // The transparent plate uses this same viewBox and front-view transform.
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / 512, size.height / 512)
      ..translate(-86.22, 25.96)
      ..scale(.71);
    final seconds = still
        ? 0.0
        : reaction.value * expression.duration.inMilliseconds / 1000;
    final gesture = switch (expression) {
      _JellyExpression.squint => _bump(seconds, .26, .28),
      _JellyExpression.happy => _bump(seconds, .40, .46),
      _JellyExpression.surprise => _bump(seconds, .34, .40),
      _ => 0.0,
    };
    _paintBlush(canvas, gesture);
    _paintEye(canvas, const Offset(406, 373), false, gesture);
    _paintEye(canvas, const Offset(558, 373), true, gesture);
    _paintMouth(canvas, gesture);
    if (expression == _JellyExpression.cry) _paintTears(canvas, seconds);
    if (expression == _JellyExpression.happy) _paintStars(canvas, seconds);
    canvas.restore();
  }

  void _paintEye(Canvas canvas, Offset origin, bool mirror, double gesture) {
    canvas
      ..save()
      ..translate(origin.dx, origin.dy);
    if (mirror) canvas.scale(-1, 1);
    if (expression == _JellyExpression.surprise) {
      _stroke(
        canvas,
        Path()
          ..moveTo(-29, -31 - gesture * 9)
          ..lineTo(-14, -39 - gesture * 9),
        _mouthInk,
        7.1,
      );
    }
    canvas.scale(1, _blinkHeight());
    switch (expression) {
      case _JellyExpression.idle:
        _openEye(canvas);
      case _JellyExpression.cry:
        canvas.save();
        canvas.clipRect(const Rect.fromLTRB(-23, -16.5, 23, 25.5));
        _openEye(canvas);
        canvas.restore();
        _stroke(
          canvas,
          Path()
            ..moveTo(-19.5, 19)
            ..quadraticBezierTo(0, 33, 19.5, 19),
          const Color(0xffcde9ff),
          2.8,
        );
      case _JellyExpression.squint:
        canvas.scale(1 + .12 * gesture, 1 - .32 * gesture);
        _stroke(
          canvas,
          Path()
            ..moveTo(-19, -5)
            ..lineTo(14, -15)
            ..moveTo(-15, 11)
            ..lineTo(18, 1),
          _eyeInk,
          9,
        );
      case _JellyExpression.happy:
        canvas.translate(0, -5 * gesture);
        canvas.scale(1 + .08 * gesture, 1);
        _stroke(
          canvas,
          Path()
            ..moveTo(-22, -3)
            ..lineTo(22, -3),
          _eyeInk,
          8.6,
        );
      case _JellyExpression.surprise:
        canvas.scale(1.25 + .05 * gesture, 1.25 + .13 * gesture);
        _stroke(
          canvas,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(0, 2.5), radius: 19.5),
          ),
          _eyeInk,
          7.2,
        );
    }
    canvas.restore();
  }

  double _blinkHeight() {
    if (still) return 1;
    final phase = blink.value;
    if (phase < .34375) {
      return 1 - .92 * Curves.easeInOut.transform(phase / .34375);
    }
    if (phase <= .46875) return .08;
    return .08 + .92 * Curves.easeInOut.transform((phase - .46875) / .53125);
  }

  void _openEye(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 43.2, height: 47.2),
      Paint()..color = _eyeInk,
    );
    canvas.drawCircle(
      const Offset(3.25, -9.25),
      9.45,
      Paint()..color = const Color(0xf7ffffff),
    );
    canvas.drawCircle(
      const Offset(-3.15, 11.4),
      3.55,
      Paint()..color = const Color(0xd6ffffff),
    );
  }

  void _paintBlush(Canvas canvas, double gesture) {
    final intensity = switch (expression) {
      _JellyExpression.squint || _JellyExpression.happy => .55,
      _JellyExpression.surprise => .27,
      _ => 0.0,
    };
    if (intensity == 0) return;
    for (final x in [373.0, 591.0]) {
      final rect = Rect.fromCenter(
        center: Offset(x, 405),
        width: 80,
        height: 51,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xffffa0b8).withValues(alpha: intensity),
              Colors.transparent,
            ],
          ).createShader(rect),
      );
    }
    if (expression != _JellyExpression.happy) return;
    for (final x in [377.0, 587.0]) {
      canvas
        ..save()
        ..translate(x, 403 - 2 * gesture)
        ..scale((x < 482 ? 1 : -1) * (1 + .08 * gesture), 1 + .08 * gesture);
      _stroke(
        canvas,
        Path()
          ..moveTo(-14, 4)
          ..lineTo(-9, -5)
          ..moveTo(-1, 5)
          ..lineTo(4, -4)
          ..moveTo(12, 5)
          ..lineTo(17, -4),
        _cheekInk.withValues(alpha: .77 + .23 * gesture),
        6.5,
      );
      canvas.restore();
    }
  }

  void _paintMouth(Canvas canvas, double gesture) {
    canvas
      ..save()
      ..translate(482, 385);
    final path = Path();
    var color = _mouthInk;
    var width = 7.0;
    switch (expression) {
      case _JellyExpression.idle:
        path
          ..moveTo(-14, -3)
          ..cubicTo(-6, 7, 6, 7, 14, -3);
      case _JellyExpression.squint:
        canvas.scale(1 + .24 * gesture, 1 - .09 * gesture);
        width = 7.5;
        path
          ..moveTo(-6, -12)
          ..cubicTo(11, -13, 13, -1, 0, 0)
          ..cubicTo(13, 1, 11, 13, -6, 12);
      case _JellyExpression.cry:
        color = _eyeInk;
        width = 5.5;
        path
          ..moveTo(-15, 5)
          ..quadraticBezierTo(-9, -6, 0, -2)
          ..quadraticBezierTo(9, -6, 15, 5);
      case _JellyExpression.happy || _JellyExpression.surprise:
        final happy = expression == _JellyExpression.happy;
        canvas
          ..translate(0, (happy ? -2 : 2) * gesture)
          ..scale(1 + (happy ? .19 : -.10) * gesture, 1 + .13 * gesture);
        path
          ..moveTo(-13, -4)
          ..cubicTo(-13, 6, -4, 8, 0, 0)
          ..cubicTo(4, 8, 13, 6, 13, -4);
    }
    _stroke(canvas, path, color, width);
    canvas.restore();
  }

  void _paintTears(Canvas canvas, double seconds) {
    if (still) {
      _pearl(canvas, const Offset(403, 409), 6.35, 1);
      _pearl(canvas, const Offset(562, 412), 5.65, 1);
      return;
    }
    const starts = [.32, .75, 1.24];
    for (var i = 0; i < starts.length; i++) {
      final progress = (seconds - starts[i]) / .83;
      if (progress < 0 || progress >= 1) continue;
      final x = i.isEven ? 404 + 5 * progress : 560 - 6 * progress;
      final opacity = progress < .68 ? 1.0 : (1 - progress) / .32;
      _pearl(
        canvas,
        Offset(x, 402 + 294 * progress * progress),
        i.isEven ? 6.35 : 5.65,
        opacity,
      );
    }
  }

  void _pearl(Canvas canvas, Offset center, double radius, double opacity) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.38, -.46),
          colors: [
            Colors.white.withValues(alpha: .95 * opacity),
            const Color(0xffe7f7ff).withValues(alpha: .65 * opacity),
            const Color(0xffa5ccf7).withValues(alpha: .53 * opacity),
          ],
        ).createShader(rect),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: .75 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _paintStars(Canvas canvas, double seconds) {
    const colors = [
      Color(0xffd6c6f7),
      Color(0xffa7ddf7),
      Color(0xffe5d2f9),
      Color(0xffb5cef8),
      Color(0xffd0c5f4),
    ];
    for (var i = 0; i < colors.length; i++) {
      final flash = (seconds - i * .22) % 1.1;
      final glow = still ? 1.0 : _bump(flash, .35, .35);
      if (glow <= 0) continue;
      final angle = (28 + i * 72) * math.pi / 180 + seconds * 2 * math.pi / 6.6;
      canvas
        ..save()
        ..translate(482 + 270 * math.cos(angle), 282 + 196 * math.sin(angle))
        ..scale(glow * (i.isEven ? 1 : .75));
      canvas.drawPath(
        _star,
        Paint()..color = colors[i].withValues(alpha: glow),
      );
      canvas.restore();
    }
  }

  static final _star = Path()
    ..moveTo(0, -13)
    ..cubicTo(1.8, -4, 4, -1.8, 13, 0)
    ..cubicTo(4, 1.8, 1.8, 4, 0, 13)
    ..cubicTo(-1.8, 4, -4, 1.8, -13, 0)
    ..cubicTo(-4, -1.8, -1.8, -4, 0, -13)
    ..close();

  static void _stroke(Canvas canvas, Path path, Color color, double width) {
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static double _bump(double time, double peak, double radius) => Curves
      .easeInOut
      .transform((1 - (time - peak).abs() / radius).clamp(0.0, 1.0));

  @override
  bool shouldRepaint(_JellyFacePainter oldDelegate) =>
      oldDelegate.expression != expression ||
      oldDelegate.still != still ||
      oldDelegate.reaction != reaction ||
      oldDelegate.blink != blink;
}
