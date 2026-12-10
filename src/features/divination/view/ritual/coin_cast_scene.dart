import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';

import 'coin_flight_layer.dart';
import 'coin_ink_floor.dart';
import 'coin_toss_motion.dart';

const coinCastLineNames = ['初爻', '二爻', '三爻', '四爻', '五爻', '上爻'];
const _lineHeight = 4.0;
const _lineSpacing = 10.5;

class CoinCastScene extends StatefulWidget {
  const CoinCastScene({
    super.key,
    required this.progress,
    required this.style,
    required this.previousStyle,
    required this.faces,
    required this.previous,
    required this.values,
    required this.moving,
    required this.tossing,
    required this.flowing,
    required this.stageHeightLimit,
    required this.stageHeadroom,
  });

  final Animation<double> progress;
  final CoinTossStyle style, previousStyle;
  final List<int>? faces;
  final List<int>? previous;
  final List<int> values;
  final bool moving;
  final bool tossing;
  final bool flowing;
  final double stageHeightLimit;
  final double stageHeadroom;

  @override
  State<CoinCastScene> createState() => _CoinCastSceneState();
}

class _CoinCastSceneState extends State<CoinCastScene>
    with SingleTickerProviderStateMixin {
  late final _linePulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4800),
  );

  @override
  void initState() {
    super.initState();
    if (widget.flowing) _linePulse.repeat();
  }

  @override
  void didUpdateWidget(CoinCastScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flowing == widget.flowing) return;
    if (widget.flowing) {
      _linePulse.repeat();
    } else {
      _linePulse.stop();
      _linePulse.value = 0;
    }
  }

  @override
  void dispose() {
    _linePulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final result = widget.faces;
    final values = widget.values;
    final pulse = widget.flowing && values.length < coinCastLineNames.length
        ? _linePulse
        : null;
    final lineSummary = [
      for (final (index, value) in values.indexed)
        '${context.uiLabel(coinCastLineNames[index])} $value',
    ].join(context.uiLabel('；'));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.tossing
          ? context.uiLabel('正在投掷三枚铜钱')
          : result == null
          ? context.uiLabel('三枚铜钱，待投掷')
          : [
              for (final (index, face) in result.indexed)
                context
                    .uiLabel('第 {index} 枚铜钱，{face}')
                    .replaceFirst('{index}', '${index + 1}')
                    .replaceFirst(
                      '{face}',
                      context.uiLabel(face == 2 ? '字面' : '背面'),
                    ),
            ].join(context.uiLabel('；')),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.min(560.0, constraints.maxWidth);
          if (width <= 0 || constraints.maxHeight < 1)
            return const SizedBox.shrink();
          final headroom = math.min(
            widget.stageHeadroom,
            constraints.maxHeight * .18,
          );
          final heightLimit = math.min(
            widget.stageHeightLimit,
            constraints.maxHeight - headroom,
          );
          final layout = coinStageLayout(
            width,
            heightLimit: heightLimit,
            headroom: headroom,
          );
          final radius = BorderRadius.circular(18);
          return Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: radius,
                border: Border.all(color: colors.outlineVariant),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: SizedBox(
                  key: const ValueKey('coin-ritual-stage'),
                  width: width,
                  height: layout.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CoinInkFloor(
                        key: const ValueKey('coin-ritual-ink'),
                        flowing: widget.flowing,
                        ground: layout.ground,
                      ),
                      Positioned(
                        top: layout.baseHeight * 0.12 - _lineHeight / 2,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Semantics(
                            container: true,
                            label: context.uiLabel('六次投掷'),
                            value: lineSummary,
                            child: RepaintBoundary(
                              child: CustomPaint(
                                key: const ValueKey('coin-ritual-lines'),
                                size: Size(
                                  64,
                                  (coinCastLineNames.length - 1) *
                                          _lineSpacing +
                                      _lineHeight,
                                ),
                                painter: _HexagramLines(
                                  colors: colors,
                                  values: values,
                                  pulse: pulse,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      CoinFlightLayer(
                        layout: layout,
                        width: width,
                        progress: widget.progress,
                        style: widget.style,
                        previousStyle: widget.previousStyle,
                        moving: widget.moving,
                        faces: result,
                        previous: widget.previous,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HexagramLines extends CustomPainter {
  _HexagramLines({
    required this.colors,
    required this.values,
    required this.pulse,
  }) : super(repaint: pulse);

  final ColorScheme colors;
  final List<int> values;
  final Animation<double>? pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = pulse?.value;
    final glow = phase == null ? 0.5 : (1 - math.cos(phase * 6 * math.pi)) / 2;
    final recorded = Paint()
      ..color = colors.primary
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _lineHeight;
    final empty = Paint()
      ..color = Color.lerp(
        colors.outlineVariant,
        colors.primary,
        0.10 + 0.48 * glow,
      )!
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    final center = size.width / 2;
    for (var index = 0; index < coinCastLineNames.length; index++) {
      final y = _lineHeight / 2 + index * _lineSpacing;
      final line = coinCastLineNames.length - 1 - index;
      final left = Offset(_lineHeight / 2, y);
      final right = Offset(size.width - _lineHeight / 2, y);
      if (line >= values.length) {
        canvas.drawLine(left, right, empty);
      } else if (values[line].isEven) {
        canvas.drawLine(left, Offset(center - 5, y), recorded);
        canvas.drawLine(Offset(center + 5, y), right, recorded);
      } else {
        canvas.drawLine(left, right, recorded);
      }
    }
  }

  @override
  bool shouldRepaint(_HexagramLines old) =>
      colors != old.colors ||
      pulse != old.pulse ||
      !listEquals(values, old.values);
}
