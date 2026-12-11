import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';

class SynastryHeading extends StatelessWidget {
  const SynastryHeading({
    super.key,
    required this.width,
    required this.compact,
  });

  final double width;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? const Color(0xffe2bdde) : const Color(0xff785573);
    final ornament = dark ? const Color(0xffbd93b7) : const Color(0xff9b7395);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          key: const ValueKey('synastry-heading-flower'),
          size: compact ? const Size(45, 12) : const Size(60, 16),
          painter: _FloralOrnament(ornament, upper: true),
        ),
        SizedBox(height: compact ? 1 : 3),
        Semantics(
          header: true,
          child: UiText(
            '你们之间，有着怎样的羁绊？',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'JovianSynastrySerif',
              fontFamilyFallback: const ['JovianSansSC'],
              fontSize: (width / 13.3).clamp(18.0, 27.0),
              fontWeight: FontWeight.w500,
              height: 1.3,
              color: ink,
            ),
          ),
        ),
        SizedBox(height: compact ? 4 : 6),
        UiText(
          '点击双方头像输入信息',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: compact ? 1 : 3),
        CustomPaint(
          key: const ValueKey('synastry-heading-sprigs'),
          size: compact ? const Size(49.5, 9) : const Size(66, 12),
          painter: _FloralOrnament(ornament, upper: false),
        ),
      ],
    );
  }
}

class _FloralOrnament extends CustomPainter {
  const _FloralOrnament(this.color, {required this.upper});

  final Color color;
  final bool upper;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1;
    final leaf = Paint()..color = color.withValues(alpha: .45);
    canvas.save();
    final center = size.center(Offset.zero);
    canvas.translate(center.dx, center.dy);
    canvas.scale(size.width / (upper ? 60 : 66));
    final radius = upper ? 6.5 : 4.0;
    final petals = upper ? 5 : 4;
    for (var i = 0; i < petals; i++) {
      canvas.save();
      canvas.rotate(i * math.pi * 2 / petals);
      final petal = Path()
        ..moveTo(0, -1)
        ..cubicTo(
          -radius * .39,
          -radius * .48,
          -radius * .37,
          -radius,
          0,
          -radius,
        )
        ..cubicTo(radius * .37, -radius, radius * .39, -radius * .48, 0, -1)
        ..close();
      canvas.drawPath(petal, ink);
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, .85, leaf);

    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(side, 1);
      final stem = upper
          ? (Path()
              ..moveTo(9, 1)
              ..cubicTo(14, 4, 20, 2, 25, -1))
          : (Path()
              ..moveTo(6, 1)
              ..cubicTo(11, 4, 20, 3, 28, -2));
      canvas.drawPath(stem, ink);
      final firstLeaf = Path()
        ..moveTo(upper ? 16 : 15, 2.5)
        ..quadraticBezierTo(15, -2.5, 20, -4)
        ..quadraticBezierTo(20, 0, upper ? 16 : 15, 2.5)
        ..close();
      canvas.drawPath(firstLeaf, leaf);
      if (upper) {
        canvas.drawCircle(const Offset(28, -2), 1, leaf);
      } else {
        final secondLeaf = Path()
          ..moveTo(22, 0)
          ..quadraticBezierTo(25, .7, 28, 3.5)
          ..quadraticBezierTo(23, 4, 22, 0)
          ..close();
        canvas.drawPath(secondLeaf, leaf);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FloralOrnament oldDelegate) =>
      color != oldDelegate.color || upper != oldDelegate.upper;
}
