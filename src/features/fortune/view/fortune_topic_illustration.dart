import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum FortuneTopicIllustrationKind { outing, romance, wealth }

class FortuneTopicIllustration extends StatelessWidget {
  const FortuneTopicIllustration({
    super.key,
    required this.kind,
    required this.color,
    required this.height,
  });

  final FortuneTopicIllustrationKind kind;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(color, Colors.white, .42)!
        : color;
    return SizedBox(
      height: height,
      child: CustomPaint(painter: _TopicPainter(kind, ink)),
    );
  }
}

class _TopicPainter extends CustomPainter {
  const _TopicPainter(this.kind, this.ink);

  final FortuneTopicIllustrationKind kind;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const drawing = Size(150, 84);
    final scale = math.min(
      size.width / drawing.width,
      size.height / drawing.height,
    );
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(
      (size.width - drawing.width * scale) / 2,
      (size.height - drawing.height * scale) / 2,
    );
    canvas.scale(scale);
    final soft = Paint()..color = ink.withValues(alpha: .12);
    final fill = Paint()..color = ink.withValues(alpha: .28);
    final stroke = Paint()
      ..color = ink.withValues(alpha: .87)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case FortuneTopicIllustrationKind.outing:
        canvas.drawOval(const Rect.fromLTWH(16, 11, 114, 63), soft);
        final route = Path()
          ..moveTo(26, 64)
          ..cubicTo(38, 38, 65, 71, 79, 48)
          ..quadraticBezierTo(88, 32, 117, 44);
        for (final metric in route.computeMetrics()) {
          for (double distance = 0; distance < metric.length; distance += 7) {
            canvas.drawPath(metric.extractPath(distance, distance + 4), stroke);
          }
        }
        canvas.drawCircle(const Offset(26, 64), 4.5, fill);
        canvas.drawCircle(const Offset(26, 64), 4.5, stroke);
        final pin = Path()
          ..moveTo(117, 45)
          ..cubicTo(111, 36, 105, 30, 105, 24)
          ..cubicTo(105, 8, 129, 8, 129, 24)
          ..cubicTo(129, 31, 124, 36, 117, 45)
          ..close();
        canvas.drawPath(pin, fill);
        canvas.drawPath(pin, stroke);
        canvas.drawCircle(const Offset(117, 24), 3.5, stroke);
      case FortuneTopicIllustrationKind.romance:
        canvas.drawCircle(const Offset(74, 43), 39, soft);
        _heart(canvas, const Offset(56, 47), 20, fill, stroke);
        _heart(canvas, const Offset(93, 33), 16, fill, stroke);
        canvas.drawLine(const Offset(32, 26), const Offset(39, 30), stroke);
        canvas.drawLine(const Offset(103, 59), const Offset(110, 56), stroke);
      case FortuneTopicIllustrationKind.wealth:
        canvas.drawOval(const Rect.fromLTWH(20, 11, 113, 61), soft);
        final receipt = RRect.fromLTRBR(
          37,
          12,
          90,
          71,
          const Radius.circular(10),
        );
        canvas.drawRRect(receipt, fill);
        canvas.drawRRect(receipt, stroke);
        for (final y in [28.0, 40.0, 52.0]) {
          canvas.drawLine(Offset(48, y), Offset(73, y), stroke);
        }
        const coin = Offset(103, 52);
        canvas.drawCircle(
          coin,
          17,
          Paint()..color = Color.lerp(ink, Colors.white, .76)!,
        );
        canvas.drawCircle(coin, 17, stroke);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: coin, width: 7, height: 7),
            const Radius.circular(1),
          ),
          stroke,
        );
    }
    canvas.restore();
  }

  void _heart(Canvas canvas, Offset center, double r, Paint fill, Paint line) {
    final heart = Path()
      ..moveTo(center.dx, center.dy + r)
      ..cubicTo(
        center.dx - r * 1.9,
        center.dy - r * .25,
        center.dx - r * .6,
        center.dy - r * 1.24,
        center.dx,
        center.dy - r * .45,
      )
      ..cubicTo(
        center.dx + r * .63,
        center.dy - r * 1.23,
        center.dx + r * 1.9,
        center.dy - r * .25,
        center.dx,
        center.dy + r,
      )
      ..close();
    canvas.drawPath(heart, fill);
    canvas.drawPath(heart, line);
  }

  @override
  bool shouldRepaint(_TopicPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.ink != ink;
}
