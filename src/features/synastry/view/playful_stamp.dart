part of 'playful_report.dart';

class _StampedTitle extends StatelessWidget {
  const _StampedTitle(this.sample, {required this.compact});

  final PlayfulSample sample;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 58.0 : 68.0;
    final width = _StampInk.sizeFor(PlayfulRarity.ssr).aspectRatio * height;
    // Keep the title centered and anchor the seal to its last character.
    // Reserve the widest imprint even while an archived grade is loading.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(width / 2, 0, width / 2, height * .60),
            child: Transform.rotate(
              angle: -.038,
              child: _Highlight(
                sample.title,
                compact ? 32 : 38,
                _sun,
                pen: true,
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            width: width,
            height: height,
            child: FittedBox(child: _RarityStamp(sample)),
          ),
        ],
      ),
    );
  }
}

class _RarityStamp extends StatefulWidget {
  const _RarityStamp(this.sample);
  final PlayfulSample sample;
  @override
  State<_RarityStamp> createState() => _RarityStampState();
}

class _RarityStampState extends State<_RarityStamp> {
  // Older saved reports and the bundled illustrations have no stored grade.
  late Future<PlayfulRarity>? _lookup = _read();
  Future<PlayfulRarity>? _read() => widget.sample.drawing?.rarity == null
      ? widget.sample.pictureBytes().then(readDrawingRarity)
      : null;

  @override
  void didUpdateWidget(_RarityStamp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sample != widget.sample) _lookup = _read();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<PlayfulRarity>(
    future: _lookup,
    builder: (context, result) {
      final rank = widget.sample.drawing?.rarity ?? result.data;
      if (rank == null) return const SizedBox.shrink();
      return Tooltip(
        message: '手绘稀有度 ${rank.label} · ${rank.description}',
        triggerMode: TooltipTriggerMode.tap,
        child: CustomPaint(
          key: const ValueKey('playful-rarity-stamp'),
          painter: _StampInk(rank),
          size: _StampInk.sizeFor(rank),
        ),
      );
    },
  );
}

class _StampInk extends CustomPainter {
  const _StampInk(this.rank);
  final PlayfulRarity rank;

  static Size sizeFor(PlayfulRarity rank) =>
      Size(60.0 + rank.label.length * 28, 68);

  // Draw the three brush letters as outlines so the thicks, hairlines and
  // long finishing stroke print the same way on the phone and share poster.
  static final _s = Path()
    ..moveTo(21, 10)
    ..cubicTo(34, -7, 1, 12, 10, 15)
    ..cubicTo(15, 17, 29, 17, 25, 25)
    ..cubicTo(22, 32, 2, 38, 0, 30)
    ..quadraticBezierTo(-1, 26, 10, 23)
    ..quadraticBezierTo(2, 28, 6, 28)
    ..cubicTo(12, 29, 25, 24, 18, 22)
    ..cubicTo(11, 20, 0, 21, 3, 13)
    ..cubicTo(6, 4, 27, -6, 29, 3)
    ..quadraticBezierTo(30, 8, 21, 10)
    ..close();
  static final _u = Path()
    ..moveTo(9, 1)
    ..quadraticBezierTo(15, -1, 14, 4)
    ..cubicTo(-6, 48, 15, 22, 25, 2)
    ..quadraticBezierTo(29, -1, 31, 3)
    ..quadraticBezierTo(20, 25, 21, 33)
    ..quadraticBezierTo(14, 34, 16, 23)
    ..cubicTo(7, 37, -3, 37, 1, 20)
    ..close();
  static final _r = Path()
    ..moveTo(0, 10)
    ..cubicTo(6, 1, 28, -6, 29, 6)
    ..quadraticBezierTo(30, 14, 12, 19)
    ..quadraticBezierTo(23, 30, 34, 34)
    ..quadraticBezierTo(25, 38, 9, 23)
    ..lineTo(4, 34)
    ..quadraticBezierTo(-1, 33, 1, 27)
    ..lineTo(9, 11)
    ..quadraticBezierTo(11, 7, 16, 8)
    ..lineTo(12, 16)
    ..cubicTo(34, 5, 22, 1, 3, 13)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final color = switch (rank) {
      PlayfulRarity.r => const Color(0xff496b67),
      PlayfulRarity.sr => const Color(0xff306aac),
      PlayfulRarity.ssr => const Color(0xffd43f32),
      PlayfulRarity.ur => const Color(0xffb87912),
    };
    final ink = Paint()..color = color;
    final radius = size.width / 2 - 3;
    // Punch the dry flecks out of the ink without erasing the title below.
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-.15);
    for (final inset in [0.0, 3.4]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: (radius - inset) * 2,
          height: 58 - inset * 2,
        ),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = inset == 0 ? 2.3 : .85,
      );
    }
    final letters = switch (rank) {
      PlayfulRarity.r => [_r],
      PlayfulRarity.sr => [_s, _r],
      PlayfulRarity.ssr => [_s, _s, _r],
      PlayfulRarity.ur => [_u, _r],
    };
    final half = letters.length * 14.0;
    for (final (i, letter) in letters.indexed) {
      final offset = Offset(i * 28 - half - 1, i.isOdd ? -17 : -18);
      canvas.drawPath(letter.shift(offset), ink);
    }
    final star = Path()
      ..moveTo(0, -6)
      ..quadraticBezierTo(.8, -1, 5, 0)
      ..quadraticBezierTo(.8, 1, 0, 6)
      ..quadraticBezierTo(-.8, 1, -5, 0)
      ..quadraticBezierTo(-.8, -1, 0, -6);
    for (final side in [-1, 1]) {
      canvas.drawPath(star.shift(Offset(side * (radius - 12), 0)), ink);
    }
    // A fixed pattern of dry paper flecks keeps the imprint still on redraw.
    final random = math.Random(19);
    final paper = Paint()
      ..color = _white.withValues(alpha: .8)
      ..blendMode = BlendMode.dstOut;
    for (var i = 0; i < size.width * 2; i++) {
      final x = (random.nextDouble() * 2 - 1) * radius;
      final y = random.nextDouble() * 60 - 30;
      canvas.drawCircle(Offset(x, y), .18 + random.nextDouble() * .6, paper);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StampInk old) => old.rank != rank;
}
