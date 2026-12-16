import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/tab_lens_glass.dart';
import '../../../ui/tab_lens.dart';

import 'synastry_circuit.dart';
import 'synastry_connection_paint.dart';

/// Travel from the selected disc to the compass edge, in dial radii.
const synastryPullDistance = synastryOrbit - SynastryCompass.diameterRatio / 2;

// The resting selection is 15% larger than each neutral glass plate.
const synastrySelectedSatellite = synastryRestingSatellite * 1.15;

/// Rotate the very same liquid lens used by the bottom dock onto the dial.
class SynastryRelationshipRim extends TabLensClipper {
  const SynastryRelationshipRim(
    this.angle, {
    this.progress = 0,
    this.press = 0,
    this.travel = 0,
  });

  final double angle, progress, press, travel;

  Offset center(Size size) {
    final radius = size.shortestSide / 2;
    return size.center(Offset.zero) +
        Offset.fromDirection(
          angle,
          radius * (synastryOrbit - synastryPullDistance * progress),
        );
  }

  @override
  Path getClip(Size size, {double inset = 0}) {
    final radius = size.shortestSide / 2;
    final c = center(size);
    final resting = radius * synastrySelectedSatellite * 2;
    if (press < .005 && travel.abs() < .005) {
      return Path()
        ..addOval(Rect.fromCircle(center: c, radius: resting / 2 - inset));
    }
    // The tangent is the movement axis. Limit radial lift so the lens
    // stays inside the same circular touch area at the top and bottom.
    final tray = Size(radius * 2, resting + 4);
    final outline = tabLensOutline(
      pose: TabLensPose(
        tray.width / 2,
        press: press,
        travel: progress > 0 ? travel.abs() : travel,
      ),
      tray: tray,
      resting: Size.square(resting),
    );
    final transform = Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..rotateZ(angle + (progress > 0 ? math.pi : math.pi / 2))
      ..translateByDouble(
        -outline.bounds.width / 2,
        -outline.bounds.height / 2,
        0,
        1,
      );
    return outline.path(inset: inset).transform(transform.storage);
  }

  @override
  Rect bounds(Size size) => getClip(size).getBounds();

  @override
  bool shouldReclip(SynastryRelationshipRim old) =>
      angle != old.angle ||
      progress != old.progress ||
      press != old.press ||
      travel != old.travel;
}

/// Exclude the moving glass footprint from the four static glass faces.
/// This avoids a second frosted rim or grey layer inside the selected disc.
class SynastryPlateExclusion extends CustomClipper<Path> {
  const SynastryPlateExclusion(this.rim);
  final SynastryRelationshipRim? rim;

  @override
  Path getClip(Size size) {
    final field = Path()..addRect(Offset.zero & size);
    return rim == null
        ? field
        : Path.combine(PathOperation.difference, field, rim!.getClip(size));
  }

  @override
  bool shouldReclip(SynastryPlateExclusion old) => rim == null
      ? old.rim != null
      : old.rim == null || rim!.shouldReclip(old.rim!);
}

class SynastrySelection extends StatelessWidget {
  const SynastrySelection({
    super.key,
    required this.rim,
    required this.moving,
    required this.dark,
  });

  final SynastryRelationshipRim rim;
  final bool moving;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: rim.progress > 0 ? _PullProgress(rim, dark) : null,
      child: TabLensGlass(
        clipKey: const ValueKey('synastry-relationship-thumb-clip'),
        faceKey: const ValueKey('synastry-relationship-thumb-face'),
        clipper: rim,
        tint: moving ? Colors.transparent : Colors.white,
        restingShadowOpacity: moving ? 0 : .11,
        dark: dark,
        lift: rim.press,
      ),
    );
  }
}

class _PullProgress extends CustomPainter {
  const _PullProgress(this.rim, this.dark);
  final SynastryRelationshipRim rim;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(
      Rect.fromCircle(
        center: rim.center(size),
        radius: rim.bounds(size).shortestSide / 2 - 1.1,
      ),
      -math.pi / 2,
      2 * math.pi * rim.progress,
      false,
      synastryConnectionStroke(dark ? Colors.white70 : Colors.black38, 2.5),
    );
  }

  @override
  bool shouldRepaint(_PullProgress old) =>
      rim.shouldReclip(old.rim) || dark != old.dark;
}
