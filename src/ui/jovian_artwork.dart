import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'glyph_style.dart';

enum JovianSymbol {
  natal,
  match,
  profile,
  outfit,
  home,
  sun,
  moon,
  planet,
  spark,
  star,
  heart,
  hands,
  people,
  person,
  newPerson,
  removePerson,
  findPerson,
  id,
  account,
  shield,
  folder,
  file,
  book,
  plan,
  calendar,
  week,
  schedule,
  history,
  work,
  bag,
  gift,
  wallet,
  coins,
  love,
  compass,
  cards,
  talk,
  write,
  mail,
  image,
  addImage,
  photo,
  phone,
  video,
  videoOff,
  player,
  sound,
  music,
  mic,
  micOff,
  wave,
  pin,
  bookmark,
  place,
  face,
  pigment,
  sliders,
  bell,
  ticket,
  pen,
  chair,
  bulb,
  bolt,
  leaf,
  flame,
  water,
  wind,
  mountains,
  horizon,
  science,
  law,
  study,
  walking,
  grid,
  link,
  puzzle,
  lock,
  device,
  eye,
  eyeOff,
  gear,
  auto,
  search,
  emptySearch,
  radar,
  bars,
  network,
  timeline,
  stone,
  info,
  scan,
  qr,
  share,
  export,
  copy,
  clip,
  finger,
  filter,
  flag,
  broadcast,
  send,
  reply,
  menu,
  dots,
  x,
  plus,
  plusCircle,
  plusBox,
  check,
  radio,
  circle,
  refresh,
  stop,
  pause,
  play,
  playCircle,
  next,
  prev,
  up,
  down,
  right,
  left,
  north,
  south,
  diagonal,
  swap,
}

/// One outline and one set of flat colour separations for every symbol.
/// The dock paints these directly, including the part under its moving lens.
class JovianArtwork extends CustomPainter {
  const JovianArtwork(this.symbol, this.selected, this.edge);

  final JovianSymbol symbol;
  final bool selected;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    _Drawing(canvas, selected, edge).draw(symbol);
    canvas.restore();
  }

  @override
  bool shouldRepaint(JovianArtwork old) =>
      old.symbol != symbol || old.selected != selected || old.edge != edge;
}

const _red = Color(0xffdf5236),
    _rose = Color(0xffef7586),
    _honey = Color(0xffffb81b),
    _cream = Color(0xfffff1ce),
    _cocoa = Color(0xff704536),
    _ink = Color(0xff47312c),
    _jade = Color(0xff42ab92),
    _blue = Color(0xff447eb9),
    _sky = Color(0xff91d2ed),
    _paper = Color(0xfffffdf2);

class _Drawing {
  _Drawing(this.c, this.on, this.edge);
  final Canvas c;
  final bool on;
  final Color edge;

  Paint _paint(Color color, [double stroke = 0]) => stroke == 0 && on
      ? (Paint()..color = color)
      : jovianGlyphOutline(
          on ? color : edge,
          width: stroke == 0 ? 1.62 : stroke,
        );

