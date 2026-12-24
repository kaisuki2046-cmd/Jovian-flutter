import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';

import 'coin_flight_layer.dart';
import 'coin_ink_floor.dart';
import 'coin_toss_motion.dart';

const coinCastLineNames = ['初爻', '二爻', '三爻', '四爻', '五爻', '上爻'];
// Equal gutters keep the strokes centered when a moving line has a mark.
const _lineCanvas = Size(140, 88);

bool isMovingCoinLine(int value) => value == 9 || value == 6;

class CoinCastScene extends StatefulWidget {
  const CoinCastScene({
    super.key,
    required this.progress,
    required this.writing,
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
    required this.onGroundLayout,
  });

  final Animation<double> progress;
  final Animation<double> writing;
  final CoinTossStyle style, previousStyle;
  final List<int>? faces;
  final List<int>? previous;
  final List<int> values;
  final bool moving;
  final bool tossing;
  final bool flowing;
  final double stageHeightLimit;
  final double stageHeadroom;
  final ValueChanged<CoinGround> onGroundLayout;

  @override
  State<CoinCastScene> createState() => _CoinCastSceneState();
}

class _CoinCastSceneState extends State<CoinCastScene>
    with SingleTickerProviderStateMixin {
  late final _linePulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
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
        [
          context.uiLabel(coinCastLineNames[index]),
          '$value',
          if (value == 9) context.uiLabel('老阳动爻'),
          if (value == 6) context.uiLabel('老阴动爻'),
        ].join(' '),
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
          widget.onGroundLayout(layout.ground);
          // Anchor the lines under the heading, independently of the tray.
          final height = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : layout.height;
          final lineTop = math.min(20.0, height * .036);
          final clearance =
              (height - layout.height) / 2 +
              headroom +
              layout.baseHeight * .26 -
              lineTop;
          final scale = math.min(
            1.0,
            math.min(width / 324, clearance / _lineCanvas.height),
          );
          return Stack(
            children: [
              Positioned(
                top: lineTop,
                left: 0,
                right: 0,
                child: Center(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    label: context.uiLabel('六次投掷'),
                    value: lineSummary,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        key: const ValueKey('coin-ritual-lines'),
                        size: _lineCanvas * scale,
                        painter: _HexagramLines(
                          colors: colors,
                          values: values,
                          pulse: pulse,
                          writing: widget.writing,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Center(
                child: ClipRect(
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
            ],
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
    required this.writing,
  }) : super(repaint: Listenable.merge([pulse, writing]));

  final ColorScheme colors;
  final List<int> values;
  final Animation<double>? pulse;
  final Animation<double> writing;

  @override
  void paint(Canvas canvas, Size size) {
    // Start visible and fade through the paper without darkening the ink.
    final phase = pulse?.value ?? 0.0;
    final opacity = (1 + math.cos(phase * 2 * math.pi)) / 2;
    final unit = size.width / _lineCanvas.width;
    final marker = Paint()..color = colors.primary;
    final recorded = Paint()
      ..color = colors.primary
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.5 * unit;
    final empty = Paint()
      ..color = const Color(0xFFBDBBB2).withValues(alpha: opacity)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.5 * unit;
    final center = size.width / 2;
    for (var index = 0; index < coinCastLineNames.length; index++) {
      final y = (6.5 + index * 15) * unit;
      final line = coinCastLineNames.length - 1 - index;
      final left = Offset(center - 45 * unit, y);
      final right = Offset(center + 45 * unit, y);
      if (line >= values.length) {
        canvas.drawLine(left, right, empty);
        continue;
      }
      final value = values[line];
      if (value.isEven) {
        canvas.drawLine(left, Offset(center - 8 * unit, y), recorded);
        canvas.drawLine(Offset(center + 8 * unit, y), right, recorded);
      } else {
        canvas.drawLine(left, right, recorded);
      }
      if (!isMovingCoinLine(value)) continue;
      final progress = line == values.length - 1 ? writing.value : 1.0;
      if (progress == 0) continue;
      canvas.save();
      canvas.translate(center + 61 * unit, y);
      // The pen angle and spread stay fixed for each row, even on redraw.
      canvas.scale(unit * const [1.03, .98, 1.05, .96, 1.0, .97][line], unit);
      canvas.rotate(const [-.06, .045, -.09, .02, -.04, .08][line]);
      if (value == 9) {
        _circle.write(canvas, marker, progress / .82);
      } else {
        _downstroke.write(canvas, marker, progress / .36);
        _crossStroke.write(canvas, marker, (progress - .46) / .37);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_HexagramLines old) =>
      colors != old.colors ||
      pulse != old.pulse ||
      writing != old.writing ||
      !listEquals(values, old.values);
}

// Pen paths in tenths of a pixel. The circle doubles back across its start;
// the two diagonals have separate pressure profiles and a pen lift between.
final _circle = _InkStroke(
  Path()
    ..moveTo(23, -31)
    ..cubicTo(1, -53, -39, -30, -46, 0)
    ..cubicTo(-52, 25, -27, 47, 1, 44)
    ..cubicTo(32, 41, 48, 29, 45, -3)
    ..cubicTo(43, -35, 19, -62, -18, -48),
  const [.43, .78, 1.25, 1.32, 1.08, .87, 1.12, .76, .08],
);
final _downstroke = _InkStroke(
  Path()
    ..moveTo(-44, -42)
    ..cubicTo(-29, -34, -2, 10, 48, 41),
  const [.8, 1.28, 1.13, .86, .2],
);
final _crossStroke = _InkStroke(
  Path()
    ..moveTo(39, -45)
    ..cubicTo(30, -24, -11, 23, -49, 44),
  const [.7, 1.32, 1.18, .81, .12],
);

class _InkStroke {
  _InkStroke(Path path, List<double> pressure) {
    final metric = path.computeMetrics().first;
    for (var i = 0; i <= _steps; i++) {
      final tip = metric.getTangentForOffset(metric.length * i / _steps)!;
      final p = (pressure.length - 1) * i / _steps;
      final radius = lerpDouble(
        pressure[p.floor()],
        pressure[p.ceil()],
        p - p.floor(),
      )!;
      final center = tip.position / 10;
      final normal = Offset(-tip.vector.dy, tip.vector.dx) * radius;
      _left.add(center + normal);
      _right.add(center - normal);
    }
  }

  static const _steps = 48;
  final _left = <Offset>[];
  final _right = <Offset>[];
  late final _dry = _outline(1);

  void write(Canvas canvas, Paint paint, double progress) {
    if (progress <= 0) return;
    final path = progress >= 1
        ? _dry
        : _outline(const Cubic(.32, .1, .48, .94).transform(progress));
    canvas.drawPath(path, paint);
  }

  Path _outline(double progress) {
    final end = _steps * progress;
    final i = end.floor();
    Offset tip(List<Offset> edge) =>
        Offset.lerp(edge[i], edge[end.ceil()], end - i)!;
    final a = tip(_left);
    final b = tip(_right);
    final path = Path()..addPolygon([..._left.take(i + 1), a], false);
    void roundTip(Offset from, Offset to) {
      final half = (to - from) / 2;
      final cap = (from + to) / 2 + Offset(-half.dy, half.dx);
      path.quadraticBezierTo(cap.dx, cap.dy, to.dx, to.dy);
    }

    roundTip(a, b);
    for (var k = i; k >= 0; k--) {
      path.lineTo(_right[k].dx, _right[k].dy);
    }
    roundTip(_right.first, _left.first);
    return path..close();
  }
}
