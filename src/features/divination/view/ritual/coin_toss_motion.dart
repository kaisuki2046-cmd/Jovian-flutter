import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show Matrix4, MatrixUtils, Offset;

const coinTossDuration = Duration(milliseconds: 950);
const coinLandingTimes = [0.70, 0.75, 0.80];

const _restingAngles = [-22.0, 24.0, -8.0];
const _restingScales = [0.94, 0.90, 1.08];
const _restingPoints = [
  Offset(-.31, -.155),
  Offset(.31, -.155),
  Offset(0, .27),
];
const _degrees = math.pi / 180;
const _gravityPerStageHeight = 11.25;
const _restitution = .18;
const _horizontalRetention = .62;
const _slideDuration = .055;

enum CoinTossStyle {
  classic([0, 0, 0], [.08, .105, .13], [1, -2, 2], 1),
  spread([-.11, .10, .04], [.09, .07, .15], [-1, 2, 1], -1.1),
  sweepLeft([-.11, -.10, -.09], [.105, .12, .095], [-2, -1, -2], -1),
  sweepRight([.10, .11, .08], [.10, .145, .12], [1, 2, 1], 1.1),
  gather([.022, -.025, -.05], [.125, .095, .17], [2, 1, -1], -.8),
  rise([-.053, .055, .006], [.055, .075, .085], [-2, 1, 2], .85);

  const CoinTossStyle(this.restOffset, this.release, this.turns, this.shake);

  final List<double> restOffset, release;
  final List<int> turns;
  final double shake;
}

final _longestFlights = [
  for (final (index, landing) in coinLandingTimes.indexed)
    landing -
        CoinTossStyle.values
            .map((style) => style.release[index])
            .reduce(math.min),
];

typedef CoinPose = ({
  double x,
  double y,
  Offset contact,
  double scale,
  double tilt,
  double flip,
  double spin,
  double edgeOpacity,
  double shadowScale,
  double shadowOpacity,
});

typedef CoinStageLayout = ({
  double height,
  double baseHeight,
  double coinSize,
  double thickness,
  CoinGround ground,
});

/// A single camera for the ink, coin faces and contact shadows.
class CoinGround {
  CoinGround(double width, double height, double baseHeight)
    : radius = width * .47,
      tilt = math.acos(
        math.min(maxFaceAspect, baseHeight * .33 / (width * .47)),
      ),
      _distance = width * 2.45,
      _center = Offset(width / 2, height - baseHeight * .415);

  final double radius, tilt, _distance;
  final Offset _center;

  static const maxFaceAspect = .62;

  late final Matrix4 transform =
      Matrix4.translationValues(_center.dx, _center.dy, 0)
        ..multiply(Matrix4.identity()..setEntry(3, 2, -1 / _distance))
        ..rotateX(tilt);

  Offset contact(int index) => _restingPoints[index] * radius;

  Offset project(Offset point) => MatrixUtils.transformPoint(transform, point);

  Matrix4 coinTransform(CoinPose pose, double thickness) {
    final point = pose.contact;
    final ground = project(point);
    return Matrix4.translationValues(-ground.dx, -ground.dy, 0)
      ..multiply(transform)
      ..translateByDouble(point.dx, point.dy, thickness / 2, 1)
      ..rotateX(pose.tilt - tilt)
      ..rotateY(pose.flip)
      ..rotateZ(pose.spin)
      ..scaleByDouble(pose.scale, pose.scale, 1, 1);
  }
}

CoinStageLayout coinStageLayout(
  double width, {
  double heightLimit = double.infinity,
  double headroom = 0,
}) {
  final baseHeight = math.min((width * 1.24).clamp(300.0, 420.0), heightLimit);
  final coinSize = math.min(math.min(76.0, width * 0.22), baseHeight * 0.24);
  return (
    height: baseHeight + headroom,
    baseHeight: baseHeight,
    coinSize: coinSize,
    thickness: (coinSize * 0.037).clamp(1.8, 2.8),
    ground: CoinGround(width, baseHeight + headroom, baseHeight),
  );
}

