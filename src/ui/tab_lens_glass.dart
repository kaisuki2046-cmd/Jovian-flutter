import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// A lens may occupy its own box (dock) or move within a larger canvas (dial).
abstract class TabLensClipper extends CustomClipper<Path> {
  const TabLensClipper();

  @override
  Path getClip(Size size, {double inset = 0});

  Rect bounds(Size size) => Offset.zero & size;
}

/// The tray supplies the blur. The moving layer adds only light and shadow.
class TabLensGlass extends StatelessWidget {
  const TabLensGlass({
    super.key,
    required this.clipper,
    required this.tint,
    required this.dark,
    required this.lift,
    this.restingShadowOpacity = 0,
    this.paintKey,
    this.clipKey,
    this.faceKey,
  });

  final TabLensClipper clipper;
  final Color tint;
  final bool dark;
  final double lift;
  final double restingShadowOpacity;
  final Key? paintKey, clipKey, faceKey;

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: paintKey,
    painter: _GlassShadow(
      color: Colors.black.withValues(
        alpha: restingShadowOpacity * (1 - lift) + (dark ? .30 : .15) * lift,
      ),
      blur: 7,
      drop: 3,
      outline: clipper,
    ),
    foregroundPainter: _SelectionRim(clipper, dark: dark, lift: lift),
    child: ClipPath(
      key: clipKey,
      clipper: clipper,
      child: ColoredBox(
        key: faceKey,
        color: tint.withValues(alpha: tint.a * (1 - lift)),
      ),
    ),
  );
}

class _SelectionRim extends CustomPainter {
  const _SelectionRim(this.outline, {required this.dark, required this.lift});

  final TabLensClipper outline;
  final bool dark;
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    // Keep one backdrop sample and paint the lifted glass edge over it.
    final rim = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: (dark ? .20 : .62) + lift * .34),
        Colors.white.withValues(alpha: dark ? .08 : .24),
        Colors.black.withValues(alpha: (dark ? .10 : .085) + lift * .22),
      ],
      stops: const [0, .52, 1],
    );
    if (lift > 0) {
      canvas.drawPath(
        outline.getClip(size, inset: 1.8),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1)
          ..color = Colors.white.withValues(alpha: (dark ? .12 : .48) * lift),
      );
    }
    canvas.drawPath(
      outline.getClip(size, inset: 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15 + lift * .65
        ..shader = rim.createShader(outline.bounds(size)),
    );
  }

  @override
  bool shouldRepaint(_SelectionRim oldDelegate) =>
      outline != oldDelegate.outline ||
      dark != oldDelegate.dark ||
      lift != oldDelegate.lift;
}

class _GlassShadow extends CustomPainter {
  const _GlassShadow({
    required this.color,
    required this.blur,
    required this.drop,
    required this.outline,
  });

  final Color color;
  final double blur;
  final double drop;
  final TabLensClipper outline;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    final bounds = Offset.zero & size;
    final glass = outline.getClip(size);
    final exterior = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(bounds.inflate(2 * blur + drop))
      ..addPath(glass, Offset.zero);
    // Keep the shadow outside the glass lens itself.
    canvas.save();
    canvas.clipPath(exterior);
    canvas.drawPath(
      glass.shift(Offset(0, drop)),
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          ui.Shadow.convertRadiusToSigma(blur),
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassShadow oldDelegate) =>
      color != oldDelegate.color ||
      blur != oldDelegate.blur ||
      drop != oldDelegate.drop ||
      outline != oldDelegate.outline;
}
