part of 'zodiac_emblem.dart';

const _greenInk = Color(0xff355847);
const _sage = Color(0xff72ac87);
const _lime = Color(0xffa9d495);
const _yellow = Color(0xffffce5a);
const _coral = Color(0xfff58e87);
const _pink = Color(0xffffb1aa);
const _roseInk = Color(0xff853e3b);
const _ivory = Color(0xfffff6d6);
const _ochre = Color(0xff96572b);
const _ice = Color(0xffd7f7ff);
const _blueInk = Color(0xff3d6684);

class _GardenPen {
  _GardenPen(this.canvas, this.dark, [this.motion]);
  final Canvas canvas;
  final bool dark;
  final _GardenMotion? motion;
  int _slot = 0;
  double get _next => motion?.value(_slot++) ?? 0;

  Color get paper => dark ? const Color(0xfff0dec8) : const Color(0xfffffdf6);
  Color get edge => dark ? const Color(0xffffdfa6) : const Color(0xff835038);

  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  void fill(Path path, Color color) =>
      canvas.drawPath(path, _fill..color = color);

  void dot(double x, double y, double r, Color color) =>
      canvas.drawCircle(Offset(x, y), r, _fill..color = color);

  void stroke(Path path, Color color, double width) => canvas.drawPath(
    path,
    _stroke
      ..color = color
      ..strokeWidth = width,
  );

  void outline(Path path, Color color, Color ink, [double width = 1]) {
    fill(path, color);
    stroke(path, ink, width);
  }

