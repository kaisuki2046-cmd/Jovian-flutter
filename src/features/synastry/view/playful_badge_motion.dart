part of 'playful_report.dart';

// The mechanical press, ink reveal and sound share this one clock.
const _issueMs = 1800;
const _contactMs = 1400;
double _phase(double t, num start, num end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

class _BadgeEntrance extends StatelessWidget {
  const _BadgeEntrance({
    required this.flight,
    required this.design,
    required this.child,
  });
  final Animation<double> flight;
  final StaffDesign design;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return AnimatedBuilder(
      animation: flight,
      child: child,
      builder: (context, card) {
        final t = flight.value * _issueMs;
        if (t >= _issueMs) return card!;
        final fall = _phase(t, 0, 345);
        final catchTime = math.max(0.0, t - 345);
        final bounce =
            20 * math.exp(-catchTime / 103) * math.sin(catchTime / 39);
        final sway = _phase(t, 305, 1230);
        // Two damped oscillations at the clasp. Ease into full size to
        // leave room for the bottom corners on a 320-pixel phone.
        final angle = .115 * (1 - sway) * math.sin(4 * math.pi * sway);
        final press = math.sin(
          math.pi * _phase(t, _contactMs, _contactMs + 110),
        );
        final y = -(1 - fall * fall) * height * .74 + bounce + 5 * press;
        return Transform.translate(
          key: const ValueKey('badge-drop'),
          offset: Offset(0, y),
          child: Transform.rotate(
            key: const ValueKey('badge-swing'),
            angle: angle - .012 * press,
            alignment: const Alignment(0, -.93),
            child: Transform.scale(
              scale: 1 - .076 * (1 - sway) - .017 * press,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  card!,
                  if (t >= 1120)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          key: const ValueKey('badge-press'),
                          painter: _PressPainter(t, design),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BadgeActions extends StatelessWidget {
  const _BadgeActions({required this.flight, required this.child});
  final Animation<double> flight;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: flight,
    child: child,
    builder: (context, controls) {
      final a = Curves.easeOutCubic.transform(
        _phase(flight.value * _issueMs, _contactMs + 80, _issueMs),
      );
      return IgnorePointer(
        ignoring: a < 1,
        child: ExcludeFocus(
          excluding: a < 1,
          child: ExcludeSemantics(
            excluding: a < 1,
            child: Transform.translate(
              offset: Offset(0, 24 * (1 - a)),
              child: Opacity(opacity: a, child: controls),
            ),
          ),
        ),
      );
    },
  );
}

/// Painted outside the PNG boundary, in the same 360 × 344 space as the ID.
class _PressPainter extends CustomPainter {
  const _PressPainter(this.time, this.design);
  final double time;
  final StaffDesign design;

  @override
  void paint(Canvas c, Size size) {
    final scale = size.height / 344;
    c.translate(size.width / 2 - 108 * scale, 275 * scale);
    c.scale(scale);
    final age = time - _contactMs;
    if (age >= 0) _sparkles(c, _phase(age, 0, 380));
    if (age > 236) return;
    final aim = Curves.easeOutCubic.transform(_phase(age, -280, -92));
    final down = Curves.easeInQuad.transform(_phase(age, -95, 0));
    final lift = Curves.easeOutCubic.transform(_phase(age, 54, 236));
    final opacity = _phase(age, -280, -195) * (1 - _phase(age, 80, 225));
    final squash = math.sin(math.pi * _phase(age, 0, 76));
    final shadow = Paint()
      ..color = _badgeInk.withValues(
        alpha: opacity * (.09 + .22 * down) * (1 - lift),
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 84 - 12 * down, height: 31),
      shadow,
    );
    c.translate(
      110 * (1 - aim) + 28 * lift,
      -76 * (1 - aim) - 80 * (1 - down) - 92 * lift,
    );
    c.rotate(.24 * (1 - aim) - .13 + .3 * lift);
    final zoom = 1.35 - .35 * down + .25 * lift;
    c.scale(zoom * (1 + .055 * squash), zoom * (1 - .12 * squash));
    if (opacity < 1) {
      c.saveLayer(
        const Rect.fromLTRB(-50, -112, 50, 28),
        Paint()..color = _white.withValues(alpha: opacity),
      );
    }
    _handle(c);
    if (opacity < 1) c.restore();
  }

  void _handle(Canvas c) {
    final palette = design.palette;
    final paint = Paint();
    void shape(Path path, Color fill, [double line = 2.4]) {
      c.drawPath(
        path,
        paint
          ..style = PaintingStyle.fill
          ..color = fill,
      );
      if (line > 0)
        c.drawPath(
          path,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = line
            ..color = _badgeInk,
        );
    }

    void bar(
      double x,
      double y,
      double w,
      double h,
      double radius,
      Color fill, [
      double weight = 2.4,
    ]) => shape(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(radius),
        ),
      ),
      fill,
      weight,
    );
    // Inked die, bevelled block and a chunky, curved enamel grip.
    bar(-33, -7, 66, 20, 6, design.stamp.art.$2);
    bar(-40, -24, 80, 28, 8, palette.edge);
    bar(-40, -27, 80, 23, 8, palette.frame);
    bar(-33, -22, 17, 4, 2, _paper, 0);
    bar(23, -22, 8, 4, 2, _paper, 0);
    shape(
      Path()
        ..moveTo(-16, -34)
        ..cubicTo(-2, -56, -27, -57, -27, -78)
        ..cubicTo(-27, -108, 27, -108, 27, -78)
        ..cubicTo(27, -57, 2, -56, 16, -34)
        ..close(),
      palette.ribbon,
    );
    c.drawPath(
      Path()
        ..moveTo(-18, -79)
        ..quadraticBezierTo(-17, -89, -6, -91),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4
        ..color = _paper,
    );
    _pixel(c, _heart, -8.75, -82, 2.5, _badgeInk);
    bar(-21, -39, 42, 13, 5, const Color(0xffffd580));
    bar(-16, -36, 10, 3, 1.5, _paper, 0);
  }

  void _sparkles(Canvas c, double t) {
    if (t >= 1) return;
    final open = Curves.easeOutCubic.transform(t);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.6;
    for (var i = 0; i < 10; i++) {
      final a = 2 * math.pi * i / 10 + .1;
      final r = 30 + (i.isEven ? 44 : 31) * open;
      final center = Offset.fromDirection(a, r);
      final color = i.isEven ? const Color(0xffffbd3a) : design.stamp.art.$2;
      paint.color = color.withValues(alpha: 1 - t * t);
      if (i.isEven) {
        c.save();
        c.translate(center.dx, center.dy);
        c.rotate(.8 * open + a);
        final unit = (1.8 + .75 * (i % 3)) * math.sin(math.pi * t);
        _pixel(c, _star, -4.5 * unit, -4.5 * unit, unit, paint.color);
        c.restore();
      } else {
        c.drawLine(center, Offset.fromDirection(a, r + 13 * (1 - t)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PressPainter oldDelegate) =>
      oldDelegate.time != time || oldDelegate.design != design;
}
