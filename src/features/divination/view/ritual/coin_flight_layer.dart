import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'coin_toss_motion.dart';

const _front = 'src/features/divination/assets/coins/qianlong-front.png';
const _back = 'src/features/divination/assets/coins/qianlong-back.png';
const _brass = Color(0xffb38b45);

class CoinFlightLayer extends StatelessWidget {
  const CoinFlightLayer({
    super.key,
    required this.layout,
    required this.width,
    required this.progress,
    required this.style,
    required this.previousStyle,
    required this.moving,
    required this.faces,
    required this.previous,
  });

  final CoinStageLayout layout;
  final double width;
  final Animation<double> progress;
  final CoinTossStyle style, previousStyle;
  final bool moving;
  final List<int>? faces, previous;

  @override
  Widget build(BuildContext context) {
    final frame = _FlightFrame(this);
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _TossDetails(frame)),
          Flow(
            clipBehavior: Clip.none,
            delegate: _CoinFlightPaint(frame),
            children: [
              for (var index = 0; index < 3; index++) ...[
                _CoinArt(
                  key: ValueKey('coin-ritual-coin-$index'),
                  asset: _front,
                  metal: true,
                ),
                const _CoinArt(asset: _front),
                const _CoinArt(asset: _back),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _FlightFrame {
  _FlightFrame(this.layer);

  final CoinFlightLayer layer;
  late final path = CoinTossPath(
    width: layer.width,
    layout: layer.layout,
    style: layer.style,
    previousStyle: layer.previousStyle,
  );
  late final _impactPoints = [
    for (final (index, time) in coinLandingTimes.indexed)
      layer.layout.ground.project(path.at(time, index, 2).contact),
  ];
  double? _paintedTime;
  late List<CoinPose> _poses;
  late List<Matrix4?> _projections;

  double get time => layer.moving ? layer.progress.value : 1;
  Listenable? get repaint => layer.moving ? layer.progress : null;

  Matrix4 projection(int index, CoinPose pose) {
    final matrix = _projections[index] ??=
        (Matrix4.translationValues(pose.x, pose.y, 0)..multiply(
          layer.layout.ground.coinTransform(pose, layer.layout.thickness),
        ));
    return matrix.clone();
  }

  List<CoinPose> get poses {
    final current = time;
    if (_paintedTime != current) {
      _paintedTime = current;
      _projections = List<Matrix4?>.filled(3, null);
      _poses = [
        for (var index = 0; index < 3; index++)
          path.at(
            current,
            index,
            layer.faces?[index] ?? 2,
            previous: layer.previous?[index] ?? 2,
          ),
      ];
    }
    return _poses;
  }
}

class _CoinFlightPaint extends FlowDelegate {
  _CoinFlightPaint(this.frame) : super(repaint: frame.repaint);

  final _FlightFrame frame;

  @override
  BoxConstraints getConstraintsForChild(
    int index,
    BoxConstraints constraints,
  ) => BoxConstraints.tightFor(
    width: frame.layer.layout.coinSize,
    height: frame.layer.layout.coinSize,
  );

  @override
  bool shouldRelayout(_CoinFlightPaint oldDelegate) =>
      oldDelegate.frame.layer.layout.coinSize != frame.layer.layout.coinSize;

  @override
  bool shouldRepaint(_CoinFlightPaint oldDelegate) =>
      oldDelegate.frame != frame;

  @override
  void paintChildren(FlowPaintingContext context) {
    final layout = frame.layer.layout;
    final half = layout.coinSize / 2;
    for (final (index, pose) in frame.poses.indexed) {
      final first = index * 3;
      final front = visibleCoinFace(pose) == 2;
      final sideDepth = (front ? 1 : -1) * layout.thickness / 2;
      final projection = frame.projection(index, pose);
      context.paintChild(
        first,
        transform: projection.clone()
          ..translateByDouble(-half, -half, -sideDepth, 1),
      );
      projection.translateByDouble(0, 0, sideDepth, 1);
      if (!front) projection.rotateY(math.pi);
      context.paintChild(
        first + (front ? 1 : 2),
        transform: projection..translateByDouble(-half, -half, 0, 1),
      );
    }
  }
}

class _CoinArt extends StatelessWidget {
  const _CoinArt({super.key, required this.asset, this.metal = false});

  final String asset;
  final bool metal;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    color: metal ? const Color(0xff99805b) : null,
    colorBlendMode: BlendMode.modulate,
    excludeFromSemantics: true,
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => const DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _brass,
        border: Border.fromBorderSide(
          BorderSide(color: Color(0xff665034), width: 2),
        ),
      ),
    ),
  );
}

class _TossDetails extends CustomPainter {
  _TossDetails(this.frame) : super(repaint: frame.repaint);

