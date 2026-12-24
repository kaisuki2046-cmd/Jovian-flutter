part of 'tarot_sequence.dart';

Widget _centered(
  _Layout l,
  double y,
  double height,
  Widget child, {
  bool interactive = false,
}) {
  return Positioned(
    left: l.w * .06,
    right: l.w * .06,
    top: l.h * (y - height / 2),
    height: l.h * height,
    child: IgnorePointer(
      ignoring: !interactive,
      child: Center(
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      ),
    ),
  );
}

Widget _tableHint(
  _Layout l, {
  required String hint,
  bool excludeSemantics = false,
  bool showSpread = false,
  Animation<double> opacity = kAlwaysCompleteAnimation,
}) {
  return Positioned(
    top: l.hintTop,
    left: 12,
    right: 12,
    child: FadeTransition(
      opacity: opacity,
      child: IgnorePointer(
        child: ExcludeSemantics(
          excluding: excludeSemantics,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: l.hintHeight * (hint.contains('\n') ? 2 : 1),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: UiText(
                    hint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: (l.w * .05).clamp(14, 16),
                      fontWeight: FontWeight.w600,
                      color: l.ink,
                    ),
                  ),
                ),
              ),
              if (showSpread && l.h > 455)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: UiText(
                      '塔罗问事 · 三张牌阵',
                      style: TextStyle(fontSize: 14, color: l.accent),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _button(
  double width,
  String label,
  VoidCallback? action, {
  bool night = false,
}) {
  return Material(
    color: night
        ? const Color(0xffdbd9ff)
        : action == null
        ? const Color(0xffa7a9c6)
        : _indigo,
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      key: const ValueKey('tarot-next'),
      onTap: action,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: UiText(
            label,
            style: TextStyle(
              fontSize: (width * .049).clamp(15, 19),
              letterSpacing: 1,
              color: night
                  ? _ink
                  : action == null
                  ? const Color(0xffeee5d2)
                  : Colors.white,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _primary(_Layout l, double y, String label, VoidCallback? action) {
  final height = math.min(l.h * .10, (l.side * .135).clamp(44.0, 54.0));
  final inset = (l.w - math.min(l.w * .84, math.max(156, l.side * .59))) / 2;
  return Positioned(
    left: inset,
    right: inset,
    top: l.h * y - height / 2,
    height: height,
    child: _button(l.side, label, action, night: l.night),
  );
}

const _pinchEnd = .56;

Widget _wheelGestureGuide(
  _Layout l,
  Animation<double> clock, {
  required bool still,
}) {
  final width = math.min(l.side * .24, 90.0);
  final progress = still ? const AlwaysStoppedAnimation(_pinchEnd / 2) : clock;
  // Start on the exposed middle of a card, just like the selectable targets.
  final slot = l.hit(l.wheelFocus, const <int>{});
  final start = slot == null ? l.wheelFocus : l.exposed(slot);
  final spoke = start - l.hub;
  // Follow the arc for a sixth of a turn, stopping short of the right edge
  // on narrow screens or when the user zooms during the demonstration.
  final right = l.w - width * .6;
  final limit = math.acos(
    ((l.hub.dx - right) / spoke.distance).clamp(-1.0, 1.0),
  );
  final sweep = (limit - _delta(spoke.direction - math.pi)).clamp(
    0.0,
    math.pi / 3,
  );

  return Positioned.fromRect(
    rect: Rect.fromCenter(
      center: start,
      width: width * 1.2,
      height: width * 1.6,
    ),
    child: AnimatedBuilder(
      animation: progress,
      builder: (_, _) {
        final t = progress.value;
        final travel = Curves.easeInOut.transform(_window(t, _pinchEnd, .9));
        final fade = _window(t, 0, .07) * (1 - _window(t, .90, 1));
        return Transform.translate(
          offset:
              Offset.fromDirection(
                spoke.direction + sweep * travel,
                spoke.distance,
              ) -
              spoke,
          child: IgnorePointer(
            key: const ValueKey('tarot-wheel-guide'),
            child: RepaintBoundary(
              child: Opacity(
                opacity: Curves.easeInOut.transform(fade),
                child: CustomPaint(painter: _GestureHint(t)),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _GestureHint extends CustomPainter {
  const _GestureHint(this.progress);
  final double progress;

  @override
  void paint(Canvas c, Size size) {
    // Spread and close the fingertips, then swipe once with the index finger.
    final pinch = _window(progress, 0, _pinchEnd);
    final slide = _window(progress, _pinchEnd, 1);
    final spread = .5 - .5 * math.cos(2 * math.pi * pinch);
    final release = Curves.easeInOut.transform(_window(pinch, .77, 1));
    final index = Offset(76 + 17 * spread, 75 - 19 * spread);
    final thumb = Offset(71 - 20 * spread, 105 + 8 * spread);
    // Keep the pinch centred, then let the index contact take over smoothly.
    final anchor = Offset.lerp((index + thumb) / 2, index, release)!;
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.width / 144);
    c.translate(-anchor.dx, -anchor.dy);

    void touch(Offset point, double strength, double pulse) {
      if (strength == 0) return;
      const violet = Color(0xff887ad7);
      c.drawCircle(
        point,
        14 + 7 * pulse,
        Paint()..color = violet.withValues(alpha: .22 * strength),
      );
      c.drawCircle(
        point,
        9 + 4 * pulse,
        Paint()..color = violet.withValues(alpha: .68 * strength),
      );
    }

    touch(index, 1, spread + math.sin(math.pi * slide));
    touch(thumb, 1 - release, spread);
    final shift = -7 * (1 - spread);
    final hand = Path()
      ..moveTo(87, 115)
      ..lineTo(index.dx - 6, index.dy)
      ..relativeCubicTo(0, -9, 12, -9, 12, 0)
      ..lineTo(99 + shift, 91)
      ..relativeCubicTo(2, -9, 12, -8, 12, 1)
      ..relativeCubicTo(3, -7, 12, -5, 12, 3)
      ..relativeCubicTo(4, -4, 11, -2, 11, 6)
      ..cubicTo(135 + shift, 114, 137 + shift, 121, 134 + shift, 135)
      ..lineTo(137 + shift, 144)
      ..lineTo(103 + shift, 154)
      ..cubicTo(99, 141, 97, 136, 83, 131)
      ..lineTo(thumb.dx - 4, thumb.dy + 6)
      ..relativeCubicTo(-8, -7, 0, -17, 8, -11)
      ..close();
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xff49426c);
    final fill = Paint()..color = _guideCream;
    c.drawShadow(hand, const Color(0x85271a16), 3, false);
    c.drawPath(hand, fill);
    c.drawPath(hand, line);
    c.translate(119 + shift, 149);
    c.rotate(-.29);
    final cuff = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-21, -5, 44, 11),
      const Radius.circular(3),
    );
    c.drawRRect(cuff, fill);
    c.drawRRect(cuff, line);
    c.restore();
  }

  @override
  bool shouldRepaint(_GestureHint old) => progress != old.progress;
}
