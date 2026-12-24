part of 'personal_report_page.dart';

typedef _ReportChapterTarget = ({_ReportTopic topic, String title});

const _topicDragThreshold = 7.0;
const _reportTagFontSize = 12.0;

class _ReportTopicPages extends StatefulWidget {
  const _ReportTopicPages({
    required this.selected,
    required this.position,
    required this.scrollPastStrip,
    required this.onMove,
    required this.onChoose,
    required this.padding,
    required this.minimumHeight,
    required this.data,
    required this.onOpen,
  });

  final _ReportTopic selected;
  final Animation<double> position;
  final double Function() scrollPastStrip;
  final ValueChanged<double> onMove;
  final ValueChanged<_ReportTopic> onChoose;
  final EdgeInsets padding;
  final double minimumHeight;
  final PersonalReportData data;
  final ValueChanged<_ReportChapterTarget> onOpen;

  @override
  State<_ReportTopicPages> createState() => _ReportTopicPagesState();
}

class _ReportTopicPagesState extends State<_ReportTopicPages> {
  double _startX = 0;
  double _distance = 0;
  double? _startPosition;

  void _track(double x, double width) {
    _distance = x - _startX;
    if (_startPosition == null && _distance.abs() < _topicDragThreshold) {
      return;
    }
    final start = _startPosition ??= widget.position.value;
    widget.onMove(start - _distance / width);
  }

  void _settle(DragEndDetails details) {
    final start = _startPosition;
    if (start == null) return;
    _startPosition = null;
    final from = start.round();
    final velocity = details.primaryVelocity ?? 0;
    var to = widget.position.value.round();
    if (to == from && (_distance.abs() >= 26 || velocity.abs() >= 240)) {
      to -= (_distance.abs() >= 26 ? _distance : velocity).sign.toInt();
    }
    widget.onChoose(
      _ReportTopic.values[to.clamp(0, _ReportTopic.values.length - 1)],
    );
  }