  void place(
    double x,
    double y,
    double scale, {
    double angle = 0,
    required double swing,
    double bloom = 0,
  }) {
    final turn = _next;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle + swing * turn);
    canvas.scale(scale * (1 + bloom * turn.abs()));
  }

  static final _spark = Path()
    ..moveTo(0, -5)
    ..quadraticBezierTo(.65, -.6, 4.15, 0)
    ..quadraticBezierTo(.9, .5, -.4, 5)
    ..quadraticBezierTo(-1.05, .55, -4.2, 0)
    ..quadraticBezierTo(-.9, -1.15, 0, -5)
    ..close();

  void star(double x, double y, double radius, [Color color = _yellow]) {
    final drift = _next;
    final glint = _next;
    canvas.save();
    canvas.translate(x + 1.3 * glint, y + 3.1 * drift);
    canvas.rotate(.37 * drift - .18 * glint);
    canvas.scale(radius / 5 * (1 + .36 * glint - .08 * drift));
    outline(_spark, Color.lerp(color, paper, .24 + .20 * glint)!, edge, .94);
    canvas.restore();
  }

  static final _blade = Path()
    ..moveTo(0, 0)
    ..cubicTo(-6, -3, -4, -10, -1, -12.3)
    ..cubicTo(3, -10, 5, -3, 0, 0)
    ..close();

  static final _vein = Path()
    ..moveTo(.1, -.7)
    ..lineTo(-.5, -6.4);

  void leaf(
    double x,
    double y,
    double length,
    double angle, [
    Color color = _lime,
    Color ink = _greenInk,
  ]) {
    place(x, y, length / 12, angle: angle, swing: .135);
    outline(_blade, color, ink, 1.03);
    stroke(_vein, ink, .83);
    canvas.restore();
  }

  static final _petals = Path()
    ..moveTo(-2.7, -3.7)
    ..cubicTo(-2.7, -8.4, 3.6, -8.6, 3, -3.6)
    ..cubicTo(7.8, -6.6, 10, 0, 4.4, 1.1)
    ..cubicTo(9, 5.2, 2.5, 9, 0, 4.2)
    ..cubicTo(-2.9, 9.8, -9.3, 4.4, -4.2, .6)
    ..cubicTo(-9.8, -.9, -7.3, -7.3, -2.7, -3.7)
    ..close();

  void daisy(double x, double y, double radius, Color color) {
    place(x, y, radius / 7, swing: .68, bloom: .095);
    outline(_petals, color, _roseInk, 1.04);
    dot(.1, .1, 2.4, _roseInk);
    dot(.1, .1, 1.65, _yellow);
    canvas.restore();
  }

  static final _bell = Path()
    ..moveTo(0, 0)
    ..cubicTo(-5.5, 0, -3.1, 4.4, -6, 7.2)
    ..quadraticBezierTo(-5, 10.5, -2, 8.8)
    ..quadraticBezierTo(.1, 11.7, 2.2, 8.7)
    ..quadraticBezierTo(5.5, 10, 6, 7)
    ..cubicTo(3, 5, 5, 0, 0, 0)
    ..close();

  void bell(double x, double y, double size, double tilt) {
    place(x, y, size / 10, angle: tilt, swing: .32);
    dot(.3, 10, 1.8, _ochre);
    dot(.3, 10, 1.15, _yellow);
    outline(_bell, paper, _greenInk);
    stroke(
      Path()
        ..moveTo(-.2, 1.6)
        ..quadraticBezierTo(-2, 2, -2.4, 5.4),
      _lime,
      1.25,
    );
    canvas.restore();
  }

  static final _fourPetals = Path()
    ..moveTo(0, -1.5)
    ..cubicTo(3, -6.3, 6.6, -2.3, 1.55, 0)
    ..cubicTo(6.2, 2.7, 2.5, 6.5, 0, 1.6)
    ..cubicTo(-3.2, 6.4, -6.2, 2.5, -1.5, 0)
    ..cubicTo(-6.7, -3, -2.4, -6, 0, -1.5)
    ..close();

  void floret(
    double x,
    double y,
    double size,
    Color color,
    Color ink, [
    double tilt = 0,
  ]) {
    place(x, y, size / 4, angle: tilt, swing: .68, bloom: .10);
    outline(_fourPetals, color, ink, .75);
    dot(0, 0, .9, ink);
    dot(0, 0, .65, _ivory);
    canvas.restore();
  }

  void hydrangea(double x, double y, double scale) {
    const ink = Color(0xff52527e);
    place(x, y, scale, swing: .14);
    floret(-4.8, -1.6, 4.75, const Color(0xffb8ceff), ink, .6);
    floret(1.5, -5.8, 4.8, const Color(0xffffcff0), ink, .16);
    floret(5.2, .4, 5.2, const Color(0xffac98ee), ink, .7);
    floret(-2, 4.3, 5.8, const Color(0xffa5e3fa), ink, .26);
    canvas.restore();
  }

  static final _lotusPetal = Path()
    ..moveTo(0, 0)
    ..cubicTo(-4.4, -2.7, -3.4, -8.2, .15, -11)
    ..cubicTo(3.8, -7.3, 4.1, -2.1, 0, 0)
    ..close();

  void lotus(double x, double y, double scale, double angle) {
    place(x, y, scale, angle: angle, swing: .245, bloom: .07);
    for (final turn in [-1.16, 1.16, -.60, .60, 0.0]) {
      canvas.save();
      canvas.rotate(turn);
      outline(
        _lotusPetal,
        turn == 0
            ? const Color(0xffffdcde)
            : turn.abs() > .9
            ? _coral
            : _pink,
        _roseInk,
        .85,
      );
      canvas.restore();
    }
    dot(0, -1.6, 2, _roseInk);
    dot(0, -1.7, 1.27, _yellow);
    canvas.restore();
  }

  static final _sunPetal = Path()
    ..moveTo(-1.4, -2.8)
    ..quadraticBezierTo(-3.8, -6.8, .15, -9.65)
    ..quadraticBezierTo(3.7, -6.1, 1.42, -2.8)
    ..close();

  void sunflower(double x, double y, double size) {
    place(x, y, size / 10, swing: .61, bloom: .095);
    for (var i = 0; i < 10; i++) {
      outline(
        _sunPetal,
        i.isEven ? _yellow : const Color(0xffffb43f),
        _ochre,
        .72,
      );
      canvas.rotate(math.pi / 5);
    }
    dot(0, 0, 4.55, _ochre);
    dot(0, 0, 3.5, const Color(0xffb96e35));
    for (final (dx, dy) in [(-1.35, -1.1), (1.25, -1.1), (.0, 1.35)]) {
      dot(dx, dy, .7, _yellow);
    }
    canvas.restore();
  }

  static final _grain = Path()
    ..moveTo(0, 0)
    ..cubicTo(-3.1, -.8, -5.1, -4, -5, -7)
    ..quadraticBezierTo(1, -5.9, 0, 0)
    ..close();

  void wheat(double x, double y, double scale, double tilt) {
    place(x, y, scale, angle: tilt, swing: .16);
    stroke(
      Path()
        ..moveTo(0, 1)
        ..quadraticBezierTo(0, -7, .3, -18),
      _ochre,
      1.25,
    );
    for (var i = 0; i < 3; i++) {
      for (final side in [-1.0, 1.0]) {
        canvas.save();
        canvas.translate(.1 * i, -4.25 * i - 3 + side * .52);
        canvas.scale(side, 1);
        outline(
          _grain,
          side > 0 ? _yellow : const Color(0xffffe696),
          _ochre,
          .8,
        );
        canvas.restore();
      }
    }
    canvas.translate(.37, -15);
    canvas.rotate(.65);
    outline(_grain, _yellow, _ochre, .8);
    canvas.restore();
  }

  static final _maple = Path()
    ..moveTo(.1, -10)
    ..lineTo(2.8, -4.5)
    ..lineTo(4.6, -5.8)
    ..lineTo(4, -.8)
    ..lineTo(8.8, -3.4)
    ..lineTo(8.1, -.3)
    ..lineTo(10.2, -.2)
    ..lineTo(5.8, 4.4)
    ..lineTo(6.8, 6.6)
    ..lineTo(.1, 5.3)
    ..lineTo(-6.6, 6.8)
    ..lineTo(-5.9, 4.5)
    ..lineTo(-10, 0)
    ..lineTo(-7.7, -.2)
    ..lineTo(-8.4, -3.4)
    ..lineTo(-4, -.6)
    ..lineTo(-4.3, -5.3)
    ..lineTo(-2.4, -4.1)
    ..close();
  static final _ribs = Path()
    ..moveTo(.2, 9.6)
    ..lineTo(0, -4.4)
    ..moveTo(-5.2, .65)
    ..lineTo(0, 3.6)
    ..lineTo(5.3, .27);

  void maple(double x, double y, double scale, double angle, Color color) {
    place(x, y, scale, angle: angle, swing: .43);
    outline(_maple, color, _roseInk, 1.08);
    stroke(_ribs, _roseInk, .9);
    canvas.restore();
  }

  static final _holly = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-1.2, -4, -4.6, -4.9)
    ..quadraticBezierTo(-2.6, -7.4, -4, -10)
    ..quadraticBezierTo(-1.1, -10.1, 0, -14)
    ..quadraticBezierTo(.9, -10.6, 3.8, -9.9)
    ..quadraticBezierTo(2.6, -7, 4.5, -4.9)
    ..quadraticBezierTo(1.1, -4, 0, 0)
    ..close();

  void holly(double x, double y, double scale, double angle) {
    place(x, y, scale, angle: angle, swing: .205);
    for (final side in [-1, 1]) {
      canvas.save();
      canvas.rotate(side * .78);
      outline(_holly, side > 0 ? _sage : _lime, _greenInk);
      stroke(_vein, _greenInk, .8);
      canvas.restore();
    }
    for (final (dx, dy) in [(-3.1, -1.0), (2.8, -2.25), (.45, 3.0)]) {
      dot(dx, dy, 3.9, _roseInk);
      dot(dx, dy, 2.92, const Color(0xfff66963));
      dot(dx - .8, dy - 1, .92, paper);
    }
    canvas.restore();
  }

  static final _pine = Path()
    ..moveTo(0, 0)
    ..lineTo(0, -19)
    ..moveTo(-6, -8)
    ..lineTo(0, -3)
    ..lineTo(5.9, -8.2)
    ..moveTo(-5.6, -12.3)
    ..lineTo(0, -7.35)
    ..lineTo(5.3, -12.1)
    ..moveTo(-4.55, -16.1)
    ..lineTo(0, -11.8)
    ..lineTo(4.25, -16.2);

  void pine(double x, double y, double scale, double angle) {
    place(x, y, scale, angle: angle, swing: .17);
    stroke(_pine, _greenInk, 3.15);
    stroke(_pine, _lime, 1.52);
    dot(-4.3, -15.9, 1.44, paper);
    dot(-.1, -19, 1.4, paper);
    dot(4.3, -16.1, 1.2, paper);
    canvas.restore();
  }

  static final _crystal = Path()
    ..moveTo(0, 0)
    ..lineTo(0, -8.1)
    ..moveTo(-2.15, -6.35)
    ..lineTo(0, -4.22)
    ..lineTo(2.1, -6.35);

  void crystal(double x, double y, double size, {bool floating = false}) {
    final drift = floating ? _next : 0.0;
    place(x + drift * 1.15, y + drift * 2.9, size / 9, swing: .49, bloom: .08);
    for (final (color, weight) in [(_blueInk, 2.6), (_ice, 1.13)]) {
      for (var i = 0; i < 6; i++) {
        stroke(_crystal, color, weight);
        canvas.rotate(math.pi / 3);
      }
    }
    dot(0, 0, 1.85, _blueInk);
    dot(0, 0, 1.15, paper);
    canvas.restore();
  }

  static final _cherryPetal = Path()
    ..moveTo(0, 0)
    ..cubicTo(-5.1, -1.3, -5.2, -8.7, -1.7, -8.2)
    ..lineTo(.05, -6.8)
    ..lineTo(1.45, -8.35)
    ..cubicTo(5.5, -9.1, 4.6, -1.4, 0, 0)
    ..close();

  void cherry(double x, double y, double size) {
    place(x, y, size / 9, swing: .66, bloom: .095);
    for (var i = 0; i < 5; i++) {
      outline(
        _cherryPetal,
        i.isEven ? const Color(0xffffc4d1) : const Color(0xffffdfdc),
        _roseInk,
        .82,
      );
      dot(0, -3.85, .68, _coral);
      canvas.rotate(math.pi * .4);
    }
    dot(0, 0, 2.35, _roseInk);
    dot(0, 0, 1.52, _yellow);
    canvas.restore();
  }
}
