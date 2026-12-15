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

class _Review extends StatefulWidget {
  const _Review({
    required this.layout,
    required this.draw,
    required this.state,
    required this.revealed,
    required this.reveal,
    required this.finish,
    required this.blocked,
  });
  final _Layout layout;
  final TarotDraw draw;
  final TarotSequenceState state;
  final Set<int> revealed;
  final ValueChanged<int> reveal;
  final VoidCallback finish;
  final bool blocked;
  @override
  State<_Review> createState() => _ReviewState();
}

class _ReviewState extends State<_Review> {
  double _dragY = 0;
  late final _pages = PageController(
    initialPage: widget.state.reviewPage,
    viewportFraction: .545,
  );
  int get index => widget.state.reviewPage;
  bool get still => MediaQuery.disableAnimationsOf(context);
  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (still) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 325),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.layout;
    final cards = widget.draw.cards;
    final card = cards[index];
    final known = widget.revealed.contains(card.slot);
    final complete = cards.every((c) => widget.revealed.contains(c.slot));
    final role = context.uiLabel(_roles[index]);
    final size = l.side * .415;
    void next() {
      if (widget.blocked) return;
      if (complete) {
        widget.finish();
        return;
      }
      if (!known) {
        widget.reveal(card.slot);
        return;
      }
      for (int i = 1; i < cards.length; i++) {
        final page = (index + i) % cards.length;
        if (!widget.revealed.contains(cards[page].slot)) {
          _go(page);
          return;
        }
      }
    }

    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) {
        if (e is! KeyDownEvent) return KeyEventResult.ignored;
        if (e.logicalKey == LogicalKeyboardKey.enter ||
            e.logicalKey == LogicalKeyboardKey.space) {
          next();
        } else if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
          _go(math.min(cards.length - 1, index + 1));
        } else if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _go(math.max(0, index - 1));
        } else {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: GestureDetector(
        onVerticalDragStart: (_) => _dragY = 0,
        onVerticalDragUpdate: (d) => _dragY += d.delta.dy,
        onVerticalDragEnd: (d) {
          if (complete && (_dragY < -60 || (d.primaryVelocity ?? 0) < -300))
            next();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            _centered(l, .137, .073, _title('翻开三张塔罗牌', l.side * .067)),
            _centered(
              l,
              .185,
              .037,
              UiText(
                '左右滑动切换卡片',
                style: TextStyle(fontSize: l.side * .035, color: _gold),
              ),
            ),
            Positioned(
              top: l.h * .405 - size * _ratio * .53,
              left: 0,
              right: 0,
              height: size * _ratio * 1.06,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    ...ScrollConfiguration.of(context).dragDevices,
                    ui.PointerDeviceKind.mouse,
                  },
                ),
                child: PageView.builder(
                  key: const ValueKey('cards'),
                  controller: _pages,
                  itemCount: cards.length,
                  onPageChanged: (page) =>
                      setState(() => widget.state.reviewPage = page),
                  itemBuilder: (context, i) {
                    final item = cards[i];
                    final up = widget.revealed.contains(item.slot);
                    void flip() {
                      if (i != index) _go(i);
                      if (!up && !widget.blocked) widget.reveal(item.slot);
                    }

                    return AnimatedBuilder(
                      animation: _pages,
                      builder: (context, child) {
                        final offset =
                            (_pages.hasClients &&
                                    _pages.position.hasContentDimensions
                                ? _pages.page ?? index.toDouble()
                                : index.toDouble()) -
                            i;
                        return Transform.scale(
                          scale: 1 - offset.abs().clamp(0.0, 1.0) * .24,
                          child: child,
                        );
                      },
                      child: Center(
                        child: SizedBox(
                          width: size,
                          height: size * _ratio,
                          child: Semantics(
                            container: true,
                            button: !up,
                            excludeSemantics: true,
                            label: up
                                ? item.face.card.name
                                : context
                                      .uiLabel('翻开{position}牌')
                                      .replaceFirst(
                                        '{position}',
                                        context.uiLabel(_roles[i]),
                                      ),
                            onTap: !up ? flip : null,
                            child: GestureDetector(
                              onTap: flip,
                              child: DecoratedBox(
                                decoration: const BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0x403c2e19),
                                      blurRadius: 15,
                                      offset: Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: TarotTurningCard(
                                  card: item,
                                  revealed: up,
                                  reducedMotion: still,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            _centered(
              l,
              .621,
              .068,
              Text(
                known ? card.face.card.name : role,
                style: TextStyle(
                  fontFamily: 'JovianSerif',
                  color: _ink,
                  fontSize: l.side * .071,
                ),
              ),
            ),
            _centered(
              l,
              .665,
              .042,
              Text(
                known
                    ? "$role · ${context.uiLabel(card.face.orientation == TarotOrientation.reversed ? '逆位' : '正位')}"
                    : context.uiLabel('点击每张牌翻开'),
                style: TextStyle(
                  fontSize: l.side * .04,
                  color: const Color(0xff756343),
                ),
              ),
            ),
            _centered(l, .747, .04, _dots(cards.length, index)),
            _primary(
              l,
              .819,
              complete
                  ? '查看解读'
                  : known
                  ? '下一张卡片'
                  : '翻开卡牌',
              widget.blocked ? null : next,
            ),
          ],
        ),
      ),
    );
  }
}
