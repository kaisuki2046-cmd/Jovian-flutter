part of 'personal_report_page.dart';

const _elementTones = {
  '金': Color(0xffdfce52),
  '木': Color(0xff47bd77),
  '水': Color(0xff6483e4),
  '火': Color(0xffd9475a),
  '土': Color(0xffd48b45),
};

class _ElementScale extends StatelessWidget {
  const _ElementScale({required this.elements});

  final List<ReportElement> elements;

  @override
  Widget build(BuildContext context) {
    if (elements.isEmpty)
      return const UiText('未提供', style: TextStyle(fontSize: 11));
    return Semantics(
      label: [
        for (final element in elements)
          '${context.uiLabel(element.name)} ${_percent(element.share)}',
      ].join(' · '),
      excludeSemantics: true,
      child: Row(
        spacing: 4,
        children: [
          for (final element in elements)
            if (element.share > 0)
              Expanded(
                flex: math.max(1, (element.share * 100).round()),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _elementTones[element.name],
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: const SizedBox(height: 4),
                ),
              ),
        ],
      ),
    );
  }
}

class _ElementDetail extends StatelessWidget {
  const _ElementDetail({required this.data});

  final PersonalReportData data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _ReportDetailHeading('五行比例', '金、木、水、火、土在这份命盘里的相对占比。'),
      if (data.elements.isEmpty)
        const _ReportGlass(child: UiText('这份命盘的五行资料不足。'))
      else
        _ReportGlass(
          padding: const EdgeInsets.fromLTRB(14, 20, 14, 18),
          child: _ElementBars(elements: data.elements),
        ),
    ],
  );
}

class _ElementBars extends StatefulWidget {
  const _ElementBars({required this.elements});

  final List<ReportElement> elements;

  @override
  State<_ElementBars> createState() => _ElementBarsState();
}

class _ElementBarsState extends State<_ElementBars>
    with SingleTickerProviderStateMixin {
  late final _flow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _flow.stop();
    } else if (!_flow.isAnimating) {
      _flow.repeat();
    }
  }

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, entry) in widget.elements.indexed)
          Expanded(
            child: Column(
              spacing: 8,
              children: [
                Text(_percent(entry.share), style: theme.textTheme.labelSmall),
                RepaintBoundary(
                  child: CustomPaint(
                    key: ValueKey(('personal-report-element', entry.name)),
                    size: const Size(13, 112),
                    willChange: _flow.isAnimating,
                    painter: _ElementWaterPainter(
                      flow: _flow,
                      index: index,
                      fraction: (entry.share / 100).clamp(0.0, 1.0),
                      tone: _elementTones[entry.name]!,
                      track: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                UiText(entry.name, style: theme.textTheme.labelMedium),
              ],
            ),
          ),
      ],
    );
  }
}

class _ElementWaterPainter extends CustomPainter {
  _ElementWaterPainter({
    required this.flow,
    required this.index,
    required this.fraction,
    required this.tone,
    required this.track,
  }) : super(repaint: flow);

  final Animation<double> flow;
  final int index;
  final double fraction;
  final Color tone;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final tube = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width / 2),
    );
    canvas.drawRRect(tube, Paint()..color = track);
    if (fraction == 0) return;

    final depth = size.height * fraction;
    final level = size.height - depth;
    final amplitude = math.min(2.1, math.min(depth, level) * .35);
    const turn = 2 * math.pi;
    final phase = flow.value * turn;
    final offset = index * 1.8;

    // One wavelength across the tube keeps the mean level at the given share.
    Path water(double angle) {
      final path = Path()..moveTo(0, size.height);
      for (var step = 0; step <= 16; step++) {
        final x = step / 16;
        path.lineTo(
          size.width * x,
          level + amplitude * math.sin(turn * x + angle),
        );
      }
      return path
        ..lineTo(size.width, size.height)
        ..close();
    }

    canvas.save();
    canvas.clipRRect(tube);
    canvas.drawPath(
      water(phase - offset + 1.2),
      Paint()..color = tone.withValues(alpha: .42),
    );
    final crest = offset - phase * 2;
    canvas.drawPath(
      water(crest),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, level),
          Offset(0, size.height),
          [
            Color.lerp(tone, Colors.white, .24)!,
            tone,
            Color.lerp(tone, Colors.black, .08)!,
          ],
          const [0, .32, 1],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ElementWaterPainter old) =>
      flow != old.flow ||
      index != old.index ||
      fraction != old.fraction ||
      tone != old.tone ||
      track != old.track;
}
