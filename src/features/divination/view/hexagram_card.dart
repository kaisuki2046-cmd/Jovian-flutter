import 'dart:math' as math;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import 'reading_journal.dart';

part 'hexagram_ink.dart';

enum HexagramStyle { liuyao, meihua }

typedef HexagramFigure = ({String label, Hexagram hexagram, List<int> moving});

String _lineDescription(List<bool> lines, List<int> moving) => [
  for (var index = lines.length - 1; index >= 0; index--)
    '第 ${index + 1} 爻${lines[index] ? '阳' : '阴'}'
        '${moving.contains(index + 1) ? '动' : ''}',
].join('、');

class HexagramCard extends StatelessWidget {
  const HexagramCard({
    super.key,
    required this.label,
    required this.hexagram,
    this.moving = const [],
    this.style = HexagramStyle.liuyao,
  });

  final String label;
  final Hexagram hexagram;
  final List<int> moving;
  final HexagramStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: BrushHexagram(
              figure: (label: label, hexagram: hexagram, moving: moving),
              style: style,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label · ${hexagram.name}',
                  style: journalHand.copyWith(fontSize: 18),
                ),
                Text(hexagram.theme),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HexagramGroup extends StatelessWidget {
  const HexagramGroup({
    super.key,
    required this.figures,
    required this.style,
    required this.compact,
  });

  final List<HexagramFigure> figures;
  final HexagramStyle style;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (!compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final figure in figures)
            HexagramCard(
              label: figure.label,
              hexagram: figure.hexagram,
              moving: figure.moving,
              style: style,
            ),
        ],
      );
    }
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal =
            constraints.maxWidth >=
            figures.length * MediaQuery.textScalerOf(context).scale(78);
        final items = [
          for (final (index, figure) in figures.indexed)
            Column(
              spacing: 5,
              children: [
                UiText(
                  figure.label,
                  style: journalHeading(context).copyWith(fontSize: 17),
                ),
                BrushHexagram(figure: figure, style: style, index: index),
                Text(
                  figure.hexagram.name,
                  style: journalHeading(context).copyWith(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                Text(
                  '上${figure.hexagram.upper.name} · 下${figure.hexagram.lower.name}',
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
        ];
        if (!horizontal || items.length == 1) {
          return Column(spacing: 16, children: items);
        }
        return Row(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final item in items) Expanded(child: item)],
        );
      },
    );
  }
}

class BrushHexagram extends StatelessWidget {
  const BrushHexagram({
    super.key,
    required this.figure,
    required this.style,
    this.index = 0,
    this.maxWidth = 98,
  });

  final HexagramFigure figure;
  final HexagramStyle style;
  final int index;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final still =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    final lines = figure.hexagram.yangLines;
    final moving = figure.moving.fold<int>(
      0,
      (mask, position) => position >= 1 && position <= lines.length
          ? mask | (1 << (position - 1))
          : mask,
    );
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: _lineDescription(lines, figure.moving),
      excludeSemantics: true,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: AspectRatio(
            aspectRatio: 1.23,
            child: RepaintBoundary(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: still ? 1 : 0, end: 1),
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 920),
                builder: (_, progress, _) => CustomPaint(
                  key: ValueKey(('hexagram-ink', style, index)),
                  painter: _HexagramInkPainter(
                    style: style,
                    pattern: figure.hexagram.pattern,
                    moving: moving,
                    dark: dark,
                    progress: progress,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
