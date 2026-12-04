import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import 'guide_assistant_sprite.dart';
import 'guide_glow.dart';

const _rippleLife = Duration(milliseconds: 1650);
const _stillLife = Duration(milliseconds: 360);
const _dragRippleSpacing = 54.0;
const _dragRippleInterval = Duration(milliseconds: 260);

typedef _Touch = ({
  Offset position,
  Duration started,
  double strength,
  bool reducedMotion,
});

class GuideReportDelivery extends StatefulWidget {
  const GuideReportDelivery({super.key});

  @override
  State<GuideReportDelivery> createState() => _GuideReportDeliveryState();
}

class _GuideReportDeliveryState extends State<GuideReportDelivery>
    with TickerProviderStateMixin {
  final _screen = OverlayPortalController()..show();
  final _clock = ValueNotifier(Duration.zero);
  final _touches = <_Touch>[];
  final _trail = <int, ({Offset position, Duration time})>{};
  late final Ticker _ticker = createTicker(_advance);
  late final _flow = AnimationController(
    vsync: this,
    duration: guideGlowPeriod,
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _syncFlow());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncFlow();
  }

  void _syncFlow() {
    if (guideMotionEnabled(context) &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      if (!_flow.isAnimating) _flow.repeat();
    } else {
      _flow.stop();
    }
  }

  void _advance(Duration elapsed) {
    _touches.removeWhere(
      (touch) =>
          elapsed - touch.started >=
          (touch.reducedMotion ? _stillLife : _rippleLife),
    );
    _clock.value = elapsed;
    if (_touches.isEmpty) _ticker.stop();
  }

  void _ripple(Offset position, double strength) {
    if (!_ticker.isActive) {
      _clock.value = Duration.zero;
      _ticker.start();
    }
    if (_touches.length >= 16) _touches.removeAt(0);
    _touches.add((
      position: position,
      started: _clock.value,
      strength: strength,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
    ));
  }

  void _press(PointerDownEvent event) {
    _trail[event.pointer] = (
      position: event.localPosition,
      time: event.timeStamp,
    );
    _ripple(event.localPosition, 1);
  }

  void _drag(PointerMoveEvent event) {
    final last = _trail[event.pointer];
    if (last == null ||
        (last.position - event.localPosition).distance < _dragRippleSpacing ||
        event.timeStamp - last.time < _dragRippleInterval) {
      return;
    }
    _trail[event.pointer] = (
      position: event.localPosition,
      time: event.timeStamp,
    );
    _ripple(event.localPosition, .53);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _flow.dispose();
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _screen,
    overlayLocation: OverlayChildLocation.rootOverlay,
    overlayChildBuilder: (context) =>
        BlockSemantics(child: _buildWater(context)),
    child: const SizedBox.expand(),
  );

  Widget _buildWater(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Listener(
      key: const ValueKey('guide-report-water'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: _press,
      onPointerMove: _drag,
      onPointerUp: (event) => _trail.remove(event.pointer),
      onPointerCancel: (event) => _trail.remove(event.pointer),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: theme.colorScheme.surface,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final glow = guideGlowSize(constraints.biggest);
                return ClipRect(
                  child: OverflowBox(
                    minWidth: glow.width,
                    maxWidth: glow.width,
                    minHeight: glow.height,
                    maxHeight: glow.height,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: GuideGlow(dark: dark, drift: _flow),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          RepaintBoundary(
            child: CustomPaint(
              painter: _WaterRipples(
                clock: _clock,
                touches: _touches,
                dark: dark,
              ),
            ),
          ),
          Center(
            child: Semantics(
              liveRegion: true,
              child: UiText(
                '正在生成报告',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: dark
                      ? const Color(0xffffeef7)
                      : const Color(0xff513e48),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterRipples extends CustomPainter {
  _WaterRipples({
    required this.clock,
    required this.touches,
    required this.dark,
  }) : super(repaint: clock);

  final ValueNotifier<Duration> clock;
  final List<_Touch> touches;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (touches.isEmpty || size.isEmpty) return;
    final span = math.min(size.width, size.height);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final touch in touches) {
      final life = touch.reducedMotion ? _stillLife : _rippleLife;
      final age =
          ((clock.value - touch.started).inMilliseconds / life.inMilliseconds)
              .clamp(0.0, 1.0);
      final fronts = touch.reducedMotion
          ? 1
          : touch.strength < 1
          ? 2
          : 3;
      for (var band = 0; band < fronts; band++) {
        final t = age - band * .12;
        if (t < 0) continue;
        final energy =
            math.pow(1 - age, 1.80).toDouble() *
            touch.strength /
            (1 + band * .34);
        final radius = touch.reducedMotion
            ? 19.0
            : 10 + (1 - math.pow(1 - t, 1.65).toDouble()) * span * .59;
        final position = touch.position + Offset(t * 4, t * 7);
        final bounds = Rect.fromCircle(center: position, radius: radius);
        final wave = Path();
        for (var step = 0; step <= 66; step++) {
          final angle = step / 66 * math.pi * 2;
          final deformation =
              radius *
              (.030 * math.sin(angle * 3 + t * 4) +
                  .016 * math.cos(angle * 5 - t * 3));
          final length = radius + deformation;
          final x = position.dx + length * math.cos(angle);
          final y = position.dy + length * math.sin(angle) * .76;
          if (step == 0) {
            wave.moveTo(x, y);
          } else {
            wave.lineTo(x, y);
          }
        }
        wave.close();
        final light = const Color(0xfffffafc);
        final shade = dark ? const Color(0xff251d35) : const Color(0xff6a596f);
        canvas.drawPath(
          wave.shift(Offset(.65, 1.7 + t * 2)),
          stroke
            ..shader = null
            ..strokeWidth = 2.4 + t * 2.6
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.7)
            ..color = shade.withValues(alpha: energy * .20),
        );
        canvas.drawPath(
          wave,
          stroke
            ..color = Colors.white
            ..strokeWidth = 1.5 + t * 1.4
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .70)
            ..shader = SweepGradient(
              colors: [
                light.withValues(alpha: energy * .06),
                light.withValues(alpha: energy * .54),
                light.withValues(alpha: energy * .12),
                light.withValues(alpha: energy * .70),
                light.withValues(alpha: energy * .06),
              ],
              stops: const [0, .24, .48, .71, 1],
              transform: GradientRotation(t * .52 + band * .19),
            ).createShader(bounds),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WaterRipples old) =>
      old.clock != clock || old.touches != touches || old.dark != dark;
}
