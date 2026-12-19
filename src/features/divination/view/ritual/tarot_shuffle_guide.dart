part of 'tarot_sequence.dart';

const _guideCream = Color(0xfffff7e5);
const _guideGold = Color(0xfff3d49a);
const _shuffleTable = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xff322c37), Color(0xff211e2a), Color(0xff2e2730)],
  ),
);

/// Light the actual cards from behind so the edge of every card stays sharp.
Widget _shuffleLight(_Layout l) => Positioned.fromRect(
  rect: Rect.fromCircle(center: l.pile, radius: l.shuffleSize * .65),
  child: const IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0x89cfaa73), Color(0x227e6041), Color(0x007e6041)],
          stops: [0, .55, 1],
        ),
      ),
    ),
  ),
);

/// Only the buttons take input. The demonstration shares the table's
/// coordinates but never moves a card or intercepts the player's first drag.
class _ShuffleGuide extends StatefulWidget {
  const _ShuffleGuide({required this.layout, required this.onClose});
  final _Layout layout;
  final VoidCallback onClose;

  @override
  State<_ShuffleGuide> createState() => _ShuffleGuideState();
}

class _ShuffleGuideState extends State<_ShuffleGuide>
    with SingleTickerProviderStateMixin {
  late final _demo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 7200),
  );
  bool? _still;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (_still == still) return;
    _still = still;
    if (still) {
      _demo.value = 1;
    } else {
      _demo.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _demo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.layout;
    return Stack(
      key: const ValueKey('tarot-shuffle-guide'),
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              key: const ValueKey('tarot-shuffle-gesture'),
              painter: _CircleGesture(l, _demo),
            ),
          ),
        ),
        _centered(
          l,
          .84,
          .10,
          Material(
            key: const ValueKey('tarot-shuffle-dismiss'),
            color: const Color(0x15ffdfaa),
            shape: StadiumBorder(
              side: BorderSide(color: l.accent.withValues(alpha: .8)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('tarot-next'),
              onTap: widget.onClose,
              child: SizedBox(
                width: l.side * .45,
                height: math.max(48, l.side * .135),
                child: Center(
                  child: UiText(
                    '知道了',
                    style: TextStyle(
                      fontSize: l.side * .045,
                      letterSpacing: 1,
                      color: l.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          interactive: true,
        ),
        if (_still == false)
          _centered(
            l,
            .928,
            .083,
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const ValueKey('tarot-shuffle-replay'),
                onTap: () => _demo.forward(from: 0),
                customBorder: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      JovianIcon(
                        Icons.replay_rounded,
                        size: 17,
                        color: l.accent,
                        outlineColor: l.accent,
                      ),
                      const SizedBox(width: 5),
                      UiText(
                        '再看一遍',
                        style: TextStyle(color: l.accent, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            interactive: true,
          ),
      ],
    );
  }
}

/// The finger and its short, fading trail share one rotation. A still frame
/// keeps the same taper when the system disables motion.
class _CircleGesture extends CustomPainter {
  _CircleGesture(this.layout, this.demo) : super(repaint: demo);
  final _Layout layout;
  final Animation<double> demo;

  @override
  void paint(Canvas canvas, Size size) {
    const turn = 2 * math.pi;
    final radius = layout.shuffleSize * .22;
    final angle = turn * (3 * demo.value - .09);
    final unit = layout.side / 360;
    canvas.save();
    canvas.translate(layout.pile.dx, layout.pile.dy);
    canvas.rotate(angle);
    // Build up the last 400 ms of motion on each replay. In this rotating
    // frame the fingertip is at (radius, 0) and the tail always lies behind it.
    final sweep = turn * math.min(3 * demo.value, 1 / 6);
    if (sweep > 0) {
      final tail = Offset.fromDirection(-sweep, radius);
      final tip = Offset(radius, 0);
      final tangentY = -radius * math.tan(sweep / 2);
      final width = 4.2 * unit * sweep / (turn / 6);
      final trail = Path()
        ..moveTo(tail.dx, tail.dy)
        ..quadraticBezierTo(radius + width * .35, tangentY, radius + width, 0)
        ..lineTo(radius - width, 0)
        ..quadraticBezierTo(radius - width * .35, tangentY, tail.dx, tail.dy)
        ..close();

      // A diffused shadow separates the taper from the fine gold card artwork.
      canvas.drawPath(
        trail,
        Paint()
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * unit)
          ..shader = ui.Gradient.linear(
            tail,
            tip,
            const [Color(0x00382339), Color(0xdf382339), Color(0xff442942)],
            const [0, .65, 1],
          ),
      );
      canvas.drawPath(
        trail,
        Paint()
          ..shader = ui.Gradient.linear(
            tail,
            tip,
            const [Color(0x00efad6a), Color(0xecffc26e), Color(0xfffff6cc)],
            const [0, .61, 1],
          ),
      );
    }

    // Anchor the fingertip, keeping the wrist upright as it follows the orbit.
    canvas.translate(radius, 0);
    canvas.rotate(-angle - .23);
    canvas.scale(unit);
    final pulse = math.pow(math.sin(angle * 2), 2).toDouble();
    _paintFinger(canvas, pulse);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CircleGesture old) =>
      old.layout.size != layout.size || old.demo != demo;
}

/// Follow the active packet after the camera moves for the second cut.
/// Painting the demonstration never changes the blade or the deck order.
class _CutGuide extends StatelessWidget {
  const _CutGuide({super.key, required this.still, required this.second});
  final bool still, second;

  @override
  Widget build(BuildContext context) => Stack(
    key: const ValueKey('tarot-cut-guide'),
    clipBehavior: Clip.none,
    children: [
      // The guide box spans the paper edge. Leave room for the wrist beyond it.
      Positioned.fill(
        bottom: second ? 0 : -_CutGesture.handRoom,
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            duration: still
                ? Duration.zero
                : const Duration(milliseconds: 3200),
            tween: Tween(begin: 0, end: 1),
            builder: (_, progress, _) =>
                CustomPaint(painter: _CutGesture(progress, second)),
          ),
        ),
      ),
    ],
  );
}

class _CutGesture extends CustomPainter {
  const _CutGesture(this.progress, this.second);
  static const handRoom = 60.0;
  final double progress;
  final bool second;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = (size.width / 275).clamp(.7, 1.15);
    if (second) {
      final press = (1 - math.cos(progress * math.pi * 4)) / 2;
      canvas.save();
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(-.23);
      canvas.scale(unit * (1 - .08 * press));
      _paintFinger(canvas, press);
      canvas.restore();
      return;
    }
    final center = Offset(size.width / 2, (size.height - handRoom) / 2);
    final travel = math.max(0.0, center.dy - 1.5 * unit);
    final head = math.min(5 * unit, travel * .65);
    final dy = math.sin(progress * math.pi * 4) * travel * .85;
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2 * unit
      ..color = const Color(0xff805329);
    final path = Path()
      ..moveTo(0, -travel)
      ..lineTo(0, travel);
    for (final sign in [-1, 1]) {
      final end = sign * travel;
      path.moveTo(-.8 * head, end - sign * head);
      path.lineTo(0, end);
      path.lineTo(.8 * head, end - sign * head);
    }
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 4 * unit
        ..color = _guideCream,
    );
    canvas.drawPath(path, ink);
    canvas.translate(21 * unit, dy);
    canvas.rotate(-.23);
    canvas.scale(unit);
    _paintFinger(canvas, dy.abs() / math.max(1.0, travel));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CutGesture old) =>
      progress != old.progress || second != old.second;
}

