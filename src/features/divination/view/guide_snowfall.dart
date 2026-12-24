part of 'guide_weather_painter.dart';

// A faint, distant treeline fades into the snow.
final _fir = Path()
  ..moveTo(0, 0)
  ..quadraticBezierTo(-.02, .15, -.076, .268)
  ..lineTo(-.042, .253)
  ..quadraticBezierTo(-.067, .35, -.126, .436)
  ..lineTo(-.076, .42)
  ..quadraticBezierTo(-.103, .52, -.162, .602)
  ..lineTo(-.10, .58)
  ..quadraticBezierTo(-.138, .68, -.192, .763)
  ..lineTo(-.139, .747)
  ..quadraticBezierTo(-.178, .868, -.245, .959)
  ..quadraticBezierTo(-.03, 1.009, .238, .971)
  ..quadraticBezierTo(.175, .883, .123, .713)
  ..lineTo(.183, .756)
  ..quadraticBezierTo(.116, .627, .087, .516)
  ..lineTo(.145, .569)
  ..quadraticBezierTo(.087, .455, .053, .338)
  ..lineTo(.101, .366)
  ..quadraticBezierTo(.042, .276, 0, 0)
  ..close();

extension _Snowfall on GuideWeatherPainter {
  void _snowfield(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final unit = math.min(w / 390, h / 760);
    final tree = _dim ? const Color(0xffb6c8ed) : const Color(0xff96a9d0);
    final mist = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(0, 1),
        [
          tree.withValues(alpha: _dim ? .09 : .21),
          tree.withValues(alpha: _dim ? .04 : .10),
          tree.withValues(alpha: 0),
        ],
        const [0, .55, 1],
      );
    for (final side in [0, 1]) {
      for (var i = 0; i < 8; i++) {
        final p = GuideWeatherPainter._samples[i + side * 8];
        final x = (.026 + i * .049 + p.y * .024) * w;
        final height = unit * (124 + 60 * p.x - 10 * i);
        c.save();
        c.translate(side == 0 ? x : w - x, h * (.663 + .028 * p.z) - height);
        c.scale(i.isEven ? height : -height, height);
        c.drawPath(_fir, mist);
        c.restore();
      }
    }

    final bank = _dim ? const Color(0xff94add7) : _cloudTint;
    for (var i = 0; i < 3; i++) {
      final y = h * (.756 + i * .067);
      c.save();
      if (i.isOdd) {
        c.translate(w, 0);
        c.scale(-1, 1);
      }
      c.drawPath(
        Path()
          ..moveTo(0, y - .05 * h)
          ..cubicTo(.24 * w, y - .066 * h, .52 * w, y + .075 * h, w, y)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, y - .04 * h), Offset(0, h), [
            bank.withValues(alpha: _dim ? .32 : .87),
            bank.withValues(alpha: _dim ? .1 : .41),
          ]),
      );
      c.restore();
    }
  }

  static final _crystal = Path()
    ..moveTo(0, 0)
    ..lineTo(0, -1)
    ..moveTo(-.24, -.79)
    ..lineTo(0, -.55)
    ..lineTo(.24, -.79);

  void _fallingSnow(Canvas c, Size s, double t) {
    final w = s.width, h = s.height;
    final unit = (math.min(w, h) / 390).clamp(.2, 1.5);
    final paint = Paint()..strokeCap = StrokeCap.round;
    final count = (w * h / 1650).round().clamp(30, 200);
    final drift = (windy ? 24 : 4) * t;
    for (var i = 0; i < count; i++) {
      final p = GuideWeatherPainter._samples[i];
      final y = (p.y * h + t * (23 + 56 * p.z) * unit) % (h + 36) - 18;
      final x =
          (p.x * w +
                  unit *
                      (drift +
                          12 * math.sin(.69 * t + i) +
                          7 * math.sin(y * .014 + i))) %
              (w + 36) -
          18;
      paint.color = _white.withValues(
        alpha: (.43 + .55 * p.z) * (_dim ? .74 : 1.0),
      );
      if (i % 11 == 0) {
        c.save();
        c.translate(x, y);
        c.rotate(t * .48 + i);
        final r = unit * (4 + 6 * p.z);
        c.scale(r, r);
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = .16;
        for (var j = 0; j < 6; j++) {
          c.drawPath(_crystal, paint);
          c.rotate(_turn / 6);
        }
        c.restore();
      } else {
        paint.style = PaintingStyle.fill;
        c.drawCircle(Offset(x, y), unit * (.9 + p.z * 2.6), paint);
      }
    }
  }
}
