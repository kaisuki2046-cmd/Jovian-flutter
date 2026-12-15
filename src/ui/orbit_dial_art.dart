part of 'orbit_dial.dart';

class _OrbitArt extends CustomPainter {
  const _OrbitArt(this.layer, this.colors, this.sign, this.style);

  final _OrbitLayer layer;
  final OrbitColors colors;
  final ZodiacOrbit? sign;
  final _ZodiacStyle? style;

  static const _canvasExtent = 256.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final extent = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - extent) / 2, (size.height - extent) / 2);
    canvas.scale(extent / _canvasExtent);
    switch (layer) {
      case _OrbitLayer.base:
        _paintBase(canvas);
      case _OrbitLayer.outer:
        _paintOuter(canvas);
      case _OrbitLayer.inner:
        _disc(
          canvas,
          const Offset(92.66, 134.87),
          4.7,
          colors.planet,
          colors.core,
          2,
        );
      case _OrbitLayer.foreground:
        _paintForeground(canvas);
    }
    canvas.restore();
  }

  void _paintBase(Canvas canvas) {
    const center = Offset(128, 128);
    _disc(
      canvas,
      center,
      80,
      colors.disc,
      style?.outerTrack ?? colors.ring,
      5.5,
    );
    _disc(
      canvas,
      center,
      57,
      style?.middleDisc ?? colors.core,
      style?.middleTrack ?? colors.planet,
      2.75,
    );
    _disc(
      canvas,
      center,
      36,
      colors.core,
      style?.innerTrack ?? colors.ring,
      3.6,
    );

    if (sign case final symbol?) {
      _paintZodiac(canvas, symbol, style!.glyph);
    } else {
      _paintCompass(canvas, center);
    }

    _disc(
      canvas,
      const Offset(107.57, 181.21),
      8,
      colors.ring,
      colors.core,
      2.8,
    );
    _disc(
      canvas,
      const Offset(138.88, 72.05),
      5.5,
      colors.glint,
      colors.core,
      2.4,
    );
  }

  void _paintCompass(Canvas canvas, Offset center) {
    final compassPoints = Path();
    for (final horizontal in [1.0, -1.0]) {
      for (final vertical in [1.0, -1.0]) {
        compassPoints.addPolygon([
          center + Offset(horizontal * 19.09, vertical * 19.09),
          center + Offset(horizontal * 14, vertical * 17.11),
          center + Offset(horizontal * 12.02, vertical * 12.02),
          center + Offset(horizontal * 17.11, vertical * 14),
        ], true);
      }
    }
    _fill(canvas, compassPoints, colors.ring);
    _fill(
      canvas,
      Path()
        ..moveTo(128, 101)
        ..quadraticBezierTo(132.95, 121.93, 150, 128)
        ..quadraticBezierTo(132.95, 134.07, 128, 155)
        ..quadraticBezierTo(123.05, 134.07, 106, 128)
        ..quadraticBezierTo(123.05, 121.93, 128, 101)
        ..close(),
      colors.star,
    );
  }

  // Each sign is centered at (128, 128) in the original 256-unit dial.
  void _paintZodiac(Canvas canvas, ZodiacOrbit symbol, Color ink) {
    void trace(Path path, double width) {
      canvas.drawPath(path, _stroke(ink, width)..strokeCap = StrokeCap.butt);
    }

    switch (symbol) {
      case ZodiacOrbit.aries:
        _paintAries(canvas, ink);
      case ZodiacOrbit.leo:
        trace(
          Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(119.8, 131),
                width: 15.8,
                height: 15.8,
              ),
            )
            ..moveTo(119, 123)
            ..cubicTo(116.5, 111.6, 121.5, 105.8, 129.1, 105.8)
            ..cubicTo(137.1, 105.8, 141.8, 112.4, 140.8, 121)
            ..cubicTo(140.2, 127.3, 136.3, 133.6, 135.1, 139.9)
            ..cubicTo(133.7, 147.2, 136.6, 151.6, 144.9, 148.4),
          4.8,
        );

      case ZodiacOrbit.virgo:
        trace(
          Path()
            ..moveTo(108.9, 107.7)
            ..quadraticBezierTo(112, 113, 112, 119.4)
            ..lineTo(112, 140.5)
            ..moveTo(112, 119.4)
            ..quadraticBezierTo(114.9, 113, 119.7, 108.2)
            ..lineTo(121.4, 108.2)
            ..quadraticBezierTo(124.1, 112.3, 124.1, 117.7)
            ..lineTo(124.1, 140.5)
            ..moveTo(124.1, 119.4)
            ..quadraticBezierTo(127.1, 113, 131.7, 108.2)
            ..lineTo(133.4, 108.2)
            ..quadraticBezierTo(136.1, 112, 136.1, 117.5)
            ..lineTo(136.1, 140)
            ..cubicTo(136.1, 144.2, 137.1, 147.4, 139.7, 150)
            ..moveTo(136.1, 124.6)
            ..quadraticBezierTo(138.7, 118.7, 142.7, 116.1)
            ..lineTo(144.3, 116.1)
            ..cubicTo(151, 129, 143.3, 142.9, 127.8, 146),
          4.1,
        );

      case ZodiacOrbit.venusPisces || ZodiacOrbit.mercuryPisces:
        trace(
          Path()
            ..moveTo(111, 107)
            ..cubicTo(122.5, 121, 122.5, 135, 111, 149)
            ..moveTo(145, 107)
            ..cubicTo(133.5, 121, 133.5, 135, 145, 149)
            ..moveTo(107.5, 128)
            ..lineTo(148.5, 128),
          5.1,
        );

      case ZodiacOrbit.gemini:
        trace(
          Path()
            ..moveTo(109.2, 108.3)
            ..quadraticBezierTo(128, 115.6, 146.8, 108.3)
            ..moveTo(109.2, 147.7)
            ..quadraticBezierTo(128, 140.4, 146.8, 147.7)
            ..moveTo(117.9, 111)
            ..lineTo(117.9, 145)
            ..moveTo(138.1, 111)
            ..lineTo(138.1, 145),
          4.9,
        );

      case ZodiacOrbit.cancer:
        trace(
          Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(116.5, 120.3),
                width: 17.8,
                height: 16.2,
              ),
            )
            ..addOval(
              Rect.fromCenter(
                center: const Offset(139.5, 135.7),
                width: 17.8,
                height: 16.2,
              ),
            )
            ..moveTo(113.2, 112.8)
            ..cubicTo(123, 109.1, 137.1, 109.5, 149.2, 115.1)
            ..moveTo(142.8, 143.2)
            ..cubicTo(133, 146.9, 118.9, 146.5, 106.8, 140.9),
          4.8,
        );

      case ZodiacOrbit.taurus:
        trace(
          Path()
            ..addOval(
              Rect.fromCenter(
                center: const Offset(128, 135.7),
                width: 25.8,
                height: 25.8,
              ),
            )
            ..moveTo(106.7, 108)
            ..cubicTo(119.1, 108, 114.8, 122.8, 128, 122.8)
            ..cubicTo(141.2, 122.8, 136.9, 108, 149.3, 108),
          4.8,
        );

      case ZodiacOrbit.scorpio:
        trace(
          Path()
            ..moveTo(108, 108.8)
            ..quadraticBezierTo(111.1, 114.5, 111.1, 120)
            ..lineTo(111.1, 141)
            ..moveTo(111.1, 120)
            ..quadraticBezierTo(114, 113.8, 118.7, 109.3)
            ..lineTo(120.7, 109.3)
            ..quadraticBezierTo(123.2, 113.3, 123.2, 119.1)
            ..lineTo(123.2, 141)
            ..moveTo(123.2, 120)
            ..quadraticBezierTo(126.1, 113.8, 130.8, 109.3)
            ..lineTo(132.8, 109.3)
            ..quadraticBezierTo(135.3, 113.3, 135.3, 119.1)
            ..lineTo(135.3, 134.5)
            ..quadraticBezierTo(135.3, 144.7, 142, 144.7)
            ..lineTo(145.8, 144.7),
          4.2,
        );
        _fill(
          canvas,
          Path()
            ..moveTo(141.8, 139)
            ..lineTo(149.8, 144.7)
            ..lineTo(141.8, 150.4)
            ..quadraticBezierTo(144.8, 144.7, 141.8, 139)
            ..close(),
          ink,
        );

      case ZodiacOrbit.libra:
        trace(
          Path()
            ..moveTo(106, 132.5)
            ..lineTo(123.2, 132.5)
            ..cubicTo(119.2, 130.3, 117, 127, 117, 122.4)
            ..cubicTo(117, 116.3, 121.9, 111.4, 128, 111.4)
            ..cubicTo(134.1, 111.4, 139, 116.3, 139, 122.4)
            ..cubicTo(139, 127, 136.8, 130.3, 132.8, 132.5)
            ..lineTo(150, 132.5)
            ..moveTo(106, 144.6)
            ..lineTo(150, 144.6),
          4.8,
        );

      case ZodiacOrbit.sagittarius:
        trace(
          Path()
            ..moveTo(108.8, 147.2)
            ..lineTo(146.5, 109.5)
            ..moveTo(123, 109.5)
            ..lineTo(146.5, 109.5)
            ..lineTo(146.5, 133)
            ..moveTo(113.5, 123.5)
            ..lineTo(132.5, 142.5),
          5,
        );

      case ZodiacOrbit.capricorn:
        trace(
          Path()
            ..moveTo(106.6, 107.6)
            ..cubicTo(113.6, 107.6, 115.2, 113.8, 115.2, 121)
            ..lineTo(115.2, 140.8)
            ..moveTo(115.2, 129.6)
            ..quadraticBezierTo(118.3, 115.8, 125.2, 107.5)
            ..lineTo(127.9, 107.5)
            ..quadraticBezierTo(130.9, 111.6, 130.9, 117.4)
            ..lineTo(130.9, 130.4)
            ..cubicTo(130.9, 137.8, 135.5, 142.9, 142.2, 142.9)
            ..cubicTo(151.9, 142.9, 152.3, 131, 142.6, 131)
            ..cubicTo(133.8, 131, 132.4, 149.5, 119.2, 149.5),
          4.2,
        );

      case ZodiacOrbit.aquarius:
        final waves = Path();
        for (final y in [120.0, 136.0]) {
          waves
            ..moveTo(106.4, y + 3.8)
            ..lineTo(117, y - 3.8)
            ..lineTo(120.8, y + 3.8)
            ..lineTo(131.4, y - 3.8)
            ..lineTo(135.2, y + 3.8)
            ..lineTo(145.8, y - 3.8)
            ..lineTo(149.6, y + 3.8);
        }
        trace(waves, 4.6);
    }
  }

  void _paintAries(Canvas canvas, Color ink) {
    _fill(
      canvas,
      Path()
        ..moveTo(116.5, 134.7)
        ..cubicTo(108.2, 134.7, 103.1, 129.1, 103.1, 121.35)
        ..cubicTo(103.1, 113.2, 109.1, 108, 116.6, 108)
        ..cubicTo(122.1, 108, 126.2, 110.65, 128, 115.3)
        ..cubicTo(129.8, 110.65, 133.9, 108, 139.4, 108)
        ..cubicTo(146.9, 108, 152.9, 113.2, 152.9, 121.35)
        ..cubicTo(152.9, 129.1, 147.8, 134.7, 139.5, 134.7)
        ..lineTo(139.5, 129.8)
        ..cubicTo(144.25, 129.8, 147.3, 126.35, 147.3, 121.35)
        ..cubicTo(147.3, 116.6, 143.9, 113, 139.45, 113)
        ..cubicTo(134.25, 113, 130.8, 116.5, 130.8, 122.65)
        ..lineTo(130.8, 151.6)
        ..lineTo(125.2, 151.6)
        ..lineTo(125.2, 122.65)
        ..cubicTo(125.2, 116.5, 121.75, 113, 116.55, 113)
        ..cubicTo(112.1, 113, 108.7, 116.6, 108.7, 121.35)
        ..cubicTo(108.7, 126.35, 111.75, 129.8, 116.5, 129.8)
        ..close(),
      ink,
    );
  }

  void _paintOuter(Canvas canvas) {
    _disc(
      canvas,
      const Offset(191.04, 78.75),
      8.6,
      colors.glint,
      colors.core,
      3,
    );
    _disc(canvas, const Offset(58.72, 168), 7.3, colors.planet, colors.core, 3);
    _disc(
      canvas,
      const Offset(181.53, 187.45),
      11.8,
      colors.planet,
      colors.core,
      2.8,
    );
    _fill(
      canvas,
      Path()
        ..moveTo(178.27, 180.08)
        ..cubicTo(170.21, 186.09, 177.42, 198.09, 186.51, 193.79)
        ..cubicTo(179.9, 193.09, 175.78, 186.24, 178.27, 180.08)
        ..close(),
      colors.core,
    );
  }

  void _paintForeground(Canvas canvas) {
    final arc = Path()
      ..moveTo(112.51, 30.22)
      ..cubicTo(105.11, 31.39, 97.86, 33.4, 90.91, 36.21);
    final flankStar = Path()
      ..moveTo(76.13, 34.42)
      ..quadraticBezierTo(80.7, 39.7, 85.74, 39.38)
      ..quadraticBezierTo(82.8, 43.48, 84.85, 50.16)
      ..quadraticBezierTo(80.28, 44.87, 75.24, 45.2)
      ..quadraticBezierTo(78.18, 41.1, 76.13, 34.42)
      ..close();

    void paintFlank({bool right = false, bool bottom = false}) {
      canvas.save();
      canvas.translate(right ? _canvasExtent : 0, bottom ? _canvasExtent : 0);
      canvas.scale(right ? -1 : 1, bottom ? -1 : 1);
      canvas.drawPath(arc, _stroke(style?.arc ?? colors.glint, 1.8));
      _fill(canvas, flankStar, colors.ring);
      canvas.restore();
    }

    final poleStar = Path()
      ..moveTo(128, 10)
      ..quadraticBezierTo(130.57, 21.33, 138.5, 25)
      ..quadraticBezierTo(130.57, 28.68, 128, 40)
      ..quadraticBezierTo(125.43, 28.68, 117.5, 25)
      ..quadraticBezierTo(125.43, 21.33, 128, 10)
      ..close();
    final poleCenter = Path()
      ..addPolygon(const [
        Offset(128, 20.5),
        Offset(130.15, 25),
        Offset(128, 29.5),
        Offset(125.85, 25),
      ], true);

    paintFlank();
    paintFlank(right: true);
    _fill(canvas, poleStar, colors.star);
    _fill(canvas, poleCenter, style?.poleCore ?? colors.core);
    paintFlank(right: true, bottom: true);
    paintFlank(bottom: true);
    _fill(canvas, poleStar.shift(const Offset(0, 206)), colors.star);
    _fill(
      canvas,
      poleCenter.shift(const Offset(0, 206)),
      style?.poleCore ?? colors.core,
    );

    _disc(
      canvas,
      const Offset(183.95, 138.88),
      12.7,
      colors.star,
      style?.middleDisc ?? colors.core,
      2.8,
    );
    _fill(
      canvas,
      Path()
        ..moveTo(183.95, 129.08)
        ..quadraticBezierTo(185.3, 137.31, 192.35, 138.88)
        ..quadraticBezierTo(185.3, 140.44, 183.95, 148.68)
        ..quadraticBezierTo(182.61, 140.44, 175.55, 138.88)
        ..quadraticBezierTo(182.61, 137.31, 183.95, 129.08)
        ..close(),
      colors.core,
    );
    _fill(
      canvas,
      Path()
        ..moveTo(79.56, 72.56)
        ..quadraticBezierTo(80.66, 78.16, 85.06, 79.56)
        ..quadraticBezierTo(80.66, 80.96, 79.56, 86.56)
        ..quadraticBezierTo(78.46, 80.96, 74.06, 79.56)
        ..quadraticBezierTo(78.46, 78.16, 79.56, 72.56)
        ..close(),
      style?.sparkle ?? colors.planet,
    );
  }

  void _disc(
    Canvas canvas,
    Offset center,
    double radius,
    Color fill,
    Color ink,
    double width,
  ) {
    canvas.drawCircle(center, radius, Paint()..color = fill);
    canvas.drawCircle(center, radius, _stroke(ink, width));
  }

  void _fill(Canvas canvas, Path path, Color color) {
    canvas.drawPath(path, Paint()..color = color);
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(_OrbitArt oldDelegate) =>
      oldDelegate.layer != layer ||
      oldDelegate.colors != colors ||
      oldDelegate.sign != sign ||
      oldDelegate.style != style;
}
