part of 'personal_report_page.dart';

class _InsightPanel extends StatelessWidget {
  const _InsightPanel(
    this.title,
    this.icon, {
    this.child,
    this.tone,
    this.onOpen,
  });

  final String title;
  final IconData icon;
  final Widget? child;
  final Color? tone;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      hint: onOpen == null ? null : context.uiLabel('查看详解'),
      child: _ReportGlass(
        translucent: true,
        onTap: onOpen,
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Semantics(
              header: true,
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 17,
                    color: tone == null
                        ? colors.onSurface
                        : _readableTone(colors, tone!),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: UiText(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (onOpen != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      size: reportDetailChevronSize,
                      color: colors.onSurfaceVariant,
                    ),
                ],
              ),
            ),
            if (child case final preview?) preview,
          ],
        ),
      ),
    );
  }
}

class _InsightText extends StatelessWidget {
  const _InsightText(this.words, {this.small = false, this.maxLines});

  final _ReportWords words;
  final bool small;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    _reportWords(context, words),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontSize: small ? 11.5 : 13,
      height: 1.64,
    ),
  );
}

Color _readableTone(ColorScheme colors, Color tone) => Color.lerp(
  tone,
  colors.onSurface,
  colors.brightness == Brightness.dark ? .30 : .32,
)!;

class _InsightChip extends StatelessWidget {
  const _InsightChip({required this.text, required this.tone, this.icon});

  final String text;
  final Color tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ink = _readableTone(Theme.of(context).colorScheme, tone);
    final label = Text(
      text,
      style: TextStyle(
        color: ink,
        fontSize: _reportTagFontSize,
        fontWeight: FontWeight.w500,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tone.withValues(alpha: .15)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        child: icon == null
            ? label
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Icon(icon, size: 14, color: ink),
                  Flexible(child: label),
                ],
              ),
      ),
    );
  }
}

class _InsightCloud extends StatelessWidget {
  const _InsightCloud(this.words, this.tone);

  final List<_ReportWords> words;
  final Color tone;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 7,
    runSpacing: 7,
    children: [
      for (final word in words)
        _InsightChip(text: _reportWords(context, word), tone: tone),
    ],
  );
}

class _InsightEntries extends StatelessWidget {
  const _InsightEntries(this.items);

  final List<(String, _ReportWords)> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, (label, words)) in items.indexed) ...[
        if (index > 0)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 9),
            child: Divider(height: 1),
          ),
        UiText(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 3),
        _InsightText(words),
      ],
    ],
  );
}

typedef _ChartAxis = ({String label, double value});

List<_ChartAxis> _reportAxes(
  PersonalReportData data,
  Map<String, List<double>> weights,
) {
  final entries = [
    for (final MapEntry(:key, :value) in weights.entries)
      (label: key, value: _weightedFocus(data, value)),
  ];
  final max = entries.map((entry) => entry.value).fold(0.0, math.max);
  return [
    for (final entry in entries)
      (label: entry.label, value: max == 0 ? 0.0 : entry.value / max),
  ];
}

class _ReportRadar extends StatelessWidget {
  const _ReportRadar({
    required this.axes,
    required this.tone,
    this.height = 178,
  });

  final List<_ChartAxis> axes;
  final Color tone;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final translated = [
      for (final axis in axes)
        (label: context.uiLabel(axis.label), value: axis.value),
    ];
    return Semantics(
      label: translated
          .map((axis) => '${axis.label} ${_percent(axis.value * 100)}')
          .join(' · '),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _RadarInk(translated, tone, colors)),
      ),
    );
  }
}

class _RadarInk extends CustomPainter {
  const _RadarInk(this.axes, this.tone, this.colors);

  final List<_ChartAxis> axes;
  final Color tone;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.max(
      16.0,
      math.min(size.height * .35, size.width * .25),
    );
    Offset vertex(int index, double fraction) {
      final angle = index * math.pi * 2 / axes.length - math.pi / 2;
      return center +
          Offset(math.cos(angle), math.sin(angle)) * (radius * fraction);
    }

