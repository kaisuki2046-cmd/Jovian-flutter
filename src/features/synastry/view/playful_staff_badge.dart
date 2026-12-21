part of 'playful_report.dart';

const _badgeInk = Color(0xff473b54);
const _paper = Color(0xfffffdf8);

/// The issued souvenir and the history thumbnail share the same card artwork.
class PlayfulStaffBadge extends StatelessWidget {
  const PlayfulStaffBadge({
    super.key,
    required this.partner,
    required this.portrait,
    required this.role,
    required this.stamp,
    required this.footer,
    required this.number,
    this.office = '搭子事务所',
  });

  final Widget portrait;
  final String partner, role, stamp, footer, number, office;

  @override
  Widget build(BuildContext context) {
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: CustomPaint(
            painter: const _Holder(),
            child: Stack(
              children: [
                Positioned(
                  left: 59,
                  top: 141,
                  width: 101,
                  height: 104,
                  child: portrait,
                ),
                line(office, 211, 118, 100, 42, color: _white, size: 18),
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
                      color: const Color(0xffe9dff3),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        role,
                        style: _type(
                          17,
                          color: const Color(0xff654779),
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
                Positioned(left: 43, top: 239, child: _souvenirSeal(stamp)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Holder extends CustomPainter {
  const _Holder();
  @override
  void paint(Canvas c, Size size) {
    const mint = Color(0xff99c7b6),
        edge = Color(0xff447370),
        gold = Color(0xffffcc75);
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
    void pixel(
      List<String> grid,
      double x,
      double y,
      double unit,
      Color color,
    ) {
      for (var j = 0; j < grid.length; j++) {
        for (var i = 0; i < grid[j].length; i++) {
          if (grid[j][i] == '#')
            box(x + i * unit, y + j * unit, unit + .12, unit + .12, 0, color);
        }
      }
    }

    const octo = [
      '..#####..',
      '.#######.',
      '#########',
      '##.###.##',
      '#########',
      '.#######.',
      '##.###.##',
    ];
    const heart = [
      '.##.##.',
      '#######',
      '#######',
      '.#####.',
      '..###..',
      '...#...',
    ];
    const star = ['..#..', '..#..', '#####', '..#..', '..#..'];
    c.drawColor(const Color(0xfff4efec), BlendMode.srcOver);
    for (var i = 0; i < 6; i++) {
      c.save();
      c.translate(18.0 + i * 65, i.isEven ? 26 : 61);
      c.rotate(i.isEven ? -.3 : .25);
      pixel(i.isEven ? octo : heart, -18, -14, 4, const Color(0xffe9e2e2));
      c.restore();
    }
    // Stitched fabric strap and two interlocking metal clips.
    box(165, -8, 30, 62, 4, const Color(0xffd59498), _badgeInk);
    box(169, -8, 22, 58, 3, const Color(0xffffd9bc));
    pixel(heart, 173, 4, 2, const Color(0xffc3657b));
    box(160, 42, 40, 39, 12, const Color(0xff574156), _badgeInk, 2);
    box(166, 49, 28, 24, 8, const Color(0xfff4efec), _badgeInk);
    box(165, 20, 30, 36, 5, const Color(0xffab86af), _badgeInk, 2);
    pixel(octo, 171, 30, 2, _paper);
    box(171, 62, 18, 46, 8, const Color(0xffd39e89), _badgeInk, 2);
    box(174, 64, 8, 31, 4, const Color(0xffffe0be));
    // Moulded rubber sleeve, raised rim and recessed card.
    box(19, 99, 322, 232, 16, const Color(0x1c473b54));
    box(19, 96, 322, 230, 15, edge, _badgeInk, 2);
    box(19, 92, 322, 230, 15, mint, edge, 2);
    box(108, 83, 144, 22, 11, mint);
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
    box(40, 114, 280, 51, 10, const Color(0xffa58ab9));
    box(40, 145, 280, 20, 0, const Color(0xffa58ab9));
    pixel(octo, 178, 129, 3, _white);
    box(53, 135, 113, 117, 10, const Color(0xffc3d7ef), _badgeInk, 1.6);
    box(57, 139, 105, 109, 7, const Color(0xffe7eff9));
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
    c.translate(42, 152);
    c.rotate(.22);
    box(-19, -18, 38, 36, 5, _paper, _badgeInk, 2);
    box(-16, -15, 32, 30, 3, const Color(0xff775878));
    pixel(heart, -10.5, -9, 3, const Color(0xffffb1be));
    c.restore();
    c.save();
    c.translate(318, 179);
    c.rotate(-.24);
    box(-15, -15, 30, 30, 6, gold, _badgeInk, 2);
    box(-12, -18, 30, 30, 5, const Color(0xff87699c), _badgeInk, 2);
    pixel(star, -4.5, -11, 3, _paper);
    c.restore();
  }

  @override
  bool shouldRepaint(_Holder oldDelegate) => false;
}
