import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

// Material and overlapping shapes adapted from “glass ico” by Javier Arduz
// Lopez, https://www.figma.com/community/file/1098985620963867591/glass-ico
// CC BY 4.0 https://creativecommons.org/licenses/by/4.0/
// Original silhouettes are laid out on a 24-unit canvas. The navigation bar
// and the larger fortune artwork share the same frosted overlap and rim.
class GlassGlyphLayers {
  GlassGlyphLayers(this.back, this.front, this.mark);
  final Path back, front, mark;
  late final exposed = Path.combine(PathOperation.difference, back, front);
  late final behind = Path.combine(PathOperation.intersect, back, front);
  late final rim = Path.combine(
    PathOperation.difference,
    front,
    front.shift(const Offset(.57, .83)),
  );
  late final lowerEdge = Path.combine(
    PathOperation.difference,
    front,
    front.shift(const Offset(-.46, -.6)),
  );

  void paintSurface(
    Canvas canvas, {
    required bool dark,
    required Color base,
    required Color top,
    required Color shade,
    required Color glass,
    bool shadow = true,
  }) {
    if (shadow) {
      canvas.glassFill(
        Path()..addOval(const Rect.fromLTWH(5.3, 20.02, 14.6, 2.16)),
        glass.withValues(alpha: .43),
        blur: 1.4,
      );
    }
    canvas.glassFill(exposed, base);
    canvas.glassWash(exposed, [top, shade.withValues(alpha: 0.93)]);
    canvas.glassWash(behind, [top, shade, shade], blur: 1.12);
    final alpha = dark ? .62 : .47;
    canvas.glassFill(front, glass.withValues(alpha: alpha));
    canvas.glassWash(front, [
      Colors.white.withValues(alpha: 0.59),
      Color.lerp(glass, Colors.white, .38)!.withValues(alpha: .17),
      shade.withValues(alpha: .16),
    ]);
    canvas.glassFill(rim, Colors.white.withValues(alpha: dark ? 0.68 : 0.84));
    canvas.glassFill(lowerEdge, shade.withValues(alpha: 0.35));
  }

  void paintMark(Canvas canvas, Color shade, Color pearl) {
    canvas.glassFill(
      mark.shift(const Offset(0, .76)),
      shade.withValues(alpha: 0.72),
      blur: 0.65,
    );
    canvas.glassFill(mark, pearl);
  }
}

extension GlassGlyphBrush on Canvas {
  void glassFill(Path path, Color paint, {double blur = 0}) {
    final brush = Paint()..color = paint;
    if (blur > 0) brush.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    drawPath(path, brush);
  }

  void glassWash(Path path, List<Color> colors, {double blur = 0}) {
    final bounds = path.getBounds();
    final brush = Paint()
      ..shader = ui.Gradient.linear(
        bounds.topLeft,
        bounds.bottomRight,
        colors,
        switch (colors.length) {
          3 => const [0, .52, 1],
          _ => null,
        },
      );
    if (blur > 0) brush.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    drawPath(path, brush);
  }
}
