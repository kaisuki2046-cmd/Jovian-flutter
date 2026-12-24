import 'dart:math' as math;
import 'dart:ui' show ClipOp;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import 'reading_journal.dart';
import 'reading_typography.dart';

part 'hexagram_ink.dart';

enum HexagramStyle { liuyao, meihua }

enum HexagramPhase { original, transition, changed }

typedef HexagramFigure = ({String label, Hexagram hexagram, List<int> moving});

String _lineDescription(HexagramFigure figure, HexagramPhase phase) {
  final lines = figure.hexagram.yangLines;
  String describe(int i) {
    final yang = lines[i];
    final line = '第 ${i + 1} 爻${yang ? '阳' : '阴'}';
    if (!figure.moving.contains(i + 1)) return line;
    return switch (phase) {
      HexagramPhase.original => '${line}动',
      HexagramPhase.transition => '${line}变${yang ? '阴' : '阳'}',
      HexagramPhase.changed => '${line}（由${yang ? '阴' : '阳'}变来）',
    };
  }

  return [for (var i = lines.length - 1; i >= 0; i--) describe(i)].join('、');
}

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
    this.typeface = JournalTypeface.hand,
  });

  final JournalTypeface typeface;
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
    final report = ReadingTextScope.maybeOf(context);
    TextStyle heading(double size) => report == null
        ? typeface.heading(context).copyWith(fontSize: size)
        : typeface.entryLabel(context, size);
    final caption = text.bodySmall
        ?.merge(typeface == JournalTypeface.hand ? null : typeface.face)
        .copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          height: 1.5,
        );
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
                UiText(figure.label, style: heading(17)),
                BrushHexagram(figure: figure, style: style, index: index),
                Text(
                  figure.hexagram.name,
                  style: heading(18),
                  textAlign: TextAlign.center,
                ),
                Text(
                  '上${figure.hexagram.upper.name} · 下${figure.hexagram.lower.name}',
                  textAlign: TextAlign.center,
                  style: caption?.merge(
                    report?.labelStyle(context, caption.fontSize ?? 14),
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
    this.phase = HexagramPhase.original,
    this.maxWidth = 98,
  });

  final HexagramFigure figure;
  final HexagramStyle style;
  final HexagramPhase phase;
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
    final changing = phase == HexagramPhase.transition && moving != 0;

    Widget paintInk(double reveal, {double change = 0, double reset = 0}) {
      return CustomPaint(
        key: ValueKey(('hexagram-ink', style, index)),
        painter: _HexagramInkPainter(
          style: style,
          phase: phase,
          pattern: figure.hexagram.pattern,
          moving: moving,
          dark: dark,
          progress: reveal,
          change: change,
          reset: reset,
        ),
      );
    }

    return Semantics(
      label: _lineDescription(figure, phase),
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
                builder: (_, reveal, _) {
                  if (!changing || reveal < 1) return paintInk(reveal);
                  if (still) return paintInk(1, change: 1);
                  return RepeatingAnimationBuilder<double>(
                    animatable: Tween(begin: 0, end: 1),
                    duration: const Duration(seconds: 5),
                    builder: (_, t, _) => paintInk(
                      1,
                      change: const Interval(
                        .16,
                        .64,
                        curve: Curves.easeInOutSine,
                      ).transform(t),
                      reset: const Interval(
                        .90,
                        1,
                        curve: Curves.easeInOut,
                      ).transform(t),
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
}
