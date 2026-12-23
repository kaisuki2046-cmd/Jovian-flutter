import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

part 'jelly_zodiac.dart';

enum JellyClothes { none, sailor, cape, scarf, christmas, maid, raincoat }

enum JellyHat { none, bow, crown, sprout, santa, glasses }

enum JellyEars {
  none,
  wings,
  ram,
  seal,
  deer,
  holly,
  lace,
  aries('白羊座', Color(0xfff48a62)),
  taurus('金牛座', Color(0xff50b996)),
  gemini('双子座', Color(0xfffa9eba)),
  cancer('巨蟹座', Color(0xffff7b72)),
  leo('狮子座', Color(0xffffb138)),
  virgo('处女座', Color(0xff9dbf60)),
  libra('天秤座', Color(0xffc997ea)),
  scorpio('天蝎座', Color(0xff946bea)),
  sagittarius('射手座', Color(0xff7c8fea)),
  capricorn('摩羯座', Color(0xffbc8967)),
  aquarius('水瓶座', Color(0xff44bed7)),
  pisces('双鱼座', Color(0xff909eee));

  const JellyEars([this.sign, this.tint]);
  final String? sign;
  final Color? tint;

  static final regular = values
      .where((v) => v.sign == null)
      .toList(growable: false);
  static final zodiac = values
      .where((v) => v.sign != null)
      .toList(growable: false);

  static JellyEars? forSun(String? sun) =>
      zodiac.where((v) => v.sign == sun || v.sign == '${sun}座').firstOrNull;
}

enum JellyTone {
  original('耳机原色', Color(0xff84c8ff), Color(0xffbddcff), Color(0xffe1eeff)),
  red('圣诞红', Color(0xffda2941), Color(0xffff9294), Color(0xffffb4d1)),
  pine('松绿', Color(0xff16796a), Color(0xff78c5aa), Color(0xffb6efde)),
  lilac('浅紫', Color(0xff9474ce), Color(0xffc3aff5), Color(0xffeed1f9));

  const JellyTone(this.label, this.color, this.band, this.lining);
  final String label;
  final Color color;
  final Color band;
  final Color lining;
}

typedef JellyOutfit = ({
  JellyClothes clothes,
  JellyHat hat,
  JellyEars ears,
  JellyTone tone,
});
const plainJelly = (
  clothes: JellyClothes.none,
  hat: JellyHat.none,
  ears: JellyEars.none,
  tone: JellyTone.original,
);

/// Draw in the same 640px coordinates as the portrait and expression layers.
class JellyOutfitPainter extends CustomPainter {
  const JellyOutfitPainter(this.outfit, {this.crop});
  final JellyOutfit outfit;
  final Rect? crop;

  @override
  void paint(Canvas c, Size size) {
    final view = crop ?? const Rect.fromLTWH(0, 0, 640, 640);
    final scale = math.min(size.width / view.width, size.height / view.height);
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(scale);
    c.translate(-view.center.dx, -view.center.dy);
    _clothing(c);
    if (outfit.tone != JellyTone.original) _tintHeadphones(c, outfit.tone);
    c.save();
    if (outfit.ears == JellyEars.lace) _laceBand(c);
    _headpiece(c);
    c.restore();
    _headphones(c);
    c.restore();
  }