  void disk(double x, double y, double r, Color color, [double stroke = 0]) =>
      c.drawCircle(Offset(x, y), r, _paint(color, stroke));
  void dot(double x, double y, double r, Color color) =>
      c.drawCircle(Offset(x, y), r, Paint()..color = on ? color : edge);
  void box(
    double x,
    double y,
    double w,
    double h,
    double r,
    Color color, [
    double stroke = 0,
  ]) => c.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
    _paint(color, stroke),
  );
  void path(Path p, Color color, [double stroke = 0]) =>
      c.drawPath(p, _paint(color, stroke));
  void stroke(List<double> xy, Color color, [double width = 1.65]) {
    final p = Path()..moveTo(xy[0], xy[1]);
    for (int i = 2; i < xy.length; i += 2) {
      p.lineTo(xy[i], xy[i + 1]);
    }
    path(p, color, width);
  }

  void shape(List<double> xy, Color color) {
    final p = Path()..moveTo(xy[0], xy[1]);
    for (int i = 2; i < xy.length; i += 2) {
      p.lineTo(xy[i], xy[i + 1]);
    }
    path(p..close(), color);
  }

  void arc(
    double x,
    double y,
    double r,
    double start,
    double end,
    Color color, [
    double weight = 1.7,
  ]) => c.drawArc(
    Rect.fromCircle(center: Offset(x, y), radius: r),
    start,
    end - start,
    false,
    _paint(color, weight),
  );
  void tilt(double angle, void Function() paint) {
    c.save();
    c.translate(12, 12);
    c.rotate(angle);
    c.translate(-12, -12);
    paint();
    c.restore();
  }

  void smile(double x, double y, double d) {
    dot(x - d, y, .78, _ink);
    dot(x + d, y, .78, _ink);
    path(
      Path()
        ..moveTo(x - 1.45, y + 1.62)
        ..quadraticBezierTo(x, y + 3.05, x + 1.45, y + 1.62),
      _ink,
      1.05,
    );
  }

  void heart(double x, double y, double r, Color color) {
    path(
      Path()
        ..moveTo(x, y + r * .87)
        ..cubicTo(
          x - r * 1.83,
          y - r * .23,
          x - r * .61,
          y - r * 1.36,
          x,
          y - r * .64,
        )
        ..cubicTo(
          x + r * .61,
          y - r * 1.36,
          x + r * 1.83,
          y - r * .23,
          x,
          y + r * .87,
        )
        ..close(),
      color,
    );
  }

  void sun() {
    for (int j = 0; j < 8; j++) {
      tilt(
        j * math.pi / 4,
        () => stroke([12, 1.85, 12, 3.55], _red, on ? 2.8 : 1.65),
      );
    }
    disk(12, 12, 6.55, _honey);
    smile(12, 11.35, 2.48);
    if (on) {
      dot(7.85, 12.65, .75, _red);
      dot(16.15, 12.65, .75, _red);
    }
  }

  void badge(double x, double y, bool add) {
    if (on) disk(x, y, 4.6, _red);
    stroke([x - 2.4, y, x + 2.4, y], _paper, 1.65);
    if (add) stroke([x, y - 2.4, x, y + 2.4], _paper, 1.65);
  }

  void person(double x, double y, double r, Color top, Color face) {
    disk(x, y, r, face);
    path(
      Path()
        ..moveTo(x - 1.66 * r, y + 2.97 * r)
        ..cubicTo(
          x - 1.64 * r,
          y + .72 * r,
          x + 1.64 * r,
          y + .72 * r,
          x + 1.66 * r,
          y + 2.97 * r,
        )
        ..quadraticBezierTo(x, y + 3.27 * r, x - 1.66 * r, y + 2.97 * r)
        ..close(),
      top,
    );
  }

  void draw(JovianSymbol s) {
    switch (s) {
      case JovianSymbol.sun:
        sun();
      case JovianSymbol.natal:
        // A birth planet and its tilted orbit. Break the back arc at the limb.
        tilt(-.40, () {
          const orbit = JovianPastels.petal;
          disk(11.9, 12.35, 7.65, JovianPastels.sky);
          if (on) {
            path(
              Path()
                ..moveTo(4.45, 14.1)
                ..cubicTo(8.6, 18.45, 17.6, 17.3, 19.52, 11.9)
                ..arcTo(
                  const Rect.fromLTWH(4.25, 4.7, 15.3, 15.3),
                  -.06,
                  2.98,
                  false,
                )
                ..close(),
              JovianPastels.blue,
            );
          }
          path(
            Path()
              ..moveTo(4.75, 9.65)
              ..cubicTo(-1.6, 11.4, .52, 15.65, 11.9, 15.65)
              ..cubicTo(23.25, 15.65, 25.45, 11.4, 19.08, 9.65),
            orbit,
            on ? 2.1 : 1.55,
          );
        });
        path(
          jovianGlyphSpark(18.75, 4.55, 3.42),
          JovianPastels.lilac,
          on ? 0 : 1.22,
        );
        if (on) {
          path(jovianGlyphSpark(9.35, 10.2, 2.73), JovianPastels.pearl);
          dot(13.05, 8.25, .83, const Color(0xffd8faff));
        }
      case JovianSymbol.match:
        path(
          Path()
            ..moveTo(14.4, 3.6)
            ..cubicTo(5.4, 4.3, 4.4, 17.2, 15.65, 19.7)
            ..cubicTo(8.9, 23.35, 1.2, 18.78, 1.8, 11.15)
            ..cubicTo(2.2, 5.8, 8.1, 1.1, 14.4, 3.6)
            ..close(),
          JovianPastels.lilac,
        );
        heart(15.62, 11.95, 6.62, JovianPastels.blush);
        if (on) {
          path(jovianGlyphSpark(18.7, 4.15, 2.48), JovianPastels.sky);
          dot(13.35, 10.18, .95, const Color(0xffffe0ea));
        }
      case JovianSymbol.cards:
        tilt(.21, () {
          if (on) {
            box(7.2, 2.2, 13.4, 17.8, 2.45, JovianPastels.violet);
          } else {
            path(
              Path()
                ..moveTo(8.1, 2.75)
                ..lineTo(17.9, 2.75)
                ..quadraticBezierTo(20.4, 2.75, 20.4, 5.25)
                ..lineTo(20.4, 17.5)
                ..quadraticBezierTo(20.4, 19.3, 19.1, 19.8),
              edge,
              1.52,
            );
          }
        });
        tilt(-.13, () {
          // The selected face is one continuous fill right to the edge.
          box(3.7, 3.65, 13.8, 17.85, 2.5, JovianPastels.lilac);
          path(
            jovianGlyphSpark(10.6, 12.55, 5.25),
            JovianPastels.pearl,
            on ? 0 : 1.38,
          );
          dot(6.62, 6.87, .88, JovianPastels.mist);
          dot(14.55, 18.25, .88, JovianPastels.mist);
        });
      case JovianSymbol.mail:
        if (on)
          tilt(
            .095,
            () => box(3.05, 5.45, 18.25, 14.95, 2.65, JovianPastels.teal),
          );
        box(1.75, 4.55, 19.45, 14.35, 2.55, JovianPastels.mint);
        final flap = Path()
          ..moveTo(2.05, 6.1)
          ..quadraticBezierTo(2.42, 4.55, 4.45, 4.55)
          ..lineTo(18.5, 4.55)
          ..quadraticBezierTo(20.38, 4.55, 20.94, 6.1)
          ..lineTo(12.76, 12.55)
          ..quadraticBezierTo(11.5, 13.6, 10.18, 12.55)
          ..close();
        if (on) {
          path(flap, const Color(0xffbcece2));
          heart(11.52, 12.3, 3.88, JovianPastels.pearl);
        } else {
          stroke([2.6, 6.2, 11.5, 13.2, 20.4, 6.2], edge, 1.36);
        }
      case JovianSymbol.profile:
        // A soft, four-footed face with over-ear headphones.
        arc(12, 11.5, 9, 3.17, 6.25, JovianPastels.blue, on ? 2.5 : 1.6);
        path(
          Path()
            ..moveTo(4.55, 14)
            ..cubicTo(3.3, 2.25, 20.7, 2.25, 19.45, 14)
            ..lineTo(19.45, 18.2)
            ..quadraticBezierTo(18, 22, 15.65, 18.8)
            ..quadraticBezierTo(14.05, 22.1, 12, 18.8)
            ..quadraticBezierTo(9.95, 22.1, 8.35, 18.8)
            ..quadraticBezierTo(6, 22, 4.55, 18.2)
            ..close(),
          const Color(0xffa0d9ed),
        );
        if (on) box(5.9, 9.1, 12.2, 7.75, 3.85, JovianPastels.pearl);
        box(1.2, 10, 3.4, 6.45, 1.7, JovianPastels.blue);
        box(19.4, 10, 3.4, 6.45, 1.7, JovianPastels.blue);
        smile(12, 12.1, 3.05);
      case JovianSymbol.heart:
        // A single, plump heart with a rounded point and one reflected glint.
        path(
          Path()
            ..moveTo(12, 6.3)
            ..cubicTo(8.15, .94, 1.92, 3.88, 1.92, 9.02)
            ..cubicTo(1.92, 13.68, 7.67, 18.14, 11.14, 20.52)
            ..quadraticBezierTo(12, 21.14, 12.86, 20.52)
            ..cubicTo(16.33, 18.14, 22.08, 13.68, 22.08, 9.02)
            ..cubicTo(22.08, 3.88, 15.85, .94, 12, 6.3)
            ..close(),
          const Color(0xffee88aa),
        );
        if (on) {
          path(
            Path()
              ..moveTo(5.37, 9.16)
              ..quadraticBezierTo(5.43, 7.15, 7.54, 6.98),
            const Color(0xffffdae6),
            1.9,
          );
        }
      case JovianSymbol.hands:
        // Interlocking friendship bracelets, with a different cut at each wrist.
        tilt(-.62, () {
          path(
            Path()
              ..moveTo(10, 8.5)
              ..lineTo(8.5, 8.5)
              ..cubicTo(0, 8.5, 0, 17.7, 8.5, 17.7)
              ..lineTo(11, 17.7)
              ..quadraticBezierTo(16, 17.7, 16, 13.5),
            JovianPastels.teal,
            on ? 3.75 : 1.95,
          );
          path(
            Path()
              ..moveTo(14, 15.5)
              ..lineTo(15.5, 15.5)
              ..cubicTo(24, 15.5, 24, 6.3, 15.5, 6.3)
              ..lineTo(13, 6.3)
              ..quadraticBezierTo(8, 6.3, 8, 10.5),
            JovianPastels.mint,
            on ? 3.75 : 1.95,
          );
        });
      case JovianSymbol.people:
        person(6.8, 8.3, 2.95, JovianPastels.blush, JovianPastels.petal);
        person(16.3, 7.3, 3.3, JovianPastels.lilac, JovianPastels.violet);
        if (on) heart(11.5, 16.7, 3.85, JovianPastels.pearl);
      case JovianSymbol.person:
        person(12, 7.1, 4.25, _blue, _honey);
      case JovianSymbol.newPerson:
      case JovianSymbol.removePerson:
      case JovianSymbol.account:
      case JovianSymbol.findPerson:
        person(8.4, 7.6, 3.65, _blue, _honey);
        if (s == JovianSymbol.findPerson) {
          disk(17.7, 11, 2.8, _jade);
          stroke([19.5, 13.2, 22, 15.8], _cocoa);
        } else {
          badge(18.8, 11.7, s != JovianSymbol.removePerson);
        }
      case JovianSymbol.home:
        shape([
          2,
          11,
          12,
          2.5,
          22,
          11,
          20,
          11,
          20,
          20.5,
          4,
          20.5,
          4,
          11,
        ], _honey);
        stroke([2, 11, 12, 2.5, 22, 11], _red, on ? 3 : 1.6);
        box(10, 13, 4, 7, 1, _cocoa);
      case JovianSymbol.work:
      case JovianSymbol.bag:
        box(
          8.15,
          3.2,
          7.7,
          6.3,
          2.2,
          s == JovianSymbol.work ? JovianPastels.blue : _cocoa,
          1.85,
        );
        box(
          2.2,
          7,
          19.6,
          13.6,
          2.5,
          s == JovianSymbol.work ? const Color(0xff80b2e5) : _red,
        );
        if (s == JovianSymbol.work) {
          path(
            Path()
              ..moveTo(2.55, 11.2)
              ..quadraticBezierTo(12, 16.4, 21.45, 11.2),
            JovianPastels.pearl,
            1.26,
          );
          box(10.4, 12.2, 3.2, 3.45, .8, JovianPastels.violet);
        } else
          arc(12, 11, 4.4, 0, math.pi, _cream);
      case JovianSymbol.talk:
      case JovianSymbol.write:
        path(
          Path()
            ..moveTo(6, 4)
            ..lineTo(18, 4)
            ..quadraticBezierTo(22, 4, 22, 8)
            ..lineTo(22, 14)
            ..quadraticBezierTo(22, 18, 18, 18)
            ..lineTo(11.8, 18)
            ..lineTo(6.7, 21.35)
            ..lineTo(6.7, 18)
            ..quadraticBezierTo(2, 18, 2, 14)
            ..lineTo(2, 8)
            ..quadraticBezierTo(2, 4, 6, 4)
            ..close(),
          _honey,
        );
        if (s == JovianSymbol.write) {
          badge(12, 11, true);
        } else {
          for (final x in [7.6, 12.0, 16.4]) {
            dot(x, 11, 1.19, _cocoa);
          }
        }
      case JovianSymbol.moon:
        path(
          Path()
            ..moveTo(13, 2.4)
            ..cubicTo(3.8, 9.8, 11.8, 19, 21.2, 14)
            ..cubicTo(17.1, 26.4, 1.1, 21.9, 2.9, 10.3)
            ..quadraticBezierTo(4.1, 2.8, 13, 2.4)
            ..close(),
          _honey,
        );
        path(jovianGlyphSpark(17.7, 6.7, 3.4), _red, on ? 0 : 1.3);
      case JovianSymbol.spark:
        path(jovianGlyphSpark(9.9, 13.35, 8.05), _honey);
        path(jovianGlyphSpark(18.35, 5.55, 3.75), _red, on ? 0 : 1.25);
        dot(19, 18.6, 1.55, _jade);
      case JovianSymbol.star:
        final a = <double>[];
        for (var j = 0; j < 10; j++) {
          final t = j * math.pi / 5;
          final r = j.isEven ? 10.5 : 5.25;
          a.addAll([12 + math.sin(t) * r, 12.5 - math.cos(t) * r]);
        }
        shape(a, _honey);
        if (on) smile(12, 12, 2.1);
      case JovianSymbol.planet:
        disk(12, 12, 9.1, _sky);
        c.drawOval(const Rect.fromLTWH(8, 3.1, 8, 17.8), _paint(_blue, 1.4));
        stroke([3, 12, 21, 12], _blue, 1.4);
      case JovianSymbol.outfit:
        shape([
          8,
          3,
          10.5,
          5,
          13.5,
          5,
          16,
          3,
          22.3,
          7.7,
          19,
          12.2,
          17.1,
          10.6,
          17.1,
          21,
          6.9,
          21,
          6.9,
          10.6,
          5,
          12.2,
          1.7,
          7.7,
        ], _jade);
        if (on) heart(12, 12, 3.2, _cream);
      case JovianSymbol.folder:
        shape([2, 5, 9, 5, 11.5, 7.5, 21, 7.5, 21, 19.6, 2, 19.6], _cocoa);
        shape([2, 10, 22, 10, 20, 20, 3.6, 20], _honey);
      case JovianSymbol.id:
      case JovianSymbol.file:
      case JovianSymbol.plan:
        tilt(s == JovianSymbol.file ? -.09 : 0, () {
          box(4, 2.7, 16, 18.7, 2.3, s == JovianSymbol.id ? _honey : _cream);
          if (s == JovianSymbol.id) {
            person(10, 9.7, 2.5, _red, _cocoa);
            stroke([15.8, 10, 17.5, 10], _cocoa);
            stroke([15.8, 13, 17.5, 13], _cocoa);
          } else {
            stroke([7.7, 7.8, 15.7, 7.8], _red, 1.75);
            stroke([7.7, 12, 16.3, 12], _cocoa, 1.45);
            stroke([7.7, 16, 12.7, 16], _cocoa, 1.45);
            if (s == JovianSymbol.plan) {
              box(8, 1.45, 8, 3.35, 1.2, _jade);
            }
          }
        });
      case JovianSymbol.book:
        path(
          Path()
            ..moveTo(2, 4.75)
            ..quadraticBezierTo(8, 3, 12, 6.4)
            ..quadraticBezierTo(16, 3, 22, 4.75)
            ..lineTo(22, 19)
            ..quadraticBezierTo(16, 17.4, 12, 20.5)
            ..quadraticBezierTo(8, 17.4, 2, 19)
            ..close(),
          _honey,
        );
        stroke([12, 6.4, 12, 20], _cocoa, 1.4);
        if (on) shape([15.5, 4.7, 19, 4.1, 19, 12, 17.2, 10.5, 15.5, 12], _red);
      case JovianSymbol.calendar:
      case JovianSymbol.week:
        box(2.8, 4.7, 18.4, 16.3, 2.3, _cream);
        if (on) box(2.8, 4.7, 18.4, 5.2, 1.1, _red);
        stroke([3.3, 9.35, 20.7, 9.35], _red, 1.35);
        for (final x in [7.4, 16.6]) {
          stroke([x, 2.5, x, 6.35], _cocoa, 1.9);
        }
        for (final x in [7.6, 12.0, 16.4]) {
          dot(x, 13, 1.05, _cocoa);
          dot(x, 17, 1.05, x == 12 ? _red : _honey);
        }
      case JovianSymbol.schedule:
      case JovianSymbol.history:
        if (s == JovianSymbol.history) {
          arc(12.5, 12.2, 8.7, 3.72, 9.08, _cocoa, on ? 2.6 : 1.75);
          stroke([2.4, 4.25, 3, 9.2, 7.8, 8.8], _red, 1.8);
        } else {
          disk(12, 12, 9.25, _honey);
          if (on) disk(12, 12, 7.2, _cream);
        }
        stroke([12.2, 7.2, 12.2, 12.55, 15.85, 15.1], _red, 1.85);
      case JovianSymbol.gift:
        box(4, 9, 16, 12, 1.55, _honey);
        box(2.15, 6.8, 19.7, 4.3, 1, _red);
        stroke([12, 7, 12, 21], _paper, on ? 2.8 : 1.4);
        path(
          Path()
            ..moveTo(12, 7)
            ..cubicTo(1, 6.8, 8, -3.5, 12, 7)
            ..cubicTo(23, 6.8, 16, -3.5, 12, 7),
          _red,
          1.4,
        );
      case JovianSymbol.wallet:
        tilt(-.15, () => box(4.25, 4.15, 14, 11, 1.6, _jade));
        box(2.3, 6.7, 18.9, 14, 2.9, _cocoa);
        box(13.5, 10.6, 8.2, 5.85, 2.4, _honey);
        dot(16.6, 13.55, .93, _cocoa);
      case JovianSymbol.coins:
        disk(12, 12, 9.6, _honey);
        if (on) disk(12, 12, 7.45, _cream);
        stroke([8.4, 7.1, 12, 11, 15.6, 7.1], _red);
        stroke([8.6, 12, 15.4, 12], _red, 1.4);
        stroke([8.6, 15, 15.4, 15], _red, 1.4);
        stroke([12, 11, 12, 17.7], _red);
      case JovianSymbol.love:
        heart(12.2, 7.25, 5.5, _rose);
        path(
          Path()
            ..moveTo(2, 16)
            ..lineTo(6, 13.8)
            ..lineTo(13.4, 15)
            ..quadraticBezierTo(15, 15.3, 13.6, 17.5)
            ..lineTo(20, 14.75)
            ..quadraticBezierTo(23.1, 14.4, 21.35, 17.6)
            ..lineTo(13, 21.45)
            ..lineTo(2, 19)
            ..close(),
          _honey,
        );
      case JovianSymbol.compass:
        disk(12, 12, 9.6, _sky);
        shape([16.8, 6.9, 14, 14, 7.1, 17.1, 10, 10], _red);
        if (on) shape([14, 14, 7.1, 17.1, 10, 10], _paper);
      case JovianSymbol.image:
      case JovianSymbol.addImage:
        box(2.5, 3.8, 19, 16.4, 2.35, _sky);
        if (on)
          disk(8.2, 9, 2.2, _honey);
        else
          dot(8.2, 9, 1.55, _cocoa);
        if (on)
          shape([
            3.25,
            17,
            8,
            13,
            11,
            15.4,
            16,
            10.6,
            21,
            16,
            21,
            19.7,
            3.25,
            19.7,
          ], _jade);
        else
          stroke([3, 17.2, 8, 13, 11, 15.4, 16, 10.6, 21, 16], _jade, 1.35);
        if (s == JovianSymbol.addImage) badge(18.9, 5.1, true);
      case JovianSymbol.photo:
        box(7, 3.3, 10, 5, 1.8, _red);
        box(2, 6.2, 20, 13.9, 2.55, _honey);
        if (on) box(2, 6.2, 20, 5.6, 1.05, _cream);
        disk(12, 13.1, 4.55, _cocoa);
        if (on) disk(10.85, 11.95, 1.35, _paper);
        dot(18.5, 8.9, .98, _red);
      case JovianSymbol.phone:
        path(
          Path()
            ..moveTo(3, 4)
            ..lineTo(7, 2.7)
            ..quadraticBezierTo(8, 2.5, 8.4, 4)
            ..lineTo(10.1, 8)
            ..lineTo(7.7, 10.5)
            ..quadraticBezierTo(9.6, 14.25, 13.6, 16.25)
            ..lineTo(16.25, 13.9)
            ..lineTo(21, 15.9)
            ..quadraticBezierTo(22, 16.7, 20.25, 20.9)
            ..cubicTo(15.1, 24, 0, 11, 3, 4)
            ..close(),
          _red,
        );
        if (on) stroke([14, 5, 16, 5.5, 18.4, 7.8, 19, 10], _honey, 2.4);
      case JovianSymbol.video:
      case JovianSymbol.videoOff:
        box(2, 5.1, 13.3, 13.8, 2.5, _honey);
        shape([15.5, 9.9, 21.8, 6, 21.8, 18, 15.5, 14.1], _red);
        if (s == JovianSymbol.videoOff) stroke([3, 2, 21, 22], _cocoa, 2);
      case JovianSymbol.player:
        box(2, 5, 20, 14, 2.1, _red);
        shape([10, 8.55, 15.9, 12, 10, 15.45], _cream);
      case JovianSymbol.mic:
      case JovianSymbol.micOff:
        box(8.7, 2, 6.6, 12.3, 3.3, _red);
        arc(12, 10.9, 6.65, 0, math.pi, _cocoa);
        stroke([12, 17.65, 12, 21.7], _cocoa);
        stroke([8.8, 21.7, 15.2, 21.7], _cocoa);
        if (s == JovianSymbol.micOff) stroke([3, 2, 21, 21], _cocoa, 1.95);
      case JovianSymbol.sound:
        shape([2.7, 9, 6.5, 9, 12, 4, 12, 20, 6.5, 15, 2.7, 15], _blue);
        arc(11, 12, 6, -.75, .75, _red);
        arc(11, 12, 10, -.75, .75, _red);
      case JovianSymbol.music:
        disk(6.15, 17.35, 3.3, _red);
        disk(17, 15.4, 3.3, _honey);
        stroke(
          [9.4, 17, 9.4, 5.5, 20.25, 3.45, 20.25, 15.4],
          _cocoa,
          on ? 2.55 : 1.6,
        );
      case JovianSymbol.wave:
      case JovianSymbol.bars:
        for (var j = 0; j < 5; j++) {
          final h = const [3.3, 6.6, 8.45, 5.5, 3.55][j];
          stroke(
            [
              4.0 + j * 4,
              12 - h,
              4.0 + j * 4,
              s == JovianSymbol.bars ? 20 : 12 + h,
            ],
            j.isEven ? _honey : _red,
            on ? 3 : 1.75,
          );
        }
      case JovianSymbol.pin:
        tilt(.55, () {
          shape([
            6,
            3,
            18,
            3,
            16,
            6,
            16,
            11,
            19.4,
            14.6,
            4.6,
            14.6,
            8,
            11,
            8,
            6,
          ], _red);
          stroke([12, 14.6, 12, 22], _cocoa);
        });
      case JovianSymbol.bookmark:
        shape([5, 3, 19, 3, 19, 21, 12, 16.4, 5, 21], _honey);
        if (on) heart(12, 9.9, 4.15, _red);
      case JovianSymbol.place:
        path(
          Path()
            ..moveTo(12, 22)
            ..cubicTo(8, 18, 4, 14, 4, 10)
            ..cubicTo(4, -.4, 20, -.4, 20, 10)
            ..quadraticBezierTo(20, 14, 12, 22)
            ..close(),
          _red,
        );
        disk(12, 9.8, 3, _cream);
      case JovianSymbol.face:
        disk(12, 12, 9.35, _honey);
        smile(12, 11, 3.3);
      case JovianSymbol.pigment:
        path(
          Path()
            ..moveTo(11.2, 21)
            ..cubicTo(-1, 21, -.6, 2.6, 12, 2.6)
            ..cubicTo(23.5, 2.6, 24.7, 15.2, 17.1, 14.5)
            ..quadraticBezierTo(12.7, 13.85, 14.4, 17.6)
            ..quadraticBezierTo(15.75, 21, 11.2, 21)
            ..close(),
          _cream,
        );
        dot(6.9, 12.9, 1.45, _red);
        dot(8.7, 7.95, 1.45, _honey);
        dot(14, 6.9, 1.45, _jade);
        dot(18, 10, 1.45, _blue);
      case JovianSymbol.sliders:
        for (int i = 0; i < 3; i++) {
          final y = 5.25 + i * 6.75;
          stroke([3, y, 21, y], _cocoa, 1.45);
          dot(i == 1 ? 16 : 8, y, 2.52, i == 1 ? _red : _honey);
        }
      case JovianSymbol.bell:
        shape([2, 9, 8, 8, 18, 3, 18, 18, 7, 14, 2, 14], _red);
        stroke([7, 15, 8.5, 20, 11.5, 20], _cocoa, 2);
        stroke([21, 9, 21, 12], _honey, 2);
      case JovianSymbol.ticket:
        tilt(-.16, () {
          path(
            Path()
              ..moveTo(2, 5)
              ..lineTo(22, 5)
              ..lineTo(22, 10)
              ..cubicTo(18, 10, 18, 14, 22, 14)
              ..lineTo(22, 19)
              ..lineTo(2, 19)
              ..lineTo(2, 14)
              ..cubicTo(6, 14, 6, 10, 2, 10)
              ..close(),
            _honey,
          );
          stroke([14.8, 6, 14.8, 18], _red, 1.35);
        });
      case JovianSymbol.pen:
        tilt(.7, () {
          box(9, 1.7, 6, 16.5, 1.2, _red);
          shape([9, 18.25, 12, 22.55, 15, 18.25], _cocoa);
          stroke([9.3, 6, 14.7, 6], _cream, 1.55);
        });
      case JovianSymbol.chair:
        box(4.5, 4, 15, 12, 3.5, _honey);
        path(
          Path()
            ..moveTo(2, 10)
            ..lineTo(6, 10)
            ..lineTo(6, 14)
            ..lineTo(18, 14)
            ..lineTo(18, 10)
            ..lineTo(22, 10)
            ..lineTo(22, 19)
            ..lineTo(2, 19)
            ..close(),
          _red,
        );
        stroke([5, 19, 5, 21], _cocoa);
        stroke([19, 19, 19, 21], _cocoa);
      case JovianSymbol.bulb:
        path(
          Path()
            ..moveTo(9, 17)
            ..cubicTo(9, 14, 4.8, 14, 4.8, 9)
            ..cubicTo(4.8, 0, 19.2, 0, 19.2, 9)
            ..cubicTo(19.2, 14, 15, 14, 15, 17)
            ..close(),
          _honey,
        );
        stroke([9.1, 20.25, 14.9, 20.25], _cocoa, 2.4);
        stroke([9, 9, 12, 12, 15, 9], _red, 1.35);
      case JovianSymbol.bolt:
        shape([
          12.8,
          1.8,
          4.5,
          13.35,
          11,
          13.35,
          9,
          22.1,
          20,
          9.75,
          13.1,
          9.75,
          16.3,
          1.8,
        ], _honey);
      case JovianSymbol.leaf:
        path(
          Path()
            ..moveTo(5, 18.7)
            ..cubicTo(-.8, 6, 13, 6.5, 20.7, 2.7)
            ..quadraticBezierTo(22, 23, 5, 18.7)
            ..close(),
          _jade,
        );
        stroke([2.6, 21.4, 14.8, 10], _cocoa, 1.5);
      case JovianSymbol.flame:
        path(
          Path()
            ..moveTo(10, 2)
            ..cubicTo(11, 7, -2, 16, 9, 21)
            ..cubicTo(21, 25, 23, 11, 17, 7)
            ..lineTo(15, 10)
            ..quadraticBezierTo(14, 5, 10, 2)
            ..close(),
          _red,
        );
        if (on) disk(12, 16.7, 4, _honey);
      case JovianSymbol.water:
      case JovianSymbol.wind:
        for (var j = 0; j < 3; j++) {
          final y = 6.4 + 5.55 * j;
          path(
            Path()
              ..moveTo(2.4, y)
              ..cubicTo(9, y - 5, 14, y + 5, 21.6, y),
            j == 1 ? _jade : _blue,
            on ? 2.7 : 1.65,
          );
        }
      case JovianSymbol.horizon:
      case JovianSymbol.mountains:
        disk(16.4, 6.1, 3.35, _honey);
        shape([
          1.7,
          19.5,
          9.5,
          6.85,
          14.1,
          14.2,
          17.55,
          11.6,
          22.3,
          19.5,
        ], _jade);
      case JovianSymbol.science:
        shape([
          9.4,
          3.3,
          14.6,
          3.3,
          14.6,
          10,
          21,
          20.5,
          3,
          20.5,
          9.4,
          10,
        ], _sky);
        stroke([7.25, 3.15, 16.75, 3.15], _cocoa);
        stroke([7.4, 14.1, 16.6, 14.1], _blue);
      case JovianSymbol.law:
        stroke([12, 2, 12, 21], _cocoa);
        stroke([7.4, 21, 16.6, 21], _cocoa);
        stroke([3, 6, 21, 6], _red);
        for (final x in [5.3, 18.7]) {
          shape([x, 6.6, x - 3.6, 15, x + 3.6, 15], _honey);
        }
      case JovianSymbol.study:
        box(6, 10, 12, 8.5, 2.15, _honey);
        shape([1.5, 8.3, 12, 3.3, 22.5, 8.3, 12, 13.7], _cocoa);
        stroke([22, 9, 22, 16], _red);
      case JovianSymbol.walking:
        disk(14, 4, 2.2, _honey);
        stroke([6, 12, 8, 8.5, 12.4, 8, 16, 12, 19.4, 12], _red);
        stroke([12, 8.4, 10, 14.25, 14.35, 16.25, 16.3, 21.3], _blue, 2.2);
        stroke([10, 14.25, 8, 19, 4.7, 21.1], _blue);
      case JovianSymbol.grid:
        for (int j = 0; j < 4; j++) {
          box(
            3.0 + 10 * (j % 2),
            3.0 + 10 * (j ~/ 2),
            7.9,
            7.9,
            2.35,
            const [_red, _honey, _jade, _blue][j],
          );
        }
      case JovianSymbol.link:
        path(
          Path()
            ..moveTo(12, 12)
            ..cubicTo(-1, 27, -1, -3, 12, 12)
            ..cubicTo(25, 27, 25, -3, 12, 12),
          _red,
          on ? 3 : 1.9,
        );
      case JovianSymbol.puzzle:
        path(
          Path()
            ..moveTo(3, 6)
            ..lineTo(9, 6)
            ..cubicTo(7, -.3, 16, -.3, 14, 6)
            ..lineTo(18.3, 6)
            ..lineTo(18.3, 11)
            ..cubicTo(23.8, 9, 23.8, 17, 18.3, 15.2)
            ..lineTo(18.3, 20.5)
            ..lineTo(3, 20.5)
            ..lineTo(3, 15.2)
            ..cubicTo(9, 17, 9, 9, 3, 11)
            ..close(),
          _jade,
        );
      case JovianSymbol.shield:
        path(
          Path()
            ..moveTo(12, 2)
            ..lineTo(20.5, 5.3)
            ..quadraticBezierTo(21, 18.2, 12, 22)
            ..quadraticBezierTo(3, 18.2, 3.5, 5.3)
            ..close(),
          _jade,
        );
        stroke([8.2, 11.3, 11.05, 14.1, 15.9, 9.1], _cream, 1.6);
      case JovianSymbol.lock:
        arc(12, 9.2, 5.05, math.pi, math.pi * 2.02, _cocoa, 2);
        box(4.2, 9.3, 15.6, 11.6, 2.35, _honey);
        stroke([12, 14, 12, 16.4], _cocoa, 2.3);
      case JovianSymbol.device:
        box(5.2, 2, 13.6, 20, 2.5, _blue);
        stroke([10.4, 18.8, 13.6, 18.8], _paper);
      case JovianSymbol.eye:
      case JovianSymbol.eyeOff:
        path(
          Path()
            ..moveTo(1.6, 12)
            ..quadraticBezierTo(12, -1.4, 22.4, 12)
            ..quadraticBezierTo(12, 25.4, 1.6, 12)
            ..close(),
          _cream,
        );
        disk(12, 12, 3.45, _cocoa);
        if (s == JovianSymbol.eyeOff) stroke([3, 2.6, 21, 21.4], _red, 2);
      case JovianSymbol.gear:
        for (int j = 0; j < 8; j++) {
          tilt(
            j * math.pi / 4,
            () => stroke([12, 2, 12, 4.2], _red, on ? 3.45 : 2.2),
          );
        }
        disk(12, 12, 7.55, _red);
        disk(12, 12, 3.22, _honey);
      case JovianSymbol.auto:
        disk(12, 12, 9.4, _blue);
        stroke([7.7, 16.8, 12, 7, 16.3, 16.8], _cream);
        stroke([9.35, 13.6, 14.65, 13.6], _cream);
      case JovianSymbol.search:
      case JovianSymbol.emptySearch:
        disk(10.4, 10.4, 7.15, _sky);
        stroke([15.8, 15.8, 21, 21], _cocoa, on ? 3.5 : 2);
        if (s == JovianSymbol.emptySearch) stroke([8, 10.4, 12.8, 10.4], _red);
      case JovianSymbol.radar:
        disk(12, 12, 9.4, _red);
        disk(12, 12, 5.4, _cream);
        dot(12, 12, 1.8, _red);
      case JovianSymbol.network:
        stroke([6.5, 16.2, 12, 7.5, 17.5, 16.2], _cocoa);
        disk(12, 5, 3.15, _red);
        disk(5.3, 18.2, 3.15, _honey);
        disk(18.7, 18.2, 3.15, _blue);
      case JovianSymbol.timeline:
        stroke([3, 18, 9, 11, 14, 14, 21, 5], _jade, 2);
        dot(21, 5, 2.15, _red);
      case JovianSymbol.stone:
        shape([12, 2, 20.8, 7, 20.8, 17, 12, 22, 3.2, 17, 3.2, 7], _honey);
        dot(12, 12, 2, _red);
      case JovianSymbol.info:
        disk(12, 12, 9.3, _blue);
        dot(12, 7.3, 1.28, _cream);
        stroke([12, 11.25, 12, 16.75], _cream, 2.1);
      case JovianSymbol.scan:
      case JovianSymbol.qr:
        for (int j = 0; j < 4; j++) {
          tilt(j * math.pi / 2, () => stroke([3, 8, 3, 3, 8, 3], _cocoa, 2));
        }
        if (s == JovianSymbol.scan)
          stroke([6, 12, 18, 12], _red);
        else {
          box(7.5, 7.5, 3, 3, .25, _cocoa);
          box(13.5, 13.5, 3, 3, .25, _red);
          dot(8.75, 15.4, 1.65, _cocoa);
          dot(15.3, 8.9, 1.65, _cocoa);
        }
      case JovianSymbol.export:
        stroke([7.4, 9, 4.6, 9, 4.6, 21, 19.4, 21, 19.4, 9, 16.6, 9], _blue);
        stroke([12, 14.6, 12, 2.3], _red);
        stroke([7.9, 6.45, 12, 2.3, 16.1, 6.45], _red);
      case JovianSymbol.share:
        stroke([15.65, 6.25, 7.5, 10.6], _cocoa);
        stroke([7.5, 13.4, 15.65, 17.75], _cocoa);
        disk(5.25, 12, 2.7, _red);
        disk(18.3, 5.1, 2.7, _honey);
        disk(18.3, 18.9, 2.7, _jade);
      case JovianSymbol.copy:
        stroke([4, 16, 3, 16, 3, 2.6, 15, 2.6, 15, 4], _cocoa);
        box(7.4, 6.6, 13.4, 14.7, 1.6, _cream);
        stroke([10.6, 11, 17.5, 11], _red, 1.35);
        stroke([10.6, 15, 15.9, 15], _red, 1.35);
      case JovianSymbol.clip:
        tilt(.67, () {
          path(
            Path()
              ..moveTo(17, 8)
              ..lineTo(17, 16)
              ..cubicTo(17, 24, 6, 24, 6, 16)
              ..lineTo(6, 6)
              ..cubicTo(6, .3, 14, .3, 14, 6)
              ..lineTo(14, 16)
              ..cubicTo(14, 18.6, 10, 18.6, 10, 16)
              ..lineTo(10, 7),
            _cocoa,
            1.7,
          );
        });
      case JovianSymbol.finger:
        for (int j = 0; j < 3; j++) {
          arc(12, 12, 9.0 - 3 * j, 2.7, 6.6, j == 1 ? _red : _cocoa, 1.4);
        }
        stroke([12, 12, 11, 18, 9, 21], _cocoa);
        stroke([17, 15, 16, 19], _red);
      case JovianSymbol.filter:
        shape([2.4, 4.2, 21.6, 4.2, 14, 12.6, 14, 19, 10, 21, 10, 12.6], _blue);
      case JovianSymbol.flag:
        stroke([5, 3, 5, 21], _cocoa, 2);
        shape([5, 4, 20, 4, 16, 9, 20, 14, 5, 14], _red);
      case JovianSymbol.broadcast:
        dot(5.25, 18.75, 2.2, _red);
        arc(4, 20, 9, -math.pi / 2, 0, _honey, 2.1);
        arc(4, 20, 16, -math.pi / 2, 0, _red, 2.1);
      case JovianSymbol.send:
        shape([2, 4, 22, 12, 2, 20, 5, 12], _blue);
        stroke([5, 12, 13, 12], _cream);
      case JovianSymbol.reply:
        path(
          Path()
            ..moveTo(3, 11)
            ..quadraticBezierTo(21, 8.5, 21, 19),
          _red,
          1.85,
        );
        stroke([9, 5, 3, 11, 9, 17], _red, 1.85);
      case JovianSymbol.menu:
        stroke([3.5, 5.8, 20.5, 5.8], _cocoa, 1.85);
        stroke([3.5, 12, 16, 12], _red, 1.85);
        stroke([3.5, 18.2, 20.5, 18.2], _cocoa, 1.85);
      case JovianSymbol.dots:
        for (final x in [5.0, 12.0, 19.0]) {
          dot(x, 12, 1.75, x == 12 ? _red : _cocoa);
        }
      case JovianSymbol.x:
        stroke([5.7, 5.7, 18.3, 18.3], _red, 1.97);
        stroke([18.3, 5.7, 5.7, 18.3], _red, 1.97);
      case JovianSymbol.plusCircle:
      case JovianSymbol.plusBox:
      case JovianSymbol.plus:
        if (s == JovianSymbol.plusCircle) disk(12, 12, 9.35, _red);
        if (s == JovianSymbol.plusBox) box(2.9, 2.9, 18.2, 18.2, 4, _red);
        final p = s == JovianSymbol.plus ? 4.6 : 7.45;
        stroke([p, 12, 24 - p, 12], _cream, 1.95);
        stroke([12, p, 12, 24 - p], _cream, 1.95);
      case JovianSymbol.check:
        stroke([3.95, 12.2, 9.55, 17.7, 20.5, 6.5], _jade, 2.5);
      case JovianSymbol.radio:
        disk(12, 12, 9.2, _jade);
        disk(12, 12, 4.1, _paper);
      case JovianSymbol.circle:
        disk(12, 12, 9.3, _cocoa);
      case JovianSymbol.refresh:
        arc(12, 12, 8, .05, 5.62, _jade, 1.95);
        stroke([18.65, 2.85, 18.65, 7.4, 14.05, 7.4], _red, 1.95);
      case JovianSymbol.stop:
        box(5.4, 5.4, 13.2, 13.2, 2.5, _red);
      case JovianSymbol.pause:
        stroke([8, 5, 8, 19], _red, 3.3);
        stroke([16, 5, 16, 19], _red, 3.3);
      case JovianSymbol.playCircle:
        disk(12, 12, 9.7, _honey);
        shape([10, 7.35, 16.5, 12, 10, 16.65], _paper);
      case JovianSymbol.play:
        shape([6.45, 3.8, 19.9, 12, 6.45, 20.2], _red);
      case JovianSymbol.up:
      case JovianSymbol.down:
      case JovianSymbol.prev:
      case JovianSymbol.next:
        tilt(
          s == JovianSymbol.up
              ? -math.pi / 2
              : s == JovianSymbol.down
              ? math.pi / 2
              : s == JovianSymbol.prev
              ? math.pi
              : 0,
          () => stroke([9.2, 6, 15.1, 12, 9.2, 18], _cocoa, 2.05),
        );
      case JovianSymbol.right:
      case JovianSymbol.left:
      case JovianSymbol.north:
      case JovianSymbol.south:
      case JovianSymbol.diagonal:
        tilt(
          s == JovianSymbol.left
              ? math.pi
              : s == JovianSymbol.north
              ? -math.pi / 2
              : s == JovianSymbol.south
              ? math.pi / 2
              : s == JovianSymbol.diagonal
              ? -math.pi / 4
              : 0,
          () {
            stroke([3.75, 12, 20.25, 12], _cocoa, 1.9);
            stroke([13.3, 5.25, 20.25, 12, 13.3, 18.75], _cocoa, 1.9);
          },
        );
      case JovianSymbol.swap:
        stroke([3, 8, 21, 8, 17, 4], _red);
        stroke([21, 16, 3, 16, 7, 20], _blue);
    }
  }
}
