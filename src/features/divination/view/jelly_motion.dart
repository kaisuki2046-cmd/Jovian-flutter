part of 'jelly_assistant.dart';

const _turn = math.pi * 2;

/// Displacement in normalized coordinates of the original 640×640 portrait.
class _JellyPose {
  const _JellyPose(this.zone, this.contact, this.t);

  final JellyTouchZone zone;
  final Offset contact;
  final double t;

  double get flight => zone == JellyTouchZone.feet ? _pulse(t, .13, .73) : 0;

  Offset deform(Offset p) {
    if (t == 1) return Offset.zero;
    final spring = math.sin(t * _turn * 2.65) * math.pow(1 - t, 3);
    switch (zone) {
      case JellyTouchZone.leftCheek:
      case JellyTouchZone.rightCheek:
        final inward = zone == JellyTouchZone.leftCheek ? 1 : -1;
        final pad = _softSpot(p - contact, .16, .132);
        final body = _softSpot(p - const Offset(.5, .59), .42, .32);
        return Offset(
          inward * spring * (.086 * pad + .012 * body) -
              (p.dx - .5) * spring * .054,
          spring * ((p.dy - contact.dy) * .26 * pad - .009 * body),
        );
      case JellyTouchZone.forehead:
        final pad = _softSpot(p - contact, .22, .13);
        final distance = (p - contact).distance;
        final edge = (distance - .54 * t) / .085;
        final ripple =
            math.sin(edge * 1.8) * math.exp(-edge * edge) * _pulse(t, .11, .8);
        return Offset(
          (p.dx - contact.dx) * (spring * .13 * pad + ripple * .044),
          spring * .085 * pad + ripple * .017,
        );
      case JellyTouchZone.feet:
        final load = _pulse(t, 0, .25);
        final landing = _pulse(t, .69, .95);
        final pressure = load * .185 + landing * .118;
        final toeWave =
            math.sin((p.dx - contact.dx) * 18 - t * 19) *
            _softSpot(p - const Offset(.5, .85), .30, .092) *
            flight;
        return Offset(
          (p.dx - .5) * (pressure * .75 - flight * .07) +
              (p.dy - .6) * (contact.dx - .5) * flight * .19,
          -flight * .113 +
              (p.dy - .84) * (flight * .09 - pressure) +
              toeWave * .022,
        );
    }
  }
}

class _JellyFrame {
  const _JellyFrame({
    required this.pose,
    required this.previous,
    required this.idle,
    required this.feedback,
    required this.reduced,
    required this.blink,
    required this.effect,
  });

  final _JellyPose pose;
  final _JellyPose? previous;
  final double idle;
  final double feedback;
  final bool reduced;
  final double blink;
  final double effect;

  bool get isDeforming => !reduced && feedback < 1;
  double get breath => reduced ? 0 : -.006 + math.sin(idle * _turn * 3) * .006;
  double get easeOffPrevious =>
      math.pow((1 - feedback * 7).clamp(0.0, 1.0), 2).toDouble();

  Offset project(Offset p) =>
      p +
      Offset(0, breath) +
      pose.deform(p) +
      (previous?.deform(p) ?? Offset.zero) * easeOffPrevious;

  // Keep taps attached to the moving artwork during a bounce or a fast double tap.
  Offset inverse(Offset p) {
    var estimate = p;
    for (var i = 0; i < 7; i++) {
      estimate += p - project(estimate);
    }
    return estimate;
  }
}

double _softSpot(Offset p, double rx, double ry) =>
    math.exp(-math.pow(p.dx / rx, 2) - math.pow(p.dy / ry, 2));

double _pulse(double t, double from, double to) =>
    math.sin(math.pi * ((t - from) / (to - from)).clamp(0.0, 1.0));
