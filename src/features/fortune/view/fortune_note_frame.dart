part of 'fortune_note_sheet.dart';

class _NoteFramePainter extends CustomPainter {
  const _NoteFramePainter(this.topic);

  final FortuneNoteTopic topic;

  @override
  void paint(Canvas canvas, Size size) {
    final palette = switch (topic) {
      FortuneNoteTopic.daily => (
        const Color(0xffc6e4e5),
        const Color(0xffb2ddf3),
        const Color(0xfffff0b3),
      ),
      FortuneNoteTopic.wealth => (
        const Color(0xffe7dcc7),
        const Color(0xfffff2b4),
        const Color(0xffd7b2f5),
      ),
      FortuneNoteTopic.romance => (
        const Color(0xffddc6e1),
        const Color(0xffeeb8e1),
        const Color(0xffc6f7da),
      ),
      FortuneNoteTopic.outfit => null,
    };
    if (palette == null || size.isEmpty) return;
    final (paper, edge, star) = palette;
    final scale = math.min(
      (size.width / 250).clamp(.82, 1.1),
      size.shortestSide / 36,
    );
    final ink = Paint()
      ..color = const Color(0xff282827)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1 * scale
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint();
    final front = Rect.fromLTRB(
      8 * scale,
      10 * scale,
      size.width - 12 * scale,
      size.height - 6 * scale,
    );
    final back = Rect.fromLTRB(
      front.left,
      front.top - 4 * scale,
      front.right + 5 * scale,
      front.bottom - 3 * scale,
    );

    void panel(Rect bounds, double radius, Color color) {
      final shape = RRect.fromRectAndRadius(
        bounds,
        Radius.circular(radius * scale),
      );
      canvas.drawRRect(shape, fill..color = color);
      canvas.drawRRect(shape, ink);
    }

    canvas.save();
    if (topic == FortuneNoteTopic.wealth) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    panel(back, 9, edge);
    panel(front, 8, paper);

    final stripWidth = math.min(62 * scale, front.width * .26);
    final stripHeight = 4.2 * scale;
    panel(
      Rect.fromCenter(
        center: Offset(front.right - 10 * scale - stripWidth / 2, front.top),
        width: stripWidth,
        height: stripHeight,
      ),
      .8,
      Colors.white,
    );
    panel(
      Rect.fromCenter(
        center: Offset(front.left + 11 * scale + stripWidth / 2, front.bottom),
        width: stripWidth,
        height: stripHeight,
      ),
      .8,
      Colors.white,
    );
    for (final side in [front.left, front.right]) {
      panel(
        Rect.fromCenter(
          center: Offset(side, front.center.dy),
          width: 7.5 * scale,
          height: 7.5 * scale,
        ),
        .55,
        Colors.white,
      );
    }

    final starInset = 11 * scale;
    final stars = [
      Offset(starInset, starInset),
      Offset(size.width - starInset, size.height - starInset),
    ];
    for (final (index, center) in stars.indexed) {
      final path = _star(center, 9.6 * scale, index == 0 ? -.12 : .12);
      canvas.drawPath(path, fill..color = star);
      canvas.drawPath(path, ink);
    }
    canvas.restore();
  }

  Path _star(Offset center, double radius, double rotation) {
    final points = List.generate(10, (index) {
      final angle = -math.pi / 2 + index * math.pi / 5 + rotation;
      final reach = index.isEven ? radius : radius * .55;
      return center + Offset(math.cos(angle) * reach, math.sin(angle) * reach);
    });
    final start = Offset.lerp(points.last, points.first, .86)!;
    final path = Path()..moveTo(start.dx, start.dy);
    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      final previous = points[(index + points.length - 1) % points.length];
      final next = points[(index + 1) % points.length];
      final before = Offset.lerp(previous, point, .86)!;
      final after = Offset.lerp(point, next, .14)!;
      path
        ..lineTo(before.dx, before.dy)
        ..quadraticBezierTo(point.dx, point.dy, after.dx, after.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_NoteFramePainter oldDelegate) =>
      oldDelegate.topic != topic;
}
