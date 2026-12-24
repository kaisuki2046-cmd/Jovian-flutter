import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'glass_glyph.dart';
import 'glyph_style.dart';

enum TabGlyphShape {
  chart,
  match,
  oracle,
  liuyao,
  meihua,
  message,
  profile,
  family,
  friendship,
  romance,
  collaboration,
  overview,
  wealth,
  study,
  collection,
}

class TabGlyph extends StatelessWidget {
  const TabGlyph(
    this.shape, {
    super.key,
    this.selected = false,
    this.flat = false,
    this.color,
    this.selectedColor,
    this.size = 24,
  });

  final TabGlyphShape shape;
  final bool selected;
  final bool flat;
  final Color? color;
  final Color? selectedColor;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: artwork(Theme.of(context).brightness),
  );

  CustomPainter artwork(Brightness brightness, {bool? filled}) {
    final active = filled ?? selected;
    return _TabArtwork(
      shape,
      active,
      brightness,
      active ? selectedColor : color,
      flat,
    );
  }
}

typedef _Layers = GlassGlyphLayers;

Path _oval(double x, double y, double rx, double ry) => Path()
  ..addOval(
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
  );

Path _box(double x, double y, double w, double h, double r) => Path()
  ..addRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
  );

final _satellite = jovianGlyphSpark(18.9, 4.02, 2.89);
final _orbit = Path()
  ..moveTo(4.4, 11.9)
  ..cubicTo(-2.7, 18.3, 1.1, 20.3, 13.7, 15.25)
  ..cubicTo(22.8, 11.6, 26.9, 5.1, 19.15, 6.9)
  ..lineTo(19.92, 8.46)
  ..cubicTo(23.25, 7.94, 20.7, 10.5, 13, 13.56)
  ..cubicTo(4.8, 16.75, 1.05, 17.1, 4.9, 13.75)
  ..close();

_Layers _planet() {
  final planet = _oval(11.9, 11.8, 8.45, 8.45);
  return _Layers(
    planet,
    _oval(12.45, 13.05, 8.18, 7.96),
    jovianGlyphSpark(10.1, 9.55, 3.36),
  );
}

_Layers _match() {
  final moon = Path.combine(
    PathOperation.difference,
    _oval(11, 11.6, 9.65, 9.65),
    _oval(16.12, 8.15, 7.88, 7.88),
  );
  final heart = Path()
    ..moveTo(15.05, 8.3)
    ..cubicTo(18.7, 3.94, 24.6, 7.48, 22.47, 12.94)
    ..cubicTo(21.62, 15.23, 17.65, 18.37, 15.88, 19.55)
    ..quadraticBezierTo(15.04, 20.12, 14.2, 19.55)
    ..cubicTo(12.46, 18.37, 8.52, 15.23, 7.62, 12.94)
    ..cubicTo(5.5, 7.48, 11.37, 3.94, 15.05, 8.3)
    ..close();
  return _Layers(moon, heart, jovianGlyphSpark(11.93, 11.93, 2.78));
}

_Layers _cards() {
  final tilt = Matrix4.identity()
    ..translateByDouble(11.8, 11.8, 0, 1)
    ..rotateZ(-.19)
    ..translateByDouble(-11.8, -11.8, 0, 1);
  return _Layers(
    _box(3.8, 2.1, 13.35, 17.95, 2.7).transform(tilt.storage),
    _box(7.4, 4.14, 13.6, 18, 2.86),
    jovianGlyphSpark(14.2, 13.12, 4.77)
      ..addOval(
        Rect.fromCircle(center: const Offset(10.25, 7.16), radius: 0.83),
      )
      ..addOval(
        Rect.fromCircle(center: const Offset(18.1, 19.1), radius: 0.83),
      ),
  );
}

// Alternate continuous and broken lines. Keep the gaps legible at 24 dp.
Path _hexagramRows(double thickness) {
  final rows = Path();
  for (var i = 0; i < 6; i++) {
    final y = 3.1 + i * 3.46 - thickness / 2;
    void bar(double x, double width) {
      rows.addPath(_box(x, y, width, thickness, thickness / 2), Offset.zero);
    }

    if (i.isEven) {
      bar(2.5, 18.5);
    } else {
      bar(2.5, 7.65);
      bar(13.35, 7.65);
    }
  }
  return rows;
}

