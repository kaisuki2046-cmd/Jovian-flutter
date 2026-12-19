import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'coin_toss_motion.dart';

class CoinInkFloor extends StatefulWidget {
  const CoinInkFloor({super.key, required this.flowing, required this.ground});

  final bool flowing;
  final CoinGround ground;

  @override
  State<CoinInkFloor> createState() => _CoinInkFloorState();
}

class _CoinInkFloorState extends State<CoinInkFloor>
    with SingleTickerProviderStateMixin {
  late final _current = AnimationController(
    vsync: this,
    // Whole turns keep all three layers continuous across the loop boundary.
    duration: const Duration(seconds: 144),
  );
  ColorScheme? _colors;
  _InkDials? _dials;

  @override
  void initState() {
    super.initState();
    if (widget.flowing) _current.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final colors = Theme.of(context).colorScheme;
    if (colors == _colors) return;
    _dials?.dispose();
    _colors = colors;
    _dials = _InkDials(colors);
  }

  @override
  void didUpdateWidget(CoinInkFloor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flowing == widget.flowing) return;
    if (widget.flowing) {
      _current.repeat();
    } else {
      _current.stop();
    }
  }

  @override
  void dispose() {
    _current.dispose();
    _dials?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _InkArrangement(widget.ground, _current, _dials!),
      ),
    );
  }
}

class _InkArrangement extends CustomPainter {
  _InkArrangement(this.ground, this.flow, this.dials) : super(repaint: flow);

  final CoinGround ground;
  final Animation<double> flow;
  final _InkDials dials;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = 2 * math.pi * flow.value;
    canvas.save();
    // Rotate within the coin plane, before projecting it into the scene.
    canvas.transform(ground.transform.storage);
    canvas.scale(ground.radius);
    // Expand towards the open space above the coins. Keep the foreground
    // point inside the stage even when the shorter layouts tilt the floor.
    canvas.translate(0, -.19);
    canvas.scale(1.04, 1.16);
    canvas.save();
    canvas.rotate(phase * 3);
    canvas.drawPicture(dials.sun);
    canvas.restore();
    canvas.save();
    canvas.rotate(math.pi / 4 - phase * 2);
    canvas.drawPicture(dials.moon);
    canvas.restore();
    canvas.scale(1.05);
    canvas.drawPicture(dials.bagua);
    canvas.rotate(phase * 8);
    canvas.drawPicture(dials.taiji);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InkArrangement old) =>
      old.ground != ground || old.dials != dials || old.flow != flow;
}

// Record each wash once. The dry brush and ink flecks stay attached to the
// paper as it turns, so animation ticks only need to position the layers.
class _InkDials {
  _InkDials(ColorScheme colors)
    : _paper = colors.surfaceContainerLow,
      _ink = colors.onSurface,
      _density = colors.brightness == Brightness.dark ? .78 : 1.0 {
    sun = _record((canvas) => _square(canvas, lunar: false));
    moon = _record((canvas) => _square(canvas, lunar: true));
    bagua = _record(_octagon);
    taiji = _record(_taiji);
  }

  final Color _paper, _ink;
  final double _density;
  late final ui.Picture sun, moon, bagua, taiji;

  void dispose() {
    sun.dispose();
    moon.dispose();
    bagua.dispose();
    taiji.dispose();
  }

