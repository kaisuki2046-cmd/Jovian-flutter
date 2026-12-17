import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';

import 'tarot_deck.dart' show TarotBackArt;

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
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        const TarotBackArt(),
        RepaintBoundary(
          child: CustomPaint(painter: _FoilMotion(_orbit, view, dark)),
        ),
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
            onHorizontalDragCancel: () => _tilt(Offset.zero),
            onHorizontalDragEnd: (_) => _tilt(Offset.zero),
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
  Widget build(BuildContext context) => const TarotBackArt();
}

class _FoilMotion extends CustomPainter {
  _FoilMotion(this.orbit, this.view, this.dark) : super(repaint: orbit);

  final bool dark;
  final Animation<double> orbit;
  final Offset view;

  static const _artBounds = Rect.fromLTWH(0, 0, 436, 876);
  static final _spark = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.18, -.18, 1, 0)
    ..quadraticBezierTo(.18, .18, 0, 1)
    ..quadraticBezierTo(-.18, .18, -1, 0)
    ..quadraticBezierTo(-.18, -.18, 0, -1)
    ..close();
  late final _reflection =
      const LinearGradient(
        colors: [Color(0x00fff5de), Color(0x1afff5de), Color(0x00fff5de)],
        transform: GradientRotation(.25),
      ).createShader(
        Rect.fromLTWH(
          85 + 11 * view.dx + 4 * view.dy,
          0,
          266,
          _artBounds.height,
        ),
      );

  @override
  void paint(Canvas canvas, Size size) {
    final time = orbit.value;
    final paint = Paint();
    canvas.save();
    canvas.scale(
      size.width / _artBounds.width,
      size.height / _artBounds.height,
    );
    for (final (i, point) in const [
      // These are the actual printed stars and gold planets, measured
      // inside the trimmed opening of the back.
      Offset(218, 283),
      Offset(299, 528),
      Offset(143, 432),
      Offset(218, 593),
    ].indexed) {
      final phase = (time * (9 + i) + i * .38) * math.pi * 2;
      final pulse = .5 + .5 * math.cos(phase);
      final radius = 2.5 + 7.5 * pulse;
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.scale(radius);
      canvas.drawPath(
        _spark,
        paint
          ..color = const Color(
            0xfffff1c8,
          ).withValues(alpha: (dark ? .46 : .62) * math.pow(pulse, 7)),
      );
      canvas.restore();
    }
    if (view != Offset.zero) {
      final weight = (view.distance / 12).clamp(0.0, 1.0);
      canvas.drawRect(
        _artBounds,
        paint
          ..color = const Color(0xffffffff).withValues(alpha: weight)
          ..shader = _reflection,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FoilMotion oldDelegate) =>
      dark != oldDelegate.dark ||
      view != oldDelegate.view ||
      orbit != oldDelegate.orbit;
}
