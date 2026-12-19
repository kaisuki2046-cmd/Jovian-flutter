part of 'reading_report_dialog.dart';

JournalEntry _meihuaEntry(
  MeihuaReading reading,
  ProReport report,
  int index,
  int count,
  double width,
) {
  const method = ReadingReportMethod.meihua;
  final paragraph = report is ProParagraphReport
      ? report.sections[method.name]![index]
      : null;
  final basis = _basisFor(reading, paragraph?.text, index, count);
  return JournalEntry(
    width: width,
    index: index,
    title: index == 0 ? '简要解读' : _hexagramBasis(paragraph!.text) ?? '解读',
    open: true,
    figure: _MeihuaFacts(
      key: ValueKey(('meihua-report-facts', index)),
      reading: reading,
      basis: basis,
    ),
    writing: [
      ReadingReportSection(
        key: ValueKey(('report-reading-entry', method, index)),
        report: report,
        method: method,
        paragraphIndex: paragraph == null ? null : index,
      ),
      if (paragraph != null)
        _ReportDetailsDisclosure(
          key: PageStorageKey(('report-reading-detail', method, index)),
          child: ReadingReportDetails(facts: _meihuaTerms(reading, basis)),
        ),
    ],
  );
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
  const _MeihuaFacts({super.key, required this.reading, required this.basis});

  final Set<_MeihuaBasis> basis;
  final MeihuaReading reading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget fact(String label, String name, int pattern, int lines) => Column(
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
                style: journalHeading(
                  context,
                ).copyWith(fontSize: 17, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
    Widget hexagram(String label, Hexagram value) =>
        fact(context.uiLabel(label), value.name, value.pattern, 6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 17,
      children: [
        if (basis.contains(_MeihuaBasis.primary))
          hexagram('本卦', reading.primary),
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
          hexagram('互卦', reading.nuclear),
        if (basis.contains(_MeihuaBasis.changed))
          hexagram('变卦', reading.changed),
      ],
    );
  }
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

// 圆盘显示第一张牌的选定时间。自动算事没有选牌记录，沿用原起卦时间。
DateTime? _firstTarotPickTime(List<GuideCardEvent> events) {
  if (events.isEmpty) return null;
  final millis = int.tryParse(events.first.epochMs);
  if (millis == null || millis <= 0 || millis > 8640000000000000) return null;
  return DateTime.fromMillisecondsSinceEpoch(millis);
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
                      style: journalHeading(
                        context,
                      ).copyWith(fontSize: 21, letterSpacing: 1.4),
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
