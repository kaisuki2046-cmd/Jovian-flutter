part of 'tarot_sequence.dart';

Widget _title(String text, double size) => UiText(
  text,
  style: TextStyle(
    fontFamily: 'JovianSerif',
    fontFamilyFallback: const ['JovianSansSC'],
    color: _ink,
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

Widget _button(double width, String label, VoidCallback? action) {
  return Material(
    color: action == null ? const Color(0xffcdbfa4) : _gold,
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
              color: action == null ? const Color(0xffeee5d2) : Colors.white,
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
    child: _button(l.side, label, action),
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
                color: const Color(0xfffffefd),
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
                            flex: 9,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _title(
                                  second
                                      ? '滑动浏览全部卡片'
                                      : _TarotSequenceState._desktop
                                      ? '点击加号放大牌轮'
                                      : '双指放大牌轮',
                                  l.w * .072,
                                ),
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
                                  child: CustomPaint(
                                    painter: _GestureHint(second),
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
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 12,
                            child: InkWell(
                              onTap: () {
                                state._dismissTips = !state._dismissTips;
                                onChange();
                              },
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      state._dismissTips
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_off,
                                      color: _gold,
                                      size: l.w * .054,
                                    ),
                                    SizedBox(width: l.w * .035),
                                    UiText(
                                      '知道了，不需要再提示',
                                      style: TextStyle(
                                        fontSize: l.w * .041,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        tooltip: context.uiLabel('关闭'),
                        onPressed: onClose,
                        icon: const Icon(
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
  _GestureHint(this.slide);
  final bool slide;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 150, size.height / 183);
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(15, 9, 98, 164),
      const Radius.circular(15),
    );
    c.drawRRect(box, Paint()..color = const Color(0xffdedfe2));
    c.save();
    c.clipRRect(box);
    for (int i = -7; i <= 7; i++) {
      c.save();
      c.translate(156, 88);
      c.rotate(i * .154);
      final card = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-130, -20, 98, 40),
        const Radius.circular(4),
      );
      c.drawRRect(card, Paint()..color = const Color(0xff424449));
      c.drawRRect(
        card,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xffa5a5a5),
      );
      c.restore();
    }
    c.restore();
    final tips = slide
        ? [const Offset(76, 75)]
        : [const Offset(93, 63), const Offset(58, 113)];
    for (final p in tips) {
      c.drawCircle(p, 11, Paint()..color = const Color(0x989d864e));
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
  bool shouldRepaint(_GestureHint old) => slide != old.slide;
}
