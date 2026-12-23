part of 'playful_report.dart';

class _Highlight extends StatelessWidget {
  const _Highlight(this.label, this.size, this.tint);
  final String label;
  final double size;
  final Color tint;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Brush(tint),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: _type(size, weight: FontWeight.w800),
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
  const _Illustration(this.sample, this.layout);
  final _ArtLayout layout;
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
    final zoom = _zoom(sample);
    final layout = widget.layout;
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          overlayColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              left: _printInset.dx,
              top: _printInset.dy,
              right: _printInset.dx,
              bottom: 5 + layout.extra,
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
                    Positioned.fill(
                      child: ClipRect(
                        child: Transform.scale(
                          scale: layout.subjectFit,
                          alignment: Alignment.bottomCenter,
                          child: Transform.scale(
                            scale: zoom,
                            child: Image(
                              image: sample.picture,
                              fit: BoxFit.contain,
                              alignment: Alignment.center,
                              filterQuality: FilterQuality.medium,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!layout.docked)
                      Positioned.fromRect(
                        rect: layout.speech,
                        child: FittedBox(
                          child: SizedBox(
                            width: _asideWidth,
                            height:
                                layout.speech.height *
                                _asideWidth /
                                layout.speech.width,
                            child: _SpeechAside(
                              text,
                              onRight: layout.onRight,
                              above:
                                  layout.speech.center.dy <
                                  _printSize.height / 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (layout.docked)
              Positioned.fromRect(
                rect: layout.speech.shift(_printInset),
                child: _SpeechAside(
                  text,
                  onRight: false,
                  above: false,
                  docked: true,
                ),
              ),
            Positioned(
              left: 0,
              top: 5,
              width: 72,
              height: 20,
              child: Transform.rotate(
                angle: -.12,
                child: ColoredBox(
                  color: const Color(0xffb3e5bd),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(sample.note, style: _type(14)),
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

class _SpeechAside extends StatelessWidget {
  const _SpeechAside(
    this.text, {
    required this.onRight,
    required this.above,
    this.docked = false,
  });
  final bool docked;
  final bool above;
  final String text;
  final bool onRight;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xff385675);
    return Flex(
      direction: docked ? Axis.horizontal : Axis.vertical,
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: CustomPaint(
            key: const ValueKey('playful-speech'),
            painter: _SpeechCloud(onRight: onRight, above: above),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 60,
                minWidth: double.infinity,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 17, 12, 7),
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 165),
                  child: FittedBox(
                    key: ValueKey(text),
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text,
                      style: _type(14.5),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4, width: 9),
        DecoratedBox(
          decoration: const ShapeDecoration(
            color: Color(0xf5ffffff),
            shape: StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: onRight || docked
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              children: [
                Text('戳我换一句', style: _type(12, color: blue)),
                const SizedBox(width: 4),
                CustomPaint(
                  size: const Size(19, 14),
                  painter: _HintArrow(onRight: onRight),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SpeechCloud extends CustomPainter {
  const _SpeechCloud({required this.onRight, required this.above});
  final bool above;
  final bool onRight;

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    c.save();
    if (onRight) {
      c.translate(w, 0);
      c.scale(-1, 1);
    }
    final bubble = Path()..moveTo(23, 10);
    if (!above) {
      bubble
        ..lineTo(w - 48, 10)
        ..quadraticBezierTo(w - 38, 8, w - 29, 0)
        ..quadraticBezierTo(w - 29, 5, w - 34, 10);
    }
    bubble
      ..lineTo(w - 23, 10)
      ..quadraticBezierTo(w, 10, w, 33)
      ..lineTo(w, h - 23);
    if (above) {
      // Point toward the drawing, clear of the hint directly underneath.
      bubble
        ..quadraticBezierTo(w, h - 15, w - 5, h - 9)
        ..quadraticBezierTo(w - 3, h - 2, w + 3, h + 2)
        ..quadraticBezierTo(w - 6, h + 2, w - 12, h - 3)
        ..quadraticBezierTo(w - 17, h, w - 24, h);
    } else {
      bubble.quadraticBezierTo(w, h, w - 24, h);
    }
    bubble
      ..lineTo(24, h)
      ..quadraticBezierTo(0, h, 0, h - 23)
      ..lineTo(0, 33)
      ..quadraticBezierTo(0, 10, 23, 10)
      ..close();
    final p = Paint()..color = const Color(0xffffce83);
    c.drawPath(bubble.shift(const Offset(1, 2)), p);
    c.drawPath(bubble, p..color = const Color(0xfffff3c7));
    c.drawPath(
      bubble,
      p
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.55
        ..color = _ink,
    );

    // A sticker on the rim and two little glints beside the tail.
    c.save();
    c.translate(1, 16);
    c.rotate(-.24);
    final star = Path();
    for (int i = 0; i < 10; i++) {
      final radius = i.isEven ? 13.0 : 7.6;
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
        ..strokeWidth = 5
        ..color = _white,
    );
    c.drawPath(
      star,
      p
        ..strokeWidth = 2.8
        ..color = _ink,
    );
    c.drawPath(
      star,
      p
        ..style = PaintingStyle.fill
        ..color = _sun,
    );
    for (final x in [-3.0, 3.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, -.3), width: 1.8, height: 3.6),
        p..color = _ink,
      );
      c.drawCircle(Offset(x * 1.6, 2), 1.4, p..color = const Color(0xffff9397));
    }
    c.drawArc(
      const Rect.fromLTWH(-1.6, 0, 3.2, 3),
      0,
      math.pi,
      false,
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _ink,
    );
    c.restore();
    for (final (x, y, r) in [(w - 6, 13.0, 6.5), (w + 4, 21.0, 3.4)]) {
      final glint = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x + 1, y - 1, x + .8 * r, y)
        ..quadraticBezierTo(x + 1, y + 1, x, y + r)
        ..quadraticBezierTo(x - 1, y + 1, x - .8 * r, y)
        ..quadraticBezierTo(x - 1, y - 1, x, y - r)
        ..close();
      c.drawPath(
        glint,
        p
          ..style = PaintingStyle.fill
          ..color = _sun,
      );
      c.drawPath(
        glint,
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15
          ..color = _ink,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_SpeechCloud oldDelegate) =>
      oldDelegate.onRight != onRight || oldDelegate.above != above;
}

class _HintArrow extends CustomPainter {
  const _HintArrow({required this.onRight});
  final bool onRight;

  @override
  void paint(Canvas c, Size size) {
    c.save();
    if (onRight) {
      c.translate(size.width, 0);
      c.scale(-1, 1);
    }
    c.drawPath(
      Path()
        ..moveTo(1, 11)
        ..quadraticBezierTo(13, 14, 17, 1)
        ..moveTo(11, 4)
        ..lineTo(17, 1)
        ..lineTo(18, 7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.45
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xff385675),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_HintArrow oldDelegate) => oldDelegate.onRight != onRight;
}
