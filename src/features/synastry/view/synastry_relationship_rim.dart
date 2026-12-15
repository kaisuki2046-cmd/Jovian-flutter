import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/liquid_glass.dart';

import 'synastry_circuit.dart';
import 'synastry_connection_paint.dart';

/// Travel from the selected disc to the compass edge, in dial radii.
const synastryPullDistance = synastryOrbit - SynastryCompass.diameterRatio / 2;

/// The thin rim and the selection fill travel together while dragging.
class SynastryRelationshipRim extends CustomClipper<Path> {
  const SynastryRelationshipRim(this.angle, {this.progress = 0});

  final double angle;
  final double progress;

  Rect bounds(Size size) {
    final radius = size.shortestSide / 2;
    final reach = radius * (synastryOrbit - synastryPullDistance * progress);
    final center =
        size.center(Offset.zero) + Offset.fromDirection(angle, reach);
    return Rect.fromCircle(center: center, radius: radius * synastrySatellite);
  }

  @override
  Path getClip(Size size) => Path()..addOval(bounds(size));

  @override
  bool shouldReclip(SynastryRelationshipRim old) =>
      angle != old.angle || progress != old.progress;
}

class SynastrySelection extends StatelessWidget {
  const SynastrySelection({
    super.key,
    required this.angle,
    required this.ink,
    required this.glow,
    required this.dark,
    required this.dragging,
    this.progress = 0,
  });

  final double angle;
  final Color ink;
  final Color glow;
  final bool dark;
  final bool dragging;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final rim = SynastryRelationshipRim(angle, progress: progress);
    final accent = Color.lerp(
      ink,
      dark ? const Color(0xffa7afb4) : const Color(0xffacb4b8),
      .48,
    )!;
    return GlassMotion(
      position: (angle, progress),
      builder: (context, lift) => CustomPaint(
        foregroundPainter: _SelectionEdge(
          rim,
          accent,
          ink,
          dark,
          lift,
          progress,
        ),
        child: ClipPath(
          key: const ValueKey('synastry-relationship-thumb-clip'),
          clipper: rim,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (lift > 0)
                LayoutBuilder(
                  builder: (context, bounds) => Stack(
                    children: [
                      Positioned.fromRect(
                        rect: rim.bounds(bounds.biggest),
                        child: LiquidRefraction(amount: lift),
                      ),
                    ],
                  ),
                ),
              ColoredBox(
                color:
                    (dark ? const Color(0xff25292c) : const Color(0xfffcfdfd))
                        .withValues(alpha: 1 - (dark ? .60 : .67) * lift),
                child: ColoredBox(
                  key: const ValueKey('synastry-relationship-thumb-face'),
                  color: glow.withValues(alpha: .25 - .08 * lift),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionEdge extends CustomPainter {
  const _SelectionEdge(
    this.rim,
    this.accent,
    this.ink,
    this.dark,
    this.lift,
    this.pull,
  );

  final SynastryRelationshipRim rim;
  final double pull;
  final Color accent;
  final Color ink;
  final bool dark;
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = rim.bounds(size);
    if (lift < 1) {
      canvas.drawOval(
        bounds.deflate(1.1),
        synastryConnectionStroke(
          accent.withValues(alpha: accent.a * (1 - lift)),
          2,
        ),
      );
      canvas.drawOval(
        bounds.deflate(3.5),
        synastryConnectionStroke(
          Colors.white.withValues(alpha: (dark ? .35 : .86) * (1 - lift)),
          1,
        ),
      );
    }
    if (lift > 0) {
      if (lift < 1)
        canvas.saveLayer(
          bounds.inflate(30),
          Paint()..color = Colors.white.withValues(alpha: lift),
        );
      paintLiquidGlass(
        canvas,
        bounds,
        rim.getClip(size),
        dark: dark,
        tint: accent,
        lift: lift,
        tilt: math.cos(rim.angle),
      );
      if (lift < 1) canvas.restore();
    }
    if (pull > 0) {
      canvas.drawArc(
        bounds.deflate(1.1),
        -math.pi / 2,
        2 * math.pi * pull,
        false,
        synastryConnectionStroke(ink, 2.5),
      );
    }
  }

  @override
  bool shouldRepaint(_SelectionEdge old) =>
      rim.shouldReclip(old.rim) ||
      pull != old.pull ||
      accent != old.accent ||
      ink != old.ink ||
      dark != old.dark ||
      lift != old.lift;
}
