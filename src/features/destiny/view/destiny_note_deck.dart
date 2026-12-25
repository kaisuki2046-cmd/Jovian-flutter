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

class _NoteDeckState extends State<_NoteDeck> with TickerProviderStateMixin {
  static const _topicGap = FortuneNoteLayout.stageInset * .75;
  static const _rearDrop = 9.0;
  static const _rearTilt = .066;
  static const _rearShrink = .034;

  static const _autoAdvanceDelay = Duration(seconds: 15);

  late final _stickerMotion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  Timer? _stickerCue;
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
  int _jumpId = 0;
  bool _covered = false;
  bool _reduceMotion = false;
  bool _dragging = false;
  bool _opening = false;

  bool get _motion => widget.motion && !_reduceMotion;

  bool get _canAutoAdvance =>
      _motion &&
      !_covered &&
      !_opening &&
      !_dragging &&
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
    _reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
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
      _stickerMotion.reset();
      _index = 0;
      _requestedIndex = null;
      _jumpId = 0;
      _travel.value = 0;
    }
    _covered = covered;
    _syncAutoAdvance();
  }

  void _cancelAutoAdvance() {
    _autoAdvance?.cancel();
    _autoAdvance = null;
    _stickerCue?.cancel();
    _stickerCue = null;
    _stickerMotion.stop();
  }

  void _playStickers() {
    if (!_canAutoAdvance) return;
    _stickerMotion.forward(from: _stickerMotion.isCompleted ? 0 : null);
    // Let the two gestures finish and rest before the next pair.
    _stickerCue = Timer(const Duration(milliseconds: 3700), _playStickers);
  }

  void _syncAutoAdvance() {
    if (!_canAutoAdvance) {
      _cancelAutoAdvance();
      return;
    }
    _stickerCue ??= Timer(const Duration(milliseconds: 450), _playStickers);
    _autoAdvance ??= Timer(_autoAdvanceDelay, () {
      _autoAdvance = null;
      if (_canAutoAdvance) unawaited(_settle(1, automatic: true));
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
    _stickerMotion.dispose();
    _travel.dispose();
    super.dispose();
  }

  void _selectNote(int index) {
    // A second tap replays the icon without restarting the page transition.
    if (index == (_requestedIndex ?? _index) && _motion) {
      setState(() => _jumpId++);
    }
    if (index == _requestedIndex) return;
    if (index == _index) {
      if (_travel.isAnimating) {
        unawaited(_settle(0, target: index));
        return;
      }
      _cancelAutoAdvance();
      _syncAutoAdvance();
      return;
    }
    final count = FortuneNoteTopic.values.length;
    final distance = (index - _index) % count;
    final step = distance <= count ~/ 2 ? 1 : -1;
    unawaited(_settle(step, target: index));
  }

  Future<void> _settle(int step, {int? target, bool automatic = false}) async {
    if (_travel.isAnimating && target == null) return;
    _cancelAutoAdvance();
    final destination = target ?? _neighbor(step);
    if (_requestedIndex != destination) {
      setState(() {
        if (automatic) {
          _jumpId = 0;
        } else if (destination != (_requestedIndex ?? _index)) {
          _jumpId++;
        }
        _requestedIndex = destination;
      });
    }
    if (_motion) {
      if (target != null && _travel.value * step > 0) _travel.value = 0;
      final remaining = (_travel.value + step).abs().clamp(0.0, 1.0);
      try {
        await _travel
            .animateTo(
              -step.toDouble(),
              duration: Duration(milliseconds: (85 + 195 * remaining).round()),
              curve: Curves.easeOutCubic,
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      if (_index != destination) _stickerMotion.reset();
      _index = destination;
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

  void _finishDrag([double? velocity]) {
    if (!_dragging) return;
    setState(() => _dragging = false);
    if (velocity == null) {
      unawaited(_settle(0));
    } else {
      _release(velocity);
    }
  }

  void _openVisibleNote() {
    if (_dragging || _covered || _opening) return;
    _opening = true;
    _cancelAutoAdvance();
    // Ignore another tap until the route has had a frame to cover the deck.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _opening = false;
      _syncAutoAdvance();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
    widget.onOpen();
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
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: _topicGap),
              child: Semantics(
                header: true,
                child: UiText(
                  '今日运势',
                  key: const ValueKey('destiny-scrolling-title'),
                  style: jovianToolbarTitle(Theme.of(context)),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            _FortunePageDots(
              selected: _requestedIndex ?? _index,
              jumpId: motion && !_covered ? _jumpId : 0,
              onSelect: _selectNote,
            ),
            LayoutBuilder(
              builder: (context, bounds) {
                final layout = FortuneNoteLayout.of(context, bounds.maxWidth);
                final FortuneNoteLayout(:width, :height, :sideOverhang) =
                    layout;
                final travelWidth = bounds.maxWidth * .78;
                // Measure the gap from the lowest rotated paper corner at rest.
                final rearHeight =
                    (1 - _rearShrink) *
                    (width * math.sin(_rearTilt) +
                        height * math.cos(_rearTilt));
                final overhang = math.max(
                  0.0,
                  _rearDrop + (rearHeight - height) / 2,
                );
                Widget sheet(FortuneNoteTopic topic) => FortuneNoteSheet(
                  date: note.date,
                  topic: topic,
                  tone: topic.tone,
                  sample: note.sample,
                  luckyColors: note.luckyColors,
                  onOpen: _openVisibleNote,
                  sideOverhang: sideOverhang,
                  assistantMaxHeight: height * .5,
                  mouseCursor: SystemMouseCursors.grab,
                  stickerMotion: motion && topic == activeTopic
                      ? _stickerMotion
                      : null,
                );
                return Container(
                  // The centered stack uses the same inset on both sides.
                  // Keep the original clearance below the rotated sheets.
                  margin: EdgeInsets.only(
                    bottom: overhang + FortuneNoteLayout.stageInset - _topicGap,
                  ),
                  width: double.infinity,
                  height: height + 2 * _topicGap,
                  child: ClipRect(
                    clipper: const _NoteDeckClipper(),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        dragStartBehavior: DragStartBehavior.down,
                        onHorizontalDragStart: (_) {
                          if (!_travel.isAnimating) {
                            setState(() => _dragging = true);
                          }
                        },
                        onHorizontalDragUpdate: (details) {
                          if (!_dragging || _travel.isAnimating) return;
                          _travel.value =
                              (_travel.value + details.delta.dx / travelWidth)
                                  .clamp(-1.0, 1.0);
                        },
                        onHorizontalDragEnd: (details) =>
                            _finishDrag(details.primaryVelocity ?? 0),
                        onHorizontalDragCancel: _finishDrag,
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
                                offset: Offset(
                                  side * 12 * rest,
                                  _rearDrop * rest,
                                ),
                                child: Transform.rotate(
                                  angle: side * _rearTilt * rest,
                                  child: Transform.scale(
                                    scale: 1 - _rearShrink * rest,
                                    child: SizedBox(
                                      width: width,
                                      height: height,
                                      child: reveal > .02
                                          ? IgnorePointer(
                                              ignoring: _dragging,
                                              child: ExcludeFocus(
                                                child: ExcludeSemantics(
                                                  child: sheet(topic),
                                                ),
                                              ),
                                            )
                                          : FortuneNotePaper(
                                              topic: topic,
                                              tone: topic.tone,
                                            ),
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
                                        ignoring: _dragging || amount == 1,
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
  const _FortunePageDots({
    required this.selected,
    required this.jumpId,
    required this.onSelect,
  });

  final int selected;
  final int jumpId;
  final ValueChanged<int> onSelect;

  static const _jumpDuration = Duration(milliseconds: 360);
  static const _jumpHeight = 6.0;

  Widget _icon(FortuneNoteTopic topic, bool active, bool dark, double scale) {
    final glyph = CustomPaint(
      key: ValueKey(('fortune-topic-icon', topic)),
      size: Size.square(17 + 7 * scale),
      painter: _FortuneTopicGlyph(topic, active: active, dark: dark),
    );
    if (!active || jumpId == 0) return glyph;
    // Only translate the painting. The button, hit target and dot stay put.
    return TweenAnimationBuilder<double>(
      key: ValueKey(jumpId),
      tween: Tween<double>(begin: 0, end: 1),
      duration: _jumpDuration,
      curve: Curves.easeInOut,
      child: glyph,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(0, -_jumpHeight * 4 * t * (1 - t)),
        child: child,
      ),
    );
  }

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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final active = index == selected;
    final activeInk = dark
        ? Color.lerp(topic.tone.accent, topic.tone.notePaper, .45)!
        : topic.tone.accent;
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
          style:
              TextButton.styleFrom(
                minimumSize: const Size(44, 50),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ).copyWith(
                overlayColor: glassFocusOverlay,
                backgroundBuilder: useParentGlass,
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
                      builder: (context, progress, _) =>
                          _icon(topic, active, dark, progress),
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
  const _FortuneTopicGlyph(
    this.topic, {
    required this.active,
    required this.dark,
  });

  final FortuneNoteTopic topic;
  final bool active;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final symbol = switch (topic) {
      FortuneNoteTopic.daily => JovianSymbol.calendar,
      FortuneNoteTopic.outfit => JovianSymbol.outfit,
      FortuneNoteTopic.wealth => JovianSymbol.coins,
      FortuneNoteTopic.romance => JovianSymbol.heart,
    };
    final brightness = dark ? Brightness.dark : Brightness.light;
    JovianArtwork(
      symbol,
      active,
      jovianGlyphColor(brightness),
      brightness,
      flat: true,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant _FortuneTopicGlyph oldDelegate) =>
      oldDelegate.topic != topic ||
      oldDelegate.active != active ||
      oldDelegate.dark != dark;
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
