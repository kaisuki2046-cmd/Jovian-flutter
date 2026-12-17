import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_glyph.dart';
import '../../../ui/glyph_style.dart';
import '../model/fortune_note_content.dart' show fortuneDayOrdinal;

enum FortuneMotif {
  sunrise,
  agenda,
  crescent,
  crown,
  plane,
  compass,
  mountains,
  location,
  loveLetter,
  hearts,
  wallet;

  static FortuneMotif outing(DateTime date) {
    const trips = [plane, compass, mountains, location];
    return trips[fortuneDayOrdinal(date) % trips.length];
  }

  static FortuneMotif romance(DateTime date) =>
      fortuneDayOrdinal(date).isEven ? loveLetter : hearts;
}

/// The topic slot stretches to the text width. Keep the artwork square.
class FortuneGlassGlyph extends StatelessWidget {
  const FortuneGlassGlyph(this.motif, {super.key, this.height = 64});

  final FortuneMotif motif;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Center(
      child: CustomPaint(
        size: Size.square(height),
        painter: FortuneGlyphPainter(motif, Theme.of(context).brightness),
      ),
    ),
  );
}

class FortuneGlyphPainter extends CustomPainter {
  const FortuneGlyphPainter(this.motif, this.brightness, {this.accent});

  final FortuneMotif motif;
  final Brightness brightness;
  final Color? accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final dark = brightness == Brightness.dark;
    final layers = _layers[motif]!;
    final (light, deep) = _tones(motif);
    final extent = size.shortestSide * (accent == null ? 1 : .83);
    canvas.save();
    canvas.translate((size.width - extent) / 2, (size.height - extent) / 2);
    canvas.scale(extent / 24);
    layers.paintSurface(
      canvas,
      dark: dark,
      base: light,
      top: light,
      shade: deep,
    );
    layers.paintMark(canvas, const Color(0xff65656c), Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(FortuneGlyphPainter old) =>
      motif != old.motif ||
      brightness != old.brightness ||
      accent != old.accent;
}

// Only the back silhouette supplies colour to the glass.
(Color, Color) _tones(FortuneMotif motif) => switch (motif) {
  FortuneMotif.sunrise => const (Color(0xffffdf53), Color(0xffff6d21)),
  FortuneMotif.agenda => const (Color(0xff69f5cb), Color(0xff00856e)),
  FortuneMotif.crescent => const (Color(0xff93d9ff), Color(0xff3831d3)),
  FortuneMotif.crown ||
  FortuneMotif.wallet => const (Color(0xffffda4b), Color(0xfffa6517)),
  FortuneMotif.plane ||
  FortuneMotif.compass ||
  FortuneMotif.location => const (Color(0xff65ebff), Color(0xff1849ed)),
  FortuneMotif.mountains => const (Color(0xffffe964), Color(0xffff8535)),
  FortuneMotif.loveLetter ||
  FortuneMotif.hearts => const (Color(0xffff98b3), Color(0xffe51e69)),
};

Path _circle(double x, double y, double r) =>
    Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
Path _tile(double x, double y, double w, double h, double r) => Path()
  ..addRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
  );
Path _join(Path a, Path b) => Path.combine(PathOperation.union, a, b);
Path _turn(Path path, double radians, double x, double y) => path.transform(
  (Matrix4.identity()
        ..translateByDouble(x, y, 0, 1)
        ..rotateZ(radians)
        ..translateByDouble(-x, -y, 0, 1))
      .storage,
);

Path _heart(double x, double y, double r) => Path()
  ..moveTo(x, y - r * .56)
  ..cubicTo(
    x + r * .68,
    y - r * 1.3,
    x + r * 1.44,
    y - r * .3,
    x + r * .74,
    y + r * .32,
  )
  ..lineTo(x + r * .15, y + r * .88)
  ..quadraticBezierTo(x, y + r * 1.02, x - r * .15, y + r * .88)
  ..lineTo(x - r * .74, y + r * .32)
  ..cubicTo(x - r * 1.44, y - r * .3, x - r * .68, y - r * 1.3, x, y - r * .56)
  ..close();

