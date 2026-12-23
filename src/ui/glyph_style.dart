import 'package:material_ui/material_ui.dart';

/// Cool, muted outlines retain contrast against the translucent dock.
/// The paired softer tones are reserved for the selected artwork.
abstract final class JovianPastels {
  static const dockBlue = Color(0xff5483f7);
  static Color dockLabel(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xffa6c4ff)
      : const Color(0xff305dc1);

  static const sky = Color(0xff93c8ef);
  static const blue = Color(0xff7399d3);
  static const lilac = Color(0xffb4a0ee);
  static const violet = Color(0xff8b73ce);
  static const blush = Color(0xfff39bb9);
  static const petal = Color(0xffffc2ce);
  static const mint = Color(0xff89d7bf);
  static const teal = Color(0xff58afa5);
  static const pearl = Color(0xfffcfaff);
  static const mist = Color(0xffdfd8ff);

  static Color outline(Brightness brightness, Color shade) => Color.lerp(
    shade,
    brightness == Brightness.dark ? pearl : const Color(0xff332d4a),
    brightness == Brightness.dark ? .55 : .46,
  )!;
}

Color jovianGlyphColor(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xffc2c2c2)
    : const Color(0xff737373);

Paint jovianGlyphOutline(Color color, {double width = 1.55}) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Path jovianGlyphSpark(double x, double y, double radius) {
  final bend = radius * .17;
  return Path()
    ..moveTo(x, y - radius)
    ..quadraticBezierTo(x + bend, y - bend, x + radius, y)
    ..quadraticBezierTo(x + bend, y + bend, x, y + radius)
    ..quadraticBezierTo(x - bend, y + bend, x - radius, y)
    ..quadraticBezierTo(x - bend, y - bend, x, y - radius)
    ..close();
}
