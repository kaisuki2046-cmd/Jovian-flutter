part of 'destiny_dashboard.dart';

class _NoteDeck extends StatefulWidget {
  const _NoteDeck({required this.notes, required this.motion});

  final List<_Note> notes;
  final bool motion;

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

  int _neighbor(int step) => (_index + step) % widget.notes.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = ModalRoute.isCurrentOf(context) == false;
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
    final distance = (index - _index) % widget.notes.length;
    final step = distance <= widget.notes.length ~/ 2 ? 1 : -1;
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
    final note = widget.notes[_index];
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
            _FortunePageDots(selected: _index, onSelect: _selectNote),
            LayoutBuilder(
              builder: (context, bounds) {
                final layout = FortuneNoteLayout.of(context, bounds.maxWidth);
                final FortuneNoteLayout(:width, :height, :sideOverhang) =
                    layout;
                final travelWidth = bounds.maxWidth * .78;
                Widget sheet(_Note note) => FortuneNoteSheet(
                  date: note.today,
                  period: note.period,
                  tone: note.tone,
                  sample: note.example,
                  luckyColors: note.luckyColors,
                  onOpen: note.open,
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
                          child: sheet(note),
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
                              final tone = widget.notes[index].tone;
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
                                                  child: sheet(
                                                    widget.notes[index],
                                                  ),
                                                ),
                                              ),
                                            )
                                          : FortuneNotePaper(tone: tone),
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

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final inactive = dark ? const Color(0xff858486) : const Color(0xffb0afb0);
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (index, forecast) in _forecasts.indexed)
          Semantics(
            selected: index == selected,
            child: SizedBox(
              width: 34,
              height: 34,
              child: IconButton(
                tooltip: context.uiLabel(forecast.label),
                onPressed: () => onSelect(index),
                icon: AnimatedContainer(
                  duration: animate
                      ? const Duration(milliseconds: 180)
                      : Duration.zero,
                  curve: Curves.easeOut,
                  key: ValueKey(('fortune-period-dot', forecast.period)),
                  width: index == selected ? 8 : 4,
                  height: index == selected ? 8 : 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == selected
                        ? forecast.tone.notePaper
                        : inactive,
                    border: index == selected
                        ? Border.all(
                            color: forecast.tone.noteInk.withValues(alpha: .45),
                            width: .7,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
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
