part of 'playful_report.dart';

const _badgeInk = Color(0xff473b54);
const _paper = Color(0xfffffdf8);

/// Fit the complete ink rectangle, including detached details, into the ID
/// window. Never trim a full-frame photo. The same widget is used on export.
class PlayfulBadgePortrait extends StatelessWidget {
  const PlayfulBadgePortrait({
    super.key,
    required this.image,
    this.analysis,
    this.initial,
  });

  final Image image;
  final Future<DrawingAnalysis>? analysis;
  final DrawingAnalysis? initial;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _white,
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: FutureBuilder<DrawingAnalysis>(
        key: ObjectKey(initial ?? analysis),
        future: initial == null ? analysis : null,
        initialData: initial,
        builder: (_, snapshot) {
          final art = snapshot.data;
          if (art == null) return image;
          return LayoutBuilder(
            builder: (_, constraints) {
              final frame = constraints.biggest;
              final fit = applyBoxFit(
                BoxFit.contain,
                art.size,
                frame,
              ).destination;
              final ink = art.inkBounds;
              final scale = math.min(
                frame.width / (fit.width * ink.width),
                frame.height / (fit.height * ink.height),
              );
              final center = Offset(
                (.5 - ink.center.dx) * fit.width,
                (.5 - ink.center.dy) * fit.height,
              );
              return Transform.translate(
                offset: center * scale,
                child: Transform.scale(scale: scale, child: image),
              );
            },
          );
        },
      ),
    ),
  );
}

/// The issued souvenir and the history thumbnail share the same card artwork.
class PlayfulStaffBadge extends StatelessWidget {
  const PlayfulStaffBadge({
    super.key,
    required this.partner,
    required this.portrait,
    required this.role,
    required this.design,
    required this.footer,
    required this.number,
    this.office = '搭子事务所',
    this.showSeal = true,
  });

  final Widget portrait;
  final String partner, role, footer, number, office;
  final StaffDesign design;
  final bool showSeal;
  String get stamp => design.stamp.label;