_Layers _liuyao() {
  final lines = _hexagramRows(2.24);
  return _Layers(
    lines,
    lines.shift(const Offset(.46, .51)),
    _box(3.4, 2.85, 5, .51, .25)
      ..addPath(_box(3.4, 16.69, 3.1, .51, .25), Offset.zero),
  );
}

_Layers _plumBlossom() {
  final bloom = Path()..moveTo(8.85, 7.65);
  for (var petal = 0; petal < 5; petal++) {
    final rotation = Matrix4.identity()
      ..translateByDouble(12, 12, 0, 1)
      ..rotateZ(petal * 2 * math.pi / 5)
      ..translateByDouble(-12, -12, 0, 1);
    final arc = Path()
      ..moveTo(8.85, 7.65)
      ..cubicTo(6.64, .06, 17.36, .06, 15.15, 7.65);
    bloom.extendWithPath(arc, Offset.zero, matrix4: rotation.storage);
  }
  bloom.close();
  return _Layers(
    bloom.shift(const Offset(-.84, -1.05)),
    bloom,
    _oval(12, 12, 1.82, 1.82)
      ..addPath(_oval(12, 8.4, .67, .67), Offset.zero)
      ..addPath(_oval(15.42, 10.89, .67, .67), Offset.zero)
      ..addPath(_oval(14.12, 14.91, .67, .67), Offset.zero)
      ..addPath(_oval(9.88, 14.91, .67, .67), Offset.zero)
      ..addPath(_oval(8.58, 10.89, .67, .67), Offset.zero),
  );
}

_Layers _chat() {
  final back = Path()
    ..moveTo(19, 15.6)
    ..quadraticBezierTo(19.1, 17, 20.68, 19.32)
    ..quadraticBezierTo(18.52, 18.9, 15.5, 16.79)
    ..cubicTo(1.14, 18.63, 1.55, 2.8, 13.9, 2.8)
    ..cubicTo(23.7, 2.8, 26.12, 11.57, 19, 15.6)
    ..close();
  final front = Path()
    ..moveTo(4.57, 18.11)
    ..cubicTo(-2.14, 13.97, 1.18, 5.73, 9.86, 5.73)
    ..cubicTo(21.48, 5.73, 22.5, 20.38, 8.37, 19.06)
    ..quadraticBezierTo(5.54, 20.95, 3, 21.53)
    ..quadraticBezierTo(4.52, 19.39, 4.57, 18.11)
    ..close();
  final dots = Path();
  for (final x in [6.12, 9.93, 13.74]) {
    dots.addOval(Rect.fromCircle(center: Offset(x, 12.5), radius: 1.18));
  }
  return _Layers(back, front, dots);
}

final _band = Path.combine(
  PathOperation.difference,
  _oval(12, 11.1, 10, 9.8),
  _oval(12, 11.7, 8.3, 8.5),
);
final _arc = Path.combine(
  PathOperation.intersect,
  _band,
  Path()..addRect(const Rect.fromLTWH(0, 0, 24, 12)),
);

_Layers _assistant() {
  final head = Path()
    ..moveTo(3.75, 14.2)
    ..cubicTo(3.48, 2.15, 20.52, 2.15, 20.25, 14.2)
    ..lineTo(20.25, 18.45)
    ..cubicTo(20.25, 21.26, 17.48, 22.02, 16.12, 19.89)
    ..quadraticBezierTo(14.16, 22.98, 12, 19.89)
    ..quadraticBezierTo(9.84, 22.98, 7.88, 19.89)
    ..cubicTo(6.52, 22.02, 3.75, 21.26, 3.75, 18.45)
    ..close();
  return _Layers(
    _oval(12, 11.8, 7.31, 7.16),
    head,
    _box(5.54, 9.04, 12.92, 7.72, 3.86),
  );
}

