part of 'zodiac_emblem.dart';

// Outline, body and reflected light for the hand-drawn stem.
(Color, Color, Color) _stemColors(ZodiacArt sign) => switch (sign) {
  ZodiacArt.aries => (_greenInk, _sage, const Color(0xffcce2a0)),
  ZodiacArt.taurus => (
    _greenInk,
    const Color(0xff97be71),
    const Color(0xffffee9c),
  ),
  ZodiacArt.gemini => (
    const Color(0xff4d5381),
    const Color(0xff9b9ddd),
    const Color(0xffffd9f1),
  ),
  ZodiacArt.cancer => (
    const Color(0xff295960),
    const Color(0xff65bab0),
    const Color(0xffd9f9c9),
  ),
  ZodiacArt.leo => (_ochre, const Color(0xffffb545), const Color(0xfffff4ac)),
  ZodiacArt.virgo => (
    const Color(0xff76512e),
    const Color(0xffd9a552),
    const Color(0xffffec97),
  ),
  ZodiacArt.libra => (
    const Color(0xff525b34),
    const Color(0xffacbe6c),
    const Color(0xfff8f3a3),
  ),
  ZodiacArt.scorpio => (
    const Color(0xff803d48),
    const Color(0xffd97363),
    const Color(0xffffc97c),
  ),
  ZodiacArt.sagittarius => (
    const Color(0xff2d5550),
    const Color(0xff65ad8e),
    const Color(0xffcbebbc),
  ),
  ZodiacArt.capricorn => (
    const Color(0xff325456),
    const Color(0xff7baeb3),
    _ice,
  ),
  ZodiacArt.aquarius => (_blueInk, const Color(0xff84c6e5), _ice),
  ZodiacArt.pisces => (
    const Color(0xff80405c),
    const Color(0xffe89cba),
    const Color(0xffffe0d2),
  ),
};

// Keep the seasonal clusters, leaving one prominent curve or joint clear
// on each sign. Adjacent blossoms use consecutive slots for staggered motion.
extension _SeasonalArrangements on _GardenPen {
  void decorate(ZodiacArt sign) {
    switch (sign) {
      case ZodiacArt.aries:
        leaf(12.7, 39.1, 10.6, -1.9);
        leaf(12.5, 39.2, 10.4, .86, _sage);
        leaf(31.8, 20.1, 14.6, .46);
        leaf(26, 14.5, 13.4, -1, _sage);
        leaf(68.7, 37, 11, -.99);
        daisy(24.7, 14.6, 8.3, _pink);
        daisy(12.4, 40.2, 5.9, _ivory);
        daisy(69.2, 35.4, 5.4, _coral);
        leaf(36, 60, 14.4, -.85);
        leaf(33.3, 69, 11.5, -1.64, _sage);
        daisy(34.3, 61.6, 7.1, const Color(0xfffffae5));
        star(92, 28, 4.7);
        star(12, 65, 5.1);
        daisy(25, 86, 4.6, _pink);
        dot(19.8, 57, 1.4, _coral);
        dot(43.4, 9, 1.5, _yellow);
        stroke(
          Path()
            ..moveTo(84, 35)
            ..lineTo(85, 31.5)
            ..moveTo(90, 38)
            ..lineTo(93.5, 36.1),
          _coral,
          1.66,
        );
      case ZodiacArt.taurus:
        leaf(17, 23, 15, .21);
        leaf(16, 22, 13, -1.25, _sage);
        bell(9, 18, 10, .2);
        bell(18.5, 23, 8.6, -.06);
        leaf(59, 19, 14, .06, _sage);
        leaf(63, 16, 15, 1.43);
        bell(62, 17, 12, -.64);
        leaf(19, 65, 15, -1.3);
        leaf(19, 63, 11, 1.25, _sage);
        bell(16, 60, 11, .54);
        bell(21, 68, 9.4, .12);
        star(37, 13, 4.8);
        star(85, 35, 5);
        star(32, 86, 3.9);
        dot(8, 42, 1.6, _yellow);
        dot(78, 22, 1.35, _coral);
      case ZodiacArt.gemini:
        leaf(19, 16, 14, -.35, _sage);
        leaf(23, 15, 13, 1.03);
        leaf(16, 19, 13, -2.35);
        hydrangea(14.5, 16.5, 1.16);
        leaf(22, 67, 14, -.4);
        leaf(23, 67, 13, 1.85, _sage);
        hydrangea(18, 69, .99);
        floret(32, 84, 4.8, _pink, _roseInk, .45);
        star(10, 45, 4.2);
        star(37, 30, 3.9);
        star(82, 31, 5.4);
        dot(76, 19, 1.55, _coral);
        dot(10, 36, 1.15, _sage);
      case ZodiacArt.cancer:
        leaf(63, 16, 12, .52);
        leaf(65, 18, 12, 1.69, _sage);
        lotus(66, 19, .97, .42);
        leaf(20, 63, 13, -2.46);
        leaf(21, 63, 12, 1.49, _sage);
        lotus(19, 64, 1.02, .25);
        star(39, 41, 4.3);
        star(85, 28, 5.3);
        star(31, 86, 4.15);
        bubbles(76, 37);
        bubbles(9, 79);
      case ZodiacArt.leo:
        leaf(49, 16, 13, .66, _sage);
        leaf(50, 17, 16, 1.55);
        sunflower(51, 17, 8.45);
        leaf(17, 67, 15, -2.36);
        leaf(19, 66, 14, 2.8, _sage);
        sunflower(19, 66, 8.6);
        star(73, 33, 6.2);
        star(88, 21, 3.9);
        star(36, 86, 4.48);
        dot(71, 21, 1.5, _coral);
        dot(9, 38, 1.3, _yellow);
      case ZodiacArt.virgo:
        wheat(40, 18, .86, 1.02);
        leaf(40, 17, 12, -.04, _sage);
        daisy(41, 17, 5.36, const Color(0xffded0ff));
        wheat(32, 67, .88, -1.1);
        wheat(31, 67, 1.06, -1.67);
        daisy(31, 66, 6.3, _ivory);
        leaf(35, 68, 11, 2.65);
        star(71, 16, 4.7);
        star(82, 33, 4.9);
        star(17, 86, 4.4);
        dot(8, 78, 1.34, _sage);
        dot(76, 27, 1.3, _yellow);
      case ZodiacArt.libra:
        osmanthus(23, 18, 1);
        osmanthus(14, 64, .93);
        crescent(70, 13);
        star(77, 25, 3.7);
        star(38, 34, 4.3);
        star(31, 84, 5.1);
        dot(8, 30, 1.53, _yellow);
        dot(83, 39, 1.15, _coral);
      case ZodiacArt.scorpio:
        maple(10.8, 14, .85, -.66, const Color(0xffffb04d));
        maple(14, 57, 1.02, -.37, const Color(0xffe56647));
        maple(29, 78, .62, 1.15, const Color(0xffffbe5b));
        star(62, 13, 5.3);
        star(87, 40, 4.2);
        star(9, 84, 4.5);
        dot(72, 18, 1.3, _coral);
        dot(14, 72, 1.5, _yellow);
      case ZodiacArt.sagittarius:
        holly(46, 14, .91, -.28);
        holly(13, 71, .79, -1.99);
        snow(52, 9.7, 18);
        star(16, 16, 5.2);
        star(83, 24, 4.8);
        star(29, 88, 4.1);
        dot(11, 24, 1.4, _coral);
        dot(91, 34, 1.55, _yellow);
      case ZodiacArt.capricorn:
        pine(15, 26, .83, .72);
        pine(31, 66, .94, -1.27);
        pine(31, 68, 1.08, -2.34);
        snow(46, 29, 16);
        crystal(16, 25, 7.2);
        crystal(31, 66, 6.5);
        crystal(58, 12, 7.4, floating: true);
        star(84, 31, 5.8);
        star(8, 87, 4.1);
        dot(73, 18, 1.33, _yellow);
        dot(6, 73, 1.36, _sage);
      case ZodiacArt.aquarius:
        snow(41, 12.6, 10);
        snow(37, 41.9, 12);
        crystal(66, 17, 7.6);
        crystal(15, 49, 8.5);
        crystal(24, 79, 7, floating: true);
        star(86, 27, 5.2);
        star(40, 33, 3.65);
        star(8, 68, 4.7);
        bubbles(76, 35);
        bubbles(37, 87);
      case ZodiacArt.pisces:
        leaf(17, 20, 14, -1.43, _sage);
        leaf(19, 19, 14, .41);
        cherry(14, 15, 10);
        leaf(18, 64, 13, -1.67);
        leaf(15, 68, 12, 2.23, _sage);
        cherry(16, 67, 8.7);
        cherry(32, 81, 5.7);
        star(38, 23, 4.2);
        star(91, 29, 5.2);
        star(9, 88, 3.8);
        bubbles(75, 28);
        dot(37, 64, 1.45, _coral);
    }
  }

