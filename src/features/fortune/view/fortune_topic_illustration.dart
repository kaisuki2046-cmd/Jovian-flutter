import 'dart:math' as math;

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
    return SizedBox.square(
      dimension: height,
      child: CustomPaint(
        key: ValueKey('peach-blossom-${flower.name}'),
        painter: _PeachBlossomPainter(flower),
      ),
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

void _paintRing(Canvas canvas, int color, int count, double degrees, Path path) {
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

class FortuneOverviewOrbit extends StatelessWidget {
  const FortuneOverviewOrbit({
    super.key,
    required this.ink,
    required this.disc,
    required this.bead,
  });

  final Color ink;
  final Color disc;
  final Color bead;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 76,
      height: 66,
      child: CustomPaint(painter: _OrbitPainter(ink, disc, bead)),
    ),
  );
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter(this.ink, this.disc, this.bead);

  final Color ink;
  final Color disc;
  final Color bead;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final track = Rect.fromCircle(center: center, radius: 26);
    canvas.drawCircle(center, 24, Paint()..color = disc);
    canvas.drawArc(
      track.inflate(4),
      -2.64,
      4.78,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3.2
        ..color = ink.withValues(alpha: .58),
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.51);
    canvas.drawOval(
      const Rect.fromLTWH(-36, -12, 72, 24),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = ink.withValues(alpha: .82),
    );
    canvas.restore();
    final sparkle = Path()
      ..moveTo(center.dx, center.dy - 13)
      ..quadraticBezierTo(
        center.dx + 3,
        center.dy - 3,
        center.dx + 12,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + 3,
        center.dy + 3,
        center.dx,
        center.dy + 13,
      )
      ..quadraticBezierTo(
        center.dx - 3,
        center.dy + 3,
        center.dx - 12,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - 3,
        center.dy - 3,
        center.dx,
        center.dy - 13,
      )
      ..close();
    canvas.drawPath(sparkle, Paint()..color = ink);
    canvas.drawCircle(
      center + const Offset(22, -20),
      5.3,
      Paint()..color = disc,
    );
    canvas.drawCircle(
      center + const Offset(22, -20),
      3.8,
      Paint()..color = bead,
    );
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.disc != disc ||
      oldDelegate.bead != bead;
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