  void _cancel() {
    if (_startPosition == null) return;
    _startPosition = null;
    widget.onChoose(widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    final reports = [
      for (final topic in _ReportTopic.values)
        Padding(
          key: ValueKey(topic),
          padding: widget.padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: widget.minimumHeight),
            child: _TopicReport(
              data: widget.data,
              topic: topic,
              onOpen: widget.onOpen,
            ),
          ),
        ),
    ];
    return LayoutBuilder(
      builder: (context, bounds) => GestureDetector(
        key: const ValueKey('personal-report-topic-content'),
        behavior: HitTestBehavior.translucent,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: (details) => _startX = details.localPosition.dx,
        onHorizontalDragUpdate: (details) =>
            _track(details.localPosition.dx, bounds.maxWidth),
        onHorizontalDragEnd: _settle,
        onHorizontalDragCancel: _cancel,
        child: ClipRect(
          child: AnimatedBuilder(
            animation: widget.position,
            builder: (context, _) {
              final position = widget.position.value;
              final current = widget.selected.index;
              final moving = position != current;
              final previews = {position.floor(), position.ceil()}
                ..remove(current);
              // The current page keeps its scroll height until the transition settles.
              final top = previews.isEmpty ? 0.0 : widget.scrollPastStrip();
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Transform.translate(
                    offset: Offset((current - position) * bounds.maxWidth, 0),
                    child: IgnorePointer(
                      ignoring: moving,
                      child: ExcludeSemantics(
                        excluding: moving,
                        child: ExcludeFocus(
                          excluding: moving,
                          child: reports[current],
                        ),
                      ),
                    ),
                  ),
                  for (final index in previews)
                    Positioned(
                      key: ValueKey(('preview', index)),
                      width: bounds.maxWidth,
                      left: (index - position) * bounds.maxWidth,
                      top: top,
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: ExcludeFocus(child: reports[index]),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReportTopicStrip extends StatefulWidget {
  const _ReportTopicStrip({
    required this.height,
    required this.selected,
    required this.position,
    required this.onMove,
    required this.onChoose,
    required this.onStep,
  });

  static const labelSize = 13.0;
  static double heightOf(BuildContext context) =>
      math.max(
        48.0,
        MediaQuery.textScalerOf(context).scale(labelSize) * 1.25 + 30,
      ) +
      8;

  final double height;

  final _ReportTopic selected;
  final Animation<double> position;
  final ValueChanged<double> onMove;
  final ValueChanged<_ReportTopic> onChoose;
  final ValueChanged<int> onStep;

  @override
  State<_ReportTopicStrip> createState() => _ReportTopicStripState();
}

class _ReportTopicStripState extends State<_ReportTopicStrip> {
  static const _topics = _ReportTopic.values;
  final _focus = FocusNode();
  double _startX = 0;
  bool _dragging = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _track(double x, double slotWidth) {
    if (!_dragging) {
      if ((x - _startX).abs() < _topicDragThreshold) return;
      _focus.requestFocus();
      setState(() => _dragging = true);
    }
    widget.onMove(x / slotWidth - .5);
  }

  void _finish({required bool commit}) {
    if (!_dragging) return;
    setState(() => _dragging = false);
    widget.onChoose(
      commit ? _topics[widget.position.value.round()] : widget.selected,
    );
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _dragging) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        widget.onStep(-1);
      case LogicalKeyboardKey.arrowRight:
        widget.onStep(1);
      case LogicalKeyboardKey.home:
        widget.onChoose(_topics.first);
      case LogicalKeyboardKey.end:
        widget.onChoose(_topics.last);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final selectedInk = dark ? colors.onPrimary : const Color(0xff3d3d3d);
    final idleInk = dark
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;
    final focusOutline =
        _focus.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final outline = focusOutline
        ? const BorderSide(color: Color(0x24000000))
        : dark
        ? BorderSide.none
        : const BorderSide(color: Color(0x10000000), width: .75);
    return Focus(
      focusNode: _focus,
      onFocusChange: (_) => setState(() {}),
      onKeyEvent: _handleKey,
      child: Semantics(
        container: true,
        label: context.uiLabel('报告主题'),
        hint: context.uiLabel('点按或拖动切换主题'),
        child: SizedBox(
          key: const ValueKey('personal-report-topic-strip'),
          height: widget.height,
          child: FrostedGlass(
            borderRadius: BorderRadius.circular(widget.height / 2),
            tintOpacity: dark ? .75 : .86,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final slotWidth = bounds.maxWidth / _topics.length;
                  return MouseRegion(
                    cursor: _dragging
                        ? SystemMouseCursors.grabbing
                        : SystemMouseCursors.grab,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      dragStartBehavior: DragStartBehavior.down,
                      onHorizontalDragStart: (details) =>
                          _startX = details.localPosition.dx,
                      onHorizontalDragUpdate: (details) =>
                          _track(details.localPosition.dx, slotWidth),
                      onHorizontalDragEnd: (_) => _finish(commit: true),
                      onHorizontalDragCancel: () => _finish(commit: false),
                      child: AnimatedBuilder(
                        animation: widget.position,
                        builder: (context, _) {
                          final position = widget.position.value;
                          final highlighted = _topics[position.round()];
                          return LiquidSegments(
                            thumbKey: const ValueKey(
                              'personal-report-topic-thumb',
                            ),
                            position: position,
                            count: _topics.length,
                            thumbDecoration: ShapeDecoration(
                              color: dark
                                  ? colors.primary
                                  : const Color(0xffe8e8e8),
                              shape: StadiumBorder(side: outline),
                            ),
                            child: Row(
                              children: [
                                for (final topic in _topics)
                                  _item(
                                    topic,
                                    topic == highlighted,
                                    topic == highlighted
                                        ? selectedInk
                                        : idleInk,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(_ReportTopic topic, bool highlighted, Color ink) {
    return Expanded(
      child: Semantics(
        selected: widget.selected == topic,
        inMutuallyExclusiveGroup: true,
        button: true,
        child: InkWell(
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          customBorder: const StadiumBorder(),
          onTap: () {
            if (!_focus.hasFocus) _focus.requestFocus();
            widget.onChoose(topic);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 2,
            children: [
              JovianIcon(
                topic.icon,
                size: 20,
                selected: highlighted,
                color: ink,
                outlineColor: ink,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: UiText(
                    topic.label,
                    style: TextStyle(
                      fontSize: _ReportTopicStrip.labelSize,
                      height: 1.25,
                      color: ink,
                      fontWeight: highlighted
                          ? FontWeight.w700
                          : FontWeight.w500,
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
}

class _TopicReport extends StatelessWidget {
  const _TopicReport({
    required this.data,
    required this.topic,
    required this.onOpen,
  });

  final PersonalReportData data;
  final _ReportTopic topic;
  final ValueChanged<_ReportChapterTarget> onOpen;

  @override
  Widget build(BuildContext context) {
    final chapters = _ReportChapters(data, topic).build(context);
    return Column(
      key: ValueKey(topic),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (chapters.isEmpty)
          const _InsightPanel(
            '命盘资料不足',
            Icons.notes_rounded,
            child: _NoTopicData(),
          ),
        for (final chapter in chapters)
          _InsightPanel(
            chapter.title,
            chapter.icon,
            tone: topic.tone,
            onOpen: () => onOpen((topic: topic, title: chapter.title)),
            child: chapter.cover,
          ),
      ],
    );
  }
}

class _ReportChapterReader extends StatelessWidget {
  const _ReportChapterReader({required this.data, required this.target});

  final PersonalReportData data;
  final _ReportChapterTarget target;

  @override
  Widget build(BuildContext context) {
    final chapter = _ReportChapters(
      data,
      target.topic,
    ).build(context).where((item) => item.title == target.title).firstOrNull;
    final colors = Theme.of(context).colorScheme;
    return Column(
      key: const ValueKey('personal-report-chapter-reader'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              if (target.topic == _ReportTopic.overview)
                _InsightChip(
                  text: context.uiLabel(target.topic.label),
                  tone: target.topic.tone,
                  icon: target.topic.icon,
                )
              else
                _ReportLabel(target.topic.label, target.topic.icon),
              Semantics(
                header: true,
                child: UiText(
                  target.title,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(color: colors.onSurface),
                ),
              ),
            ],
          ),
        ),
        _ReportGlass(
          translucent: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 19),
          child: chapter?.reading ?? const _NoTopicData(),
        ),
      ],
    );
  }
}

class _NoTopicData extends StatelessWidget {
  const _NoTopicData();

  @override
  Widget build(BuildContext context) => const _InsightText((
    '已有资料不足以确定十神分布，这个主题暂时无法解读。',
    'The available chart does not establish a stable Ten Gods distribution for this topic.',
  ));
}
