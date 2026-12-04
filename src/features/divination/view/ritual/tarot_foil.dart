import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/widgets.dart';

const _assets = 'src/features/divination/assets/tarot';
const tarotFoilStill = '$_assets/star-orbit-neutral.webp';
const tarotFoilStillImage = ResizeImage(AssetImage(tarotFoilStill), width: 416);
const tarotFoilEngraving = ResizeImage(
  AssetImage('$_assets/star-orbit-engraving.webp'),
  width: 416,
);

class TarotFoilBack extends StatefulWidget {
  const TarotFoilBack({super.key, this.active = true, this.flightAngle});

  final bool active;
  final double? flightAngle;

  @override
  State<TarotFoilBack> createState() => _TarotFoilBackState();
}

class _TarotFoilBackState extends State<TarotFoilBack>
    with SingleTickerProviderStateMixin {
  static const _maxAngle = 18.0;
  late final _orbit = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 62),
  );
  Offset _view = Offset.zero;

  bool get _animated =>
      widget.active &&
      !MediaQuery.disableAnimationsOf(context) &&
      TickerMode.valuesOf(context).enabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateOrbit();
  }

  @override
  void didUpdateWidget(TarotFoilBack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) _updateOrbit();
  }

  void _updateOrbit() {
    if (_animated) {
      if (!_orbit.isAnimating) _orbit.repeat();
    } else {
      _orbit.stop();
    }
  }

  @override
  void dispose() {
    _orbit.dispose();
    super.dispose();
  }

  void _tilt(Offset view) {
    if (view != _view) setState(() => _view = view);
  }

  Widget _surface(Offset view) {
    final angle = view.dx / _maxAngle;
    const neutral = Color(0xffa57951);
    final paper = Color.lerp(
      neutral,
      angle < 0 ? const Color(0xff362b21) : const Color(0xfff0e3c9),
      angle.abs(),
    )!;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: paper,
          child: const Image(
            image: tarotFoilEngraving,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
        RepaintBoundary(child: CustomPaint(painter: _FoilMotion(_orbit, view))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_animated) {
      return const _FoilStill();
    }
    final flightAngle = widget.flightAngle;
    if (flightAngle != null) {
      // The transfer already supplies the physical rotation.
      return _surface(Offset(flightAngle.clamp(-_maxAngle, _maxAngle), 0));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        return MouseRegion(
          onHover: (event) {
            final p = event.localPosition;
            final x = ((p.dx / width - .5) / .53).clamp(-1.0, 1.0);
            _tilt(
              Offset(
                math.sin(x * math.pi / 2) * _maxAngle,
                (.5 - p.dy / height) * 6,
              ),
            );
          },
          onExit: (_) => _tilt(Offset.zero),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            // A horizontal inspection wins the drag arena. A tap still flips the card.
            onHorizontalDragUpdate: (event) => _tilt(
              Offset(
                (_view.dx + event.delta.dx / width * 2 * _maxAngle).clamp(
                  -_maxAngle,
                  _maxAngle,
                ),
                0,
              ),
            ),
            child: TweenAnimationBuilder<Offset>(
              tween: Tween<Offset>(begin: Offset.zero, end: _view),
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOut,
              // The angle changes the optical layers inside the existing frame.
              // Only the ritual's transfer and reveal rotate the card itself.
              builder: (_, view, _) => _surface(view),
            ),
          ),
        );
      },
    );
  }
}

class _FoilStill extends StatelessWidget {
  const _FoilStill();

  @override
  Widget build(BuildContext context) => const Image(
    image: tarotFoilStillImage,
    fit: BoxFit.fill,
    excludeFromSemantics: true,
  );
}

class _FoilMotion extends CustomPainter {
  _FoilMotion(this.orbit, this.view) : super(repaint: orbit);

  final Animation<double> orbit;
  final Offset view;

