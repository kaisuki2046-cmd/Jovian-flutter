part of 'jelly_outfit.dart';

// The origin is the center of each ear cup. Positive x points toward the
// face on both sides. Only the bow is drawn in whole-portrait coordinates.
extension _ZodiacEarClips on JellyOutfitPainter {
  static const _honey = Color(0xffffbd48);
  static const _milk = Color(0xfffff3db);
  static const _mint = Color(0xff61d4ae);
  static const _peach = Color(0xffff8e84);
  static const _blue = Color(0xff69c9fb);
  static const _lilac = Color(0xffae8dfd);
  static const _shine = Color(0xceffffff);
  static const _ink = Color(0xff573750);

  // Rounded enamel, with a darker turned edge and a small contact shadow.
  void _enamel(Canvas c, Path p, Color dye) {
    final rim = Color.lerp(dye, _ink, .32)!;
    _fabric(c, p, [
      Color.lerp(dye, Colors.white, .74)!,
      Color.lerp(dye, Colors.white, .18)!,
      dye,
      rim,
    ]);
    c.save();
    c.clipPath(p);
    _line(c, p.shift(const Offset(0, 3)), _shine, 4);
    c.restore();
  }

  void _wire(Canvas c, Path p, {double width = 9, Color color = _honey}) {
    _line(
      c,
      p.shift(const Offset(0, 2)),
      Color.lerp(color, _ink, .44)!,
      width + 2,
    );
    _line(c, p, color, width);
    _line(c, p.shift(Offset(0, -width * .21)), _shine, width * .25);
  }

  void _jewelStar(
    Canvas c,
    double x,
    double y,
    double radius,
    Color color, {
    double tilt = 0,
  }) {
    c.save();
    c.translate(x, y);
    c.rotate(tilt);
    final p = Path();
    Offset tip(int i) {
      final a = i * math.pi / 5;
      final r = radius * (i.isOdd ? .59 : 1.14);
      return Offset(math.sin(a) * r, -math.cos(a) * r);
    }

    final start = Offset.lerp(tip(-1), tip(0), .5)!;
    p.moveTo(start.dx, start.dy);
    for (int i = 0; i < 10; i++) {
      final v = tip(i), m = Offset.lerp(v, tip(i + 1), .5)!;
      p.quadraticBezierTo(v.dx, v.dy, m.dx, m.dy);
    }
    _enamel(c, p..close(), color);
    _line(
      c,
      Path()
        ..moveTo(-radius * .22, -radius * .42)
        ..lineTo(-radius * .06, -radius * .67),
      _shine,
      radius * .1,
    );
    c.restore();
  }

  void _petal(
    Canvas c,
    double x,
    double y,
    double rotation,
    double length,
    double width,
    Color color,
  ) {
    c.save();
    c.translate(x, y);
    c.rotate(rotation);
    _enamel(
      c,
      Path()
        ..moveTo(0, 0)
        ..cubicTo(
          -width,
          -length * .27,
          -width * .37,
          -length * .88,
          0,
          -length,
        )
        ..cubicTo(width * .43, -length * .84, width, -length * .27, 0, 0)
        ..close(),
      color,
    );
    _line(
      c,
      Path()
        ..moveTo(0, -length * .15)
        ..lineTo(0, -length * .57),
      _shine,
      3,
    );
    c.restore();
  }

  // A soft chamfer outside the enamel follows the tilt of the headphones.
  void _cup(Canvas c, Color tint) {
    c.save();
    c.translate(-7, -2);
    c.rotate(.24);
    final base = Path()..addOval(const Rect.fromLTRB(-45, -77, 45, 77));
    final shade = Color.lerp(tint, const Color(0xff5b437e), .32)!;
    _silk(c, base, [
      shade,
      tint,
      Color.lerp(tint, Colors.white, .64)!,
      tint,
      shade,
    ], depth: 6);
    final inset = Path()..addOval(const Rect.fromLTRB(-37, -68, 37, 68));
    _enamel(c, inset, tint);
    _line(c, inset, const Color(0xffffefc4), 3);
    c.restore();
  }