  @override
  Widget build(BuildContext context) {
    final palette = design.palette;
    Widget line(
      String text,
      double x,
      double y,
      double w,
      double h, {
      Color color = _badgeInk,
      double size = 18,
      FontWeight weight = FontWeight.w800,
    }) => Positioned(
      left: x,
      top: y,
      width: w,
      height: h,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          maxLines: 1,
          style: _type(size, color: color, weight: weight),
        ),
      ),
    );
    return Semantics(
      label: '${partner}的工牌，$role，$stamp，$number，$footer',
      excludeSemantics: true,
      child: SizedBox(
        width: 360,
        height: 344,
        child: CustomPaint(
          painter: _Holder(palette),
          child: Stack(
            children: [
              Positioned(
                left: 57,
                top: 139,
                width: 105,
                height: 109,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: portrait,
                ),
              ),
              line(office, 211, 118, 100, 42, size: 18),
              line(partner, 178, 173, 118, 37, size: 26),
              Positioned(
                left: 178,
                top: 214,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 130),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Color.lerp(palette.banner, _paper, .54),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      role,
                      style: _type(
                        17,
                        color: _badgeInk,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              line(
                number,
                179,
                247,
                126,
                22,
                size: 14,
                color: const Color(0xff776e80),
                weight: FontWeight.w500,
              ),
              line(footer, 179, 273, 130, 22, size: 15),
              if (showSeal)
                Positioned(
                  left: 41,
                  top: 244,
                  child: Transform.scale(
                    scale: .9,
                    child: _StaffSeal(design.stamp),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

const _octo = [
  '..#####..',
  '.#######.',
  '#########',
  '##.###.##',
  '#########',
  '.#######.',
  '##.###.##',
];
const _heart = [
  '.##.##.',
  '#######',
  '#######',
  '.#####.',
  '..###..',
  '...#...',
];
const _star = [
  '....#....',
  '...###...',
  '...###...',
  '#########',
  '.#######.',
  '..#####..',
  '..#####..',
  '.###.###.',
  '.#.....#.',
];

void _pixel(
  Canvas c,
  List<String> grid,
  double x,
  double y,
  double unit,
  Color color,
) {
  // Paint a single path so rotated pins don't show seams between pixels.
  final pixels = Path();
  for (var j = 0; j < grid.length; j++) {
    for (var i = 0; i < grid[j].length; i++) {
      if (grid[j][i] == '#') {
        pixels.addRect(Rect.fromLTWH(x + i * unit, y + j * unit, unit, unit));
      }
    }
  }
  c.drawPath(pixels, Paint()..color = color);
}

/// Archive stationery is a separate sibling, never a part of the badge PNG.
class PlayfulBadgeBackdrop extends StatelessWidget {
  const PlayfulBadgeBackdrop({super.key, required this.palette});
  final StaffPalette palette;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Stationery(palette));
}

class _Stationery extends CustomPainter {
  const _Stationery(this.palette);
  final StaffPalette palette;

  @override
  void paint(Canvas c, Size size) {
    final bounds = Offset.zero & size;
    final paper = Color.lerp(_paper, palette.frame, .24)!;
    c.drawRect(bounds, Paint()..color = paper);
    final grid = Paint()
      ..color = palette.edge.withValues(alpha: .07)
      ..strokeWidth = .8;
    for (var x = 4.0; x < size.width; x += 16) {
      c.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 4.0; y < size.height; y += 16) {
      c.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final ink = Color.lerp(paper, palette.edge, .19)!;
    for (var i = 0; i < 6; i++) {
      c.save();
      c.translate(23.0 + i * 62, i.isEven ? 20 : 60);
      c.rotate(i.isEven ? -.24 : .22);
      _pixel(c, i.isEven ? _octo : _heart, -15, -12, 3.3, ink);
      c.restore();
    }
    _pixel(c, _star, 222, 21, 1.5, ink);
    _pixel(c, _star, 313, 72, 1.1, ink);
  }

  @override
  bool shouldRepaint(_Stationery oldDelegate) => palette != oldDelegate.palette;
}

class _Holder extends CustomPainter {
  const _Holder(this.palette);
  final StaffPalette palette;
  @override
  void paint(Canvas c, Size size) {
    final frame = palette.frame, edge = palette.edge;
    final ribbon = palette.ribbon, banner = palette.banner;
    final brush = Paint();
    void box(
      double x,
      double y,
      double w,
      double h,
      double r,
      Color fill, [
      Color? stroke,
      double weight = 1.5,
    ]) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(r),
      );
      c.drawRRect(
        rect,
        brush
          ..style = PaintingStyle.fill
          ..color = fill,
      );
      if (stroke != null)
        c.drawRRect(
          rect,
          brush
            ..style = PaintingStyle.stroke
            ..strokeWidth = weight
            ..color = stroke,
        );
    }

    void dot(double x, double y, double r, Color color) => c.drawCircle(
      Offset(x, y),
      r,
      brush
        ..style = PaintingStyle.fill
        ..color = color,
    );
    // Stitched fabric strap and two interlocking metal clips.
    box(165, 3, 30, 42, 6, ribbon, _badgeInk, 2);
    box(169, 6, 22, 30, 4, Color.lerp(ribbon, _paper, .65)!);
    _pixel(c, _heart, 173, 9, 2, _badgeInk);
    // A real opening in the buckle lets the host surface show through.
    final buckle = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromLTRBR(160, 42, 200, 81, const Radius.circular(12)))
      ..addRRect(RRect.fromLTRBR(166, 49, 194, 73, const Radius.circular(8)));
    c.drawPath(buckle, Paint()..color = edge);
    c.drawPath(
      buckle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = _badgeInk,
    );
    box(165, 24, 30, 32, 5, banner, _badgeInk, 2);
    _pixel(c, _octo, 171, 33, 2, _badgeInk);
    box(171, 62, 18, 46, 8, const Color(0xffd39e89), _badgeInk, 2);
    box(174, 64, 8, 31, 4, const Color(0xffffe0be));
    // Moulded rubber sleeve, raised rim and recessed card.
    box(19, 99, 322, 232, 16, const Color(0x1c473b54));
    box(19, 96, 322, 230, 15, edge, _badgeInk, 2);
    box(19, 92, 322, 230, 15, frame, edge, 2);
    box(108, 83, 144, 22, 11, frame);
    c.drawPath(
      Path()
        ..moveTo(107, 92)
        ..quadraticBezierTo(111, 82, 122, 82)
        ..lineTo(238, 82)
        ..quadraticBezierTo(249, 82, 253, 92),
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = edge,
    );
    for (final x in [121.0, 158.0, 218.0]) {
      box(x, 91, x == 158 ? 44 : 21, 10, 5, const Color(0xff364354));
    }
    box(172, 69, 16, 29, 6, const Color(0xffcb9182), _badgeInk);
    box(175, 70, 8, 21, 4, const Color(0xffffdfc5));
    for (var i = 0; i < 28; i++) {
      for (final y in [101.0, 312.0]) {
        if (y > 110 || i < 7 || i > 20) box(31.0 + i * 11, y, 6, 1.6, 1, edge);
      }
    }
    for (var i = 0; i < 17; i++) {
      for (final x in [28.0, 330.0]) {
        box(x, 113.0 + i * 11, 1.6, 6, 1, edge);
      }
    }
    box(36, 109, 288, 198, 14, edge);
    box(39, 113, 282, 190, 11, _paper, _badgeInk, 2);
    box(40, 114, 280, 51, 10, banner);
    box(40, 145, 280, 20, 0, banner);
    _pixel(c, _octo, 178, 129, 3, _badgeInk);
    box(
      53,
      135,
      113,
      117,
      10,
      Color.lerp(palette.frame, banner, .45)!,
      _badgeInk,
      1.6,
    );
    box(57, 139, 105, 109, 7, Color.lerp(frame, _white, .81)!);
    for (var i = 0; i < 18; i++) {
      box(
        106 + i * 3.3,
        271,
        i % 3 == 0 ? 2.6 : 1.3,
        17,
        0,
        const Color(0xff655e70),
      );
    }
    for (var i = 0; i < 12; i++) {
      box(179 + i * 10.5, 269, 6, 1, 0, const Color(0xffbdafbd));
    }
    // Enamel pins and tiny daisies sewn into the frame.
    for (final p in const [
      Offset(70, 102),
      Offset(282, 102),
      Offset(29, 203),
      Offset(331, 265),
      Offset(110, 313),
      Offset(299, 313),
    ]) {
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5;
        dot(p.dx + 4 * math.cos(a), p.dy + 4 * math.sin(a), 3.3, _paper);
      }
      dot(p.dx, p.dy, 2.8, const Color(0xffe7a14b));
    }
    c.save();
    c.translate(37, 152);
    c.rotate(.22);
    box(-19, -18, 38, 36, 5, _paper, _badgeInk, 2);
    box(-16, -15, 32, 30, 3, _badgeInk);
    _pixel(c, _heart, -10.5, -9, 3, ribbon);
    c.restore();
    c.save();
    c.translate(318, 179);
    c.rotate(-.24);
    box(-15, -15, 30, 30, 6, ribbon, _badgeInk, 2);
    box(-12, -18, 30, 30, 5, edge, _badgeInk, 2);
    _pixel(c, _star, -6, -12, 2, _paper);
    c.restore();
  }

  @override
  bool shouldRepaint(_Holder oldDelegate) => palette != oldDelegate.palette;
}

enum _SealCut { ring, flower, ticket, diamond, oval }

extension _SealArt on StaffStamp {
  (_SealCut, Color, List<String>) get art => switch (this) {
    StaffStamp.intern => (
      _SealCut.flower,
      const Color(0xff177e67),
      ['##...##', '###.###', '.#####.', '...#...', '...#...'],
    ),
    StaffStamp.permanent => (_SealCut.ring, const Color(0xffc43d42), _star),
    StaffStamp.attendance => (
      _SealCut.diamond,
      const Color(0xffad4d17),
      ['......##', '.....##.', '##..##..', '.####...', '..##....'],
    ),
    StaffStamp.slacking => (
      _SealCut.oval,
      const Color(0xff2a6ab1),
      ['..####..#', '.######.#', '##.######', '.######.#', '..####..#'],
    ),
    StaffStamp.special => (_SealCut.ticket, const Color(0xff8144a5), _star),
    StaffStamp.duty => (_SealCut.ring, const Color(0xff18667c), _octo),
    StaffStamp.early => (
      _SealCut.ticket,
      const Color(0xffcd4a36),
      ['....##..', '.....##.', '########', '.....##.', '....##..'],
    ),
    StaffStamp.vacation => (_SealCut.flower, const Color(0xffbd406b), _heart),
    StaffStamp.promotion => (
      _SealCut.diamond,
      const Color(0xff8444a0),
      ['#...#...#', '##.###.##', '.#######.', '.#######.', '.#######.'],
    ),
    StaffStamp.paid => (
      _SealCut.oval,
      const Color(0xff9c5027),
      ['#...#', '.#.#.', '#####', '..#..', '#####', '..#..'],
    ),
  };
}

class _StaffSeal extends StatelessWidget {
  const _StaffSeal(this.stamp);
  final StaffStamp stamp;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -.19,
    child: CustomPaint(
      painter: _SealPainter(stamp),
      child: SizedBox.square(
        dimension: 62,
        child: Center(
          child: Text(
            stamp.label,
            style: _type(
              19,
              pen: true,
              color: stamp.art.$2,
              weight: FontWeight.w800,
            ),
          ),
        ),
      ),
    ),
  );
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.stamp);
  final StaffStamp stamp;

  @override
  void paint(Canvas c, Size size) {
    final (shape, ink, mark) = stamp.art;
    c.translate(size.width / 2, size.height / 2);
    final rim = Path();
    switch (shape) {
      case _SealCut.ring:
        rim.addOval(const Rect.fromLTRB(-29, -29, 29, 29));
      case _SealCut.flower:
        for (var i = 0; i < 12; i++) {
          final a = math.pi * i / 6;
          final mid = Offset.fromDirection(a, 34);
          final end = Offset.fromDirection(a + math.pi / 12, 26.5);
          if (i == 0) rim.moveTo(end.dx, -end.dy);
          rim.quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
        }
        rim.close();
      case _SealCut.ticket:
        rim.addRRect(
          RRect.fromLTRBR(-29, -22, 29, 22, const Radius.circular(5)),
        );
      case _SealCut.diamond:
        rim.addPolygon(const [
          Offset(-15, -27),
          Offset(15, -27),
          Offset(28, -14),
          Offset(28, 14),
          Offset(15, 27),
          Offset(-15, 27),
          Offset(-28, 14),
          Offset(-28, -14),
        ], true);
      case _SealCut.oval:
        rim.addOval(const Rect.fromLTRB(-31, -24, 31, 24));
    }
    c.drawPath(rim, Paint()..color = Color.lerp(_paper, ink, .045)!);
    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    c.drawPath(rim, pen);
    c.save();
    c.scale(.86);
    c.drawPath(rim, pen..strokeWidth = 1.3);
    c.restore();
    final tight = shape == _SealCut.ticket || shape == _SealCut.oval;
    final y = tight ? 13.4 : 16.6;
    final unit = (tight ? 6.5 : 9.0) / mark.length;
    _pixel(
      c,
      mark,
      -mark.first.length * unit / 2,
      -y - mark.length * unit / 2,
      unit,
      ink,
    );
    c.drawLine(Offset(-10, y), Offset(-4, y), pen);
    c.drawLine(Offset(4, y), Offset(10, y), pen);
    c.drawCircle(Offset(0, y), 1.6, pen..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_SealPainter oldDelegate) => stamp != oldDelegate.stamp;
}
