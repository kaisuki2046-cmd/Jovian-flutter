part of 'personal_report_page.dart';

typedef _WaterBand = ({double top, double height, double amplitude});

class _WishBottle extends StatelessWidget {
  const _WishBottle({required this.wave, required this.layers});

  final Animation<double> wave;
  final List<({String label, double share})> layers;

  // Divide the centerline between the shoulder and the raised glass base.
  // Usually the heights are exactly proportional. If the smallest share
  // cannot hold a label, give it the minimum height and scale the differences
  // between shares together so unequal values never collapse to equal bands.
  List<_WaterBand> _layoutBands() {
    if (layers.isEmpty) return const [];
    const surface = 233.0;
    const depth = 689.0 - surface;
    const minHeight = 68.0;
    final total = layers.fold(0.0, (sum, layer) => sum + layer.share);
    final smallest = layers.last.share;
    final constrained = depth * smallest / total < minHeight;
    final unitsPerShare = constrained
        ? (depth - minHeight * layers.length) /
              (total - smallest * layers.length)
        : depth / total;
    var top = surface;
    final bands = <_WaterBand>[];
    for (final layer in layers) {
      final height = constrained
          ? minHeight + (layer.share - smallest) * unitsPerShare
          : layer.share * unitsPerShare;
      // The layers are in descending order. A surface can never have a
      // thinner layer above it, so this bound protects both adjacent labels.
      final amplitude = ((height - 64) / 2).clamp(5.0, 20.0);
      bands.add((top: top, height: height, amplitude: amplitude));
      top += height;
    }
    return bands;
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        final scale = side / 800;
        final bands = _layoutBands();
        return Center(
          child: SizedBox.square(
            dimension: side,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('destiny-wish-bottle'),
                    painter: _WishBottlePainter(wave, bands),
                    willChange: wave.isAnimating,
                  ),
                ),
                for (final (index, band) in bands.indexed)
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: Offset(
                        side / 2,
                        (band.top + band.height / 2) * scale,
                      ),
                      width: (index == 0 ? 456 : 394) * scale,
                      height: (band.height - 2 * band.amplitude - 2) * scale,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        layers[index].label,
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: math.min(16, side * .08),
                          fontWeight: FontWeight.w600,
                          height: 1,
                          color: const Color(0xc223232c),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

// 800 × 800 artwork from 星愿瓶-柔和描边版.svg. Keep the glass and lettering
// still. Only the three paths inside the glass move during the eight-second loop.
class _WishBottlePainter extends CustomPainter {
  _WishBottlePainter(this.wave, this.bands) : super(repaint: wave);

  final Animation<double> wave;
  final List<_WaterBand> bands;

  static final _interior = Path()
    ..moveTo(319, 116)
    ..cubicTo(306, 211, 275, 254, 187, 285)
    ..cubicTo(110, 312, 74, 326, 74, 359)
    ..cubicTo(74, 404, 115, 456, 155, 498)
    ..cubicTo(191, 536, 184, 563, 177, 628)
    ..cubicTo(169, 705, 180, 733, 219, 733)
    ..cubicTo(276, 733, 331, 689, 400, 689)
    ..cubicTo(469, 689, 524, 733, 581, 733)
    ..cubicTo(620, 733, 631, 705, 623, 628)
    ..cubicTo(616, 563, 609, 536, 645, 498)
    ..cubicTo(685, 456, 726, 404, 726, 359)
    ..cubicTo(726, 326, 690, 312, 613, 285)
    ..cubicTo(525, 254, 494, 211, 481, 116)
    ..close();

  static final _silhouette = Path()
    ..moveTo(296, 106)
    ..cubicTo(283, 196, 264, 231, 178, 261)
    ..cubicTo(93, 290, 48, 309, 48, 359)
    ..cubicTo(48, 414, 92, 471, 136, 516)
    ..cubicTo(165, 546, 156, 570, 151, 625)
    ..cubicTo(142, 724, 164, 759, 219, 759)
    ..cubicTo(283, 759, 336, 715, 400, 715)
    ..cubicTo(464, 715, 517, 759, 581, 759)
    ..cubicTo(636, 759, 658, 724, 649, 625)
    ..cubicTo(644, 570, 635, 546, 664, 516)
    ..cubicTo(708, 471, 752, 414, 752, 359)
    ..cubicTo(752, 309, 707, 290, 622, 261)
    ..cubicTo(536, 231, 517, 196, 504, 106)
    ..close();

  static final _cork = Path()
    ..moveTo(319, 55)
    ..quadraticBezierTo(318, 43, 331, 41)
    ..quadraticBezierTo(400, 29, 469, 41)
    ..quadraticBezierTo(482, 43, 481, 55)
    ..lineTo(476, 113)
    ..quadraticBezierTo(475, 124, 462, 125)
    ..quadraticBezierTo(400, 132, 338, 125)
    ..quadraticBezierTo(325, 124, 324, 113)
    ..close();

  static final _lip = Path()
    ..moveTo(288, 94)
    ..quadraticBezierTo(288, 84, 301, 82)
    ..quadraticBezierTo(400, 62, 499, 82)
    ..quadraticBezierTo(512, 84, 512, 94)
    ..lineTo(511, 105)
    ..quadraticBezierTo(510, 114, 501, 111)
    ..quadraticBezierTo(400, 90, 299, 111)
    ..quadraticBezierTo(290, 114, 289, 105)
    ..close();

  static final _lipShine = Path()
    ..moveTo(308, 96)
    ..quadraticBezierTo(336, 90, 365, 88)
    ..moveTo(383, 86)
    ..lineTo(388, 86)
    ..moveTo(410, 86)
    ..quadraticBezierTo(453, 87, 488, 95);

  static final _neck = Path()
    ..moveTo(302, 194)
    ..cubicTo(307, 183, 311, 169, 314, 157);

  static final _shoulder = Path()
    ..moveTo(99, 311)
    ..cubicTo(150, 289, 218, 274, 274, 231)
    ..cubicTo(290, 218, 310, 239, 296, 254)
    ..cubicTo(259, 297, 181, 327, 116, 348)
    ..cubicTo(90, 356, 76, 321, 99, 311)
    ..close();

  static final _base = Path()
    ..moveTo(164, 681)
    ..cubicTo(163, 667, 182, 665, 185, 679)
    ..cubicTo(191, 712, 208, 720, 239, 715)
    ..cubicTo(253, 713, 257, 730, 244, 734)
    ..cubicTo(205, 747, 167, 727, 164, 681)
    ..close();

  static final _fleck = Path()
    ..moveTo(270, 722)
    ..lineTo(282, 718);

  // Cache the SVG curves around y = 0. Placement and amplitude are applied
  // at paint time without rebuilding paths or laying out text on every tick.
  static Path _water(double x, double period) {
    const waves = [
      (1.14, 5.68, 11.16),
      (16.63, 23.26, 29.34),
      (35.43, 40.87, 42.0),
      (43.14, 39.38, 32.16),
      (24.94, 14.95, 8.34),
      (1.73, -1.13, 0.0),
    ];
    const y = -21.0;
    final path = Path()..moveTo(x, y);
    final step = period / 18;
    var cursor = x;
    for (var i = 0; i < 4; i++) {
      for (final (first, second, end) in waves) {
        path.cubicTo(
          cursor + step,
          y + first,
          cursor + step * 2,
          y + second,
          cursor + step * 3,
          y + end,
        );
        cursor += step * 3;
      }
    }
    return path
      ..lineTo(cursor, 800)
      ..lineTo(x, 800)
      ..close();
  }

  static final _waves = [
    (path: _water(-975, 478), travel: 956.0, color: const Color(0xffaedbca)),
    (path: _water(-275, 552), travel: -1104.0, color: const Color(0xffd7bfdf)),
    (path: _water(-667, 445), travel: 445.0, color: const Color(0xff96c2da)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const glass = Color(0xfff4e9cf);
    const shine = Color(0xfffffdf7);
    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.1
      ..color = const Color(0xffa18c81);

    void glassPart(Path path, Color color) {
      canvas.drawPath(path, fill..color = color);
      canvas.drawPath(path, stroke);
    }

    canvas.save();
    canvas.scale(size.shortestSide / 800);
    glassPart(_silhouette, glass);
    canvas.save();
    canvas.clipPath(_interior);
    for (final (index, band) in bands.indexed) {
      final layer = _waves[index];
      canvas.save();
      canvas.translate(wave.value * layer.travel, band.top);
      canvas.scale(1, band.amplitude / 21);
      canvas.drawPath(layer.path, fill..color = layer.color);
      canvas.restore();
    }
    canvas.restore();

    glassPart(_cork, const Color(0xffbc9e86));
    glassPart(_lip, glass);
    stroke.color = shine;
    canvas.drawPath(_lipShine, stroke..strokeWidth = 5.5);
    canvas.drawPath(_neck, stroke..strokeWidth = 16);
    canvas.drawPath(_shoulder, fill..color = shine);
    canvas.drawPath(_base, fill);
    canvas.drawPath(_fleck, stroke..strokeWidth = 15);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WishBottlePainter oldDelegate) =>
      wave != oldDelegate.wave || bands != oldDelegate.bands;
}
