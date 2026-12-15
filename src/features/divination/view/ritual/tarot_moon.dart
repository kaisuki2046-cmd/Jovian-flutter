import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'tarot_lunar_phase.dart';

/// The Moon is independent of the draw count and of the deck's frame clock.
class TarotMoon extends StatefulWidget {
  const TarotMoon({super.key, required this.diameter, required this.dark});
  final double diameter;
  final bool dark;
  @override
  State<TarotMoon> createState() => _TarotMoonState();
}

class _TarotMoonState extends State<TarotMoon> with WidgetsBindingObserver {
  double _phase = tarotLunarPhase(DateTime.now());
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  void _update() => setState(() => _phase = tarotLunarPhase(DateTime.now()));
  void _schedule() {
    _refresh?.cancel();
    _refresh = Timer.periodic(const Duration(minutes: 10), (_) => _update());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _update();
      _schedule();
    } else {
      _refresh?.cancel();
    }
  }

  @override
  void dispose() {
    _refresh?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Center(
      child: SizedBox.square(
        dimension: widget.diameter * .27,
        child: CustomPaint(painter: TarotMoonArt(_phase, widget.dark)),
      ),
    ),
  );
}

class TarotMoonArt extends CustomPainter {
  const TarotMoonArt(this.phase, this.dark);
  final double phase;
  final bool dark;
  static const disc = Rect.fromLTRB(-100, -100, 100, 100);
  static const k = 55.228475;

  // Orthographic projection. Mirror only the terminator as the light wanes,
  // so the engraved lunar features never change sides.
  static Path boundary(double phase, {bool fill = false}) {
    final x = math.cos(2 * math.pi * phase);
    final path = Path()
      ..moveTo(0, -100)
      ..cubicTo(x * k, -100, x * 100, -k, x * 100, 0)
      ..cubicTo(x * 100, k, x * k, 100, 0, 100);
    if (fill) {
      path
        ..cubicTo(k, 100, 100, k, 100, 0)
        ..cubicTo(100, -k, k, -100, 0, -100)
        ..close();
    }
    return phase <= .5
        ? path
        : path.transform(
            (Matrix4.identity()..scaleByDouble(-1, 1, 1, 1)).storage,
          );
  }

  static Paint line(Color ink, double width) => Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  static void glint(Canvas c, double x, double y, double r, Color color) {
    final star = Path()
      ..moveTo(0, -1)
      ..quadraticBezierTo(.08, -.12, .7, 0)
      ..quadraticBezierTo(.08, .12, 0, 1)
      ..quadraticBezierTo(-.08, .12, -.7, 0)
      ..quadraticBezierTo(-.08, -.12, 0, -1);
    c.save();
    c.translate(x, y);
    c.scale(r);
    c.drawPath(star, Paint()..color = color);
    c.restore();
  }

  // Irregular contours so the maria read as engraving rather than round pits.
  static final _ocean = Path()
    ..moveTo(-64, -22)
    ..cubicTo(-78, -35, -62, -58, -46, -57)
    ..cubicTo(-40, -67, -21, -62, -15, -58)
    ..cubicTo(-5, -62, -1, -51, -9, -46)
    ..cubicTo(0, -31, -9, -21, -24, -19)
    ..quadraticBezierTo(-28, -10, -39, -18)
    ..quadraticBezierTo(-52, -10, -46, -4)
    ..cubicTo(-40, 1, -61, 3, -58, 16)
    ..quadraticBezierTo(-74, 27, -79, 8)
    ..quadraticBezierTo(-82, -8, -64, -22);
  static final _sea = Path()
    ..moveTo(22, -48)
    ..cubicTo(33, -60, 55, -49, 50, -34)
    ..cubicTo(69, -27, 63, -14, 54, -8)
    ..cubicTo(63, 5, 51, 8, 45, 4)
    ..quadraticBezierTo(36, 12, 31, 5)
    ..cubicTo(25, -4, 28, -11, 34, -15)
    ..cubicTo(15, -24, 11, -34, 22, -48);
  static final _cuts = Path()
    ..moveTo(-66, -28)
    ..quadraticBezierTo(-69, -51, -46, -54)
    ..moveTo(-40, -57)
    ..quadraticBezierTo(-31, -62, -22, -56)
    ..moveTo(-50, -8)
    ..quadraticBezierTo(-44, -22, -25, -20)
    ..moveTo(18, -35)
    ..quadraticBezierTo(22, -56, 43, -46)
    ..moveTo(35, -15)
    ..quadraticBezierTo(24, -7, 34, 3)
    ..moveTo(-77, 3)
    ..quadraticBezierTo(-77, -4, -69, -12);
  static final _etching = Path()
    ..addPath(_sea, Offset.zero)
    ..addPath(_ocean, Offset.zero);