// The four relationship symbols use the same solid back, frosted front,
// diffused overlap and small pearl mark as the navigation artwork.
Path _person(double x, double y, double scale) {
  final body = _oval(x, y, 3.5 * scale, 3.5 * scale);
  body.addPath(
    Path()
      ..moveTo(x - 6.05 * scale, y + 11.2 * scale)
      ..cubicTo(
        x - 6.05 * scale,
        y + 4.5 * scale,
        x - 3.1 * scale,
        y + 3.8 * scale,
        x,
        y + 3.8 * scale,
      )
      ..cubicTo(
        x + 3.1 * scale,
        y + 3.8 * scale,
        x + 6.05 * scale,
        y + 4.5 * scale,
        x + 6.05 * scale,
        y + 11.2 * scale,
      )
      ..quadraticBezierTo(
        x + 6.05 * scale,
        y + 12.3 * scale,
        x + 4.7 * scale,
        y + 12.3 * scale,
      )
      ..lineTo(x - 4.7 * scale, y + 12.3 * scale)
      ..quadraticBezierTo(
        x - 6.05 * scale,
        y + 12.3 * scale,
        x - 6.05 * scale,
        y + 11.2 * scale,
      )
      ..close(),
    Offset.zero,
  );
  return body;
}

_Layers _family() => _Layers(
  _person(7.1, 6.9, .89),
  _person(15.7, 6.8, 1.04),
  jovianGlyphSpark(16.4, 15.2, 1.8),
);

Path _link(double x, double y) {
  final loop = Path.combine(
    PathOperation.difference,
    _box(-4.6, -7.2, 9.2, 14.4, 4.6),
    _box(-2.15, -4.75, 4.3, 9.5, 2.15),
  );
  return loop.transform(
    (Matrix4.identity()
          ..translateByDouble(x, y, 0, 1)
          ..rotateZ(.72))
        .storage,
  );
}

_Layers _friendship() =>
    _Layers(_link(8, 15.8), _link(16, 8.4), _oval(15.6, 3.9, 1.52, .84));

Path _heart(double x, double y, double scale, double rotation) {
  final silhouette = Path()
    ..moveTo(0, -4.2)
    ..cubicTo(5.1, -10.3, 12.1, -5.2, 8.8, 1.1)
    ..cubicTo(7.3, 4.4, 3.1, 7.5, 0, 9.5)
    ..cubicTo(-3.1, 7.5, -7.3, 4.4, -8.8, 1.1)
    ..cubicTo(-12.1, -5.2, -5.1, -10.3, 0, -4.2)
    ..close();
  return silhouette.transform(
    (Matrix4.identity()
          ..translateByDouble(x, y, 0, 1)
          ..rotateZ(rotation)
          ..scaleByDouble(scale, scale, 1, 1))
        .storage,
  );
}

_Layers _romance() => _Layers(
  _heart(8.1, 8.9, .68, -.26),
  _heart(13.6, 12.5, .94, .12),
  jovianGlyphSpark(15.6, 8.3, 2.2),
);

_Layers _collaboration() {
  final handle = Path.combine(
    PathOperation.difference,
    _box(7.2, 2.3, 9.6, 7.4, 2.4),
    _box(9.5, 4.5, 5, 4.8, .85),
  );
  final body = Path.combine(
    PathOperation.union,
    handle,
    _box(2, 7.3, 20, 14.1, 3.4),
  );
  final lid = Path()
    ..moveTo(2.6, 8.2)
    ..quadraticBezierTo(2.6, 6.9, 5.3, 6.9)
    ..lineTo(18.7, 6.9)
    ..quadraticBezierTo(21.4, 6.9, 21.4, 9)
    ..lineTo(21.4, 14.1)
    ..quadraticBezierTo(12, 17.1, 2.6, 14.1)
    ..close();
  return _Layers(body, lid, _box(10.35, 12.6, 3.3, 2.7, .85));
}

_Layers _collection() => _Layers(
  _box(2.25, 13.5, 8.25, 8.25, 2.55)
    ..addPath(_box(13.5, 2.25, 8.25, 8.25, 2.55), Offset.zero),
  _box(2.25, 2.25, 8.25, 8.25, 2.55)
    ..addPath(_box(13.5, 13.5, 8.25, 8.25, 2.55), Offset.zero),
  jovianGlyphSpark(17.625, 6.375, 3.35),
);

_Layers _overview() => _Layers(
  jovianGlyphSpark(16.8, 7.4, 6.25),
  jovianGlyphSpark(9.8, 13.1, 9.1)
    ..addPath(jovianGlyphSpark(19.6, 18.7, 2.7), Offset.zero),
  jovianGlyphSpark(9.8, 13.1, 3.15),
);

