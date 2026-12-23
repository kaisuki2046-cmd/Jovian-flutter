import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'report_motion.dart';

part 'zodiac_botanicals.dart';
part 'zodiac_motion.dart';
part 'zodiac_seasons.dart';

enum ZodiacArt {
  aries('白羊', '♈', '01_aries', 8.9, Rect.fromLTWH(36.5, 36, 67, 67)),
  taurus('金牛', '♉', '02_taurus', 9.6, Rect.fromLTWH(39, 39, 64, 64)),
  gemini('双子', '♊', '03_gemini', 9.2, Rect.fromLTWH(39, 41, 62, 62)),
  cancer('巨蟹', '♋', '04_cancer', 8.4, Rect.fromLTWH(38, 42, 62, 62)),
  leo('狮子', '♌', '05_leo', 9, Rect.fromLTWH(43, 44, 60, 60)),
  virgo('处女', '♍', '06_virgo', 7.6, Rect.fromLTWH(40, 42, 62, 62)),
  libra('天秤', '♎', '07_libra', 8.8, Rect.fromLTWH(38, 40, 64, 64)),
  scorpio('天蝎', '♏', '08_scorpio', 7.6, Rect.fromLTWH(39, 40, 63, 63)),
  sagittarius('射手', '♐', '09_sagittarius', 9.1, Rect.fromLTWH(36, 38, 66, 66)),
  capricorn('摩羯', '♑', '10_capricorn', 8, Rect.fromLTWH(39, 42, 62, 62)),
  aquarius('水瓶', '♒', '11_aquarius', 8.4, Rect.fromLTWH(38, 37, 66, 66)),
  pisces('双鱼', '♓', '12_pisces', 9.2, Rect.fromLTWH(42, 42, 61, 61));

  const ZodiacArt(
    this.label,
    this.glyph,
    this.file,
    this._weight,
    this._portrait,
  );

  final String label;
  final String glyph;
  final String file;
  final double _weight;
  final Rect _portrait;

  static final bySign = Map<String, ZodiacArt>.unmodifiable({
    for (final art in values) art.label: art,
  });

  AssetImage get asset =>
      AssetImage('src/features/account/history/assets/zodiac/$file.png');
  ImageProvider get image => ResizeImage(asset, width: 256);
}

class ZodiacEmblem extends StatefulWidget {
  const ZodiacEmblem(this.art, {super.key, this.fullResolution = false});

  final ZodiacArt art;
  final bool fullResolution;

  @override
  State<ZodiacEmblem> createState() => _ZodiacEmblemState();
}

class _ZodiacEmblemState extends ReportMotionState<ZodiacEmblem> {
  final _garden = _GardenMotion();

  @override
  Duration get period => _GardenMotion.period;

  @override
  void initState() {
    super.initState();
    motion.addListener(() => _garden.tick(motion.value));
  }

