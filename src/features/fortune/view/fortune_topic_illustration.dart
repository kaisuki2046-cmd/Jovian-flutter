import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../model/fortune_note_content.dart' show fortuneDayOrdinal;

part 'peach_blossoms.g.dart';

class FortunePeachBlossomArt extends StatelessWidget {
  const FortunePeachBlossomArt({
    super.key,
    required this.date,
    required this.height,
  });

  final DateTime date;
  final double height;

  @override
  Widget build(BuildContext context) {
    const flowers = _Blossom.values;
    final flower = flowers[fortuneDayOrdinal(date) % flowers.length];
    final asset =
        'src/features/fortune/assets/peach_blossom/${flower.name}.png';
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: Transform.translate(
            offset: const Offset(0, 1),
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(asset),
                    fit: BoxFit.contain,
                    colorFilter: const ColorFilter.mode(
                      Color(0x47774752),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        ColorFiltered(
          // Bring out the pink petals while keeping the pale stamens and alpha.
          colorFilter: const ColorFilter.matrix([
            1.04, 0, 0, 0, 0, // Red
            -.20, 1.20, 0, 0, 1, // Green
            -.075, 0, 1.075, 0, 3, // Blue
            0, 0, 0, 1, 0, // Alpha
          ]),
          child: Image.asset(
            asset,
            key: ValueKey('peach-blossom-${flower.name}'),
            height: height,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => SizedBox(
              height: height,
              child: CustomPaint(painter: _PeachBlossomPainter(flower)),
            ),
          ),
        ),
      ],
    );
  }
}

class _PeachBlossomPainter extends CustomPainter {
  const _PeachBlossomPainter(this.flower);

  final _Blossom flower;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 64;
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2 + 1.5 * scale);
    canvas.scale(scale);
    _paintBlossom(canvas, flower);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PeachBlossomPainter oldDelegate) =>
      oldDelegate.flower != flower;
}

void _paintRing(
  Canvas canvas,
  int color,
  int count,
  double degrees,
  Path path,
) {
  final paint = Paint()..color = Color(color);
  canvas.save();
  canvas.rotate(degrees * math.pi / 180);
  for (var index = 0; index < count; index++) {
    canvas.drawPath(path, paint);
    if (index + 1 < count) canvas.rotate(2 * math.pi / count);
  }
  canvas.restore();
}

class FortuneWealthCoinArt extends StatelessWidget {
  const FortuneWealthCoinArt({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'src/features/fortune/assets/wealth-coin.png',
    height: height,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

enum FortuneTopicIllustrationKind {
  romance(0xffaa536f, 0xffe7a5bc),
  wealth(0xff8b682d, 0xffe0bd7a);

  const FortuneTopicIllustrationKind(this._lightInk, this._darkInk);

  final int _lightInk;
  final int _darkInk;

  Color inkFor(Brightness brightness) =>
      Color(brightness == Brightness.dark ? _darkInk : _lightInk);
}

class FortuneTopicIllustration extends StatelessWidget {
  const FortuneTopicIllustration({
    super.key,
    required this.kind,
    required this.height,
  });

  final FortuneTopicIllustrationKind kind;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ink = kind.inkFor(colors.brightness);
    return SizedBox(
      height: height,
      child: CustomPaint(painter: _TopicPainter(kind, ink, colors.surface)),
    );
  }
}

class _TopicPainter extends CustomPainter {
  const _TopicPainter(this.kind, this.ink, this.surface);

  final FortuneTopicIllustrationKind kind;
  final Color ink;
  final Color surface;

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
    final fill = Paint()..color = ink.withValues(alpha: .34);
    final stroke = Paint()
      ..color = ink.withValues(alpha: .87)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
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
          Paint()..color = Color.lerp(surface, ink, .24)!,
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
      oldDelegate.kind != kind ||
      oldDelegate.ink != ink ||
      oldDelegate.surface != surface;
}
