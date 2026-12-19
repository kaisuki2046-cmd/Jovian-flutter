part of 'jelly_assistant.dart';

/// The outside edge of the headphone band in 640×640 portrait coordinates.
/// Use the same breathing and touch deformation as the mesh beneath it.
class _JellyPrecipitationPainter extends CustomPainter {
  _JellyPrecipitationPainter(
    this.weather,
    this.bounds,
    this.frame,
    Listenable repaint,
  ) : super(repaint: repaint);

  final JellyPrecipitation weather;
  final Rect bounds;
  final _JellyFrame Function() frame;

  @override
  void paint(Canvas canvas, Size size) {
    if (bounds.isEmpty) return;
    final state = frame();
    canvas.save();
    canvas.translate(bounds.left, bounds.top + bounds.width * .43);
    canvas.scale(bounds.width, bounds.width);
    Offset surface(double x) {
      const radius = .413;
      final y = .096 + radius - math.sqrt(radius * radius - x * x);
      return state.project(Offset(.5 + x, y));
    }

    if (weather == JellyPrecipitation.snow) {
      _snow(canvas, surface);
    } else if (!state.reduced) {
      // Both motion phases follow the same point on the bouncing headphones.
      final storm = weather == JellyPrecipitation.storm;
      final cycles = storm ? 12 : 8;
      const sites = [-.09, .24, -.285, .06, -.19, .16, .0, .31];
      for (var i = 0; i < sites.length; i++) {
        final age =
            ((state.idle * cycles + i / sites.length) % 1) * (12 / cycles) -
            .34;
        if (age > .39) continue;
        final x = sites[i];
        final at = surface(x);
        _splash(canvas, at, x, age, i);
      }
    }
    canvas.restore();
  }

  void _splash(Canvas c, Offset at, double x, double age, int seed) {
    final ink = Paint()..strokeCap = StrokeCap.round;
    final storm = weather == JellyPrecipitation.storm;
    if (age < 0) {
      final d = -age * (storm ? 1.95 : 1.46);
      final end = at + Offset(d * (storm ? .22 : .14), -d);
      final start =
          end + (storm ? const Offset(.027, -.123) : const Offset(.013, -.093));
      ink
        ..strokeWidth = storm ? .013 : .010
        ..shader = ui.Gradient.linear(start, end, const [
          Color(0x00ffffff),
          Color(0xffffffff),
        ]);
      c.drawLine(start, end, ink);
      c.drawCircle(end, storm ? .009 : .006, ink);
      return;
    }
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(math.asin(x / .413));
    if (storm) c.scale(1.22);
    final ripple = (age / .21).clamp(0.0, 1.0);
    if (ripple < 1) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: .125 * ripple,
          height: .028 * ripple,
        ),
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = .006
          ..color = Colors.white.withValues(alpha: 1 - ripple),
      );
    }
    ink.style = PaintingStyle.fill;
    for (var i = 0; i < 5; i++) {
      final speed = .68 + .37 * math.sin(seed * 4.0 + i * 7.9).abs();
      final vx = (i - 2) * .195 + .06 * math.cos(seed + i.toDouble());
      final lift = speed * age - 2.75 * age * age;
      if (lift < 0) continue;
      final point = Offset(vx * age, -lift);
      final alpha = (lift * 36).clamp(0.0, 1.0);
      final r = (i.isEven ? .0085 : .0125) * (1 - age);
      c.drawCircle(
        point,
        r + .0025,
        ink..color = const Color(0xff6fadd7).withValues(alpha: .7 * alpha),
      );
      c.drawCircle(
        point,
        r,
        ink..color = Colors.white.withValues(alpha: alpha),
      );
    }
    c.restore();
  }

  void _snow(Canvas c, Offset Function(double) surface) {
    final ink = Paint();
    for (var i = 0; i <= 60; i++) {
      final x = (i - 30) * .009;
      final at = surface(x);
      final depth =
          .009 + .011 * math.sin(math.pi * i / 60) + .003 * math.sin(i * .73);
      c.drawCircle(at, depth, ink..color = const Color(0xffbed6f5));
      c.drawCircle(
        at - const Offset(0, .004),
        depth,
        ink..color = const Color(0xfff9fdff),
      );
    }
  }

  @override
  bool shouldRepaint(_JellyPrecipitationPainter old) =>
      old.weather != weather || old.bounds != bounds || old.frame != frame;
}