// Only compute path intersections once per silhouette, never on a frame tick.
final _layers = <FortuneMotif, GlassGlyphLayers>{
  FortuneMotif.sunrise: GlassGlyphLayers(
    _circle(14.8, 8.9, 6.6),
    _join(
      _join(_circle(10.4, 12.6, 6.2), _circle(17, 14.8, 4.8)),
      _tile(1.5, 11.2, 15.6, 8.4, 4.2),
    ),
    jovianGlyphSpark(10.3, 12.8, 3.25)
      ..addPath(jovianGlyphSpark(14.2, 15.4, 1.2), Offset.zero),
  ),
  FortuneMotif.agenda: GlassGlyphLayers(
    _join(
      _tile(3, 4.3, 18, 15.5, 4),
      _tile(6.1, 2, 2.25, 5, 1.1)
        ..addPath(_tile(15.65, 2, 2.25, 5, 1.1), Offset.zero),
    ),
    _tile(2, 7, 20, 14.4, 3.8),
    Path()
      ..moveTo(7.12, 14.61)
      ..cubicTo(6.08, 13.57, 7.61, 12.04, 8.65, 13.08)
      ..lineTo(10.87, 15.3)
      ..lineTo(15.59, 10.58)
      ..cubicTo(16.63, 9.54, 18.16, 11.07, 17.12, 12.11)
      ..lineTo(11.63, 17.6)
      ..quadraticBezierTo(10.87, 18.36, 10.11, 17.6)
      ..close(),
  ),
  FortuneMotif.crescent: GlassGlyphLayers(
    Path()
      ..moveTo(10.7, 2.6)
      ..cubicTo(1.7, 3.8, -.6, 15.5, 7.55, 20.1)
      ..cubicTo(12.45, 23.1, 19.85, 20.6, 21.35, 14.5)
      ..quadraticBezierTo(21.65, 13.6, 20.7, 14)
      ..cubicTo(12.9, 16.8, 6.95, 9.1, 11.28, 3.4)
      ..quadraticBezierTo(11.85, 2.43, 10.7, 2.6)
      ..close(),
    jovianGlyphSpark(14.4, 10.6, 8.4),
    jovianGlyphSpark(14.4, 10.6, 3.4)
      ..addPath(jovianGlyphSpark(7.65, 15.4, 1.25), Offset.zero),
  ),
  FortuneMotif.crown: GlassGlyphLayers(
    _turn(_tile(5.55, 4.55, 12.9, 12.9, 2.85), .785, 12, 11),
    Path()
      ..moveTo(3.7, 18.4)
      ..lineTo(1.35, 7.4)
      ..quadraticBezierTo(1.1, 5.8, 2.6, 6.65)
      ..lineTo(8, 10.45)
      ..lineTo(11.25, 5.1)
      ..quadraticBezierTo(12, 3.9, 12.75, 5.1)
      ..lineTo(16, 10.45)
      ..lineTo(21.4, 6.65)
      ..quadraticBezierTo(22.9, 5.8, 22.65, 7.4)
      ..lineTo(20.3, 18.4)
      ..quadraticBezierTo(19.9, 20.6, 17.7, 20.6)
      ..lineTo(6.3, 20.6)
      ..quadraticBezierTo(4.1, 20.6, 3.7, 18.4)
      ..close(),
    jovianGlyphSpark(12, 12.8, 3.2)
      ..addPath(_tile(6.6, 17.1, 10.8, 1.4, .7), Offset.zero),
  ),
  FortuneMotif.plane: GlassGlyphLayers(
    _circle(10.8, 13.2, 8.7),
    Path()
      ..moveTo(2.2, 10.3)
      ..lineTo(20.95, 2.45)
      ..quadraticBezierTo(22.6, 1.8, 22.16, 3.6)
      ..lineTo(17.32, 20.18)
      ..quadraticBezierTo(16.95, 21.75, 15.7, 20.62)
      ..lineTo(10.1, 15.95)
      ..lineTo(7.85, 18.2)
      ..quadraticBezierTo(7.15, 18.8, 7.08, 17.9)
      ..lineTo(6.78, 13.7)
      ..lineTo(2.1, 11.8)
      ..quadraticBezierTo(.5, 11, 2.2, 10.3)
      ..close(),
    Path()
      ..moveTo(6.8, 13.74)
      ..lineTo(18.8, 5.7)
      ..lineTo(9.93, 14.74)
      ..lineTo(7.48, 17.92)
      ..close(),
  ),
  FortuneMotif.compass: GlassGlyphLayers(
    _circle(11.3, 11.1, 9.35),
    _circle(13, 13.35, 8.85),
    Path()
      ..moveTo(17.6, 6.8)
      ..lineTo(14.47, 14.6)
      ..lineTo(7.2, 18.4)
      ..lineTo(10.36, 10.76)
      ..close()
      ..addOval(const Rect.fromLTWH(11.2, 11.4, 2.4, 2.4))
      ..fillType = PathFillType.evenOdd,
  ),
  FortuneMotif.mountains: GlassGlyphLayers(
    _circle(15.45, 8.85, 6.7),
    Path()
      ..moveTo(1.6, 17.6)
      ..lineTo(8, 6.7)
      ..quadraticBezierTo(9.35, 4.5, 10.7, 6.7)
      ..lineTo(15, 13.55)
      ..lineTo(17, 10.8)
      ..quadraticBezierTo(18.2, 9.2, 19.25, 11.05)
      ..lineTo(22.5, 17.6)
      ..quadraticBezierTo(24, 20.65, 20.58, 20.65)
      ..lineTo(3.5, 20.65)
      ..quadraticBezierTo(-.15, 20.65, 1.6, 17.6)
      ..close(),
    Path()
      ..moveTo(6.6, 12.1)
      ..lineTo(9.4, 7.4)
      ..lineTo(12.45, 12.1)
      ..lineTo(10.45, 11.4)
      ..lineTo(9.1, 12.9)
      ..lineTo(8.2, 11.45)
      ..close(),
  ),
  FortuneMotif.location: GlassGlyphLayers(
    Path()..addOval(const Rect.fromLTWH(1.6, 12, 20.8, 9.2)),
    Path()
      ..moveTo(12, 19.1)
      ..cubicTo(9, 16.35, 4.5, 12.7, 4.5, 9.3)
      ..cubicTo(4.5, -.6, 19.5, -.6, 19.5, 9.3)
      ..cubicTo(19.5, 12.7, 15, 16.35, 12, 19.1)
      ..close(),
    _circle(12, 9.25, 3.15),
  ),
  FortuneMotif.loveLetter: GlassGlyphLayers(
    _turn(_heart(11.5, 9.6, 8.5), -.13, 11.5, 9.6),
    Path()
      ..moveTo(1.5, 9.4)
      ..quadraticBezierTo(1.5, 7.7, 3.3, 8.7)
      ..lineTo(12, 13.75)
      ..lineTo(20.7, 8.7)
      ..quadraticBezierTo(22.5, 7.7, 22.5, 9.4)
      ..lineTo(22.5, 17.6)
      ..quadraticBezierTo(22.5, 21.1, 19, 21.1)
      ..lineTo(5, 21.1)
      ..quadraticBezierTo(1.5, 21.1, 1.5, 17.6)
      ..close(),
    _heart(12, 14.45, 3.25),
  ),
  FortuneMotif.hearts: GlassGlyphLayers(
    _turn(_heart(8.6, 8.7, 7.25), -.29, 8.6, 8.7),
    _turn(_heart(14, 13.1, 8.95), .17, 14, 13.1),
    jovianGlyphSpark(15, 12.8, 3.25)
      ..addPath(jovianGlyphSpark(18, 10.3, 1.12), Offset.zero),
  ),
  FortuneMotif.wallet: GlassGlyphLayers(
    _join(
      _circle(14.2, 8.3, 6.35),
      _turn(_tile(2.3, 6.1, 16.6, 11.1, 2.35), -.26, 10, 12),
    ),
    _tile(1.65, 7.8, 20.7, 13.4, 3.55),
    _tile(13.1, 12.05, 9.35, 4.75, 2.35)
      ..addOval(const Rect.fromLTWH(14.6, 13.32, 2.2, 2.2))
      ..fillType = PathFillType.evenOdd,
  ),
};
