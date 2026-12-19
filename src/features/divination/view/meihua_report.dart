part of 'reading_report_dialog.dart';

class _MeihuaReportPage extends StatelessWidget {
  const _MeihuaReportPage({required this.chart, required this.report});

  static const method = ReadingReportMethod.meihua;
  final GuideChart chart;
  final ProReport? report;

  @override
  Widget build(BuildContext context) {
    final current = report;
    final structured = current is ProParagraphReport ? current : null;
    final reading = chart.meihua;
    final figure = _ReportFigure(method: method, chart: chart);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, size) {
          final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
          final stacked = size.maxWidth < 238 || size.maxWidth < 202 * scale;
          return SingleChildScrollView(
            key: const PageStorageKey(('report-page', method)),
            padding: const EdgeInsets.only(top: 9, bottom: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: _MeihuaDial(
                    diameter: math.min(268, size.maxWidth * .91),
                    primary: reading.primary,
                    moving: reading.moving,
                    time: chart.castStartedAt.toLocal(),
                  ),
                ),
                const SizedBox(height: 23),
                if (current != null) ..._paragraphs(context, current, stacked),
                const SizedBox(height: 12),
                if (structured == null)
                  figure
                else
                  _ReportDetailsDisclosure(
                    key: const PageStorageKey(('report-details', method)),
                    child: figure,
                  ),
                if (structured != null)
                  JournalMemo(
                    key: const ValueKey(('report-memo', method)),
                    child: ReadingReportSection(
                      report: structured,
                      method: method,
                      paragraphIndex:
                          structured.sections[method.name]!.length - 1,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Iterable<Widget> _paragraphs(
    BuildContext context,
    ProReport current,
    bool stacked,
  ) sync* {
    final paragraphs = current is ProParagraphReport
        ? current.sections[method.name]!
        : null;
    final count = paragraphs == null ? 1 : paragraphs.length - 1;
    final theme = Theme.of(context);
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    for (var i = 0; i < count; i++) {
      final paragraph = paragraphs?[i];
      final basis = _basisFor(chart.meihua, paragraph?.text, i, count);
      final facts = _MeihuaFacts(
        key: ValueKey(('meihua-report-facts', i)),
        reading: chart.meihua,
        stacked: stacked,
        basis: basis,
      );
      final writing = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (paragraph != null) ...[
            Row(
              children: [
                Expanded(
                  child: UiText(
                    i == 0 ? '简要解读' : _hexagramBasis(paragraph.text) ?? '解读',
                    style: caption,
                  ),
                ),
                Text((i + 1).toString().padLeft(2, '0'), style: caption),
              ],
            ),
            const SizedBox(height: 5),
          ],
          ReadingReportSection(
            key: ValueKey(('report-reading-entry', method, i)),
            report: current,
            method: method,
            paragraphIndex: paragraph == null ? null : i,
          ),
          if (paragraph != null)
            _ReportDetailsDisclosure(
              key: PageStorageKey(('report-reading-detail', method, i)),
              compact: true,
              child: ReadingReportDetails(
                facts: _meihuaTerms(chart.meihua, basis),
              ),
            ),
        ],
      );
      // The fact and its explanation share one row, including expanded detail.
      final gap = i < count - 1 ? 15.0 : 0.0;
      if (stacked) {
        yield facts;
        yield writing;
        yield SizedBox(height: gap);
      } else {
        yield Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 35, child: facts),
            Expanded(
              flex: 65,
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: journalRule(context), width: .8),
                  ),
                ),
                padding: EdgeInsets.only(left: 14, bottom: gap),
                child: writing,
              ),
            ),
          ],
        );
      }
    }
  }
}

enum _MeihuaBasis { primary, body, use, nuclear, changed }

Set<_MeihuaBasis> _basisFor(
  MeihuaReading reading,
  String? text,
  int index,
  int count,
) {
  const pair = {_MeihuaBasis.body, _MeihuaBasis.use};
  // Older, unstructured reports have a single text block.
  if (text == null)
    return {...pair, _MeihuaBasis.nuclear, _MeihuaBasis.changed};
  // The opening sentence states the basis. Later sentences may compare it
  // with another hexagram and must not change the figure for this paragraph.
  final opening = text.split(RegExp(r'[。！？!?\n]')).first;
  final both = RegExp(r'体用|体[生克]用|用[生克]体').hasMatch(opening);
  final body = both || RegExp(r'体卦|体为|为体').hasMatch(opening);
  final use = both || RegExp(r'用卦|用为|为用').hasMatch(opening);
  final facts = {
    if (body) _MeihuaBasis.body,
    if (use) _MeihuaBasis.use,
    if (!body && !use && opening.contains('本卦')) _MeihuaBasis.primary,
    if (opening.contains('互卦')) _MeihuaBasis.nuclear,
    if (opening.contains('变卦') || opening.contains('之卦')) _MeihuaBasis.changed,
  };
  if (facts.isNotEmpty) return facts;
  if (opening.contains(reading.changed.name)) return {_MeihuaBasis.changed};
  if (opening.contains(reading.nuclear.name)) return {_MeihuaBasis.nuclear};
  if (opening.contains(reading.primary.name)) return {_MeihuaBasis.primary};
  if (index == 0) return pair;
  return {index == count - 1 ? _MeihuaBasis.changed : _MeihuaBasis.nuclear};
}

