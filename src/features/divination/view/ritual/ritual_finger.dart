import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

void paintRitualFinger(Canvas canvas, double pulse) {
  final glow = 15 + 4 * pulse;
  canvas.drawCircle(
    Offset.zero,
    glow,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        glow,
        const [Color(0xfffaffff), Color(0xc490dbff), Color(0x008389ff)],
        const [0, .42, 1],
      ),
  );

  final hand = Path()
    ..moveTo(-4, 25)
    ..lineTo(-4, 3)
    ..cubicTo(-4, -2, 4, -2, 4, 3)
    ..lineTo(4, 16)
    ..cubicTo(6, 13, 11, 14, 12, 18)
    ..cubicTo(15, 16, 19, 18, 20, 21)
    ..cubicTo(24, 20, 27, 22, 27, 26)
    ..lineTo(26, 36)
    ..quadraticBezierTo(25, 46, 18, 46)
    ..lineTo(6, 46)
    ..quadraticBezierTo(2, 46, -1, 42)
    ..lineTo(-15, 26)
    ..cubicTo(-19, 20, -12, 17, -8, 21)
    ..close();
  canvas.drawShadow(hand, const Color(0xff271a16), 4, false);
  canvas.drawPath(hand, Paint()..color = const Color(0xfffffbff));
  canvas.drawPath(
    hand,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2
      ..color = const Color(0xff49426c),
  );
}
