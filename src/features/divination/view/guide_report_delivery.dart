import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import 'guide_assistant_sprite.dart';
import 'guide_glow.dart';

const _rippleLife = Duration(milliseconds: 1120);
const _stillLife = Duration(milliseconds: 360);
const _dragRippleSpacing = 76.0;
const _dragRippleInterval = Duration(milliseconds: 400);
const _progressWidth = 156.0;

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
  final _backdropPhase = ValueNotifier(0.0);
  final _touches = <_Touch>[];
  final _trail = <int, ({Offset position, Duration time})>{};
  late final Ticker _ticker = createTicker(_advance);
  late final _flow = AnimationController(vsync: this, duration: guideGlowPeriod)
    ..addListener(_advanceBackdrop);
  late final _progress = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 30),
  );
  late final _assistantMotion = Listenable.merge([_flow, _progress]);
  late final AppLifecycleListener _lifecycle;

  // Leave the last stretch for the finished report from the gateway.
  double get _progressFraction =>
      .05 + .89 * Curves.easeOutCubic.transform(_progress.value);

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
      if (!_progress.isAnimating && !_progress.isCompleted) _progress.forward();
    } else {
      _flow.stop();
      _progress.stop();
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

  void _advanceBackdrop() {
    // Keep the assistant at display refresh rate while the slow wash moves at 30fps.
    final steps = guideGlowPeriod.inSeconds * 30;
    _backdropPhase.value = (_flow.value * steps).floor() / steps;
  }

  void _ripple(Offset position, double strength) {
    if (!_ticker.isActive) {
      _clock.value = Duration.zero;
      _ticker.start();
    }
    if (_touches.length >= 4) _touches.removeAt(0);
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
    _progress.dispose();
    _ticker.dispose();
    _clock.dispose();
    _backdropPhase.dispose();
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
    final motion = guideMotionEnabled(context);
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
                        painter: GuideGlow(dark: dark, drift: _backdropPhase),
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
            child: IgnorePointer(
              child: Column(
                key: const ValueKey('guide-report-loading'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: context.uiLabel('戴着蓝色耳机的果冻章鱼助手'),
                    image: true,
                    child: SizedBox.square(
                      dimension: 126,
                      child: Flow(
                        clipBehavior: Clip.none,
                        delegate: _ReportPaintMotion(_assistantMotion, () {
                          if (!motion) return Matrix4.identity();
                          final tip = (_progressFraction - .5) * _progressWidth;
                          final phase = _flow.value * (2 * math.pi * 4);
                          final sway = math.sin(phase);
                          final lift = 1.25 * (math.cos(phase) - 1);
                          return Matrix4.translationValues(
                              63 + tip + 4 * sway,
                              lift + 63,
                              0,
                            )
                            ..rotateZ(.04 * sway)
                            ..translateByDouble(-63, -63, 0, 1);
                        }),
                        children: const [
                          GuideAssistantStill(
                            key: ValueKey('guide-report-assistant'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    label: context.uiLabel('正在生成报告'),
                    child: ClipRRect(
                      key: const ValueKey('guide-report-progress'),
                      borderRadius: BorderRadius.circular(5),
                      child: ColoredBox(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: dark ? .17 : .12,
                        ),
                        child: SizedBox(
                          width: _progressWidth,
                          height: 6,
                          child: Flow(
                            delegate: _ReportPaintMotion(
                              _progress,
                              () => Matrix4.diagonal3Values(
                                _progressFraction,
                                1,
                                1,
                              ),
                            ),
                            children: [
                              DecoratedBox(
                                key: const ValueKey(
                                  'guide-report-progress-fill',
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  gradient: LinearGradient(
                                    colors: dark
                                        ? const [
                                            Color(0xff9db8f7),
                                            Color(0xffe4c8f5),
                                          ]
                                        : const [
                                            Color(0xff6f8fc1),
                                            Color(0xffa481ad),
                                          ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportPaintMotion extends FlowDelegate {
  _ReportPaintMotion(Listenable motion, this.transform)
    : super(repaint: motion);

  final Matrix4 Function() transform;

  @override
  void paintChildren(FlowPaintingContext context) {
    context.paintChild(0, transform: transform());
  }

  @override
  bool shouldRepaint(_ReportPaintMotion oldDelegate) =>
      oldDelegate.transform != transform;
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

  static final _contour = Path()
    ..moveTo(1, 0)
    ..cubicTo(1, .55, .51, 1.02, -.02, 1)
    ..cubicTo(-.57, .98, -1.02, .58, -1, .02)
    ..cubicTo(-.98, -.54, -.55, -1.02, -.03, -1)
    ..cubicTo(.55, -.98, 1, -.55, 1, 0)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    if (touches.isEmpty || size.isEmpty) return;
    final span = math.min(size.width, size.height);
    final stroke = Paint()..style = PaintingStyle.stroke;
    final light = dark ? const Color(0xffe8eaff) : const Color(0xffe8d3e6);
    for (final touch in touches) {
      final life = touch.reducedMotion ? _stillLife : _rippleLife;
      final elapsed = (clock.value - touch.started).inMicroseconds / 1000;
      final fronts = touch.reducedMotion || touch.strength < 1 ? 1 : 2;
      for (var band = 0; band < fronts; band++) {
        final delay = 115 * band;
        if (elapsed < delay) continue;
        final t = ((elapsed - delay) / (life.inMilliseconds - delay)).clamp(
          0.0,
          1.0,
        );
        final energy = (1 - t) * (1 - t) * touch.strength / (1 + band * .28);
        final radius = touch.reducedMotion
            ? 19.0
            : 8 + Curves.easeOutQuad.transform(t) * span * .42;
        canvas.save();
        canvas.translate(touch.position.dx, touch.position.dy);
        canvas.scale(radius, radius * .83);
        canvas.drawPath(
          _contour,
          stroke
            ..color = light.withValues(alpha: energy * (dark ? .46 : .60))
            ..strokeWidth = (1.45 + t * 1.05) / radius,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WaterRipples old) =>
      old.clock != clock || old.touches != touches || old.dark != dark;
}
