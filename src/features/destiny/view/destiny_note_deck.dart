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
  late final _travel = AnimationController(
    vsync: this,
    lowerBound: -1,
    upperBound: 1,
    value: 0,
  );
  int _index = 0;
  int? _requestedIndex;
  bool _covered = false;

  bool get _motion => widget.motion && !MediaQuery.disableAnimationsOf(context);

  int _neighbor(int step) => (_index + step) % FortuneNoteTopic.values.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateCoverage();
  }

  @override
  void didUpdateWidget(covariant _NoteDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.coveredByPage != oldWidget.coveredByPage) _updateCoverage();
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
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  void _selectNote(int index) {
    if (index == _index) return;
    final count = FortuneNoteTopic.values.length;
    final distance = (index - _index) % count;
    final step = distance <= count ~/ 2 ? 1 : -1;
    unawaited(_settle(step, target: index));
  }

  Future<void> _settle(int step, {int? target}) async {
    if (_travel.isAnimating) return;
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

    return CallbackShortcuts(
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
  }
}

class _FortunePageDots extends StatelessWidget {
  const _FortunePageDots({required this.selected, required this.onSelect});

  static const _characters = ['今', '日', '运', '势'];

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
                  height: MediaQuery.textScalerOf(context).scale(25),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      key: ValueKey(('fortune-topic-letter', topic)),
                      duration: duration,
                      curve: Curves.easeOut,
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: active
                            ? activeInk
                            : theme.colorScheme.onSurfaceVariant,
                        fontSize: active ? 21 : 15,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        height: 1.1,
                      ),
                      child: Text(_characters[index]),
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
