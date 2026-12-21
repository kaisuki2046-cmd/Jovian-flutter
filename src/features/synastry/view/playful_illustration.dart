part of 'playful_report.dart';

class _Highlight extends StatelessWidget {
  const _Highlight(this.label, this.size, this.tint, {this.pen = false});
  final String label;
  final double size;
  final Color tint;
  final bool pen;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Brush(tint),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: _type(size, pen: pen, weight: FontWeight.w800),
        textAlign: TextAlign.center,
      ),
    ),
  );
}

class _Brush extends CustomPainter {
  const _Brush(this.tint);
  final Color tint;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .67)
        ..lineTo(w, h * .62)
        ..lineTo(w - 3, h * .8)
        ..lineTo(w, h * .96)
        ..lineTo(0, h * .98)
        ..lineTo(3, h * .84)
        ..close(),
      Paint()..color = tint,
    );
  }

  @override
  bool shouldRepaint(_Brush old) => old.tint != tint;
}

class _Illustration extends StatefulWidget {
  const _Illustration(this.sample);
  final PlayfulSample sample;

  @override
  State<_Illustration> createState() => _IllustrationState();
}

class _IllustrationState extends State<_Illustration> {
  int _line = 0;

  @override
  void didUpdateWidget(_Illustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sample != widget.sample) _line = 0;
  }

  void _nextLine() {
    setState(() => _line = (_line + 1) % widget.sample.lines.length);
  }

  @override
  Widget build(BuildContext context) {
    final sample = widget.sample;
    final text = sample.lines[_line];
    return Semantics(
      button: true,
      liveRegion: true,
      label: sample.alt + text,
      hint: '点一下听下一句',
      onTap: _nextLine,
      excludeSemantics: true,
      child: TextButton(
        key: const ValueKey('playful-illustration'),
        onPressed: _nextLine,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          overlayColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _Annotations())),
            Positioned(
              left: 44,
              top: 4,
              width: 200,
              height: 184,
              child: Transform.rotate(
                angle: -.04,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: _white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x36593c30),
                        blurRadius: 4,
                        offset: Offset(1, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    key: const ValueKey('playful-report-art'),
                    fit: StackFit.expand,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 21, 22, 6),
                        child: Image(
                          image: sample.picture,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                      Positioned(
                        right: 6,
                        top: 5,
                        width: 108,
                        height: 51,
                        child: FittedBox(
                          alignment: Alignment.topRight,
                          child: _RarityStamp(sample),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 26,
              top: 13,
              width: 54,
              height: 14,
              child: Transform.rotate(
                angle: -.46,
                child: const ColoredBox(color: Color(0xb6ffc988)),
              ),
            ),
            Positioned(
              left: 206,
              top: 120,
              width: 74,
              height: 59,
              // Keep the handwriting, tape and paper on the same plane.
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 0, .00032)
                  ..setEntry(3, 1, -.00018)
                  ..rotateZ(.096),
                child: CustomPaint(
                  key: const ValueKey('playful-speech'),
                  painter: const _Memo(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 7, 4, 4),
                    child: Column(
                      children: [
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 165),
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(scale: animation, child: child),
                            child: FittedBox(
                              key: ValueKey(_line),
                              fit: BoxFit.scaleDown,
                              child: Text(
                                text,
                                style: _type(
                                  13,
                                  color: const Color(0xff67523f),
                                  pen: true,
                                  weight: FontWeight.w400,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          '戳我换一句',
                          style: _type(
                            10.5,
                            color: const Color(0xff886849),
                            weight: FontWeight.w400,
                            pen: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 6,
              top: 142,
              width: 62,
              height: 19,
              child: Transform.rotate(
                angle: -.06,
                child: ColoredBox(
                  color: const Color(0xffb3e5bd),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(sample.note, style: _type(13, pen: true)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Annotations extends CustomPainter {
  const _Annotations();
  @override
  void paint(Canvas c, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = _ink;
    c.drawPath(
      Path()
        ..moveTo(23, 136)
        ..quadraticBezierTo(10, 116, 37, 109)
        ..moveTo(28, 105)
        ..lineTo(37, 109)
        ..lineTo(32, 118),
      pen,
    );
    c.save();
    c.translate(201, 135);
    c.scale(.76);
    c.rotate(-.085);
    c.drawRect(
      const Rect.fromLTWH(0, 0, 91, 65),
      Paint()..color = const Color(0x65def6dc),
    );
    pen
      ..color = const Color(0x998ac5a0)
      ..strokeWidth = .85;
    for (double x = 0; x < 92; x += 13) {
      c.drawLine(Offset(x, 0), Offset(x, 65), pen);
    }
    for (double y = 0; y < 66; y += 13) {
      c.drawLine(Offset(0, y), Offset(91, y), pen);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Annotations oldDelegate) => false;
}

class _Memo extends CustomPainter {
  const _Memo();
  @override
  void paint(Canvas c, Size size) {
    const w = 106.0, h = 84.0;
    c.save();
    c.scale(size.width / w, size.height / h);
    final p = Paint();
    final note = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(15, h)
      ..lineTo(0, h - 14)
      ..close();
    c.drawPath(
      note.shift(const Offset(1, 2.5)),
      p..color = const Color(0x34ba836e),
    );
    c.drawPath(note, p..color = const Color(0xfffff0bc));
    c.drawPath(
      Path()
        ..moveTo(0, h - 14)
        ..lineTo(15, h)
        ..lineTo(13, h - 14)
        ..close(),
      p..color = const Color(0xffffd787),
    );
    c.drawPath(
      Path()
        ..moveTo(25, -4)
        ..lineTo(75, -9)
        ..lineTo(77, 3)
        ..lineTo(27, 8)
        ..close(),
      p..color = const Color(0xbffbc08b),
    );
    c.translate(w - 3, h - 3);
    c.rotate(.28);
    final star = Path();
    for (int i = 0; i < 10; i++) {
      final radius = i.isEven ? 13.5 : 7.4;
      final angle = i * math.pi / 5 - math.pi / 2;
      final x = radius * math.cos(angle), y = radius * math.sin(angle);
      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }
    star.close();
    c.drawPath(
      star,
      p
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 5
        ..color = _white,
    );
    c.drawPath(
      star,
      p
        ..strokeWidth = 2
        ..color = const Color(0xffffbc50),
    );
    c.drawPath(star, p..style = PaintingStyle.fill);
    for (final x in [-3.0, 3.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, .5), width: 2.4, height: 4.4),
        p..color = _ink,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Memo oldDelegate) => false;
}