_Layers _wealth() => _Layers(
  _oval(9.2, 9.5, 8, 8),
  _oval(13.55, 13.45, 8.95, 8.95),
  Path()
    ..moveTo(9.1, 8.5)
    ..lineTo(11.55, 8.5)
    ..lineTo(13.55, 11.45)
    ..lineTo(15.55, 8.5)
    ..lineTo(18, 8.5)
    ..lineTo(15.1, 12.4)
    ..lineTo(17.3, 12.4)
    ..lineTo(17.3, 14)
    ..lineTo(14.55, 14)
    ..lineTo(14.55, 15)
    ..lineTo(17.3, 15)
    ..lineTo(17.3, 16.6)
    ..lineTo(14.55, 16.6)
    ..lineTo(14.55, 18.6)
    ..lineTo(12.55, 18.6)
    ..lineTo(12.55, 16.6)
    ..lineTo(9.8, 16.6)
    ..lineTo(9.8, 15)
    ..lineTo(12.55, 15)
    ..lineTo(12.55, 14)
    ..lineTo(9.8, 14)
    ..lineTo(9.8, 12.4)
    ..lineTo(12, 12.4)
    ..close(),
);

_Layers _study() => _Layers(
  Path()
    ..moveTo(1.6, 5.25)
    ..quadraticBezierTo(6.9, 2.6, 12, 6)
    ..quadraticBezierTo(16.5, 2, 20.45, 2.8)
    ..lineTo(20.45, 17.25)
    ..lineTo(12, 20.7)
    ..quadraticBezierTo(7.3, 17.7, 1.6, 19.4)
    ..close(),
  Path()
    ..moveTo(12, 6)
    ..quadraticBezierTo(17, 3.85, 22.4, 5.4)
    ..lineTo(22.4, 19.4)
    ..quadraticBezierTo(17, 17.65, 12, 20.7)
    ..quadraticBezierTo(8.4, 17.6, 5.1, 17.3)
    ..lineTo(5.1, 2.8)
    ..quadraticBezierTo(8.8, 3, 12, 6)
    ..close(),
  _box(11.2, 7.3, 1.6, 11.7, .8)
    ..addPath(_box(14.65, 9.3, 5.4, 1.55, .75), Offset.zero)
    ..addPath(_box(14.65, 12.6, 4.1, 1.55, .75), Offset.zero),
);

// The lens repaints several times per frame. Reuse the same silhouettes for
// both states so the fill meets the resting icon exactly during a drag.
final _forms = <TabGlyphShape, _Layers>{
  TabGlyphShape.chart: _planet(),
  TabGlyphShape.match: _match(),
  TabGlyphShape.oracle: _cards(),
  TabGlyphShape.liuyao: _liuyao(),
  TabGlyphShape.meihua: _plumBlossom(),
  TabGlyphShape.message: _chat(),
  TabGlyphShape.profile: _assistant(),
  TabGlyphShape.family: _family(),
  TabGlyphShape.friendship: _friendship(),
  TabGlyphShape.romance: _romance(),
  TabGlyphShape.collaboration: _collaboration(),
  TabGlyphShape.collection: _collection(),
  TabGlyphShape.overview: _overview(),
  TabGlyphShape.wealth: _wealth(),
  TabGlyphShape.study: _study(),
};

// Keep the resting contours aligned with the moving selection.
final _planetDisc = _oval(11.9, 12.12, 8.38, 8.38);
final _orbitAcrossPlanet = Path.combine(
  PathOperation.intersect,
  _planetDisc,
  _orbit,
);
final _orbitLine = Path()
  ..moveTo(3.6, 12.8)
  ..cubicTo(-2.8, 19.6, 4.6, 18.15, 13.35, 14.38)
  ..cubicTo(21.7, 10.9, 25.85, 6.15, 19.4, 7.66);

final _headphones = Path()
  ..moveTo(2.9, 10.6)
  ..cubicTo(3.55, -.65, 20.45, -.65, 21.1, 10.6)
  ..addPath(_box(1.23, 10.2, 3.32, 6.54, 1.66), Offset.zero)
  ..addPath(_box(19.45, 10.2, 3.32, 6.54, 1.66), Offset.zero);

