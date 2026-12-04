part of 'destiny_dashboard.dart';

enum _DestinyGlyph { day, week, month, year, slip, chevron }

class _DestinyGlyphIcon extends StatelessWidget {
  const _DestinyGlyphIcon(this.shape, {this.size = 24});

  final _DestinyGlyph shape;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _DestinyGlyphPainter(
      shape,
      jovianGlyphColor(Theme.of(context).brightness),
    ),
  );
}

class _DestinyGlyphPainter extends CustomPainter {
  const _DestinyGlyphPainter(this.shape, this.color);

  final _DestinyGlyph shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final outline = jovianGlyphOutline(color);
    final fill = Paint()..color = color;
    switch (shape) {
      case _DestinyGlyph.day:
        canvas.drawPath(jovianGlyphSpark(12, 12, 5.6), outline);
        for (final (from, to) in const [
          (Offset(4.6, 4.6), Offset(6.2, 6.2)),
          (Offset(19.4, 4.6), Offset(17.8, 6.2)),
          (Offset(4.6, 19.4), Offset(6.2, 17.8)),
          (Offset(19.4, 19.4), Offset(17.8, 17.8)),
        ]) {
          canvas.drawLine(from, to, outline);
        }
      case _DestinyGlyph.week:
        canvas.drawRRect(
          RRect.fromLTRBR(2.3, 6.5, 21.7, 17.5, const Radius.circular(3)),
          outline,
        );
        for (var day = 0; day < 7; day++) {
          canvas.drawCircle(Offset(5.3 + day * 2.24, 12), .81, fill);
        }
      case _DestinyGlyph.month:
        canvas.drawRRect(
          RRect.fromLTRBR(4.1, 5.7, 19.9, 20.5, const Radius.circular(2.5)),
          outline,
        );
        canvas.drawLine(const Offset(4.4, 10), const Offset(19.6, 10), outline);
        for (final x in const [8.4, 15.6]) {
          canvas.drawLine(Offset(x, 3.5), Offset(x, 7.5), outline);
          canvas.drawCircle(Offset(x, 13.7), .95, fill);
          canvas.drawCircle(Offset(x, 17), .95, fill);
        }
      case _DestinyGlyph.year:
        canvas.translate(12, 12);
        canvas.rotate(-.56);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 20, height: 12.5),
          outline,
        );
        canvas.drawCircle(Offset.zero, 2.6, outline);
        canvas.drawCircle(const Offset(7, -4.45), 1.45, fill);
      case _DestinyGlyph.slip:
        canvas.drawRRect(
          RRect.fromLTRBR(5.6, 2.8, 18.4, 21.2, const Radius.circular(2.5)),
          outline,
        );
        canvas.drawPath(jovianGlyphSpark(12, 11, 3.2), outline);
        canvas.drawLine(
          const Offset(10, 17.2),
          const Offset(14, 17.2),
          outline,
        );
      case _DestinyGlyph.chevron:
        canvas.drawPath(
          Path()
            ..moveTo(10, 6.8)
            ..lineTo(15, 12)
            ..lineTo(10, 17.2),
          outline,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DestinyGlyphPainter old) =>
      old.shape != shape || old.color != color;
}