void _paintFinger(Canvas canvas, double pulse) {
  final glow = 15 + 4 * pulse;
  canvas.drawCircle(
    Offset.zero,
    glow,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        glow,
        const [Color(0xfffff7cf), Color(0xbaffc161), Color(0x00ffb246)],
        const [0, .42, 1],
      ),
  );

  final hand = Path()
    ..moveTo(-4, 25)
    ..lineTo(-4, 3)
    ..cubicTo(-4, -2, 4, -2, 4, 3)
    ..lineTo(4, 16)
    ..cubicTo(6, 13, 11, 14, 12, 18)
    ..cubicTo(15, 16, 19, 18, 20, 21)
    ..cubicTo(24, 20, 27, 22, 27, 26)
    ..lineTo(26, 36)
    ..quadraticBezierTo(25, 46, 18, 46)
    ..lineTo(6, 46)
    ..quadraticBezierTo(2, 46, -1, 42)
    ..lineTo(-15, 26)
    ..cubicTo(-19, 20, -12, 17, -8, 21)
    ..close();
  canvas.drawShadow(hand, const Color(0xff271a16), 4, false);
  canvas.drawPath(hand, Paint()..color = _guideCream);
  canvas.drawPath(
    hand,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2
      ..color = const Color(0xff49303b),
  );
}