  final _FlightFrame frame;
  static const _rimSegments = 32;
  static final _rimCircle = List.generate(_rimSegments, (index) {
    final angle = index * 2 * math.pi / _rimSegments;
    return Offset(math.cos(angle), math.sin(angle));
  });

  @override
  void paint(Canvas canvas, Size size) {
    final layout = frame.layer.layout;
    final ground = layout.ground;
    canvas.save();
    canvas.transform(ground.transform.storage);
    for (final pose in frame.poses) {
      final shadow = Rect.fromCircle(
        center: pose.contact + Offset(0, layout.coinSize * .05),
        radius: layout.coinSize * pose.shadowScale * .58,
      );
      canvas.drawOval(
        shadow,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xff281e16).withValues(alpha: pose.shadowOpacity),
              const Color(0x00281e16),
            ],
          ).createShader(shadow),
      );
    }
    canvas.restore();

    if (!frame.layer.moving) return;
    _paintCoinRims(canvas);
    final brush = Paint();
    for (final (index, landing) in coinLandingTimes.indexed) {
      final age = ((frame.time - landing) / .145).clamp(0.0, 1.0);
      if (age == 0 || age == 1) continue;
      final contact = frame._impactPoints[index];
      final trail = math.sin(math.pi * age);
      for (final side in [-1.0, 1.0]) {
        canvas.drawCircle(
          contact +
              Offset(side * layout.coinSize * (.32 + .44 * age), -12 * trail),
          (1 - age) * 1.5,
          brush..color = _brass.withValues(alpha: trail * .51),
        );
      }
    }
  }

  void _paintCoinRims(Canvas canvas) {
    final layout = frame.layer.layout;
    final brush = Paint();
    for (final (index, pose) in frame.poses.indexed) {
      if (pose.edgeOpacity <= .01) continue;
      final projection = frame.projection(index, pose);
      final halfDepth = layout.thickness / 2;
      final near = projection.clone()..translateByDouble(0, 0, halfDepth, 1);
      final far = projection..translateByDouble(0, 0, -halfDepth, 1);
      final top = <Offset>[];
      final bottom = <Offset>[];
      for (final point in _rimCircle) {
        final rim = point * (layout.coinSize * .45);
        top.add(MatrixUtils.transformPoint(near, rim));
        bottom.add(MatrixUtils.transformPoint(far, rim));
      }
      final rim = Path();
      for (var i = 0; i < _rimSegments; i++) {
        final j = (i + 1) % _rimSegments;
        final tangent = top[j] - top[i];
        final depth = bottom[i] - top[i];
        if (tangent.dx * depth.dy > tangent.dy * depth.dx) {
          rim.addPolygon([top[i], top[j], bottom[j], bottom[i]], true);
        }
      }
      canvas.drawPath(
        rim,
        brush..color = _brass.withValues(alpha: pose.edgeOpacity),
      );
    }
  }

  @override
  bool shouldRepaint(_TossDetails oldDelegate) => oldDelegate.frame != frame;
}