class _MeihuaFacts extends StatelessWidget {
  const _MeihuaFacts({
    super.key,
    required this.reading,
    required this.stacked,
    required this.basis,
  });

  final Set<_MeihuaBasis> basis;
  final MeihuaReading reading;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget fact(String label, String name, int pattern, int lines) => Padding(
      padding: const EdgeInsets.only(right: 9, bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MeihuaSymbol(pattern: pattern, lines: lines, width: 17),
                const SizedBox(width: 7),
                Text(
                  name,
                  style: journalHand.copyWith(fontSize: 17, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final items = [
      if (basis.contains(_MeihuaBasis.primary))
        fact(
          context.uiLabel('本卦'),
          reading.primary.name,
          reading.primary.pattern,
          6,
        ),
      if (basis.contains(_MeihuaBasis.body))
        fact(
          context.uiLabel('体卦'),
          '${reading.body.name}${reading.body.element}',
          reading.body.pattern,
          3,
        ),
      if (basis.contains(_MeihuaBasis.use))
        fact(
          context.uiLanguage == InterfaceLanguage.chinese
              ? '用卦'
              : 'Use trigram',
          '${reading.use.name}${reading.use.element}',
          reading.use.pattern,
          3,
        ),
      if (basis.contains(_MeihuaBasis.nuclear))
        fact(
          context.uiLabel('互卦'),
          reading.nuclear.name,
          reading.nuclear.pattern,
          6,
        ),
      if (basis.contains(_MeihuaBasis.changed))
        fact(
          context.uiLabel('变卦'),
          reading.changed.name,
          reading.changed.pattern,
          6,
        ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: stacked
          ? Wrap(
              children: [
                for (final item in items)
                  FractionallySizedBox(widthFactor: .5, child: item),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
    );
  }
}

class _MeihuaDial extends StatelessWidget {
  const _MeihuaDial({
    required this.diameter,
    required this.primary,
    required this.moving,
    required this.time,
  });

  final double diameter;
  final Hexagram primary;
  final int moving;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final clock =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    return RepaintBoundary(
      child: CustomPaint(
        key: const ValueKey('meihua-report-clock'),
        painter: _DayDialPainter(
          ink: colors.onSurface,
          minutes: time.hour * 60 + time.minute,
        ),
        child: SizedBox.square(
          dimension: diameter,
          child: Center(
            child: SizedBox.square(
              dimension: diameter * .59,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 70,
                      child: BrushHexagram(
                        style: HexagramStyle.liuyao,
                        figure: (
                          label: '本卦',
                          hexagram: primary,
                          moving: [moving],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      primary.name,
                      style: journalHand.copyWith(
                        fontSize: 21,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.uiLanguage == InterfaceLanguage.chinese
                          ? '$clock 起卦'
                          : 'Cast at $clock',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayDialPainter extends CustomPainter {
  const _DayDialPainter({required this.ink, required this.minutes});
  final Color ink;
  final int minutes;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * .38;
    final pen = Paint();
    for (var hour = 0; hour < 24; hour++) {
      final main = hour % 6 == 0;
      final unit = Offset.fromDirection(hour * math.pi / 12 - math.pi / 2);
      final half = main ? 3.2 : 2.2;
      pen
        ..color = main ? ink : ink.withValues(alpha: .37)
        ..strokeWidth = main ? 2.2 : 1.5;
      canvas.drawLine(
        center + unit * (radius - half),
        center + unit * (radius + half),
        pen,
      );
      if (!main) continue;
      final number = TextPainter(
        text: TextSpan(
          text: '$hour',
          style: TextStyle(
            color: ink,
            fontSize: 13,
            fontFamily: 'JovianSansSC',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      number.paint(
        canvas,
        center + unit * (radius + 19) - number.size.center(Offset.zero),
      );
      number.dispose();
    }
    // The cursor records the local casting time, not a forecast or a live clock.
    final angle = minutes * math.pi / 720 - math.pi / 2;
    final marker = center + Offset.fromDirection(angle, radius - 11);
    canvas.drawCircle(
      marker,
      4.1,
      pen
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    canvas.drawCircle(marker, 1.4, pen..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_DayDialPainter old) =>
      old.ink != ink || old.minutes != minutes;
}

class _MeihuaSymbol extends StatelessWidget {
  const _MeihuaSymbol({
    required this.pattern,
    required this.lines,
    required this.width,
  });
  final int pattern;
  final int lines;
  final double width;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final unit = width / 14;
    Widget stroke(double fraction) => ColoredBox(
      color: ink,
      child: SizedBox(width: width * fraction, height: unit),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: unit * 1.15,
      children: [
        // Bit zero is the bottom line of both trigrams and hexagrams.
        for (var bit = lines - 1; bit >= 0; bit--)
          if (pattern & (1 << bit) != 0)
            stroke(1)
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                stroke(.42),
                SizedBox(width: width * .16),
                stroke(.42),
              ],
            ),
      ],
    );
  }
}