final _dockLines = <TabGlyphShape, Path>{
  TabGlyphShape.liuyao: _hexagramRows(1.7),
  TabGlyphShape.meihua: _forms[TabGlyphShape.meihua]!.front,
  TabGlyphShape.chart: Path.from(_planetDisc)..addPath(_orbitLine, Offset.zero),
  for (final shape in [
    TabGlyphShape.match,
    TabGlyphShape.oracle,
    TabGlyphShape.message,
    TabGlyphShape.family,
    TabGlyphShape.friendship,
    TabGlyphShape.romance,
    TabGlyphShape.collaboration,
    TabGlyphShape.collection,
    TabGlyphShape.overview,
    TabGlyphShape.wealth,
    TabGlyphShape.study,
  ])
    shape: Path()
      ..addPath(_forms[shape]!.exposed, Offset.zero)
      ..addPath(_forms[shape]!.front, Offset.zero),
  TabGlyphShape.profile: Path()
    ..addPath(_forms[TabGlyphShape.profile]!.front, Offset.zero)
    ..addPath(_headphones, Offset.zero),
};

void _paintOutline(Canvas canvas, TabGlyphShape shape, Path lines, Color ink) {
  if (shape == TabGlyphShape.liuyao) {
    canvas.drawPath(lines, Paint()..color = ink);
    return;
  }
  canvas.drawPath(lines, jovianGlyphOutline(ink, width: 1.55));
  final detail = jovianGlyphOutline(ink, width: 1.28);
  switch (shape) {
    case TabGlyphShape.chart:
      canvas.drawPath(_satellite, detail);
      canvas.drawPath(_forms[shape]!.mark, detail);
    case TabGlyphShape.match:
      canvas.drawPath(_forms[shape]!.mark, detail);
    case TabGlyphShape.oracle:
      canvas.drawPath(jovianGlyphSpark(14.2, 13.12, 4.4), detail);
    case TabGlyphShape.message:
      for (final x in [6.12, 9.93, 13.74]) {
        canvas.drawLine(
          Offset(x, 12.4),
          Offset(x, 12.6),
          jovianGlyphOutline(ink, width: 1.85),
        );
      }
    case TabGlyphShape.profile:
      for (final x in [9.42, 14.58]) {
        canvas.drawLine(
          Offset(x, 12.1),
          Offset(x, 13.45),
          jovianGlyphOutline(ink, width: 1.7),
        );
      }
    case TabGlyphShape.meihua:
    case TabGlyphShape.wealth:
    case TabGlyphShape.study:
    case TabGlyphShape.collaboration:
    case TabGlyphShape.collection:
      canvas.drawPath(_forms[shape]!.mark, Paint()..color = ink);
    case TabGlyphShape.liuyao:
    case TabGlyphShape.romance:
    case TabGlyphShape.family:
    case TabGlyphShape.friendship:
    case TabGlyphShape.overview:
      break;
  }
}

// Use the original outlines for both states, with solid inks on selection.
void _paintFlat(
  Canvas canvas,
  TabGlyphShape shape,
  Color foreground,
  Color background,
) {
  final layers = _forms[shape]!;
  final ink = Paint()..color = foreground;
  final secondary = Paint()..color = background;
  final detail = Paint()..color = JovianPastels.pearl;
  switch (shape) {
    case TabGlyphShape.chart:
      canvas.drawPath(_planetDisc, ink);
      canvas.drawPath(_orbit, ink);
      canvas.drawPath(_orbitAcrossPlanet, detail);
      canvas.drawPath(layers.mark, detail);
      canvas.drawPath(_satellite, ink);
    case TabGlyphShape.profile:
      canvas.drawPath(layers.front, ink);
      canvas.drawPath(_headphones, jovianGlyphOutline(background));
      for (final x in [9.42, 14.58]) {
        canvas.drawLine(
          Offset(x, 12.1),
          Offset(x, 13.45),
          jovianGlyphOutline(JovianPastels.pearl, width: 1.85),
        );
      }
    default:
      canvas.drawPath(layers.back, secondary);
      canvas.drawPath(layers.front, ink);
      if (shape != TabGlyphShape.romance) canvas.drawPath(layers.mark, detail);
  }
}

