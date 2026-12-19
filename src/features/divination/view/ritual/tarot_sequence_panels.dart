part of 'tarot_sequence.dart';

Widget _title(String text, double size, Color ink) => UiText(
  text,
  style: TextStyle(
    fontFamily: 'JovianSerif',
    fontFamilyFallback: const ['JovianSansSC'],
    color: ink,
    fontSize: size,
    letterSpacing: 1,
    fontWeight: FontWeight.w500,
  ),
);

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

Widget _preparationHeading(
  _Layout l, {
  required String title,
  required String hint,
  bool excludeSemantics = false,
  bool showSpread = false,
}) {
  final ink = l.ink;
  return Positioned(
    top: 4,
    left: 0,
    right: 0,
    child: IgnorePointer(
      child: ExcludeSemantics(
        excluding: excludeSemantics,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 44,
              child: Center(
                child: SizedBox(
                  width: math.max(1, l.w - 104),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: UiText(
                      title,
                      style: TextStyle(
                        fontSize: (l.w * .068).clamp(21, 28),
                        fontFamily: 'JovianSerif',
                        fontFamilyFallback: const ['JovianSansSC'],
                        color: ink,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: l.hintHeight * (hint.contains('\n') ? 2 : 1),
              width: l.w * .9,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: UiText(
                  hint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: (l.w * .042).clamp(14, 17),
                    color: ink.withValues(alpha: .86),
                    letterSpacing: .35,
                  ),
                ),
              ),
            ),
            if (showSpread && l.h > 455)
              Container(
                height: math.min(27, l.h * .042),
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                decoration: const ShapeDecoration(
                  color: Color(0x18907847),
                  shape: StadiumBorder(),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: UiText(
                    '塔罗问事 · 三张牌阵',
                    style: TextStyle(
                      fontSize: math.min(l.w * .034, 14),
                      color: l.accent,
                    ),
                  ),
                ),
              ),
          ],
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
        ? _guideGold
        : action == null
        ? const Color(0xffcdbfa4)
        : _gold,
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
              fontSize: width * .049,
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
  final height = math.min(l.h * .086, l.side * .155);
  return Positioned(
    left: l.w * .069,
    right: l.w * .069,
    top: l.h * y - height / 2,
    height: height,
    child: _button(l.side, label, action, night: l.night),
  );
}

Widget _dots(int length, int current) => Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    for (int i = 0; i < length; i++)
      Container(
        width: 6,
        height: 6,
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: current == i ? _gold : const Color(0xffd6cdbb),
          shape: BoxShape.circle,
        ),
      ),
  ],
);