  void _facet(Canvas c, double x, double y, double size, Color tint) {
    c.save();
    c.translate(x, y);
    c.scale(size / 40);
    final jewel = Path()
      ..moveTo(0, -43)
      ..lineTo(30, -5)
      ..lineTo(0, 43)
      ..lineTo(-30, -5)
      ..close();
    _enamel(c, jewel, tint);
    c.drawPath(
      Path()
        ..moveTo(0, -41)
        ..lineTo(0, 40)
        ..lineTo(-29, -5)
        ..close(),
      Paint()..color = const Color(0x55ffffff),
    );
    c.drawPath(
      Path()
        ..moveTo(0, 41)
        ..lineTo(0, 2)
        ..lineTo(29, -5)
        ..close(),
      Paint()..color = const Color(0x40653a85),
    );
    _line(c, jewel, const Color(0xffffdc93), 4);
    _line(
      c,
      Path()
        ..moveTo(-16, -7)
        ..lineTo(-4, -23),
      _shine,
      5,
    );
    c.restore();
  }

  void _aries(Canvas c) {
    // A little wool peeks out around the ridged curl of each horn.
    _plush(c, 1, 6, 54, 73, _milk);
    for (final (x, y) in const <(double, double)>[
      (31, -52),
      (-2, -52),
      (42, -22),
      (35, 14),
      (15, 46),
      (-16, 52),
    ]) {
      _plush(c, x, y, 26, 28, _milk);
    }
    c.save();
    c.translate(-103, -99);
    c.scale(.75);
    _enamel(
      c,
      Path()
        ..moveTo(216, 113)
        ..cubicTo(199, 9, 58, 14, 49, 114)
        ..cubicTo(38, 208, 157, 225, 167, 153)
        ..cubicTo(172, 105, 111, 104, 110, 141)
        ..cubicTo(108, 162, 136, 163, 139, 144)
        ..cubicTo(153, 174, 90, 180, 96, 130)
        ..cubicTo(99, 87, 160, 83, 177, 147)
        ..quadraticBezierTo(204, 149, 216, 113)
        ..close(),
      const Color(0xffffa153),
    );
    for (final (x, y, a, b, u, v)
        in const <(double, double, double, double, double, double)>[
          (191, 70, 168, 76, 163, 115),
          (141, 43, 120, 62, 131, 99),
          (92, 52, 82, 80, 105, 110),
          (55, 98, 61, 121, 96, 128),
          (53, 151, 70, 165, 101, 152),
        ]) {
      _line(
        c,
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(a, b, u, v),
        const Color(0x97bf5732),
        5,
      );
    }
    _line(
      c,
      Path()
        ..moveTo(67, 96)
        ..quadraticBezierTo(99, 21, 174, 70),
      _shine,
      7,
    );
    c.restore();
    _jewelStar(c, 25, 56, 25, const Color(0xffff7366), tilt: .18);
  }

  void _taurus(Canvas c) {
    _cup(c, _mint);
    // The horn emerges from a gold socket set into the top of the pad.
    _enamel(
      c,
      Path()
        ..moveTo(38, -45)
        ..cubicTo(11, -56, -19, -81, -27, -128)
        ..quadraticBezierTo(-31, -140, -38, -123)
        ..cubicTo(-53, -74, -36, -23, 3, -14)
        ..quadraticBezierTo(26, -13, 38, -45)
        ..close(),
      const Color(0xffffdda0),
    );
    _wire(
      c,
      Path()
        ..moveTo(-4, -16)
        ..quadraticBezierTo(27, -19, 33, -47),
      width: 10,
    );
    _petal(c, -3, 8, .97, 84, 40, const Color(0xff3abb96));
    _petal(c, 3, 12, -1.12, 53, 26, const Color(0xffafe185));
    _pearl(c, -8, 9, 15, _milk);
    _gem(c, -16, 66, 10, JellyOutfitPainter._gold);
    _enamel(
      c,
      Path()
        ..moveTo(-49, 52)
        ..cubicTo(-33, 37, -40, 15, -14, 15)
        ..cubicTo(14, 15, 4, 40, 16, 52)
        ..quadraticBezierTo(17, 63, -17, 63)
        ..quadraticBezierTo(-53, 64, -49, 52)
        ..close(),
      _honey,
    );
    _line(
      c,
      Path()
        ..moveTo(-42, 51)
        ..quadraticBezierTo(-17, 57, 10, 51),
      const Color(0xffb97337),
      4,
    );
  }