  void osmanthus(double x, double y, double scale) {
    place(x, y, scale, swing: .11);
    leaf(0, 0, 15.4, -.64, _sage);
    leaf(0, 0, 13.6, .98);
    floret(-5, 0, 5.6, _yellow, _ochre, .43);
    floret(3.1, -3.2, 5.55, const Color(0xffffa652), _ochre, .6);
    floret(2, 5.3, 4.9, const Color(0xffffe794), _ochre, .08);
    canvas.restore();
  }

  void bubbles(double x, double y) {
    for (final (dx, dy, r) in [(0.0, 0.0, 2.87), (5.3, 6.5, 1.88)]) {
      final top = y + dy + _next * 2.95;
      dot(x + dx, top, r, _blueInk);
      dot(x + dx, top, r - .77, _ice);
      dot(x + dx - .26 * r, top - .26 * r, .31 * r, paper);
    }
  }

  void snow(double x, double y, double length) {
    final cap = Path()
      ..moveTo(x, y + 2)
      ..cubicTo(x, y - 1.7, x + length * .18, y - 3, x + length * .32, y - 2)
      ..quadraticBezierTo(x + length * .64, y - 7, x + length * .88, y - 1.5)
      ..quadraticBezierTo(x + length * 1.23, y + 1.4, x + length * .9, y + 3.3)
      ..cubicTo(x + length * .56, y + 1.6, x + length * .26, y + 4.7, x, y + 2)
      ..close();
    outline(cap, paper, _blueInk, .87);
  }

  void crescent(double x, double y) {
    place(x, y + 1.65 * _next, 1, swing: .19);
    outline(
      Path()
        ..moveTo(1, -7.4)
        ..cubicTo(-11, -6.5, -7.6, 11, 4, 6.3)
        ..quadraticBezierTo(6.3, 5.4, 7, 3)
        ..cubicTo(-.3, 5.3, -3.6, -2.4, 1, -7.4)
        ..close(),
      _yellow,
      _ochre,
    );
    canvas.restore();
  }
}