class _Help extends StatelessWidget {
  const _Help({
    required this.layout,
    required this.state,
    required this.onClose,
    required this.onChange,
  });
  final _Layout layout;
  final TarotSequenceState state;
  final VoidCallback onClose, onChange;
  @override
  Widget build(BuildContext context) {
    final l = layout;
    final second = state._hint == 1;
    void show(int index) {
      state._hint = index;
      onChange();
    }

    return BlockSemantics(
      child: ColoredBox(
        color: const Color(0x53241b18),
        child: Stack(
          children: [
            const Positioned.fill(child: ModalBarrier(dismissible: false)),
            Positioned(
              left: l.w * .034,
              right: l.w * .034,
              top: l.h * .27,
              bottom: l.h * .065,
              child: Material(
                borderRadius: BorderRadius.circular(l.side * .09),
                color: l.night
                    ? const Color(0xff302b37)
                    : const Color(0xfffffaf2),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: l.side * .087),
                      child: Column(
                        children: [
                          const Spacer(flex: 4),
                          Expanded(
                            flex: 8,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _title(
                                  second ? '滑动浏览全部卡片' : '双指开合，缩放牌轮',
                                  l.w * .063,
                                  l.ink,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: UiText(
                                second
                                    ? '轻点一张牌即可抽取'
                                    : _TarotSequenceState._desktop
                                    ? '也可滚动鼠标滚轮缩放'
                                    : '双指张开放大，捏合缩小',
                                style: TextStyle(color: l.accent, fontSize: 15),
                              ),
                            ),
                          ),
                          const Spacer(flex: 2),
                          Expanded(
                            flex: 23,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onHorizontalDragEnd: (d) =>
                                  show((d.primaryVelocity ?? 0) < 0 ? 1 : 0),
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: .82,
                                  child: TweenAnimationBuilder<double>(
                                    key: ValueKey(second),
                                    tween: Tween(begin: 0, end: 1),
                                    duration:
                                        MediaQuery.disableAnimationsOf(context)
                                        ? Duration.zero
                                        : const Duration(milliseconds: 2700),
                                    builder: (_, t, _) => CustomPaint(
                                      painter: _GestureHint(second, t),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Spacer(flex: 3),
                          Expanded(
                            flex: 5,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _dots(2, state._hint),
                            ),
                          ),
                          Expanded(
                            flex: 8,
                            child: SizedBox(
                              width: double.infinity,
                              child: _button(
                                l.w,
                                second ? '完成' : '下一步',
                                second ? onClose : () => show(1),
                                night: l.night,
                              ),
                            ),
                          ),
                          const Spacer(flex: 5),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        tooltip: context.uiLabel('关闭'),
                        onPressed: onClose,
                        icon: const JovianIcon(
                          Icons.cancel_rounded,
                          size: 24,
                          color: Color(0xffc7c5c1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GestureHint extends CustomPainter {
  _GestureHint(this.slide, this.progress);
  final bool slide;
  final double progress;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 150, size.height / 183);
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(15, 9, 98, 164),
      const Radius.circular(15),
    );
    final motion = .5 - .5 * math.cos(4 * math.pi * progress);
    c.drawRRect(box, Paint()..color = const Color(0xffede3d2));
    c.save();
    c.clipRRect(box);
    for (int i = -7; i <= 7; i++) {
      c.save();
      c.translate(156, 88);
      if (slide) {
        c.rotate(motion * .53);
      } else {
        c.scale(1 + .18 * motion);
      }
      c.rotate(i * .154);
      final card = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-130, -20, 98, 40),
        const Radius.circular(4),
      );
      c.drawRRect(card, Paint()..color = const Color(0xfffff8e8));
      c.drawRRect(
        card,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xffb79767),
      );
      c.restore();
    }
    c.restore();
    if (slide) c.translate(0, -motion * 32);
    final tips = slide
        ? [const Offset(76, 75)]
        : [const Offset(93, 63), const Offset(58, 113)];
    for (final p in tips) {
      c.drawCircle(
        p,
        11 + (slide ? 0 : 4 * motion),
        Paint()..color = const Color(0xbbdda757),
      );
    }
    final hand = Path();
    if (slide) {
      hand.moveTo(87, 113);
      hand.lineTo(71, 78);
      hand.cubicTo(68, 70, 78, 66, 82, 74);
      hand.lineTo(92, 94);
    } else {
      hand.moveTo(87, 115);
      hand.lineTo(87, 64);
      hand.cubicTo(87, 54, 99, 54, 99, 64);
      hand.lineTo(99, 91);
    }
    final shift = slide ? -7.0 : 0.0;
    hand.relativeCubicTo(2, -9, 12, -8, 12, 1);
    hand.relativeCubicTo(3, -7, 12, -5, 12, 3);
    hand.relativeCubicTo(4, -4, 11, -2, 11, 6);
    hand.cubicTo(135 + shift, 114, 137 + shift, 121, 134 + shift, 135);
    hand.lineTo(137 + shift, 144);
    hand.lineTo(103 + shift, 154);
    hand.cubicTo(99, 141, 97, 136, 83, 131);
    if (slide) {
      hand.lineTo(67, 111);
      hand.cubicTo(60, 102, 69, 97, 76, 103);
      hand.lineTo(87, 113);
    } else {
      hand.lineTo(55, 119);
      hand.cubicTo(45, 115, 51, 104, 60, 107);
      hand.lineTo(87, 115);
    }
    hand.close();
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xff565252);
    final fill = Paint()..color = const Color(0xfffffdfb);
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
  }

  @override
  bool shouldRepaint(_GestureHint old) =>
      slide != old.slide || progress != old.progress;
}
