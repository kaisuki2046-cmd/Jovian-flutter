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
    duration: const Duration(seconds: 32),
  );
  ColorScheme? _colors;
  List<ui.Picture> _brushwork = const [];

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
    for (final picture in _brushwork) {
      picture.dispose();
    }
    _colors = colors;
    _brushwork = _InkArrangement.recordBrushwork(colors);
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
    for (final picture in _brushwork) {
      picture.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _InkArrangement(widget.ground, _colors!, _current, _brushwork),
      ),
    );
  }
}

typedef _BrushStroke = ({Path path, double opacity});

class _InkArrangement extends CustomPainter {
  _InkArrangement(this.ground, this.colors, this.flow, this.brushwork)
    : super(repaint: flow);

  final CoinGround ground;
  final ColorScheme colors;
  final Animation<double> flow;
  final List<ui.Picture> brushwork;

  static const _taijiRadius = .416;
  // One bit per line, from the outside edge toward the center.
  static const _trigrams = [7, 6, 2, 4, 0, 1, 5, 3];
  static final _taiji = _taijiPath();
  static final _wash = _makeBrushwork();

  static List<ui.Picture> recordBrushwork(ColorScheme colors) {
    final density = colors.brightness == Brightness.dark ? .80 : 1.0;
    final ink = colors.onSurface;
    final paint = Paint();
    return _wash
        .map((layer) {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          for (final stroke in layer) {
            canvas.drawPath(
              stroke.path,
              paint..color = ink.withValues(alpha: stroke.opacity * density),
            );
          }
          return recorder.endRecording();
        })
        .toList(growable: false);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final angle = -2 * math.pi * flow.value;
    final ink = colors.onSurface;
    final dark = colors.brightness == Brightness.dark;
    canvas.save();
    canvas.transform(ground.transform.storage);
    canvas.scale(ground.radius);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = .0045
      ..color = ink.withValues(alpha: dark ? .18 : .21);
    canvas.drawCircle(Offset.zero, .946, ring);
    canvas.drawCircle(Offset.zero, .798, ring..strokeWidth = .003);

    final brush = Paint();
    for (final (index, layer) in brushwork.indexed) {
      canvas.save();
      canvas.rotate(angle + math.sin(angle + index * 1.7) * .12);
      canvas.drawPicture(layer);
      canvas.restore();
    }

    canvas.save();
    canvas.rotate(angle - .22);
    final pigment = ink.withValues(alpha: dark ? .78 : .94);
    canvas.drawCircle(Offset.zero, _taijiRadius, brush..color = colors.surface);
    canvas.drawPath(_taiji, brush..color = pigment);
    canvas.drawCircle(const Offset(0, .208), .048, brush);
    canvas.drawCircle(
      const Offset(0, -.208),
      .048,
      brush..color = colors.surface,
    );
    canvas.drawCircle(
      Offset.zero,
      _taijiRadius,
      ring..color = ink.withValues(alpha: .30),
    );
    canvas.restore();

    ring
      ..color = ink.withValues(alpha: dark ? .51 : .57)
      ..strokeWidth = .010;
    for (final (index, pattern) in _trigrams.indexed) {
      canvas.save();
      canvas.rotate(index * math.pi / 4);
      for (var line = 0; line < 3; line++) {
        final y = -.908 + line * .031;
        if ((pattern & (1 << (2 - line))) != 0) {
          canvas.drawLine(Offset(-.063, y), Offset(.063, y), ring);
        } else {
          canvas.drawLine(Offset(-.063, y), Offset(-.016, y), ring);
          canvas.drawLine(Offset(.016, y), Offset(.063, y), ring);
        }
      }
      canvas.restore();
    }
    canvas.restore();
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

  static List<List<_BrushStroke>> _makeBrushwork() {
    final random = math.Random(86);
    final layers = <List<_BrushStroke>>[];
    for (final (start, arc, radius, spread, strength) in const [
      (-2.72, 4.06, .45, .20, .47),
      (1.56, 3.10, .49, .22, .34),
      (-.90, 4.70, .59, .32, .21),
      (2.72, 2.40, .62, .33, .24),
      (-2.24, 2.30, .72, .23, .13),
    ]) {
      final strokes = <_BrushStroke>[];
      for (var strand = 0; strand < 23; strand++) {
        final broad = strand < 4;
        final strandWidth = broad
            ? .013 + random.nextDouble() * .031
            : .002 + random.nextDouble() * .005;
        final startOffset = random.nextDouble() * .52;
        final length = arc * (.55 + random.nextDouble() * .45);
        final radiusOffset = (random.nextDouble() - .46) * .13;
        final ripple = random.nextDouble() * math.pi * 2;
        final left = <Offset>[];
        final right = <Offset>[];
        for (var sample = 0; sample <= 62; sample++) {
          final t = sample / 62;
          final angle = start + startOffset + length * t;
          final center =
              radius +
              radiusOffset +
              spread * t +
              .023 * math.sin(angle * 2 + ripple) +
              .012 * math.sin(angle * 5 - ripple);
          final taper = math.pow(math.sin(t * math.pi), .68).toDouble();
          final width =
              strandWidth * taper * (.69 + .31 * math.sin(9 * t + ripple));
          final radial = Offset(math.cos(angle), math.sin(angle));
          left.add(radial * (center - width));
          right.add(radial * (center + width));
        }
        final stroke = Path()..addPolygon([...left, ...right.reversed], true);
        strokes.add((
          path: stroke,
          opacity:
              strength *
              (broad ? .38 : .34) *
              (.42 + random.nextDouble() * .58),
        ));
      }
      for (var dot = 0; dot < 16; dot++) {
        final angle = start + random.nextDouble() * arc;
        final depth = radius + spread * .33 + random.nextDouble() * .19;
        final center = Offset(math.cos(angle), math.sin(angle)) * depth;
        final dotRadius =
            .002 + .009 * random.nextDouble() * random.nextDouble();
        strokes.add((
          path: Path()
            ..addOval(Rect.fromCircle(center: center, radius: dotRadius)),
          opacity: strength * (.30 + random.nextDouble() * .46),
        ));
      }
      layers.add(strokes);
    }
    return layers;
  }

  @override
  bool shouldRepaint(_InkArrangement old) =>
      old.ground != ground || old.colors != colors || old.flow != flow;
}