class _TabArtwork extends CustomPainter {
  const _TabArtwork(
    this.shape,
    this.active,
    this.brightness,
    this.color,
    this.flat,
  );
  final TabGlyphShape shape;
  final bool active;
  final bool flat;
  final Brightness brightness;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final dark = brightness == Brightness.dark;
    if (!active) {
      canvas.save();
      canvas.scale(size.width / 24, size.height / 24);
      _paintOutline(
        canvas,
        shape,
        _dockLines[shape]!,
        color ?? jovianGlyphColor(brightness),
      );
      canvas.restore();
      return;
    }
    final layers = _forms[shape]!;
    final (base, top, shade, tint) = switch (shape) {
      TabGlyphShape.chart => (
        JovianPastels.sky,
        const Color(0xff35e5ff),
        const Color(0xff1943ff),
        const Color(0xff007aff),
      ),
      TabGlyphShape.match => (
        JovianPastels.blush,
        const Color(0xffff7ab5),
        const Color(0xffff135a),
        const Color(0xffff267d),
      ),
      TabGlyphShape.oracle ||
      TabGlyphShape.overview ||
      TabGlyphShape.collection => (
        JovianPastels.violet,
        const Color(0xffc36dff),
        const Color(0xff5311ff),
        const Color(0xff872aff),
      ),
      TabGlyphShape.message => (
        JovianPastels.mint,
        const Color(0xff32ffd2),
        const Color(0xff00a08c),
        const Color(0xff00e4b0),
      ),
      TabGlyphShape.family || TabGlyphShape.liuyao => (
        const Color(0xffffb56e),
        const Color(0xffffbd55),
        const Color(0xffef600e),
        const Color(0xffff8826),
      ),
      TabGlyphShape.friendship || TabGlyphShape.study => (
        JovianPastels.teal,
        const Color(0xff42ebc5),
        const Color(0xff168b77),
        const Color(0xff3fcaab),
      ),
      TabGlyphShape.romance || TabGlyphShape.meihua => (
        JovianPastels.petal,
        const Color(0xffff93c4),
        const Color(0xffcf246c),
        const Color(0xffef65a1),
      ),
      TabGlyphShape.collaboration => (
        JovianPastels.blue,
        const Color(0xff6bc9fe),
        const Color(0xff315cc2),
        const Color(0xff5999ee),
      ),
      TabGlyphShape.profile => (
        JovianPastels.blue,
        const Color(0xff55f3ff),
        const Color(0xff0063f6),
        const Color(0xff00baff),
      ),
      TabGlyphShape.wealth => (
        const Color(0xffffbb52),
        const Color(0xffffe26b),
        const Color(0xffed6611),
        const Color(0xffffa20d),
      ),
    };
    const pearl = JovianPastels.pearl;
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    if (flat) {
      final accent = color;
      _paintFlat(
        canvas,
        shape,
        accent ?? Color.lerp(base, shade, .52)!,
        accent == null ? base : Color.lerp(accent, pearl, .38)!,
      );
      canvas.restore();
      return;
    }
    layers.paintSurface(
      canvas,
      dark: dark,
      base: base,
      top: top,
      shade: shade,
      glass: tint,
    );
    if (shape == TabGlyphShape.chart) {
      canvas.drawPath(
        _orbit,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(1, 12),
            const Offset(23, 12),
            [base, pearl, pearl, base],
            const [0, .27, .71, 1],
          ),
      );
      canvas.glassFill(_satellite, dark ? top : tint);
    }
    layers.paintMark(canvas, shade, pearl);
    if (shape == TabGlyphShape.profile) {
      canvas.glassWash(_arc, [top, shade]);
      for (final x in [1.03, 19.37]) {
        final pad = _box(x, 10, 3.6, 6.92, 1.8);
        canvas.glassFill(pad, const Color(0xffa0d9ed));
        canvas.glassWash(pad, [top.withValues(alpha: 0.52), shade]);
      }
      final eyes = _oval(9.42, 12.75, .91, 1.35)
        ..addPath(_oval(14.58, 12.75, .91, 1.35), Offset.zero);
      canvas.glassFill(eyes, const Color(0xff283750));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TabArtwork old) =>
      old.shape != shape ||
      old.flat != flat ||
      old.active != active ||
      old.brightness != brightness ||
      old.color != color;
}