    final grid = Paint()
      ..color = colors.onSurface.withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final fraction in const [.25, .5, .75, 1.0]) {
      canvas.drawPath(
        Path()..addPolygon([
          for (var i = 0; i < axes.length; i++) vertex(i, fraction),
        ], true),
        grid,
      );
    }
    for (var i = 0; i < axes.length; i++) {
      canvas.drawLine(center, vertex(i, 1), grid);
    }
    final points = [
      for (final (i, axis) in axes.indexed) vertex(i, axis.value),
    ];
    final outline = Path()..addPolygon(points, true);
    canvas.drawPath(outline, Paint()..color = tone.withValues(alpha: .21));
    _inkStroke(canvas, outline, tone, width: 1.85, echo: false);
    final marker = Paint()..color = _readableTone(colors, tone);
    for (final point in points) {
      canvas.drawCircle(point, 2.5, marker);
    }
    for (final (i, axis) in axes.indexed) {
      final point = vertex(i, 1);
      final horizontal = point.dx - center.dx;
      final label = TextPainter(
        text: TextSpan(
          text: axis.label,
          style: TextStyle(
            fontSize: 10,
            fontFamily: 'JovianSansSC',
            color: colors.onSurfaceVariant,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: math.max(34, size.width * .20));
      final x = horizontal.abs() < 6
          ? point.dx - label.width / 2
          : horizontal > 0
          ? point.dx + 9
          : point.dx - label.width - 9;
      final y = horizontal.abs() < 6
          ? (point.dy < center.dy ? point.dy - label.height - 6 : point.dy + 6)
          : point.dy - label.height / 2;
      label.paint(
        canvas,
        Offset(x.clamp(0.0, math.max(0, size.width - label.width)), y),
      );
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_RadarInk oldDelegate) =>
      axes != oldDelegate.axes ||
      colors != oldDelegate.colors ||
      tone != oldDelegate.tone;
}

class _InsightBar extends StatelessWidget {
  const _InsightBar(
    this.label,
    this.value,
    this.tone, {
    this.percent = false,
    this.gradient = false,
  });

  final String label;
  final double value;
  final Color tone;
  final bool percent;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fraction = value.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(8);
    final track = colors.onSurface.withValues(alpha: .09);
    return Column(
      spacing: 5,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (percent)
              Text(
                _percent(value * 100),
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
          ],
        ),
        if (gradient)
          Container(
            width: double.infinity,
            height: 5,
            decoration: BoxDecoration(color: track, borderRadius: radius),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: fraction,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [Color.lerp(colors.surface, tone, .28)!, tone],
                  ),
                ),
              ),
            ),
          )
        else
          LinearProgressIndicator(
            minHeight: 5,
            borderRadius: radius,
            value: fraction,
            color: tone,
            backgroundColor: track,
            semanticsLabel: label,
            semanticsValue: percent ? _percent(value * 100) : null,
          ),
      ],
    );
  }
}

class _LifeStageRail extends StatelessWidget {
  const _LifeStageRail({
    required this.ranges,
    required this.current,
    required this.tone,
  });

