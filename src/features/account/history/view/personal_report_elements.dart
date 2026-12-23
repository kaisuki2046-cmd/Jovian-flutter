part of 'personal_report_page.dart';

const _elementTones = {
  '金': Color(0xfff8d477),
  '木': Color(0xff83dbbc),
  '水': Color(0xff94bdfb),
  '火': Color(0xfff9a3b9),
  '土': Color(0xfff8b88f),
};

class _ElementPanel extends StatelessWidget {
  const _ElementPanel({required this.elements, this.onOpen});

  final List<ReportElement> elements;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final ordered = elements.indexed.toList()
      ..sort((a, b) {
        final byShare = b.$2.share.compareTo(a.$2.share);
        return byShare != 0 ? byShare : a.$1.compareTo(b.$1);
      });
    final sorted = [for (final entry in ordered) entry.$2];
    if (onOpen case final open?) {
      return _SymbolCover(
        title: '五行',
        icon: Icons.grain_rounded,
        onTap: open,
        child: sorted.isEmpty ? const UiText('未提供') : _ElementStrip(sorted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _ReportDetailHeading('五行比例', '金、木、水、火、土在这份命盘里的相对占比。'),
        _ReportGlass(
          child: sorted.isEmpty
              ? const UiText('这份命盘的五行资料不足。')
              : _ElementBars(elements: sorted),
        ),
      ],
    );
  }
}

class _ElementStrip extends StatelessWidget {
  const _ElementStrip(this.elements);

  final List<ReportElement> elements;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final compact = bounds.maxWidth < 300;
      final fontSize = compact ? 12.0 : 13.0;
      final scale = MediaQuery.textScalerOf(context).scale(fontSize);
      // Use two rows of text when larger labels or decimal values need room.
      final stacked =
          context.uiLanguage == InterfaceLanguage.english ||
          scale * 22 > bounds.maxWidth ||
          (scale * 27 > bounds.maxWidth &&
              elements.any((e) => _percent(e.share).contains('.')));
      final style = TextStyle(
        fontSize: fontSize,
        height: 1.25,
        color: Theme.of(context).colorScheme.onSurface,
      );
      return Column(
        spacing: 10,
        children: [
          // Row reserves the gaps first. Only positive shares take up space
          // on the strip, but all five values remain in the legend.
          Row(
            spacing: 3,
            children: [
              for (final e in elements)
                if (e.share > 0)
                  Expanded(
                    flex: math.max(1, (e.share * 10000).round()),
                    child: _segment(e, compact ? 10 : 12),
                  ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 5,
            children: [
              for (final e in elements)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Flex(
                      key: ValueKey(('personal-report-element', e.name)),
                      direction: stacked ? Axis.vertical : Axis.horizontal,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 3,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _elementTones[e.name],
                              ),
                              child: SizedBox.square(
                                dimension: compact ? 8 : 9,
                              ),
                            ),
                            Text(
                              context.uiLabel(e.name),
                              style: style.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Text(_percent(e.share), style: style),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );

  Widget _segment(ReportElement e, double height) {
    final tone = _elementTones[e.name]!;
    return Container(
      key: ValueKey(('personal-report-segment', e.name)),
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .22, .68, 1],
          colors: [
            Color.lerp(tone, Colors.white, .38)!,
            Color.lerp(tone, Colors.white, .13)!,
            tone,
            Color.lerp(tone, Colors.black, .03)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: .16),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
    );
  }
}

class _ElementBars extends StatelessWidget {
  const _ElementBars({required this.elements});

  static const _rowHeight = 30.0;
  static const _spacing = 8.0;

  final List<ReportElement> elements;

  @override
  Widget build(BuildContext context) => Column(
    spacing: _spacing,
    children: [
      for (final entry in elements)
        ConstrainedBox(
          key: ValueKey(('personal-report-element', entry.name)),
          constraints: const BoxConstraints(minHeight: _rowHeight),
          child: _InsightBar(
            context.uiLabel(entry.name),
            entry.share / 100,
            _elementTones[entry.name]!,
            percent: true,
            gradient: true,
          ),
        ),
    ],
  );
}