  static ui.Picture _record(void Function(Canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    return recorder.endRecording();
  }

  Color _tone(double opacity) => _ink.withValues(alpha: opacity * _density);
  Paint _fill(double opacity) => Paint()..color = _tone(opacity);
  Paint _line(double width, double opacity) => _fill(opacity)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  void _square(Canvas canvas, {required bool lunar}) {
    final random = math.Random(lunar ? 23 : 86);
    final side = lunar ? .661 : .697;
    final tip = side * math.sqrt2;
    final rim = Rect.fromLTRB(-side, -side, side, side);
    final frame = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rim)
      ..addRect(rim.deflate(.114));
    final wash = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_tone(.27), _tone(.08), _tone(.22), _tone(.09), _tone(.25)],
        stops: const [0, .32, .58, .76, 1],
      ).createShader(rim);
    canvas.drawPath(frame, wash);
    canvas.drawRect(rim.deflate(.012), _line(.009, .18));
    canvas.drawRect(rim.deflate(.026), _line(.008, 1)..color = _paper);
    canvas.drawRect(rim.deflate(.102), _line(.008, .20));

    for (var edge = 0; edge < 4; edge++) {
      _dryBrush(canvas, random, side);
      canvas.rotate(math.pi / 2);
    }

    // Each point holds a different seal on the two wheels. The pale gutter
    // between seals keeps their silhouettes legible as they cross.
    canvas.rotate(math.pi / 4);
    final seal = Path()
      ..addPolygon([
        Offset(0, -tip + .036),
        Offset(.195, -tip + .231),
        Offset(-.195, -tip + .231),
      ], true);
    final cut = Paint()..color = _paper;
    final keyline = _line(.008, 1)..color = _paper;
    final center = Offset(0, -tip + .119);
    final sealInk = _paperWash(.31);
    for (var point = 0; point < 4; point++) {
      canvas.drawPath(seal, sealInk);
      canvas.drawPath(seal, keyline);
      canvas.drawCircle(center, .044, keyline);
      if (lunar) {
        canvas.drawCircle(center, .032, cut);
        canvas.drawCircle(
          center.translate(.014, -.010),
          .029,
          Paint()..color = Color.alphaBlend(_tone(.34), _paper),
        );
      } else {
        for (final x in [-.014, .014]) {
          for (final y in [-.014, .014]) {
            canvas.drawCircle(center.translate(x, y), .010, cut);
          }
        }
      }
      canvas.drawLine(
        center.translate(0, .044),
        center.translate(0, .094),
        keyline,
      );
      for (final sign in [-1, 1]) {
        final curl = Path()
          ..moveTo(sign * .116, -tip + .208)
          ..quadraticBezierTo(sign * .067, -tip + .145, 0, -tip + .202)
          ..quadraticBezierTo(
            sign * .058,
            -tip + .171,
            sign * .065,
            -tip + .208,
          )
          ..close();
        canvas.drawPath(curl, cut);
      }
      canvas.rotate(math.pi / 2);
    }
  }

  void _dryBrush(Canvas canvas, math.Random random, double side) {
    final paper = Paint();
    for (var i = 0; i < 24; i++) {
      final start = -side + random.nextDouble() * .24;
      final end = side - random.nextDouble() * .56;
      final y = -side + .16 * random.nextDouble() - .045;
      final w = (.003 + random.nextDouble() * .014) * (i < 6 ? 2.7 : .8);
      final streak = Path()
        ..moveTo(start, y)
        ..quadraticBezierTo(-.25, y - w, end, y + .007)
        ..quadraticBezierTo(.15, y + w, start, y);
      final color = i.isEven ? _tone(.10) : _paper.withValues(alpha: .37);
      canvas.drawPath(streak, paper..color = color);
    }
    for (var i = 0; i < 44; i++) {
      final x = (random.nextDouble() * 2 - 1) * side;
      final y = -side + (random.nextDouble() - .50) * .19;
      final radius = .0015 + .0075 * math.pow(random.nextDouble(), 3);
      canvas.drawCircle(
        Offset(x, y),
        radius,
        paper..color = _tone(.06 + .21 * random.nextDouble()),
      );
    }
  }

  Paint _paperWash(double strength) => Paint()
    ..shader = ui.Gradient.linear(
      const Offset(-.11, -.05),
      const Offset(.09, .05),
      [
        for (final weight in [1.13, .70, 1.0, .82, 1.06])
          Color.alphaBlend(_tone(strength * weight), _paper),
      ],
      const [0, .22, .47, .65, 1],
      ui.TileMode.mirror,
    );

  // One bit per line, from the outside edge toward the center.
  static const _trigrams = [7, 6, 2, 4, 0, 1, 5, 3];
  static const _taijiRadius = .293;

  void _octagon(Canvas canvas) {
    // The paper underneath the trigrams masks the moving inner edges.
    Path octagon(double apothem) => Path()
      ..addPolygon([
        for (var i = 0; i < 8; i++)
          Offset.fromDirection(
            (2 * i + 1) * math.pi / 8,
            apothem / math.cos(math.pi / 8),
          ),
      ], true);
    final paper = Paint()..color = _paper;
    canvas.drawPath(octagon(.686), paper);
    canvas.drawPath(octagon(.675), _line(.009, .32));
    canvas.drawPath(octagon(.646), _line(.032, .19));
    canvas.drawPath(octagon(.565), _line(.008, .26));
    canvas.drawPath(octagon(.546), _line(.014, .20));
    _ringWash(canvas);

    final bar = _line(.016, 1)..color = _paper;
    final tablet = Rect.fromCenter(
      center: const Offset(0, -.618),
      width: .232,
      height: .116,
    );
    final pigment = _paperWash(.40);
    for (final (index, pattern) in _trigrams.indexed) {
      canvas.save();
      canvas.rotate(index * math.pi / 4);
      canvas.drawRect(tablet.inflate(.009), paper);
      canvas.drawRect(tablet, pigment);
      for (var line = 0; line < 3; line++) {
        final y = -.648 + line * .030;
        if ((pattern & (1 << (2 - line))) != 0) {
          canvas.drawLine(Offset(-.076, y), Offset(.076, y), bar);
        } else {
          canvas.drawLine(Offset(-.076, y), Offset(-.018, y), bar);
          canvas.drawLine(Offset(.018, y), Offset(.076, y), bar);
        }
      }
      // Leave narrow paper gaps between the eight arcs.
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: .465),
        -5 * math.pi / 8 + .026,
        math.pi / 4 - .052,
        false,
        _line(.043, .27),
      );
      if (index.isOdd) {
        canvas.translate(0, -.504);
        canvas.drawCircle(Offset.zero, .080, paper);
        canvas.drawCircle(Offset.zero, .071, pigment);
        final cloud = Path()
          ..moveTo(-.046, .014)
          ..cubicTo(-.026, -.044, .003, .026, .035, -.038)
          ..cubicTo(.030, .020, -.014, -.008, -.046, .014);
        canvas.drawPath(cloud, paper);
        canvas.translate(.010, .024);
        canvas.drawPath(cloud, paper);
      } else {
        canvas.drawCircle(const Offset(0, -.510), .014, _fill(.42));
      }
      canvas.restore();
    }

    canvas.drawCircle(Offset.zero, .500, _line(.007, .27));
    canvas.drawCircle(Offset.zero, .424, _line(.011, .27));
    canvas.drawCircle(Offset.zero, .395, _line(.028, .18));
    canvas.drawCircle(Offset.zero, .375, _line(.006, .34));
    final ray = Path()
      ..addPolygon(const [
        Offset(-.023, -_taijiRadius - .016),
        Offset(0, -.370),
        Offset(.023, -_taijiRadius - .016),
      ], true);
    for (var i = 0; i < 32; i++) {
      canvas.drawPath(ray, _fill(i.isEven ? .31 : .22));
      canvas.drawLine(
        const Offset(0, -.375),
        const Offset(0, -.415),
        _line(.006, .30),
      );
      canvas.rotate(math.pi / 16);
    }
  }

  void _taiji(Canvas canvas) {
    final paper = Paint()..color = _paper;
    canvas.drawCircle(Offset.zero, _taijiRadius, paper);
    canvas.drawPath(_taijiPath(), _paperWash(.39));
    const eye = _taijiRadius * .13;
    canvas.drawCircle(const Offset(0, _taijiRadius / 2), eye, _fill(.39));
    canvas.drawCircle(const Offset(0, -_taijiRadius / 2), eye, paper);
    canvas.drawCircle(Offset.zero, _taijiRadius, _line(.011, .32));
  }

  void _ringWash(Canvas canvas) {
    final random = math.Random(123);
    final brush = Paint();
    for (var i = 0; i < 56; i++) {
      final radius = (i < 24 ? .25 : .58) + .25 * random.nextDouble();
      final width = i.isEven
          ? .003 + .009 * random.nextDouble()
          : .02 + .067 * random.nextDouble();
      final start = 2 * math.pi * random.nextDouble();
      final length = 1.3 + 3 * random.nextDouble();
      final inside = <Offset>[];
      final outside = <Offset>[];
      for (var sample = 0; sample <= 48; sample++) {
        final t = sample / 48;
        final ray = Offset.fromDirection(start + t * length);
        final distance =
            radius +
            .07 * t +
            .014 * math.sin(12 * t) +
            .016 * random.nextDouble();
        final w = width * math.sin(math.pi * t);
        inside.add(ray * (distance - w));
        outside.add(ray * (distance + w));
      }
      canvas.drawPath(
        Path()..addPolygon([...inside, ...outside.reversed], true),
        brush..color = _tone(.022 + .057 * random.nextDouble()),
      );
    }
  }

  static Path _taijiPath() {
    const half = _taijiRadius / 2;
    return Path()
      ..moveTo(0, -_taijiRadius)
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: _taijiRadius),
        -math.pi / 2,
        math.pi,
        false,
      )
      ..arcTo(
        Rect.fromCircle(center: const Offset(0, half), radius: half),
        math.pi / 2,
        -math.pi,
        false,
      )
      ..arcTo(
        Rect.fromCircle(center: const Offset(0, -half), radius: half),
        math.pi / 2,
        math.pi,
        false,
      )
      ..close();
  }
}
