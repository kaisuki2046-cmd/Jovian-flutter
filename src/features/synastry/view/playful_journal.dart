part of 'playful_report.dart';

const _blueSlipBounds = Rect.fromLTWH(92, 19, 176, 72);
const _printOrigin = Offset(40, 95);
const _printInset = Offset(4, 2);

/// A single paper layout for the popup, saved reading and shared poster.
class _Journal extends StatelessWidget {
  const _Journal(this.sample, this.outcome, this.analysis, this.sealPercent);
  final ValueNotifier<int> sealPercent;
  final DrawingAnalysis? analysis;
  final PlayfulSample sample;
  final PlayfulOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final layout = _placeArt(sample, analysis);
    final rank = sample.drawing?.rarity ?? analysis?.rarity;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 424),
          child: FittedBox(
            child: MediaQuery.withNoTextScaling(
              child: SizedBox(
                width: 360,
                height: 490 + layout.extra,
                child: Transform.rotate(
                  angle: -.027,
                  child: CustomPaint(
                    painter: const _Binder(),
                    child: ValueListenableBuilder<int>(
                      valueListenable: sealPercent,
                      child: _Illustration(sample, layout),
                      builder: (context, percent, illustration) {
                        final seal = _sealBounds(_sealSide * percent / 100);
                        final titleInset = math.max(
                          8.0,
                          _blueSlipBounds.right - seal.left,
                        );
                        return Stack(
                          children: [
                            Positioned.fromRect(
                              rect: _blueSlipBounds,
                              child: Transform.rotate(
                                angle: -.024,
                                child: CustomPaint(
                                  key: const ValueKey('playful-report-slip'),
                                  painter: const _BlueSlip(),
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      8,
                                      15,
                                      titleInset,
                                      4,
                                    ),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          height: 19,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              '我 × ${sample.partner} 的合盘报告',
                                              style: _type(
                                                14,
                                                color: const Color(0xff394859),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: _Highlight(
                                              sample.title,
                                              26,
                                              _sun,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: _printOrigin.dx - _printInset.dx,
                              top: _printOrigin.dy - _printInset.dy,
                              width: 288,
                              height: 302 + layout.extra,
                              child: illustration!,
                            ),
                            if (rank != null)
                              Positioned.fromRect(
                                rect: seal,
                                child: _RarityStamp(rank),
                              ),
                            Positioned(
                              left: 45,
                              top: 397 + layout.extra,
                              width: 270,
                              height: 42,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        outcome.setup,
                                        style: _type(
                                          15,
                                          weight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: _Highlight(
                                        outcome.punch,
                                        15,
                                        _sun,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Coordinates are paper units. The parent scales the binding and content together.
class _Binder extends CustomPainter {
  const _Binder();
  @override
  void paint(Canvas c, Size size) {
    final bottom = size.height - 45;
    final fill = Paint();
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const raspberry = Color(0xffed4865);
    const edge = Color(0xffc83252);
    const paper = Color(0xfffffbef);
    final cover = RRect.fromLTRBR(
      15,
      10,
      345,
      bottom + 30,
      const Radius.circular(18),
    );
    c.drawRRect(
      cover.shift(const Offset(-7, 6)),
      fill..color = const Color(0x49ff9ba2),
    );
    c.drawRRect(cover.shift(const Offset(0, 3)), fill..color = edge);
    c.drawRRect(cover, fill..color = raspberry);
    c.save();
    c.clipRRect(cover);
    pen
      ..strokeWidth = 2
      ..color = const Color(0x20ffded0);
    for (double i = -size.height; i < 350; i += 6) {
      c.drawLine(Offset(i, 365), Offset(i + size.height, 5), pen);
    }
    pen
      ..strokeWidth = 8
      ..color = const Color(0x11a31843);
    for (double i = 18; i < size.height; i += 50) {
      c.drawLine(Offset(i, 0), Offset(i, size.height), pen);
      c.drawLine(Offset(0, i), Offset(360, i), pen);
    }
    c.restore();
    c.drawRRect(
      RRect.fromLTRBR(25, 25, 339, bottom + 16, const Radius.circular(9)),
      fill..color = edge,
    );
    // Mint page flags underneath the stack.
    for (var i = 0; i < 3; i++) {
      c.drawRect(
        Rect.fromLTWH(10 + i * 5.0, 92 + i * 28.0, 34, 19),
        fill..color = const Color(0xff89d9b2),
      );
    }
    for (int i = 4; i >= 0; i--) {
      final offset = i * 1.75;
      final page = Rect.fromLTRB(
        34 + offset * .35,
        26 + offset,
        332 + offset * .35,
        bottom + offset,
      );
      c.drawRect(page, fill..color = paper);
      c.drawRect(
        page,
        pen
          ..strokeWidth = .65
          ..color = const Color(0x55ad6570),
      );
    }
    pen
      ..strokeWidth = .75
      ..color = const Color(0xffe5e1d6);
    for (double x = 48; x <= 308; x += 20) {
      c.drawLine(Offset(x, 47), Offset(x, bottom - 14), pen);
    }
    for (double y = 47; y <= bottom - 14; y += 20) {
      c.drawLine(Offset(48, y), Offset(308, y), pen);
    }
    // A fabric bookmark emerging between the page edges.
    c.save();
    c.translate(0, bottom - 333);
    c.drawPath(
      Path()
        ..moveTo(247, 333)
        ..lineTo(272, 333)
        ..lineTo(272, 371)
        ..lineTo(259.5, 359)
        ..lineTo(247, 371)
        ..close(),
      fill..color = const Color(0xffaaddee),
    );
    c.drawRect(
      const Rect.fromLTWH(247, 333, 25, 5),
      fill..color = const Color(0x332e7ba0),
    );
    c.restore();
    // The ring crosses the page edge and catches light on the upper arc.
    for (final y in [
      61.0,
      98.0,
      135.0,
      bottom - 107,
      bottom - 70,
      bottom - 33,
    ]) {
      c.drawCircle(Offset(321, y), 5, fill..color = const Color(0xfff1c5c2));
      c.drawCircle(Offset(321, y), 3.9, fill..color = edge);
      final wire = Path()
        ..moveTo(321, y)
        ..cubicTo(321, y - 20, 353, y - 20, 353, y);
      c.drawPath(
        wire.shift(const Offset(0, 1.7)),
        pen
          ..strokeWidth = 3.8
          ..color = const Color(0x325b3c40),
      );
      c.drawPath(
        wire,
        pen
          ..strokeWidth = 3.3
          ..color = const Color(0xff827d80),
      );
      c.drawPath(
        wire.shift(const Offset(0, -.7)),
        pen
          ..strokeWidth = 1.1
          ..color = const Color(0xfff5f3ea),
      );
    }
  }

  @override
  bool shouldRepaint(_Binder oldDelegate) => false;
}

class _BlueSlip extends CustomPainter {
  const _BlueSlip();
  @override
  void paint(Canvas c, Size size) {
    final paper = Path()..moveTo(0, 0);
    for (double x = 15; x < size.width; x += 24) {
      paper
        ..lineTo(x - 2, 0)
        ..lineTo(x - 2, 7)
        ..arcToPoint(
          Offset(x + 2, 7),
          radius: const Radius.circular(4),
          largeArc: true,
          clockwise: false,
        )
        ..lineTo(x + 2, 0);
    }
    paper
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    c.drawPath(
      paper.shift(const Offset(2, 3)),
      Paint()..color = const Color(0x24b57661),
    );
    c.drawPath(paper, Paint()..color = const Color(0xffc9ebfa));
    final clip = Path()
      ..moveTo(93, 0)
      ..lineTo(93, -2)
      ..cubicTo(93, -11, 105, -11, 105, -2)
      ..lineTo(105, 13)
      ..cubicTo(105, 20, 96, 20, 96, 13)
      ..lineTo(96, 6)
      ..cubicTo(96, 2, 102, 2, 102, 6)
      ..lineTo(102, 12);
    final metal = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.save();
    c.translate(size.width / 2, 0);
    c.scale(.8);
    c.translate(-99, 0);
    c.drawPath(
      clip.shift(const Offset(1, 1)),
      metal
        ..strokeWidth = 2
        ..color = const Color(0x3347536a),
    );
    c.drawPath(
      clip,
      metal
        ..strokeWidth = 1.6
        ..color = const Color(0xff45526d),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_BlueSlip oldDelegate) => false;
}
