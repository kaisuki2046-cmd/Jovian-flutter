import 'package:material_ui/material_ui.dart';

Color jovianGlyphColor(Brightness brightness, {bool selected = false}) {
  final dark = brightness == Brightness.dark;
  return selected
      ? (dark ? const Color(0xff73b3ff) : const Color(0xff176ce4))
      : (dark ? const Color(0xffaeb0b7) : const Color(0xff61666c));
}

Paint jovianGlyphOutline(Color color, {double width = 1.65}) => Paint()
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
