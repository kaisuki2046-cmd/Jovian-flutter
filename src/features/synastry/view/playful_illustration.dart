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

// One tappable illustration. All pen coordinates share the original 360 × 232 frame.
class _Illustration extends StatelessWidget {
  const _Illustration({
    required this.sample,
    required this.line,
    required this.onPressed,
  });
  final PlayfulSample sample;
  final int line;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final chips = sample.drawing?.wide ?? sample.chips;
    final x = chips ? 290.0 : 286.0, y = chips ? 59.0 : 71.0;
    final text = sample.lines[line];
    final compact = MediaQuery.sizeOf(context).height < 745;
    return Semantics(
      button: true,
      liveRegion: true,
      label: sample.alt + text,
      hint: '点一下听下一句',
      onTap: onPressed,
      excludeSemantics: true,
      child: TextButton(
        key: const ValueKey('playful-illustration'),
        onPressed: onPressed,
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
                      left: chips ? 34 : 89,
                      top: chips ? 0 : -1,
                      width: chips ? 232 : 158,
                      height: chips ? 232 : 237,
                      child: Image(
                        image: sample.picture,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                    Positioned.fill(child: CustomPaint(painter: _Notes(chips))),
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
                            key: ValueKey(line),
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
                      left: chips ? 250 : 23,
                      top: chips ? 149 : 139,
                      width: 84,
                      child: Transform.rotate(
                        angle: -.11,
                        child: _Highlight(sample.note, 17, _sun, pen: true),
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
  const _Notes(this.chips);
  final bool chips;
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final marks = chips
        ? (Path()
            ..moveTo(52, 62)
            ..lineTo(35, 60)
            ..moveTo(54, 48)
            ..lineTo(41, 37)
            ..moveTo(63, 37)
            ..lineTo(59, 22)
            ..moveTo(295, 180)
            ..quadraticBezierTo(278, 209, 215, 183)
            ..moveTo(226, 180)
            ..lineTo(214, 183)
            ..lineTo(220, 194))
        : (Path()
            ..moveTo(128, 45)
            ..lineTo(113, 42)
            ..moveTo(132, 35)
            ..lineTo(122, 25)
            ..moveTo(141, 28)
            ..lineTo(138, 16)
            ..moveTo(66, 170)
            ..quadraticBezierTo(75, 200, 124, 199)
            ..moveTo(113, 192)
            ..lineTo(125, 199)
            ..lineTo(114, 205));
    canvas.drawPath(marks, ink);
    canvas.save();
    canvas.translate(chips ? 290 : 286, chips ? 59 : 71);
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
  bool shouldRepaint(_Notes old) => old.chips != chips;
}