  final List<String> ranges;
  final int? current;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final (index, range) in ranges.indexed)
          Expanded(
            child: Column(
              spacing: 5,
              children: [
                SizedBox(
                  height: 15,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Row(
                        children: [
                          for (final shown in [
                            index > 0,
                            index + 1 < ranges.length,
                          ])
                            Expanded(
                              child: SizedBox(
                                height: 1,
                                child: ColoredBox(
                                  color: shown
                                      ? tone.withValues(alpha: .36)
                                      : Colors.transparent,
                                ),
                              ),
                            ),
                        ],
                      ),
                      Icon(
                        index == current
                            ? Icons.radio_button_checked_rounded
                            : Icons.circle,
                        size: index == current ? 15 : 6,
                        color: _readableTone(colors, tone),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      range,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: index == current
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _WealthLeakFunnel extends StatelessWidget {
  const _WealthLeakFunnel({required this.exampleReport});

  final bool exampleReport;

  // The example only lists four types of spending. Keep their original shares of income.
  static const _shares = [
    (label: '人情往来', percent: 32, fill: Color(0x21a78551)),
    (label: '冲动消费', percent: 25, fill: Color(0x3bbd7182)),
    (label: '高风险投机', percent: 17, fill: Color(0x21729987)),
    (label: '情绪性支出', percent: 12, fill: Color(0x216a91ad)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      spacing: 9,
      children: [
        Row(
          children: [
            const Expanded(
              child: UiText(
                '什么地方容易漏财',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            if (!exampleReport)
              UiText(
                '示例',
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
          ],
        ),
        UiText(
          '按占比排序 · 宽度 = 各项占收入的比例',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 272),
          child: Column(
            spacing: 5,
            children: [
              for (final item in _shares)
                FractionallySizedBox(
                  widthFactor: item.percent / _shares.first.percent,
                  child: CustomPaint(
                    painter: _LeakFunnelInk(item.fill),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 8,
                      ),
                      child: DefaultTextStyle.merge(
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: _readableTone(
                            colors,
                            item.fill.withValues(alpha: 1),
                          ),
                        ),
                        child: Column(
                          spacing: 1,
                          children: [
                            UiText(item.label),
                            Text(
                              '${item.percent}%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeakFunnelInk extends CustomPainter {
  const _LeakFunnelInk(this.fill);

  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final inset = w * .05;
    const r = 4.0;
    final shape = Path()
      ..moveTo(r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w - 1, r)
      ..lineTo(w - inset + 1, h - r)
      ..quadraticBezierTo(w - inset, h, w - inset - r, h)
      ..lineTo(inset + r, h)
      ..quadraticBezierTo(inset, h, inset - 1, h - r)
      ..lineTo(1, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
    canvas.drawPath(shape, Paint()..color = fill);
    _inkStroke(
      canvas,
      shape,
      fill.withValues(alpha: .62),
      width: 1,
      echo: false,
    );
  }

  @override
  bool shouldRepaint(_LeakFunnelInk oldDelegate) => oldDelegate.fill != fill;
}

class _TrendInk extends CustomPainter {
  const _TrendInk({
    required this.values,
    required this.selected,
    required this.tone,
    required this.track,
  });

  final List<double> values;
  final int selected;
  final Color tone;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      for (final (index, value) in values.indexed)
        Offset(
          size.width * (index + .5) / values.length,
          size.height * (.9 - value * .77),
        ),
    ];
    final guide = Paint()
      ..color = track
      ..strokeWidth = 1;
    for (final height in const [.24, .60, .92]) {
      canvas.drawLine(
        Offset(0, height * size.height),
        Offset(size.width, height * size.height),
        guide,
      );
    }
    canvas.drawLine(
      Offset(points[selected].dx, 7),
      Offset(points[selected].dx, size.height),
      guide,
    );
    final curve = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final point = points[i];
      final midpoint = (previous.dx + point.dx) / 2;
      curve.cubicTo(
        midpoint,
        previous.dy,
        midpoint,
        point.dy,
        point.dx,
        point.dy,
      );
    }
    final area = Path.from(curve)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone.withValues(alpha: .32), tone.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    _inkStroke(canvas, curve, tone, width: 2.2, echo: false);
    for (final (index, point) in points.indexed) {
      if (index == selected)
        canvas.drawCircle(
          point,
          7,
          Paint()..color = tone.withValues(alpha: .20),
        );
      canvas.drawCircle(
        point,
        index == selected ? 4 : 2.3,
        Paint()..color = tone,
      );
    }
  }

  @override
  bool shouldRepaint(_TrendInk oldDelegate) =>
      values != oldDelegate.values ||
      selected != oldDelegate.selected ||
      tone != oldDelegate.tone ||
      track != oldDelegate.track;
}