  void _fabric(Canvas c, Path path, List<Color> colors) {
    final bounds = path.getBounds();
    c.drawPath(
      path.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0x333c2859)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    c.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(bounds),
    );
    c.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = colors.last.withValues(alpha: .65),
    );
  }

  void _line(Canvas c, Path p, Color color, double width) => c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color,
  );

  static const _gold = [
    Color(0xfffff9c7),
    Color(0xffffd77b),
    Color(0xffdd8a44),
  ];
  static const _rose = [
    Color(0xffffdee9),
    Color(0xffff94b2),
    Color(0xffcc4b7c),
  ];
  static const _snow = Color(0xfff8fcff);

  void _gem(Canvas c, double x, double y, double radius, List<Color> colors) {
    _fabric(
      c,
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: radius)),
      colors,
    );
    c.drawCircle(
      Offset(x - radius * .28, y - radius * .32),
      radius * .24,
      Paint()..color = _snow,
    );
  }

  // Soft inner shadows follow the silhouette, even along the scalloped hem.
  void _silk(Canvas c, Path shape, List<Color> palette, {double depth = 14}) {
    final bounds = shape.getBounds();
    c.drawPath(
      shape.shift(Offset(0, depth * .45)),
      Paint()
        ..color = const Color(0x353a477c)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, depth * .55),
    );
    c.drawPath(
      shape,
      Paint()
        ..shader = LinearGradient(
          colors: palette,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(bounds),
    );
    c.save();
    c.clipPath(shape);
    void rim(double dy, Color color, double blur) {
      c.drawPath(
        shape.shift(Offset(0, dy)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = blur * 1.7
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }

    rim(-depth * .16, const Color(0x86604fa2), depth);
    rim(depth * .18, const Color(0x99ffffff), depth * .42);
    c.restore();
    _line(c, shape, const Color(0x75ecfbff), 1.8);
  }

  void _light(Canvas c, double x, double y, double w, double h, Color color) {
    c.save();
    c.translate(x, y);
    c.scale(w / 2, h / 2);
    c.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withAlpha(0)],
        ).createShader(const Rect.fromLTRB(-1, -1, 1, 1)),
    );
    c.restore();
  }

  void _pearl(Canvas c, double x, double y, double r, Color tint) {
    final center = Offset(x, y);
    c.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.36, -.48),
          radius: .78,
          colors: [
            _snow,
            tint,
            const Color(0xff9189cc),
            const Color(0xffc0e8ff),
          ],
          stops: const [0, .54, .88, 1],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    c.drawCircle(
      center + Offset(-r * .35, -r * .4),
      r * .23,
      Paint()..color = Colors.white,
    );
  }

  void _drop(Canvas c, double x, double y, double angle) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    c.scale(.58);
    _line(
      c,
      Path()
        ..moveTo(0, 0)
        ..lineTo(0, 46),
      const Color(0xff928ac0),
      5,
    );
    _line(
      c,
      Path()
        ..moveTo(-1, 0)
        ..lineTo(-1, 46),
      _snow,
      2,
    );
    _pearl(c, 0, 26, 9, const Color(0xff8fdafa));
    final crystal = Path()
      ..moveTo(0, 38)
      ..lineTo(17, 55)
      ..lineTo(0, 81)
      ..lineTo(-17, 55)
      ..close();
    c.drawPath(
      crystal,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xff948de2), Color(0xffecfcff), Color(0xff74bced)],
        ).createShader(crystal.getBounds()),
    );
    c.drawPath(
      Path()
        ..moveTo(-17, 55)
        ..lineTo(0, 60)
        ..lineTo(17, 55)
        ..lineTo(0, 38)
        ..close(),
      Paint()..color = const Color(0x96ffffff),
    );
    c.drawPath(
      Path()
        ..moveTo(-17, 55)
        ..lineTo(0, 60)
        ..lineTo(0, 81)
        ..close(),
      Paint()..color = const Color(0x808c8edf),
    );
    c.restore();
  }

  static const _velvet = [
    Color(0xff97223e),
    Color(0xffeb4555),
    Color(0xffff7980),
    Color(0xffd72a46),
    Color(0xffa31e38),
  ];

  // Keep the tufts stable across expression changes and bounce frames.
  static final _brimFleece = _fleece(
    Path()
      ..moveTo(118, 224)
      ..cubicTo(218, 163, 395, 148, 506, 202),
    44,
    42,
  );
  static final _hemFleece = _fleece(
    Path()
      ..moveTo(78, 531)
      ..quadraticBezierTo(110, 552, 162, 540)
      ..quadraticBezierTo(201, 559, 256, 547)
      ..quadraticBezierTo(320, 566, 384, 547)
      ..quadraticBezierTo(439, 559, 478, 540)
      ..quadraticBezierTo(530, 552, 562, 531),
    14,
    17,
  );
  static final _pomFleece = _fleece(
    Path()
      ..addOval(Rect.fromCircle(center: const Offset(557, 118), radius: 37)),
    17,
    19,
  )..addOval(Rect.fromCircle(center: const Offset(557, 118), radius: 35));

  static Path _fleece(Path seam, double radius, double stride) {
    final curve = seam.computeMetrics().first;
    final count = (curve.length / stride).round();
    final fluff = Path();
    for (var i = 0; i <= count; i++) {
      final t = curve.getTangentForOffset(curve.length * i / count)!;
      final normal = Offset(-t.vector.dy, t.vector.dx);
      final center = t.position + normal * (radius * .06 * math.sin(i * 4));
      final r = radius * (1 + .07 * math.cos(i * 2.4));
      fluff.addOval(Rect.fromCircle(center: center, radius: r));
      for (final side in [-1, 1]) {
        final tuft = center + normal * (side * r * .85) + t.vector * (r * .42);
        fluff.addOval(Rect.fromCircle(center: tuft, radius: r * .29));
      }
    }
    return fluff;
  }

  void _fur(Canvas c, Path fluff, double depth) {
    final bounds = fluff.getBounds();
    c.drawPath(
      fluff.shift(Offset(0, depth * .45)),
      Paint()
        ..color = const Color(0x806e4457)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, depth * .34),
    );
    c.drawPath(
      fluff,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xfffff5e9), Colors.white, Color(0xfff5eaf4)],
        ).createShader(bounds),
    );
    c.save();
    c.clipPath(fluff);
    c.drawPath(
      fluff.shift(Offset(0, -depth * .56)),
      Paint()
        ..color = const Color(0xfffffdf9)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, depth * .5),
    );
    c.restore();
  }

  void _santaHat(Canvas c) {
    final cap = Path()
      ..moveTo(101, 212)
      ..cubicTo(124, 68, 210, 8, 327, 10)
      ..cubicTo(452, 11, 526, 55, 571, 156)
      ..quadraticBezierTo(481, 122, 425, 91)
      ..quadraticBezierTo(495, 135, 525, 197)
      ..quadraticBezierTo(316, 111, 101, 212)
      ..close();
    _silk(c, cap, _velvet, depth: 22);
    _line(
      c,
      Path()
        ..moveTo(490, 125)
        ..quadraticBezierTo(408, 58, 370, 79),
      const Color(0x80931c39),
      11,
    );
    _light(c, 208, 105, 134, 122, const Color(0x50ffb5b3));
    _fur(c, _brimFleece, 16);
    _fur(c, _pomFleece, 13);
    c.save();
    c.translate(229, 99);
    c.rotate(-.2);
    for (var i = 0; i < 6; i++) {
      _line(
        c,
        Path()
          ..moveTo(0, 0)
          ..lineTo(0, -33)
          ..moveTo(-10, -21)
          ..lineTo(0, -13)
          ..lineTo(10, -21),
        _cream,
        5,
      );
      c.rotate(math.pi / 3);
    }
    c.restore();
  }

  static const _navy = [
    Color(0xff181a36),
    Color(0xff494c76),
    Color(0xff20213e),
    Color(0xff50557e),
    Color(0xff181a36),
  ];
  static const _linen = [
    Color(0xffcacbe4),
    Color(0xfffffefd),
    Color(0xffeeefff),
    Color(0xffffffff),
    Color(0xffcacbe4),
  ];

  void _maidTop(Canvas c) {
    const ink = Color(0xff20223c);
    const satin = [Color(0xff11142b), Color(0xff393d5c), Color(0xff15172d)];
    // Fit the blouse between the tentacle roots (y=510) and tips (y=570).
    c.save();
    c.translate(320, 511);
    c.scale(.61, .57);
    c.translate(-320, -472);
    _silk(
      c,
      Path()
        ..moveTo(164, 481)
        ..quadraticBezierTo(320, 518, 476, 481)
        ..lineTo(461, 541)
        ..quadraticBezierTo(320, 559, 179, 541)
        ..close(),
      _navy,
      depth: 6,
    );
    _silk(
      c,
      Path()
        ..moveTo(225, 495)
        ..quadraticBezierTo(320, 515, 415, 495)
        ..lineTo(398, 546)
        ..quadraticBezierTo(320, 554, 242, 546)
        ..close(),
      _linen,
      depth: 4,
    );
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.translate(320, 0);
      c.scale(sign, 1);
      _silk(
        c,
        Path()
          ..moveTo(124, 491)
          ..cubicTo(156, 457, 204, 474, 222, 514)
          ..lineTo(169, 540)
          ..quadraticBezierTo(132, 540, 124, 491)
          ..close(),
        _navy,
        depth: 6,
      );
      c.save();
      c.translate(194, 519);
      c.rotate(-.45);
      final cuff = Path()
        ..moveTo(-34, -8)
        ..lineTo(34, -8)
        ..lineTo(34, 7);
      for (var i = 0; i < 5; i++) {
        final x = 34.0 - 13.6 * i;
        cuff.quadraticBezierTo(x - 6.8, 25, x - 13.6, 7);
      }
      _silk(c, cuff..close(), _linen, depth: 3);
      _line(
        c,
        Path()
          ..moveTo(-31, 3)
          ..lineTo(31, 3),
        const Color(0xff9297bd),
        2,
      );
      c.restore();
      _line(
        c,
        Path()
          ..moveTo(79, 508)
          ..lineTo(68, 544),
        ink,
        8,
      );
      _silk(
        c,
        Path()
          ..moveTo(0, 499)
          ..quadraticBezierTo(96, 497, 159, 472)
          ..quadraticBezierTo(153, 516, 44, 522)
          ..quadraticBezierTo(16, 521, 0, 499)
          ..close(),
        _linen,
        depth: 5,
      );
      final seam =
          (Path()
                ..moveTo(42, 515)
                ..quadraticBezierTo(120, 507, 147, 483))
              .computeMetrics()
              .first;
      for (double i = 0; i < seam.length; i += 17) {
        _line(c, seam.extractPath(i, i + 9), ink, 3);
      }
      _silk(
        c,
        Path()
          ..moveTo(0, 503)
          ..lineTo(42, 528)
          ..lineTo(24, 534)
          ..close(),
        satin,
        depth: 3,
      );
      _silk(
        c,
        Path()
          ..moveTo(0, 502)
          ..cubicTo(61, 466, 61, 536, 0, 509)
          ..close(),
        satin,
        depth: 4,
      );
      c.restore();
    }
    _silk(
      c,
      Path()..addOval(const Rect.fromLTRB(308, 494, 332, 516)),
      satin,
      depth: 3,
    );
    for (final y in [525.0, 540.0]) {
      c.drawCircle(Offset(320, y), 5, Paint()..color = ink);
    }
    c.restore();
  }

  void _laceBand(Canvas c) {
    final arc = Path()
      ..moveTo(106, 188)
      ..cubicTo(208, 26, 432, 26, 534, 188);
    final inner = Path()
      ..moveTo(139, 191)
      ..cubicTo(230, 82, 410, 82, 501, 191);
    void lace(Path edge, double direction) {
      final curve = edge.computeMetrics().first;
      // Layer the smaller side folds behind the broad central puff.
      const folds = [
        (offset: .435, width: .13, height: 26.0),
        (offset: .317, width: .17, height: 40.0),
        (offset: .17, width: .21, height: 51.0),
        (offset: 0.0, width: .26, height: 64.0),
      ];
      for (final fold in folds) {
        for (final side in [-1, 1]) {
          if (fold.offset == 0 && side == 1) continue;
          final t = curve.getTangentForOffset(
            curve.length * (.5 + side * fold.offset),
          )!;
          c.save();
          c.translate(t.position.dx, t.position.dy);
          c.rotate(-t.angle);
          c.scale(curve.length * fold.width / 2, direction * fold.height);
          final puff = Path()
            ..moveTo(-.94, .04)
            ..cubicTo(-1.12, -.54, -.62, -1, 0, -1)
            ..cubicTo(.62, -1, 1.12, -.54, .94, .04)
            ..quadraticBezierTo(0, -.07, -.94, .04)
            ..close();
          c.drawPath(
            puff,
            Paint()
              ..shader = const RadialGradient(
                center: Alignment(-.12, -.55),
                radius: 1.06,
                colors: [
                  Color(0xffffffff),
                  Color(0xfffffcfb),
                  Color(0xffe3e1ec),
                  Color(0xffaaa9c2),
                ],
                stops: [0, .42, .78, 1],
              ).createShader(puff.getBounds()),
          );
          c.restore();
        }
      }
      _line(c, edge, const Color(0xff21203a), 17);
      _line(
        c,
        edge.shift(Offset(0, -3 * direction)),
        const Color(0xff414366),
        6,
      );
    }

    lace(arc, 1);
    lace(inner, -1);
  }

  void _glasses(Canvas c) {
    const ink = Color(0xffb75580);
    final frame = Path()
      ..moveTo(295, 382)
      ..quadraticBezierTo(320, 367, 345, 382);
    for (final x in [239.0, 401.0]) {
      final lens = Rect.fromCenter(
        center: Offset(x, 390),
        width: 113,
        height: 104,
      );
      c.drawOval(
        lens,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x38ffcde8), Color(0x00ffffff), Color(0x32f6b0db)],
          ).createShader(lens),
      );
      frame
        ..addOval(lens)
        ..moveTo(x + (x < 320 ? -59 : 59), 378)
        ..lineTo(x + (x < 320 ? -108 : 108), 349);
      _line(
        c,
        Path()
          ..moveTo(x - 42, 373)
          ..quadraticBezierTo(x - 35, 359, x - 23, 355),
        Colors.white,
        6,
      );
    }
    _line(c, frame.shift(const Offset(0, 5)), const Color(0x33634b64), 12);
    _line(c, frame, ink, 12);
    _line(c, frame.shift(const Offset(0, -1)), const Color(0xffffafc9), 7);
    for (final x in [180.0, 460.0]) {
      c.save();
      c.translate(x, 363);
      c.rotate(x < 320 ? -.4 : .4);
      final heart = Path()
        ..moveTo(0, 13)
        ..cubicTo(-32, -7, -10, -21, 0, -9)
        ..cubicTo(10, -21, 32, -7, 0, 13)
        ..close();
      _silk(c, heart, const [
        Color(0xffed6596),
        Color(0xffffc1d7),
        Color(0xffef739d),
      ], depth: 3);
      c.drawCircle(const Offset(-8, -6), 3, Paint()..color = Colors.white);
      c.restore();
    }
  }

  void _raincoat(Canvas c) {
    const yellow = [
      Color(0xffffb222),
      Color(0xffffdf42),
      Color(0xfffff28a),
      Color(0xffffda36),
      Color(0xffffb21b),
    ];
    const seam = Color(0xffe3911f);
    const gloss = Color(0xcfffffe1);
    // The hood sits inside the headphone arch. Leave the expression layer
    // and the tips of all four feet visible when the portrait moves.
    final hood = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(118, 198)
      ..cubicTo(206, 87, 434, 87, 522, 198)
      ..cubicTo(478, 242, 525, 367, 572, 371)
      ..cubicTo(614, 476, 501, 520, 320, 516)
      ..cubicTo(139, 520, 26, 476, 68, 371)
      ..cubicTo(115, 367, 162, 242, 118, 198)
      ..close()
      ..moveTo(320, 192)
      ..cubicTo(470, 192, 525, 287, 525, 391)
      ..cubicTo(525, 464, 439, 478, 320, 478)
      ..cubicTo(201, 478, 115, 464, 115, 391)
      ..cubicTo(115, 287, 170, 192, 320, 192)
      ..close();
    _silk(c, hood, yellow, depth: 12);
    // A short waterproof brim and a highlight following its curved edge.
    final brim = Path()
      ..moveTo(145, 241)
      ..cubicTo(177, 124, 463, 124, 495, 241)
      ..quadraticBezierTo(500, 257, 478, 244)
      ..cubicTo(401, 195, 239, 195, 162, 244)
      ..quadraticBezierTo(140, 257, 145, 241)
      ..close();
    _fabric(c, brim, const [
      Color(0xfffff99e),
      Color(0xffffde30),
      Color(0xffffaa14),
    ]);
    _line(
      c,
      Path()
        ..moveTo(187, 208)
        ..quadraticBezierTo(222, 177, 284, 173),
      gloss,
      7,
    );
    _light(c, 391, 175, 62, 20, const Color(0xbfffffef));

    final body = Path()
      ..moveTo(98, 434)
      ..cubicTo(176, 486, 464, 486, 542, 434)
      ..quadraticBezierTo(568, 449, 597, 506)
      ..cubicTo(532, 538, 425, 517, 320, 536)
      ..cubicTo(215, 517, 108, 538, 43, 506)
      ..quadraticBezierTo(72, 449, 98, 434)
      ..close();
    _silk(c, body, yellow, depth: 10);
    _line(
      c,
      Path()
        ..moveTo(320, 477)
        ..lineTo(320, 531),
      seam,
      4,
    );
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(320, 0);
      c.scale(side, 1);
      _line(
        c,
        Path()
          ..moveTo(26, 521)
          ..cubicTo(111, 510, 209, 525, 258, 499),
        gloss,
        6,
      );
      final collar = Path()
        ..moveTo(4, 477)
        ..cubicTo(114, 475, 202, 454, 212, 419)
        ..quadraticBezierTo(239, 432, 212, 455)
        ..quadraticBezierTo(178, 481, 78, 497)
        ..quadraticBezierTo(49, 505, 4, 477)
        ..close();
      _fabric(c, collar, const [
        Color(0xfffff8ab),
        Color(0xffffdf36),
        Color(0xffffb11e),
      ]);
      _line(
        c,
        Path()
          ..moveTo(62, 483)
          ..quadraticBezierTo(128, 477, 172, 456),
        gloss,
        4,
      );
      c.restore();
    }
    for (final y in [486.0, 515.0]) {
      c.drawCircle(Offset(320, y + 2), 12, Paint()..color = seam);
      _pearl(c, 320, y, 10, const Color(0xffc6efff));
    }
  }

  void _winterDress(Canvas c) {
    final dress = Path()
      ..moveTo(178, 490)
      ..quadraticBezierTo(320, 510, 462, 490)
      ..cubicTo(511, 489, 559, 504, 563, 535)
      ..quadraticBezierTo(530, 555, 478, 543)
      ..quadraticBezierTo(439, 562, 384, 550)
      ..quadraticBezierTo(320, 569, 256, 550)
      ..quadraticBezierTo(201, 562, 162, 543)
      ..quadraticBezierTo(110, 555, 77, 535)
      ..cubicTo(81, 504, 129, 489, 178, 490)
      ..close();
    _silk(c, dress, _velvet, depth: 10);
    c.save();
    c.clipPath(dress);
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.translate(320, 0);
      c.scale(sign, 1);
      for (final dx in [63.0, 158.0]) {
        _line(
          c,
          Path()
            ..moveTo(dx * .68, 496)
            ..quadraticBezierTo(dx, 515, dx, 554),
          const Color(0x75960e36),
          13,
        );
        _light(c, dx + 36, 525, 68, 62, const Color(0xa4ffadb0));
      }
      c.restore();
    }
    c.restore();
    _fur(c, _hemFleece, 7);
    _line(
      c,
      Path()
        ..moveTo(169, 493)
        ..quadraticBezierTo(320, 519, 471, 493),
      const Color(0xff207360),
      13,
    );
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.translate(320, 515);
      c.scale(1.14);
      c.scale(sign, 1);
      _silk(
        c,
        Path()
          ..moveTo(0, 0)
          ..cubicTo(48, -34, 57, -16, 49, 10)
          ..quadraticBezierTo(44, 26, 0, 4)
          ..close(),
        const [Color(0xff176252), Color(0xff52b292), Color(0xff146454)],
        depth: 5,
      );
      c.restore();
    }
    _gem(c, 320, 522, 15, _gold);
  }

  void _tintHeadphones(Canvas c, JellyTone tone) {
    final dye = tone.color;
    final bright = Color.lerp(tone.band, Colors.white, .55)!;
    final seam = Color.lerp(tone.lining, dye, .42)!;
    final shade = Color.lerp(dye, const Color(0xff221431), .34)!;
    if (outfit.hat != JellyHat.santa) {
      final band = Path()
        ..moveTo(112, 200)
        ..cubicTo(212, 46, 428, 46, 528, 200);
      _line(c, band, Color.lerp(tone.band, dye, .44)!, 47);
      _line(c, band.shift(const Offset(0, -4)), tone.band, 40);
      _line(c, band.shift(const Offset(0, -14)), bright, 8);
      _line(
        c,
        Path()
          ..moveTo(229, 102)
          ..quadraticBezierTo(320, 66, 411, 102),
        _cream,
        7,
      );
    }
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(320 + side * 242, 280);
      c.rotate(-side * .24);
      final pad = Path()..addOval(const Rect.fromLTRB(-44, -89, 44, 89));
      _silk(c, pad.shift(Offset(-side * 12, 0)), [
        seam,
        tone.lining,
        seam,
      ], depth: 5);
      _silk(c, pad, [shade, dye, tone.band, dye, shade], depth: 9);
      c.translate(side * 12, 0);
      final plate = Path()..addOval(const Rect.fromLTRB(-30, -60, 30, 60));
      _silk(c, plate, [seam, tone.lining, seam], depth: 6);
      _line(c, plate, const Color(0xfff9d99a), 4);
      c.drawPath(
        Path()
          ..moveTo(0, -29)
          ..quadraticBezierTo(2, -4, 17, 0)
          ..quadraticBezierTo(2, 4, 0, 29)
          ..quadraticBezierTo(-2, 4, -17, 0)
          ..quadraticBezierTo(-2, -4, 0, -29)
          ..close(),
        Paint()..color = _cream,
      );
      c.restore();
    }
  }

  void _hollyBell(Canvas c) {
    // One full-sized clip in the swatch, a mirrored pair on the outfit.
    final bell = Path()
      ..moveTo(-32, 17)
      ..cubicTo(-30, -32, 30, -32, 32, 17)
      ..quadraticBezierTo(31, 37, 44, 44)
      ..quadraticBezierTo(0, 56, -44, 44)
      ..quadraticBezierTo(-31, 37, -32, 17)
      ..close();
    _gem(c, 0, 48, 12, _gold);
    _silk(c, bell, const [
      Color(0xffc57923),
      Color(0xfffff6b5),
      Color(0xffffbf46),
      Color(0xffaa551b),
    ], depth: 6);
    _line(
      c,
      Path()
        ..moveTo(-41, 42)
        ..quadraticBezierTo(0, 51, 41, 42),
      _gold.first,
      6,
    );
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.scale(sign, 1);
      _silk(
        c,
        Path()
          ..moveTo(0, -18)
          ..quadraticBezierTo(5, -38, 4, -61)
          ..quadraticBezierTo(24, -54, 28, -77)
          ..quadraticBezierTo(38, -58, 62, -67)
          ..quadraticBezierTo(50, -47, 67, -39)
          ..quadraticBezierTo(39, -34, 41, -17)
          ..quadraticBezierTo(21, -27, 0, -18)
          ..close(),
        const [Color(0xff145646), Color(0xff52b38b), Color(0xff177460)],
        depth: 6,
      );
      _line(
        c,
        Path()
          ..moveTo(9, -24)
          ..lineTo(43, -53),
        const Color(0xff8bdbab),
        4,
      );
      c.restore();
    }
    for (final p in const [Offset(-15, -30), Offset(15, -31), Offset(0, -12)]) {
      _gem(c, p.dx, p.dy, 16, const [
        Color(0xffff9390),
        Color(0xffee3344),
        Color(0xffa21036),
      ]);
    }
  }

  // Tentacles start near y=509. Keep the cuff on their roots and the tips
  // visible above the portrait crop at y=573.
  void _clothing(Canvas c) {
    if (outfit.clothes == JellyClothes.raincoat) return _raincoat(c);
    if (outfit.clothes == JellyClothes.maid) return _maidTop(c);
    if (outfit.clothes == JellyClothes.none) return;
    if (outfit.clothes == JellyClothes.christmas) {
      _winterDress(c);
      return;
    }
    final cloud = outfit.clothes == JellyClothes.sailor;
    final cape = outfit.clothes == JellyClothes.cape;
    const pink = [
      Color(0xffeca4c5),
      Color(0xffffdce6),
      Color(0xffffaecd),
      Color(0xffd593cb),
    ];
    const blue = [
      Color(0xff81c6ec),
      Color(0xffc6f4ff),
      Color(0xff9dddff),
      Color(0xff89e1fb),
      Color(0xff7cafe8),
    ];
    const violet = [
      Color(0xffb3ddff),
      Color(0xffa397eb),
      Color(0xffd0b4ff),
      Color(0xff899cea),
    ];
    if (cloud || cape) {
      for (final sign in [-1.0, 1.0]) {
        _drop(c, 320 + sign * 145, 516, -sign * .43);
        _drop(c, 320 + sign * 92, 524, -sign * .15);
      }
    }
    if (cloud) {
      final hem = Path()
        ..moveTo(181, 506)
        ..cubicTo(142, 509, 139, 548, 190, 536)
        ..quadraticBezierTo(214, 556, 251, 539)
        ..quadraticBezierTo(284, 559, 320, 542)
        ..quadraticBezierTo(356, 559, 389, 539)
        ..quadraticBezierTo(426, 556, 450, 536)
        ..cubicTo(501, 548, 498, 509, 459, 506)
        ..quadraticBezierTo(320, 522, 181, 506)
        ..close();
      _silk(c, hem, blue, depth: 9);
      for (final x in [173.0, 219.0, 283.0, 357.0, 421.0, 467.0]) {
        _light(
          c,
          x,
          (x - 320).abs() > 120 ? 525 : 535,
          44,
          18,
          const Color(0xb0e7ffff),
        );
      }
    } else if (cape) {
      for (final side in [1.0, -1.0]) {
        c.save();
        c.translate(320, 0);
        c.scale(side, 1);
        _silk(
          c,
          Path()
            ..moveTo(0, 516)
            ..quadraticBezierTo(79, 516, 137, 502)
            ..cubicTo(157, 503, 161, 529, 189, 535)
            ..cubicTo(142, 551, 128, 535, 97, 544)
            ..quadraticBezierTo(42, 561, 0, 516)
            ..close(),
          violet,
          depth: 8,
        );
        _line(
          c,
          Path()
            ..moveTo(26, 531)
            ..cubicTo(83, 559, 115, 524, 164, 536),
          _gold.first,
          3,
        );
        for (final x in [69.0, 126.0]) {
          c.save();
          c.translate(x, x == 69 ? 530 : 522);
          c.drawPath(
            Path()
              ..moveTo(0, -10)
              ..quadraticBezierTo(1, -1, 8, 0)
              ..quadraticBezierTo(1, 1, 0, 10)
              ..quadraticBezierTo(-1, 1, -8, 0)
              ..quadraticBezierTo(-1, -1, 0, -10)
              ..close(),
            Paint()..color = _gold.first,
          );
          c.restore();
        }
        c.restore();
      }
    } else {
      _silk(
        c,
        Path()
          ..moveTo(410, 515)
          ..cubicTo(463, 491, 474, 542, 512, 513)
          ..cubicTo(498, 566, 439, 522, 410, 515)
          ..close(),
        pink,
        depth: 7,
      );
      _silk(
        c,
        Path()
          ..moveTo(403, 515)
          ..cubicTo(448, 511, 428, 550, 466, 551)
          ..cubicTo(430, 580, 409, 539, 403, 515)
          ..close(),
        pink,
        depth: 7,
      );
    }
    final band = Path()
      ..moveTo(178, 503)
      ..cubicTo(250, 510, 390, 510, 462, 503)
      ..quadraticBezierTo(478, 511, 459, 522)
      ..cubicTo(387, 540, 253, 540, 181, 522)
      ..quadraticBezierTo(162, 511, 178, 503)
      ..close();
    _silk(
      c,
      band,
      cloud
          ? blue
          : cape
          ? violet
          : pink,
      depth: 7,
    );
    _line(
      c,
      Path()
        ..moveTo(186, 510)
        ..quadraticBezierTo(320, 527, 454, 510),
      const Color(0xcfffffff),
      3,
    );
    if (cloud || cape) {
      _pearl(c, 320, 522, 15, cape ? _gold[1] : const Color(0xffa8ceff));
    } else {
      _pearl(c, 412, 518, 20, const Color(0xffffb8d4));
      _pearl(c, 435, 511, 10, const Color(0xffffe7c0));
    }
  }

  // Mirror each clip around the headphone arch, outside the forehead.
  void _headphones(Canvas c) {
    if (outfit.ears == JellyEars.none || outfit.ears == JellyEars.lace) return;
    if (outfit.ears == JellyEars.holly && crop != null) {
      c.save();
      c.translate(320, 112);
      _hollyBell(c);
      c.restore();
      return;
    }
    for (final side in [-1.0, 1.0]) {
      c.save();
      if (outfit.ears.sign != null) {
        // Zodiac accessories wrap the outer plate of each ear cup.
        c.translate(320 + side * 245, 276);
        c.scale(-side, 1);
      } else {
        c.translate(320 + side * 182, 102);
        c.scale(side, 1);
      }
      switch (outfit.ears) {
        case JellyEars.lace:
        case JellyEars.none:
          break;
        case JellyEars.holly:
          // Keep the Christmas hem anchors across all outfits.
          c.translate(23, 419);
          c.scale(.7);
          c.rotate(-.13);
          _hollyBell(c);
        case JellyEars.wings:
          // Fold the wings closer together in the standalone wardrobe thumbnail.
          c.translate(crop == null ? 42 : -160, crop == null ? 148 : 75);
          for (final i in [2, 1, 0]) {
            c.save();
            if (crop == null) c.scale(.71, 1);
            c.rotate(i * .42);
            final feather = Path()
              ..moveTo(-18, 4)
              ..cubicTo(-44, -66, 40, -67, 69, -144 + i * 22)
              ..cubicTo(105 - i * 14, -85 + i * 18, 55, -4, 11, 12)
              ..quadraticBezierTo(-9, 20, -18, 4)
              ..close();
            _silk(c, feather, const [
              Color(0xffb4cff6),
              Color(0xfffaffff),
              Color(0xffe9e7ff),
              Color(0xffb6cef4),
            ], depth: 8);
            _line(
              c,
              Path()
                ..moveTo(0, -14)
                ..quadraticBezierTo(44, -55, 60, -97 + i * 16),
              const Color(0xccffffff),
              4,
            );
            c.restore();
          }
          _pearl(c, 1, 3, 22, const Color(0xff99dbff));
        case JellyEars.ram:
          c.save();
          c.translate(51, 57);
          c.rotate(-.27);
          _plush(c, 0, 0, 78, 42, const Color(0xffd9efff));
          _plush(c, 4, 4, 51, 24, const Color(0xffa1caef));
          c.restore();
          c.translate(0, 12);
          c.scale(.77);
          _plush(c, 0, -4, 79, 77, const Color(0xffadd6fa));
          final curl = Path()
            ..moveTo(-50, 40)
            ..cubicTo(-80, -53, 36, -72, 40, -11)
            ..cubicTo(45, 46, -26, 40, -18, 1)
            ..quadraticBezierTo(-15, -12, 1, -7);
          _line(c, curl.shift(const Offset(0, 6)), const Color(0xdaf1fdff), 9);
          _line(c, curl, const Color(0xff729aca), 9);
        case JellyEars.seal:
          if (side < 0) {
            _plush(c, -15, 22, 42, 39, _cream);
            _plush(c, 34, 57, 29, 30, _cream);
            _pearl(c, 17, 27, 21, const Color(0xffff92ab));
          } else {
            c.translate(-10, 11);
            c.rotate(.61);
            _plush(c, -6, 7, 84, 62, _cream);
            for (final x in [-39.0, 27.0]) {
              c.drawCircle(
                Offset(x, 4),
                10,
                Paint()..color = const Color(0xff473844),
              );
              c.drawCircle(Offset(x - 3, 1), 3, Paint()..color = Colors.white);
            }
            _plush(c, -17, 22, 16, 13, const Color(0xffbcaea8));
            _plush(c, 5, 22, 16, 13, const Color(0xffbcaea8));
            c.drawCircle(
              const Offset(-6, 13),
              6,
              Paint()..color = const Color(0xff584753),
            );
            _line(
              c,
              Path()
                ..moveTo(43, -44)
                ..quadraticBezierTo(56, -81, 81, -89),
              const Color(0xff658050),
              6,
            );
            _plush(c, 42, -52, 25, 24, const Color(0xffef4165));
          }
        case JellyEars.deer:
          c.save();
          c.translate(46, 52);
          c.rotate(-.46);
          _plush(c, 0, 0, 59, 28, const Color(0xffab705e));
          _plush(c, 3, 3, 36, 14, const Color(0xffeba997));
          c.restore();
          final horn = Path()
            ..moveTo(-14, 29)
            ..quadraticBezierTo(46, -9, 40, -72)
            ..moveTo(13, -2)
            ..quadraticBezierTo(-28, -5, -36, -39)
            ..moveTo(36, -37)
            ..lineTo(73, -48);
          _line(c, horn.shift(const Offset(0, 5)), const Color(0xffc88d73), 42);
          _line(c, horn, const Color(0xffffe8c4), 40);
          _line(
            c,
            horn.shift(const Offset(-4, -5)),
            const Color(0xfffff6e4),
            21,
          );
          for (final y in [-62.0, -21.0, 16.0]) {
            final x = y < -40
                ? 40.0
                : y < 0
                ? 29.0
                : 2.0;
            _line(
              c,
              Path()
                ..moveTo(x - 15, y - 8)
                ..lineTo(x + 15, y + 8),
              const Color(0xffcd4760),
              12,
            );
          }
          _pearl(c, -33, -38, 11, const Color(0xff5fbbac));
          _pearl(c, 71, -49, 11, _gold[1]);
          _pearl(c, 7, 32, 17, const Color(0xffec5472));
        case JellyEars.aries:
          _aries(c);
        case JellyEars.taurus:
          _taurus(c);
        case JellyEars.gemini:
          _gemini(c, right: side > 0);
        case JellyEars.cancer:
          _cancer(c);
        case JellyEars.leo:
          _leo(c);
        case JellyEars.virgo:
          _virgo(c);
        case JellyEars.libra:
          _libra(c, right: side > 0);
        case JellyEars.scorpio:
          _scorpio(c);
        case JellyEars.sagittarius:
          _sagittarius(c);
        case JellyEars.capricorn:
          _capricorn(c);
        case JellyEars.aquarius:
          _aquarius(c);
        case JellyEars.pisces:
          _pisces(c, right: side > 0);
      }
      c.restore();
    }
    if (outfit.ears == JellyEars.sagittarius) _bowAndArrow(c);
  }

  static const _cream = Color(0xfffff8ee);

  void _plush(Canvas c, double x, double y, double rx, double ry, Color dye) {
    final bounds = Rect.fromCenter(
      center: Offset(x, y),
      width: rx * 2,
      height: ry * 2,
    );
    c.drawOval(
      bounds.shift(const Offset(0, 5)),
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
        ..color = const Color(0x40392a58),
    );
    c.drawOval(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.27, -.4),
          radius: .78,
          colors: [
            Color.lerp(dye, Colors.white, .58)!,
            dye,
            Color.lerp(dye, const Color(0xff654865), .32)!,
          ],
          stops: const [0, .59, 1],
        ).createShader(bounds),
    );
    final fringe = Paint()
      ..color = dye.withValues(alpha: .48)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < rx * 2; i++) {
      final a = i * math.pi / rx;
      final p = Offset(x + rx * math.cos(a), y + ry * math.sin(a));
      c.drawLine(
        p - Offset.fromDirection(a, 3),
        p + Offset.fromDirection(a + .35, 2 + 2 * math.sin(i * 13)),
        fringe,
      );
    }
  }

  void _crown(Canvas c) {
    // The darker inner band sits behind the three polished points.
    final back = Path()
      ..moveTo(242, 45)
      ..quadraticBezierTo(320, 10, 398, 45)
      ..lineTo(379, 89)
      ..lineTo(261, 89)
      ..close();
    _fabric(c, back, const [
      Color(0xffffd982),
      Color(0xffb26023),
      Color(0xff8b492e),
    ]);
    final front = Path()
      ..moveTo(234, 35)
      ..quadraticBezierTo(282, 89, 320, 12)
      ..quadraticBezierTo(358, 89, 406, 35)
      ..lineTo(384, 107)
      ..quadraticBezierTo(320, 127, 256, 107)
      ..close();
    c.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xffca7934),
            Color(0xffffdd8a),
            Color(0xfffff9ce),
            Color(0xffffbd47),
            Color(0xffda8128),
            Color(0xffffdf85),
            Color(0xffab5a29),
          ],
        ).createShader(front.getBounds()),
    );
    _line(c, front, const Color(0xffd39442), 3);
    _line(
      c,
      Path()
        ..moveTo(245, 50)
        ..quadraticBezierTo(283, 94, 320, 26)
        ..quadraticBezierTo(357, 94, 395, 50),
      const Color(0xfffff4ba),
      6,
    );
    final rim = Path()
      ..moveTo(255, 100)
      ..quadraticBezierTo(320, 120, 385, 100);
    _line(c, rim, const Color(0xffb06327), 18);
    _line(c, rim.shift(const Offset(0, -3)), const Color(0xffffcf60), 14);
    _line(c, rim.shift(const Offset(0, -7)), const Color(0xfffff9d2), 5);
    for (final p in const [Offset(234, 35), Offset(320, 14), Offset(406, 35)]) {
      _pearl(c, p.dx, p.dy, 13, _gold[1]);
    }
    _gem(c, 320, 78, 26, _gold);
    _pearl(c, 320, 77, 20, const Color(0xff9375ec));
    for (final x in [273.0, 367.0]) {
      _pearl(c, x, 79, 8, const Color(0xffa4e4ff));
    }
  }

  void _headpiece(Canvas c) {
    // The head starts at y=129, below the headphone band at y=61..109.
    if (outfit.hat == JellyHat.crown || outfit.hat == JellyHat.sprout) {
      final crown = outfit.hat == JellyHat.crown;
      c.translate(crown ? 366 : 320, crown ? 186 : 168);
      if (crown) c.rotate(.32);
      c.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: crown ? 90 : 36,
          height: 13,
        ),
        Paint()
          ..color = const Color(0x437967a1)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      c.scale(.66);
      c.translate(-320, crown ? -110 : -88);
    }
    switch (outfit.hat) {
      case JellyHat.none:
        return;
      case JellyHat.glasses:
        _glasses(c);
      case JellyHat.santa:
        _santaHat(c);
      case JellyHat.bow:
        c.translate(404, 181);
        c.scale(.67);
        c.rotate(.48);
        for (var i = 0; i < 2; i++) {
          _fabric(
            c,
            Path()
              ..moveTo(0, 0)
              ..cubicTo(92, -93, 93, -29, 85, 27)
              ..quadraticBezierTo(78, 73, 0, 12)
              ..close(),
            _rose,
          );
          _line(
            c,
            Path()
              ..moveTo(18, 5)
              ..lineTo(51, -7),
            const Color(0xffffd6e4),
            8,
          );
          c.scale(-1, 1);
        }
        _gem(c, 0, 4, 25, _rose);
      case JellyHat.crown:
        _crown(c);
      case JellyHat.sprout:
        _line(
          c,
          Path()
            ..moveTo(315, 88)
            ..quadraticBezierTo(330, 43, 355, 38),
          const Color(0xff54966d),
          13,
        );
        const leaf = [Color(0xffefffb3), Color(0xff9ddd96), Color(0xff4aa588)];
        _fabric(
          c,
          Path()
            ..moveTo(327, 65)
            ..quadraticBezierTo(312, 2, 225, 15)
            ..quadraticBezierTo(250, 88, 327, 65)
            ..close(),
          leaf,
        );
        _fabric(
          c,
          Path()
            ..moveTo(331, 57)
            ..quadraticBezierTo(355, 0, 422, 14)
            ..quadraticBezierTo(407, 75, 331, 57)
            ..close(),
          leaf,
        );
    }
  }

  @override
  bool shouldRepaint(JellyOutfitPainter old) =>
      outfit != old.outfit || crop != old.crop;
}