  @override
  Widget build(BuildContext context) {
    final art = widget.art;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox.square(
      dimension: 104,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SignPainter(art, dark),
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _SeasonPainter(art, dark, _garden, motion),
                  willChange: true,
                ),
              ),
            ),
          ),
          Positioned.fromRect(
            rect: art._portrait,
            child: Transform.rotate(
              angle: .13,
              child: Image(
                image: widget.fullResolution ? art.asset : art.image,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.art, this.dark);
  final ZodiacArt art;
  final bool dark;

  // Draw in the same 104-unit square as the portrait. Keep the distinguishing
  // horns, loops and arrowheads clear of the lower-right overlap.
  @override
  void paint(Canvas canvas, Size size) {
    final mark = Path();
    switch (art) {
      case ZodiacArt.aries:
        mark
          ..moveTo(13.1, 40.3)
          ..cubicTo(-2, 21.7, 17.3, 2, 30.2, 18.1)
          ..cubicTo(39.5, 29, 38.1, 56, 36.8, 75.2)
          ..cubicTo(36.7, 50.8, 40, 24.2, 52.1, 15.4)
          ..cubicTo(71.5, .7, 82, 26.1, 67.9, 37.8);
      case ZodiacArt.taurus:
        mark
          ..moveTo(7, 13)
          ..cubicTo(18, 13, 17, 33, 36, 33)
          ..cubicTo(55, 33, 54, 13, 65, 13)
          ..addOval(Rect.fromCircle(center: const Offset(36, 54), radius: 21));
      case ZodiacArt.gemini:
        mark
          ..moveTo(7, 12)
          ..quadraticBezierTo(38, 24, 69, 12)
          ..moveTo(7, 73)
          ..quadraticBezierTo(38, 61, 69, 73)
          ..moveTo(21, 16.2)
          ..lineTo(21, 68.8)
          ..moveTo(55, 16.2)
          ..lineTo(55, 68.8);
      case ZodiacArt.cancer:
        mark
          ..addOval(Rect.fromCircle(center: const Offset(19, 38), radius: 10.5))
          ..moveTo(8.5, 38)
          ..cubicTo(8.5, 16, 42, 5, 69, 18)
          ..addOval(Rect.fromCircle(center: const Offset(59, 38), radius: 10.5))
          ..moveTo(69.5, 38)
          ..cubicTo(69.5, 60, 36, 71, 9, 58);
      case ZodiacArt.leo:
        mark
          ..addOval(
            Rect.fromCircle(center: const Offset(18.5, 56), radius: 11.5),
          )
          ..moveTo(30, 56)
          ..cubicTo(30, 44, 21, 39, 21, 29)
          ..cubicTo(21, 7, 54, 5, 54, 27)
          ..cubicTo(54, 37, 41, 48, 41, 55)
          ..cubicTo(41, 64, 49, 67, 55, 56);
      case ZodiacArt.virgo:
      case ZodiacArt.scorpio:
        mark
          ..moveTo(6, 15)
          ..quadraticBezierTo(11, 19, 11, 27)
          ..lineTo(11, 55)
          ..moveTo(11, 27)
          ..cubicTo(11, 11, 27, 11, 27, 25)
          ..lineTo(27, 55)
          ..moveTo(27, 27)
          ..cubicTo(27, 11, 43, 11, 43, 25)
          ..lineTo(43, 42);
        if (art == ZodiacArt.virgo) {
          mark
            ..cubicTo(43, 53, 49, 62, 60, 65)
            ..moveTo(43, 42)
            ..cubicTo(43, 29, 60, 19, 62, 34)
            ..cubicTo(64, 48, 51, 62, 32, 67);
        } else {
          mark
            ..cubicTo(43, 61, 54, 61, 70, 32)
            ..moveTo(56, 35)
            ..lineTo(70, 32)
            ..lineTo(73, 46);
        }
      case ZodiacArt.libra:
        mark
          ..moveTo(7, 45)
          ..lineTo(25, 45)
          ..cubicTo(11, 34, 18, 12, 38, 12)
          ..cubicTo(58, 12, 65, 34, 51, 45)
          ..lineTo(69, 45)
          ..moveTo(7, 63)
          ..lineTo(69, 63);
      case ZodiacArt.sagittarius:
        mark
          ..moveTo(9, 73)
          ..lineTo(68, 14)
          ..moveTo(38, 14)
          ..lineTo(68, 14)
          ..lineTo(68, 44)
          ..moveTo(11, 39)
          ..lineTo(43, 71);
      case ZodiacArt.capricorn:
        mark
          ..moveTo(6, 17)
          ..quadraticBezierTo(13, 22, 13, 32)
          ..lineTo(13, 54)
          ..moveTo(13, 32)
          ..cubicTo(13, 11, 30, 6, 35, 25)
          ..cubicTo(39, 41, 42, 51, 54, 51)
          ..cubicTo(70, 51, 70, 30, 57, 30)
          ..cubicTo(39, 30, 46, 68, 22, 72);
      case ZodiacArt.aquarius:
        for (final top in [14.0, 42.0]) {
          mark
            ..moveTo(7, top + 13)
            ..lineTo(24, top)
            ..lineTo(30, top + 13)
            ..lineTo(47, top)
            ..lineTo(53, top + 13)
            ..lineTo(70, top);
        }
      case ZodiacArt.pisces:
        mark
          ..moveTo(10, 12)
          ..cubicTo(32, 27, 32, 57, 10, 72)
          ..moveTo(66, 12)
          ..cubicTo(44, 27, 44, 57, 66, 72)
          ..moveTo(9, 42)
          ..lineTo(67, 42);
    }
    final (ink, stem, glint) = _stemColors(art);
    final pen = _GardenPen(canvas, dark);
    final width = art._weight;
    pen.stroke(mark, pen.paper, width + 2.7);
    pen.stroke(mark, ink, width);
    pen.stroke(mark, stem, width - 3.3);
    if (art == ZodiacArt.aries) {
      pen.stroke(
        Path()
          ..moveTo(10.7, 29)
          ..quadraticBezierTo(11, 22, 14.6, 19.3)
          ..moveTo(29, 18.5)
          ..quadraticBezierTo(35, 25.3, 36, 40.3)
          ..moveTo(38.6, 61.6)
          ..lineTo(38, 71)
          ..moveTo(45, 30.4)
          ..quadraticBezierTo(50, 15.2, 60.6, 13)
          ..moveTo(73.4, 24.6)
          ..quadraticBezierTo(74, 31.1, 68, 36.3),
        const Color(0xffcce2a0),
        1.35,
      );
    } else {
      // Short, offset pen strokes follow the curves without filling the loops.
      canvas.save();
      canvas.translate(-.65, -.8);
      for (final line in mark.computeMetrics()) {
        final n = line.length;
        pen.stroke(line.extractPath(.07 * n, .33 * n), glint, 1.2);
        if (n > 42) pen.stroke(line.extractPath(.61 * n, .8 * n), glint, 1.2);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SignPainter oldDelegate) =>
      art != oldDelegate.art || dark != oldDelegate.dark;
}

class _SeasonPainter extends CustomPainter {
  _SeasonPainter(this.art, this.dark, this.garden, this.motion)
    : super(repaint: motion);

  final ZodiacArt art;
  final bool dark;
  final _GardenMotion garden;
  final Animation<double> motion;

  @override
  void paint(Canvas canvas, Size size) {
    _GardenPen(canvas, dark, garden).decorate(art);
  }

  @override
  bool shouldRepaint(_SeasonPainter oldDelegate) =>
      art != oldDelegate.art ||
      dark != oldDelegate.dark ||
      garden != oldDelegate.garden ||
      motion != oldDelegate.motion;
}