  static const _artBounds = Rect.fromLTWH(0, 0, 832, 1450);
  static const _starCenter = Offset(416, 663);
  static const _ring = Rect.fromLTRB(-208, -100, 208, 100);
  static final _metal = const LinearGradient(
    colors: [
      Color(0xff826039),
      Color(0xffead4a0),
      Color(0xff9c7747),
      Color(0xfff0dbab),
    ],
    stops: [0, .22, .51, 1],
  ).createShader(_ring);
  static final _aroundStar = Path.combine(
    PathOperation.difference,
    Path()..addRect(_artBounds),
    Path()
      ..moveTo(416, 435)
      ..cubicTo(419, 517, 419, 580, 432, 623)
      ..lineTo(490, 584)
      ..lineTo(452, 642)
      ..cubicTo(500, 655, 571, 660, 644, 663)
      ..cubicTo(569, 666, 498, 670, 451, 684)
      ..lineTo(489, 741)
      ..lineTo(432, 702)
      ..cubicTo(420, 749, 419, 823, 416, 883)
      ..cubicTo(413, 823, 411, 749, 399, 702)
      ..lineTo(341, 741)
      ..lineTo(381, 684)
      ..cubicTo(333, 670, 264, 667, 188, 663)
      ..cubicTo(264, 660, 334, 655, 381, 642)
      ..lineTo(342, 584)
      ..lineTo(400, 623)
      ..cubicTo(412, 577, 413, 517, 416, 435)
      ..close(),
  );
  static const _stars = [
    Offset(61, 244),
    Offset(771, 243),
    Offset(343, 191),
    Offset(483, 192),
    Offset(225, 232),
    Offset(605, 230),
    Offset(138, 399),
    Offset(193, 387),
    Offset(638, 387),
    Offset(108, 468),
    Offset(284, 517),
    Offset(266, 533),
    Offset(592, 524),
    Offset(704, 532),
    Offset(123, 627),
    Offset(601, 579),
    Offset(127, 772),
    Offset(654, 737),
    Offset(501, 834),
    Offset(191, 914),
    Offset(643, 915),
    Offset(474, 994),
    Offset(234, 1060),
    Offset(595, 1058),
    Offset(61, 1086),
    Offset(770, 1101),
    Offset(101, 1192),
    Offset(729, 1186),
  ];
  static final _rivet = const RadialGradient(
    center: Alignment(-.32, -.4),
    colors: [Color(0xffffefc9), Color(0xffdec89c), Color(0xff76542f)],
  ).createShader(const Rect.fromLTRB(-12, -12, 12, 12));
  static final _spark = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.18, -.18, 1, 0)
    ..quadraticBezierTo(.18, .18, 0, 1)
    ..quadraticBezierTo(-.18, .18, -1, 0)
    ..quadraticBezierTo(-.18, -.18, 0, -1)
    ..close();
  late final _reflection =
      const LinearGradient(
        colors: [Color(0x00fff5de), Color(0x2afff5de), Color(0x00fff5de)],
        transform: GradientRotation(.25),
      ).createShader(
        Rect.fromLTWH(
          160 + 21 * view.dx + 6 * view.dy,
          0,
          512,
          _artBounds.height,
        ),
      );

  @override
  void paint(Canvas canvas, Size size) {
    final time = orbit.value * 62;
    final paint = Paint();
    canvas.save();
    canvas.scale(
      size.width / _artBounds.width,
      size.height / _artBounds.height,
    );
    canvas.save();
    canvas.clipPath(_aroundStar);
    canvas.translate(_starCenter.dx, _starCenter.dy);
    canvas.rotate((-42 / 180 + orbit.value * 2) * math.pi);
    canvas.drawOval(
      _ring,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.8
        ..color = const Color(0xd921180e),
    );
    canvas.drawOval(
      _ring,
      paint
        ..strokeWidth = 2.5
        ..shader = _metal,
    );
    paint
      ..shader = null
      ..style = PaintingStyle.fill;
    for (final angle in const [-.61, 2.82]) {
      canvas.save();
      canvas.translate(208 * math.cos(angle), 100 * math.sin(angle));
      canvas.drawCircle(
        Offset.zero,
        14.8,
        paint..color = const Color(0xff342418),
      );
      canvas.drawCircle(Offset.zero, 11.4, paint..shader = _rivet);
      paint.shader = null;
      canvas.restore();
    }
    canvas.restore();
    for (final (i, point) in _stars.indexed) {
      final period = 2.9 + ((i * 37) % 47) / 10;
      final phase = (time / period + i * .381966) * math.pi * 2;
      final pulse = .5 + .5 * math.cos(phase);
      final radius = 2.4 + 5 * pulse;
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.scale(radius);
      canvas.drawPath(
        _spark,
        paint
          ..color = const Color(
            0xfffff1c8,
          ).withValues(alpha: .04 + .75 * math.pow(pulse, 5)),
      );
      canvas.restore();
    }
    canvas.drawRect(_artBounds, paint..shader = _reflection);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FoilMotion oldDelegate) =>
      view != oldDelegate.view || orbit != oldDelegate.orbit;
}
