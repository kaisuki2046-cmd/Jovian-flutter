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

class _Perforation extends CustomPainter {
  const _Perforation();
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = const Color(0xffb8b7cc)
      ..strokeWidth = 1.6;
    for (double x = 0; x < size.width; x += 8)
      canvas.drawLine(Offset(x, 1), Offset(x + 4, 1), pen);
  }

  @override
  bool shouldRepaint(_Perforation old) => false;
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
    final wide = sample.drawing?.wide ?? sample.chips;
    const x = 290.0;
    final y = wide ? 59.0 : 71.0;
    final text = sample.lines[_line];
    final compact = MediaQuery.sizeOf(context).height < 745;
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: compact ? 178 : 232),
          child: FittedBox(
            child: MediaQuery.withNoTextScaling(
              child: SizedBox(
                width: 360,
                height: 232,
                child: Stack(
                  children: [
                    Positioned(
                      // Leave the speech bubble its own space, even for
                      // rectangular drawings without transparent margins.
                      left: wide ? 6 : 68,
                      top: 0,
                      width: wide ? 214 : 152,
                      height: 232,
                      child: Image(
                        key: const ValueKey('playful-report-art'),
                        image: sample.picture,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: _Notes(wide)),
                      ),
                    ),
                    Positioned(
                      left: x - 65,
                      top: y - 40,
                      width: 130,
                      height: 80,
                      child: const CustomPaint(
                        key: ValueKey('playful-speech'),
                        painter: _SpeechBubble(),
                      ),
                    ),
                    Positioned(
                      left: x - 54,
                      top: y - 30,
                      width: 108,
                      height: 55,
                      child: Transform.rotate(
                        angle: .045,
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
                                16,
                                pen: true,
                                weight: FontWeight.w800,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: x - 44,
                      top: y + 39,
                      width: 94,
                      child: Transform.rotate(
                        angle: .045,
                        child: Text(
                          '戳我换一句',
                          textAlign: TextAlign.center,
                          style: _type(13, pen: true, color: sample.accent),
                        ),
                      ),
                    ),
                    Positioned(
                      left: wide ? 246 : 1,
                      top: wide ? 149 : 139,
                      width: wide ? 84 : 72,
                      child: Transform.rotate(
                        angle: -.11,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _Highlight(sample.note, 17, _sun, pen: true),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Notes extends CustomPainter {
  const _Notes(this.wide);
  final bool wide;
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final marks = Path()
      ..moveTo(17, 35)
      ..lineTo(2, 32)
      ..moveTo(21, 24)
      ..lineTo(10, 13)
      ..moveTo(32, 17)
      ..lineTo(28, 3);
    canvas.drawPath(marks.shift(wide ? Offset.zero : const Offset(63, 8)), ink);
    final arrow = wide
        ? (Path()
            ..moveTo(291, 180)
            ..quadraticBezierTo(271, 209, 222, 183)
            ..moveTo(233, 180)
            ..lineTo(221, 183)
            ..lineTo(227, 194))
        : (Path()
            ..moveTo(45, 170)
            ..quadraticBezierTo(54, 200, 103, 199)
            ..moveTo(92, 192)
            ..lineTo(104, 199)
            ..lineTo(93, 205));
    canvas.drawPath(arrow, ink);
  }

  @override
  bool shouldRepaint(_Notes old) => old.wide != wide;
}

class _SpeechBubble extends CustomPainter {
  const _SpeechBubble();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(.045);
    final balloon = Path()
      ..moveTo(-58, 5)
      ..cubicTo(-72, -21, -47, -39, -4, -38)
      ..cubicTo(39, -40, 64, -29, 63, -3)
      ..cubicTo(67, 25, 31, 38, -13, 32)
      ..quadraticBezierTo(-27, 31, -37, 26)
      ..lineTo(-60, 35)
      ..lineTo(-50, 18)
      ..quadraticBezierTo(-57, 12, -58, 5)
      ..close();
    canvas.drawPath(balloon, Paint()..color = const Color(0xfff0f7ce));
    canvas.drawPath(balloon, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpeechBubble old) => false;
}