  void _gemini(Canvas c, {required bool right}) {
    final color = right ? _blue : const Color(0xffff87a3);
    _cup(c, Color.lerp(color, Colors.white, .44)!);
    _jewelStar(c, 0, -4, 69, color, tilt: -.22);
    for (final d in [-1, 1]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(d * 14.0, -4), width: 8, height: 13),
        Paint()..color = _ink,
      );
      _line(
        c,
        Path()
          ..moveTo(d * 20, 7)
          ..lineTo(d * 26, 7),
        _shine,
        5,
      );
    }
    _line(
      c,
      Path()
        ..moveTo(-5, 3)
        ..quadraticBezierTo(0, 10, 5, 3),
      _ink,
      3.5,
    );
    _jewelStar(c, 35, -67, 21, _honey, tilt: .21);
    _pearl(c, -17, 62, 11, right ? _peach : _blue);
  }

  void _cancer(Canvas c) {
    const coral = Color(0xfffa6759);
    _cup(c, const Color(0xffffac98));
    // The open claw wraps the outer edge, with a little pearl in its grip.
    _pearl(c, 0, -42, 23, _milk);
    _enamel(
      c,
      Path()
        ..moveTo(-42, 15)
        ..cubicTo(-83, -34, -27, -115, 14, -94)
        ..cubicTo(-27, -78, -38, -24, 0, -13)
        ..cubicTo(36, -2, 38, -45, 30, -62)
        ..cubicTo(80, -37, 61, 31, 6, 44)
        ..quadraticBezierTo(-27, 50, -42, 15)
        ..close(),
      coral,
    );
    _line(
      c,
      Path()
        ..moveTo(-42, -27)
        ..quadraticBezierTo(-40, -57, -18, -73),
      _shine,
      7,
    );
    _line(
      c,
      Path()
        ..moveTo(46, -27)
        ..quadraticBezierTo(54, -5, 37, 7),
      _shine,
      5,
    );
    _plush(c, -12, 47, 33, 23, coral);
    _jewelStar(c, -15, 43, 22, const Color(0xffffe1a2));
  }

  void _leo(Canvas c) {
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      _plush(
        c,
        math.cos(a) * 43,
        math.sin(a) * 57,
        23,
        26,
        i.isOdd ? _honey : const Color(0xffff9a3b),
      );
    }
    _plush(c, 0, -4, 49, 58, const Color(0xffffd680));
    _plush(c, 2, -6, 35, 40, const Color(0xffe58a5d));
    _enamel(
      c,
      Path()
        ..moveTo(-37, -19)
        ..lineTo(-17, -3)
        ..lineTo(0, -33)
        ..lineTo(17, -3)
        ..lineTo(37, -19)
        ..lineTo(27, 21)
        ..lineTo(-27, 21)
        ..close(),
      _honey,
    );
    _wire(
      c,
      Path()
        ..moveTo(-27, 21)
        ..lineTo(27, 21),
      width: 6,
    );
    _gem(c, 0, 7, 10, JellyOutfitPainter._rose);
    _pearl(c, 0, -33, 7, _milk);
  }

  void _virgo(Canvas c) {
    _cup(c, const Color(0xff95d2a6));
    _petal(c, 5, -15, .47, 107, 32, _mint);
    _petal(c, 5, 5, -.38, 80, 27, const Color(0xff9bce72));
    _wire(
      c,
      Path()
        ..moveTo(4, -5)
        ..quadraticBezierTo(13, -55, 5, -118),
      width: 4,
    );
    for (var i = 0; i < 4; i++) {
      _petal(c, 7, -32 - i * 17, -.79, 36, 14, _honey);
      _petal(c, 9, -38 - i * 17, .68, 32, 13, _honey);
    }
    _petal(c, -9, 17, 2.77, 61, 30, _mint);
    c.save();
    c.translate(-8, 3);
    for (var i = 0; i < 8; i++) {
      c.rotate(math.pi / 4);
      _plush(c, 0, -31, 16, 26, const Color(0xfffff7e9));
    }
    _gem(c, 0, 0, 23, JellyOutfitPainter._gold);
    c.restore();
  }

  void _libra(Canvas c, {required bool right}) {
    // Two level, hanging pans: the headphone band is the beam of the scales.
    const lavender = Color(0xffa295eb);
    _cup(c, lavender);
    _jewelStar(c, -5, -22, 48, const Color(0xffffce6d), tilt: .18);
    _pearl(c, -5, -21, 15, _milk);
    _wire(
      c,
      Path()
        ..moveTo(-17, 55)
        ..lineTo(-17, 81),
      width: 5,
    );
    _wire(
      c,
      Path()
        ..moveTo(-55, 147)
        ..lineTo(-17, 79)
        ..lineTo(22, 147),
      width: 4,
    );
    _pearl(c, -17, 69, 12, _milk);
    if (right) {
      _gem(c, -17, 129, 17, JellyOutfitPainter._gold);
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi / 4;
        _line(
          c,
          Path()
            ..moveTo(-17 + math.cos(a) * 23, 129 - math.sin(a) * 23)
            ..lineTo(-17 + math.cos(a) * 28, 129 - math.sin(a) * 28),
          _honey,
          3.8,
        );
      }
    } else {
      _enamel(
        c,
        Path()
          ..moveTo(-12, 104)
          ..cubicTo(-56, 111, -41, 162, 3, 138)
          ..cubicTo(-18, 140, -28, 115, -12, 104)
          ..close(),
        _honey,
      );
    }
    _enamel(
      c,
      Path()
        ..moveTo(-60, 145)
        ..lineTo(26, 145)
        ..cubicTo(17, 186, -50, 186, -60, 145)
        ..close(),
      lavender,
    );
    _wire(
      c,
      Path()
        ..moveTo(-60, 145)
        ..lineTo(26, 145),
      width: 7,
    );
    _pearl(c, -17, 177, 8, _milk);
  }

  void _scorpio(Canvas c) {
    const violet = Color(0xff9873d7);
    const plum = Color(0xff61478c);
    const orchid = Color(0xfff091dc);
    _cup(c, plum);
    // The tail curls around the plate toward the amethyst inset.
    _enamel(
      c,
      Path()
        ..moveTo(-23, 60)
        ..cubicTo(-100, 13, -54, -156, 40, -102)
        ..cubicTo(63, -90, 65, -63, 50, -46)
        ..quadraticBezierTo(48, -96, 0, -74)
        ..cubicTo(-36, -57, -48, 26, 6, 35)
        ..cubicTo(36, 51, 9, 79, -23, 60)
        ..close(),
      violet,
    );
    for (final (x, y, u, v) in const <(double, double, double, double)>[
      (-22, 59, -5, 33),
      (-51, 30, -27, 15),
      (-60, -11, -33, -8),
      (-48, -60, -23, -48),
      (-18, -98, -3, -74),
      (25, -107, 19, -79),
    ]) {
      _line(
        c,
        Path()
          ..moveTo(x, y)
          ..lineTo(u, v),
        const Color(0xff634293),
        5,
      );
      _line(
        c,
        Path()
          ..moveTo(x, y - 3)
          ..lineTo(u, v - 3),
        const Color(0x82ffd9fa),
        2.5,
      );
    }
    _enamel(
      c,
      Path()
        ..moveTo(42, -73)
        ..cubicTo(78, -76, 65, -24, 23, -31)
        ..quadraticBezierTo(42, -45, 42, -73)
        ..close(),
      orchid,
    );
    _facet(c, 3, -6, 30, orchid);
    _pearl(c, 5, 55, 9, _milk);
  }

  void _sagittarius(Canvas c) {
    _cup(c, const Color(0xff8293e4));
    // The matching flights point softly up the sides of the ear cups.
    for (final (x, y, a, dye) in const <(double, double, double, Color)>[
      (-3, 1, -.25, _milk),
      (2, -3, .14, _blue),
      (7, -1, .56, _lilac),
    ]) {
      _petal(c, x, y, a, 86, 24, dye);
    }
    _jewelStar(c, -8, 12, 37, _honey, tilt: -.2);
    _pearl(c, -8, 12, 10, _milk);
  }

  void _bowAndArrow(Canvas c) {
    // Rest the nock beside the right tentacle, clear of the eyes and mouth.
    c.save();
    c.translate(535, 462);
    c.scale(.75);
    c.rotate(-.64);
    final bow = Path()
      ..moveTo(-49, -112)
      ..cubicTo(-37, -76, 43, -105, 43, -7)
      ..cubicTo(43, 105, -37, 76, -49, 112);
    _wire(
      c,
      Path()
        ..moveTo(-49, -112)
        ..lineTo(-99, 0)
        ..lineTo(-49, 112),
      width: 3,
      color: const Color(0xffffdda1),
    );
    _wire(c, bow, width: 24);
    _wire(c, bow, width: 14, color: const Color(0xff7e75d3));
    for (final y in [-111.0, 111.0]) {
      _pearl(c, -49, y, 10, _milk);
    }
    _wire(
      c,
      Path()
        ..moveTo(-124, 0)
        ..lineTo(99, 0),
      width: 9,
    );
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.scale(1, sign);
      _enamel(
        c,
        Path()
          ..moveTo(-75, 0)
          ..lineTo(-100, -23)
          ..lineTo(-134, -23)
          ..lineTo(-117, 0)
          ..close(),
        _lilac,
      );
      c.restore();
    }
    _enamel(
      c,
      Path()
        ..moveTo(133, 0)
        ..quadraticBezierTo(114, -18, 74, -28)
        ..lineTo(87, 0)
        ..lineTo(74, 28)
        ..quadraticBezierTo(114, 18, 133, 0)
        ..close(),
      _honey,
    );
    _jewelStar(c, 42, 0, 32, _honey, tilt: .3);
    _pearl(c, 42, 0, 11, _blue);
    c.restore();
  }

  void _capricorn(Canvas c) {
    _cup(c, const Color(0xff88d3bd));
    _enamel(
      c,
      Path()
        ..moveTo(40, -37)
        ..cubicTo(53, -103, -18, -123, -18, -165)
        ..cubicTo(-66, -101, -6, -96, -30, -40)
        ..quadraticBezierTo(4, -13, 40, -37)
        ..close(),
      const Color(0xffb57a5f),
    );
    for (final (x, y, u, v) in const <(double, double, double, double)>[
      (-31, -123, -6, -130),
      (-28, -95, 16, -103),
      (-19, -69, 35, -75),
    ]) {
      _line(
        c,
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo((x + u) / 2, y + 16, u, v),
        const Color(0xff87503d),
        6,
      );
    }
    _wire(
      c,
      Path()
        ..moveTo(-27, -43)
        ..quadraticBezierTo(6, -24, 39, -43),
      width: 11,
    );
    _petal(c, -10, 35, 2.34, 64, 24, _mint);
    _petal(c, -10, 35, -2.68, 51, 23, _mint);
    _facet(c, -6, 7, 36, const Color(0xff37b69e));
  }

  void _aquarius(Canvas c) {
    const sea = Color(0xff2abadd);
    const azure = Color(0xff568cf2);
    _cup(c, const Color(0xff91dcff));
    // The two ripples are inset into a translucent, droplet-shaped shell.
    _enamel(
      c,
      Path()
        ..moveTo(10, -97)
        ..cubicTo(-13, -64, -65, -32, -63, 14)
        ..cubicTo(-61, 93, 47, 94, 50, 10)
        ..cubicTo(53, -36, 14, -60, 10, -97)
        ..close(),
      sea,
    );
    _line(
      c,
      Path()
        ..moveTo(-43, -5)
        ..quadraticBezierTo(-40, -25, -14, -47),
      _shine,
      8,
    );
    _enamel(
      c,
      Path()
        ..moveTo(-59, 14)
        ..cubicTo(-25, -19, -4, 40, 45, 1)
        ..cubicTo(46, 82, -46, 92, -59, 14)
        ..close(),
      azure,
    );
    for (final y in [9.0, 32.0]) {
      _line(
        c,
        Path()
          ..moveTo(-53, y)
          ..cubicTo(-17, y - 28, -1, y + 32, 43, y - 3),
        const Color(0xffefffff),
        9,
      );
    }
    _pearl(c, 42, -72, 17, _blue);
    _pearl(c, 25, -104, 9, sea);
    _pearl(c, -30, 77, 14, _blue);
    _pearl(c, -13, 103, 9, sea);
  }

  void _pisces(Canvas c, {required bool right}) {
    final dye = right ? _blue : _peach;
    _cup(c, Color.lerp(dye, Colors.white, .5)!);
    c.save();
    c.translate(-3, -10);
    c.rotate(.25);
    _petal(c, 7, 40, -2.39, 75, 35, dye);
    _petal(c, 7, 40, 2.68, 79, 34, dye);
    _petal(c, -25, -15, -2.16, 47, 23, dye);
    _enamel(
      c,
      Path()
        ..moveTo(9, 52)
        ..cubicTo(-63, 19, -60, -68, 0, -65)
        ..cubicTo(50, -64, 61, 9, 9, 52)
        ..close(),
      dye,
    );
    _line(
      c,
      Path()
        ..moveTo(-38, -21)
        ..quadraticBezierTo(-4, -3, 38, -23),
      _shine,
      6,
    );
    _petal(c, 5, -5, 2.44, 36, 18, _milk);
    _gem(c, -9, -39, 10, const [Color(0xff885157), _ink, Color(0xff212239)]);
    _line(
      c,
      Path()
        ..moveTo(-2, -28)
        ..lineTo(7, -29),
      _shine,
      4,
    );
    c.restore();
    _pearl(c, 3, -94, 12, _milk);
    _pearl(c, 28, -114, 8, _blue);
  }
}
