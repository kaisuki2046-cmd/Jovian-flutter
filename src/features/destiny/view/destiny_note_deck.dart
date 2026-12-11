part of 'destiny_dashboard.dart';

class _NoteDeck extends StatefulWidget {
  const _NoteDeck({
    super.key,
    required this.note,
    required this.onOpen,
    required this.motion,
    required this.coveredByPage,
  });

  final FortuneDailyNote note;
  final VoidCallback onOpen;
  final bool motion;
  final bool coveredByPage;

  @override
  State<_NoteDeck> createState() => _NoteDeckState();
}

class _NoteDeckState extends State<_NoteDeck>
    with SingleTickerProviderStateMixin {
  static const _autoAdvanceDelay = Duration(seconds: 15);

  late final _travel = AnimationController(
    vsync: this,
    lowerBound: -1,
    upperBound: 1,
    value: 0,
  );
  late final AppLifecycleListener _lifecycle;
  final _heldPointers = <int>{};
  Timer? _autoAdvance;
  int _index = 0;
  int? _requestedIndex;
  bool _covered = false;
  bool _reduceMotion = false;

  bool get _motion => widget.motion && !_reduceMotion;

  bool get _canAutoAdvance =>
      _motion &&
      !_covered &&
      _heldPointers.isEmpty &&
      !_travel.isAnimating &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  int _neighbor(int step) => (_index + step) % FortuneNoteTopic.values.length;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _syncAutoAdvance());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _updateCoverage();
  }

  @override
  void didUpdateWidget(covariant _NoteDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateCoverage();
  }

  void _updateCoverage() {
    final covered =
        widget.coveredByPage || ModalRoute.isCurrentOf(context) == false;
    if (_covered && !covered) {
      _index = 0;
      _requestedIndex = null;
      _travel.value = 0;
    }
    _covered = covered;
    _syncAutoAdvance();
  }

  void _cancelAutoAdvance() {
    _autoAdvance?.cancel();
    _autoAdvance = null;
  }

  void _syncAutoAdvance() {
    if (!_canAutoAdvance) {
      _cancelAutoAdvance();
      return;
    }
    _autoAdvance ??= Timer(_autoAdvanceDelay, () {
      _autoAdvance = null;
      if (_canAutoAdvance) unawaited(_settle(1));
    });
  }

  void _holdPointer(int pointer) {
    _heldPointers.add(pointer);
    _syncAutoAdvance();
  }

  void _releasePointer(int pointer) {
    _heldPointers.remove(pointer);
    _syncAutoAdvance();
  }

  @override
  void dispose() {
    _cancelAutoAdvance();
    _lifecycle.dispose();
    _travel.dispose();
    super.dispose();
  }

  void _selectNote(int index) {
    if (index == _index) {
      _cancelAutoAdvance();
      _syncAutoAdvance();
      return;
    }
    final count = FortuneNoteTopic.values.length;
    final distance = (index - _index) % count;
    final step = distance <= count ~/ 2 ? 1 : -1;
    unawaited(_settle(step, target: index));
  }

  Future<void> _settle(int step, {int? target}) async {
    if (_travel.isAnimating) return;
    _cancelAutoAdvance();
    _requestedIndex = target;
    if (_motion) {
      try {
        await _travel
            .animateTo(
              -step.toDouble(),
              duration: Duration(milliseconds: step == 0 ? 220 : 330),
              curve: Curves.easeOutCubic,
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _index = target ?? _neighbor(step);
      _requestedIndex = null;
      _travel.value = 0;
    });
    _syncAutoAdvance();
  }

  void _release(double velocity) {
    final offset = _travel.value;
    final direction = offset.abs() >= .19
        ? offset.sign
        : offset.abs() >= .03 && velocity.abs() >= 540
        ? velocity.sign
        : 0.0;
    unawaited(_settle(-direction.toInt()));
  }

  @override
  Widget build(BuildContext context) {
    final activeTopic = FortuneNoteTopic.values[_index];
    final note = widget.note;
    final motion = _motion;

    final deck = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            unawaited(_settle(-1)),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            unawaited(_settle(1)),
      },
      child: Focus(
        skipTraversal: true,
        child: Column(
          children: [
            const SizedBox(height: 10),
            _FortunePageDots(selected: _index, onSelect: _selectNote),
            LayoutBuilder(
              builder: (context, bounds) {
                final layout = FortuneNoteLayout.of(context, bounds.maxWidth);
                final FortuneNoteLayout(:width, :height, :sideOverhang) =
                    layout;
                final travelWidth = bounds.maxWidth * .78;
                Widget sheet(FortuneNoteTopic topic) => FortuneNoteSheet(
                  date: note.date,
                  topic: topic,
                  tone: topic.tone,
                  sample: note.sample,
                  luckyColors: note.luckyColors,
                  onOpen: widget.onOpen,
                  sideOverhang: sideOverhang,
                  assistantMaxHeight: height * .5,
                  mouseCursor: SystemMouseCursors.grab,
                );
                return SizedBox(
                  width: double.infinity,
                  height: layout.stageHeight,
                  child: ClipRect(
                    clipper: const _NoteDeckClipper(),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        dragStartBehavior: DragStartBehavior.down,
                        onHorizontalDragUpdate: (details) {
                          if (_travel.isAnimating) return;
                          _travel.value =
                              (_travel.value + details.delta.dx / travelWidth)
                                  .clamp(-1.0, 1.0);
                        },
                        onHorizontalDragEnd: (details) =>
                            _release(details.primaryVelocity ?? 0),
                        onHorizontalDragCancel: () => unawaited(_settle(0)),
                        child: AnimatedBuilder(
                          animation: _travel,
                          child: sheet(activeTopic),
                          builder: (context, front) {
                            final position = _travel.value;
                            final amount = position.abs();
                            final next = _neighbor(1);
                            final previous = _neighbor(-1);
                            final goingBack = position > 0;
                            final incoming =
                                (amount > 0 ? _requestedIndex : null) ??
                                (goingBack ? previous : next);

                            Widget behind(
                              int index,
                              double side,
                              bool incoming,
                            ) {
                              final topic = FortuneNoteTopic.values[index];
                              final reveal = incoming ? amount : 0.0;
                              final rest = 1 - reveal;
                              return Transform.translate(
                                offset: Offset(side * 12 * rest, 9 * rest),
                                child: Transform.rotate(
                                  angle: side * .066 * rest,
                                  child: Transform.scale(
                                    scale: 1 - .034 * rest,
                                    child: SizedBox(
                                      width: width,
                                      height: height,
                                      child: reveal > .02
                                          ? IgnorePointer(
                                              child: ExcludeFocus(
                                                child: ExcludeSemantics(
                                                  child: sheet(topic),
                                                ),
                                              ),
                                            )
                                          : FortuneNotePaper(tone: topic.tone),
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                if (previous != next)
                                  if (goingBack)
                                    behind(next, 1, false)
                                  else
                                    behind(previous, -1, false),
                                behind(
                                  incoming,
                                  goingBack && previous != next ? -1 : 1,
                                  true,
                                ),
                                Transform.translate(
                                  offset: Offset(
                                    position * travelWidth,
                                    motion ? amount * 16 : 0,
                                  ),
                                  child: Transform.rotate(
                                    alignment: const Alignment(0, -.62),
                                    angle: motion ? position * .42 : 0,
                                    child: Opacity(
                                      opacity: ((1 - amount) / .42).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      child: IgnorePointer(
                                        ignoring: amount > 0,
                                        child: SizedBox(
                                          key: const ValueKey(
                                            'destiny-note-front',
                                          ),
                                          width: width,
                                          height: height,
                                          child: front,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const Positioned(
                                  top: 1,
                                  child: FortuneNotePin(),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
    return Listener(
      onPointerDown: (event) => _holdPointer(event.pointer),
      onPointerUp: (event) => _releasePointer(event.pointer),
      onPointerCancel: (event) => _releasePointer(event.pointer),
      child: deck,
    );
  }
}

class _FortunePageDots extends StatelessWidget {
  const _FortunePageDots({required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (index, topic) in FortuneNoteTopic.values.indexed)
          _indicator(context, index, topic),
      ],
    );
  }

  Widget _indicator(BuildContext context, int index, FortuneNoteTopic topic) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final active = index == selected;
    final activeInk = dark
        ? Color.lerp(topic.tone.accent, topic.tone.notePaper, .45)!
        : topic.tone.accent;
    final inactiveInk = theme.colorScheme.onSurfaceVariant.withValues(
      alpha: .76,
    );
    final inactiveDot = dark
        ? const Color(0xff858486)
        : const Color(0xffb0afb0);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final label = context.uiLabel(topic.label);

    return Semantics(
      label: label,
      selected: active,
      inMutuallyExclusiveGroup: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: TextButton(
          onPressed: () => onSelect(index),
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 50),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                SizedBox(
                  height: 26,
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: active ? 1 : 0),
                      duration: duration,
                      curve: Curves.easeOut,
                      builder: (context, progress, _) => CustomPaint(
                        key: ValueKey(('fortune-topic-icon', topic)),
                        size: Size.square(17 + 7 * progress),
                        painter: _FortuneTopicGlyph(
                          topic,
                          Color.lerp(inactiveInk, activeInk, progress)!,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 8,
                  child: Center(
                    child: AnimatedContainer(
                      key: ValueKey(('fortune-topic-dot', topic)),
                      duration: duration,
                      curve: Curves.easeOut,
                      width: active ? 8 : 4,
                      height: active ? 8 : 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? topic.tone.notePaper : inactiveDot,
                        border: active
                            ? Border.all(color: activeInk, width: .8)
                            : null,
                      ),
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
}

class _FortuneTopicGlyph extends CustomPainter {
  const _FortuneTopicGlyph(this.topic, this.color);

  final FortuneNoteTopic topic;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final outline = jovianGlyphOutline(color);
    final fill = Paint()..color = color;
    const center = Offset(12, 12);
    switch (topic) {
      case FortuneNoteTopic.daily:
        canvas.drawCircle(center, 9, outline);
        final needle = Path()
          ..moveTo(16.2, 7.8)
          ..lineTo(13.9, 13.9)
          ..lineTo(7.8, 16.2)
          ..lineTo(10.1, 10.1)
          ..close();
        canvas.drawPath(needle, outline);
      case FortuneNoteTopic.outfit:
        final palette = Path()
          ..moveTo(12, 3)
          ..cubicTo(7, 3, 3, 6.8, 3, 12)
          ..cubicTo(3, 17, 6.8, 21, 11, 21)
          ..cubicTo(13.4, 21, 14.2, 19.1, 13, 17.4)
          ..cubicTo(11.7, 15.6, 12.6, 14.2, 14.5, 14.2)
          ..lineTo(17.7, 14.2)
          ..cubicTo(21, 14.2, 21.8, 10.9, 20.2, 7.7)
          ..cubicTo(18.8, 4.9, 15.6, 3, 12, 3)
          ..close();
        canvas.drawPath(palette, outline);
        canvas.drawCircle(const Offset(7.3, 11.7), 1.1, fill);
        canvas.drawCircle(const Offset(10.2, 7.7), 1.1, fill);
        canvas.drawCircle(const Offset(15.3, 8.2), 1.1, fill);
      case FortuneNoteTopic.wealth:
        canvas.drawCircle(center, 8.65, outline);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: 5.6, height: 5.6),
            const Radius.circular(.65),
          ),
          outline,
        );
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: 6.1),
          -.99 * pi,
          .4 * pi,
          false,
          jovianGlyphOutline(color, width: 1.2),
        );
      case FortuneNoteTopic.romance:
        canvas.save();
        canvas.translate(center.dx, center.dy);
        final petal = Path()
          ..moveTo(-2.94, -4.05)
          ..cubicTo(-5.5, -7.8, -3.9, -11.1, -1.55, -10.05)
          ..quadraticBezierTo(-.6, -9.66, 0, -8.8)
          ..quadraticBezierTo(.6, -9.66, 1.55, -10.05)
          ..cubicTo(3.9, -11.1, 5.5, -7.8, 2.94, -4.05);
        for (var index = 0; index < 5; index++) {
          canvas.drawPath(petal, outline);
          canvas.rotate(2 * pi / 5);
        }
        canvas.drawCircle(Offset.zero, 1.25, fill);
        canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FortuneTopicGlyph oldDelegate) =>
      oldDelegate.topic != topic || oldDelegate.color != color;
}

class _NoteDeckClipper extends CustomClipper<Rect> {
  const _NoteDeckClipper();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -FortuneNoteLayout.sideBleed,
    0,
    size.width + FortuneNoteLayout.sideBleed,
    size.height,
  );

  @override
  bool shouldReclip(_NoteDeckClipper oldClipper) => false;
}