({double x, double y}) coinRestingPosition(
  double width,
  int index, {
  double heightLimit = double.infinity,
  double headroom = 0,
}) => _restingPosition(
  index,
  coinStageLayout(width, heightLimit: heightLimit, headroom: headroom),
);

({double x, double y}) _restingPosition(int index, CoinStageLayout layout) {
  final point = layout.ground.project(layout.ground.contact(index));
  return (x: point.dx, y: point.dy);
}

class CoinTossPath {
  CoinTossPath({
    required this.width,
    required this.layout,
    this.style = CoinTossStyle.classic,
    this.previousStyle = CoinTossStyle.classic,
  });

  final double width;
  final CoinStageLayout layout;
  final CoinTossStyle style;
  final CoinTossStyle previousStyle;

  // Use one acceleration for every throw on this stage, bounded by the
  // longest airborne interval so the coins fit even on a short screen.
  late final double _gravity = [
    (layout.baseHeight + (layout.height - layout.baseHeight) * 1.55) *
        _gravityPerStageHeight,
    for (final (index, airTime) in _longestFlights.indexed)
      8 *
          math.max(
            0,
            _restingPosition(index, layout).y - layout.coinSize * .68,
          ) /
          (airTime * airTime),
  ].reduce(math.min);

  CoinPose at(double progress, int index, int face, {int previous = 2}) {
    final p = progress.clamp(0.0, 1.0);
    final release = style.release[index];
    final landing = coinLandingTimes[index];
    final airTime = landing - release;
    final elapsed = (p - release).clamp(0.0, airTime);
    final flight = elapsed / airTime;
    final lift = _gravity * elapsed * (airTime - elapsed) / 2;
    final bounceTime = airTime * _restitution;
    final bounced = (p - landing).clamp(0.0, bounceTime);
    final rebound = _gravity * bounced * (bounceTime - bounced) / 2;
    final sliding = (p - landing - bounceTime).clamp(0.0, _slideDuration);
    // The coin carries its horizontal velocity through the air, loses some at
    // impact, and comes to rest under friction after the final contact.
    final travel =
        (elapsed +
            _horizontalRetention *
                (bounced + sliding * (1 - sliding / (2 * _slideDuration)))) /
        (airTime + _horizontalRetention * (bounceTime + _slideDuration / 2));
    final start = previousStyle.restOffset[index];
    final lateral = start + (style.restOffset[index] - start) * travel;
    final contact = layout.ground.contact(index) + Offset(width * lateral, 0);
    final ground = layout.ground.project(contact);

    final bouncePhase = bounced / bounceTime;
    final rocking = math.sin(2 * math.pi * bouncePhase) * (1 - bouncePhase);
    final initialFace = previous == 3 ? math.pi : 0.0;
    final finalFace = face == 3 ? math.pi : 0.0;
    final tilt = layout.ground.tilt + .15 * rocking;
    final flip =
        initialFace +
        (2 * math.pi * style.turns[index] + finalFace - initialFace) * flight +
        .10 * rocking;
    final normal = math.cos(tilt) * math.cos(flip);
    final elevation = (lift + rebound) / layout.height;
    return (
      x: ground.dx,
      y: ground.dy - lift - rebound,
      contact: contact,
      scale: _restingScales[index] * (1 + .09 * elevation),
      tilt: tilt,
      flip: flip,
      spin: _restingAngles[index] * _degrees,
      edgeOpacity: (1 - normal.abs() * 7).clamp(0.0, 1.0),
      shadowScale: _restingScales[index] * (1 + elevation * .65),
      shadowOpacity: .22 * (1 - elevation * .95),
    );
  }
}

/// Uses the authoritative recorded face to select the final orientation.
CoinPose coinTossPose(
  double progress,
  int index,
  int face,
  double width, {
  int previous = 2,
  double heightLimit = double.infinity,
  double headroom = 0,
}) {
  final layout = coinStageLayout(
    width,
    heightLimit: heightLimit,
    headroom: headroom,
  );
  return CoinTossPath(
    width: width,
    layout: layout,
  ).at(progress, index, face, previous: previous);
}

int visibleCoinFace(CoinPose pose) =>
    math.cos(pose.tilt) * math.cos(pose.flip) >= 0 ? 2 : 3;