  static void etch(Canvas c, Color ink, Color gleam) {
    c.drawPath(_etching, Paint()..color = ink.withValues(alpha: ink.a * .34));
    c.drawPath(_cuts, line(ink, 1.75));
    c.save();
    c.clipPath(_etching);
    final hatch = line(ink.withValues(alpha: ink.a * .62), 1.25);
    for (int i = -10; i <= 4; i++) {
      c.drawLine(Offset(-80, i * 5 + 3), Offset(65, i * 5 - 21), hatch);
    }
    c.restore();
    final lip = line(ink, 1.7);
    final light = line(gleam, 2.0);
    for (final (x, y, r) in const [
      (-23.0, 44.0, 6.5),
      (11.0, -6.0, 5.0),
      (65.0, -32.0, 7.0),
      (-39.0, 13.0, 3.5),
    ]) {
      final box = Rect.fromCircle(center: Offset(x, y), radius: r);
      c.drawArc(box, 2.6, 2.3, false, lip);
      c.drawArc(box, .13, 1.86, false, light);
    }
    for (final p in const [
      Offset(-40, 53),
      Offset(-18, 66),
      Offset(-22, 24),
      Offset(3, 51),
    ]) {
      c.drawLine(
        Offset.lerp(const Offset(-23, 44), p, .45)!,
        p,
        line(ink.withValues(alpha: ink.a * .6), 1.25),
      );
    }
    for (final p in const [
      Offset(24, 38),
      Offset(32, 45),
      Offset(31, 33),
      Offset(-56, 35),
      Offset(-2, -32),
      Offset(66, 15),
      Offset(-9, 70),
    ]) {
      c.drawCircle(p, 1.85, Paint()..color = ink);
    }
  }

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.shortestSide / 280);
    final rim = dark ? const Color(0xffc2a372) : const Color(0xffa8774c);
    final night = dark ? const Color(0xff231f38) : const Color(0xfffff8ee);
    final sky = dark ? const Color(0xff39314c) : const Color(0xfff5e7d7);
    final shade = dark ? const Color(0xffb69876) : const Color(0xff9c7781);
    final tint = dark ? const Color(0xffe7c88e) : const Color(0xffd0a467);
    final light = dark ? const Color(0xfffff0c7) : const Color(0xfff5ddaa);
    c.save();
    c.rotate(.34);
    c.drawCircle(
      Offset.zero,
      100,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.35, -.52),
          radius: .75,
          colors: [sky, night],
        ).createShader(disc),
    );
    for (var i = 0; i < 5; i++) {
      c.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 95 - i * 4.5),
        2.05 + i * .115,
        1.62 - i * .24,
        false,
        line(shade.withValues(alpha: .43 - i * .053), 1.6),
      );
    }
    etch(
      c,
      shade.withValues(alpha: dark ? .16 : .155),
      sky.withValues(alpha: .35),
    );
    final lit = boundary(phase, fill: true);
    c.save();
    c.clipPath(lit);
    c.drawCircle(
      Offset.zero,
      100,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-.75, .83),
          end: const Alignment(.8, -.74),
          colors: [tint, light, Color.lerp(tint, light, .24)!, light],
          stops: const [0, .52, .82, 1],
        ).createShader(disc),
    );
    etch(c, const Color(0x63814b27), const Color(0xc0fff9da));
    c.drawCircle(Offset.zero, 95, line(const Color(0xdffff6cd), 2.6));
    for (var i = 0; i < 3; i++) {
      c.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 90 - i * 4.5),
        .07 + i * .1,
        1.2 - i * .19,
        false,
        line(const Color(0x809a683c), 1.45),
      );
    }
    c.restore();
    final gain = (math.sin(2 * math.pi * phase).abs() * 4).clamp(0.0, 1.0);
    c.drawPath(boundary(phase), line(rim.withValues(alpha: .93 * gain), 2.3));
    c.drawCircle(
      Offset.zero,
      100,
      line(rim.withValues(alpha: dark ? .68 : .92), 2.0),
    );
    c.drawArc(disc, -1.29, .8, false, line(const Color(0xccfff3c8), 2));
    c.restore();

    final gold = dark ? const Color(0xffe6c789) : const Color(0xffba854f);
    glint(c, -86, -73, 14, gold);
    glint(c, 97, 58, 9, gold);
    c.drawCircle(const Offset(-104, -47), 2.5, Paint()..color = gold);
    c.restore();
  }

  @override
  bool shouldRepaint(TarotMoonArt old) =>
      old.phase != phase || old.dark != dark;
}
