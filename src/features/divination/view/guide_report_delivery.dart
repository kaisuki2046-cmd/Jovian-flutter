import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import 'guide_assistant_sprite.dart';
import 'guide_glow.dart';
import 'jelly_outfit.dart';
import 'jelly_wardrobe.dart';

const _rippleLife = Duration(milliseconds: 1120);
const _stillLife = Duration(milliseconds: 360);
const _dragRippleSpacing = 76.0;
const _dragRippleInterval = Duration(milliseconds: 400);
const _tipInterval = Duration(seconds: 10);
const _readingTips = [
  '六爻用三枚铜钱投六次，从下往上排成一卦。',
  '报告里可以切换塔罗和六爻。',
  '同一张塔罗牌放在不同牌位，解读的重点也会随之改变。',
];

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
  late final AppLifecycleListener _lifecycle;
  final _tipIndex = ValueNotifier(0);
  Timer? _tipTimer;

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
    final active =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (active) {
      _tipTimer ??= Timer.periodic(_tipInterval, (_) {
        _tipIndex.value = (_tipIndex.value + 1) % _readingTips.length;
      });
    } else {
      _tipTimer?.cancel();
      _tipTimer = null;
    }
    if (active && guideMotionEnabled(context)) {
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
    _tipTimer?.cancel();
    _tipIndex.dispose();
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
          IgnorePointer(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final diameter = math.min(
                    224.0,
                    math.min(bounds.maxWidth * .52, bounds.maxHeight * .43),
                  );
                  final ringGradient = LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: dark
                        ? const [Color(0xff96b7d4), Color(0xffbcadd5)]
                        : const [Color(0xff86acca), Color(0xffac98c7)],
                  );
                  final stroke = diameter * .05;
                  final gap = diameter * .20;
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        key: const ValueKey('guide-report-loading'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.uiLanguage == InterfaceLanguage.english
                                ? 'Loading...'
                                : '加载中...',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: dark
                                  ? Colors.white
                                  : const Color(0xff353733),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height:
                                MediaQuery.textScalerOf(context).scale(14) * 3,
                            width: 360,
                            child: ValueListenableBuilder<int>(
                              valueListenable: _tipIndex,
                              builder: (context, index, _) => AnimatedSwitcher(
                                duration: motion
                                    ? const Duration(milliseconds: 280)
                                    : Duration.zero,
                                child: UiText(
                                  _readingTips[index],
                                  key: ValueKey('guide-report-tip-$index'),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 14,
                                    height: 1.45,
                                    color: dark
                                        ? const Color(0xffc2ccc5)
                                        : const Color(0xff747971),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: gap * .75),
                          AnimatedBuilder(
                            animation: _progress,
                            child: Semantics(
                              label: context.uiLabel('戴着蓝色耳机的果冻章鱼助手'),
                              image: true,
                              child: AnimatedBuilder(
                                animation: _flow,
                                builder: (context, child) {
                                  if (!motion) return child!;
                                  final cycle = (_flow.value * 10) % 1;
                                  final t = math.min(1.0, cycle / .75);
                                  final lift =
                                      .5 - .5 * math.cos(2 * math.pi * t);
                                  // Keep the feet planted during the 300 ms landing and rebound.
                                  final landing = math.max(
                                    0.0,
                                    (cycle - .75) * 4,
                                  );
                                  final squash =
                                      .055 *
                                      math.sin(2 * math.pi * landing) *
                                      (1 - landing);
                                  return Transform.translate(
                                    offset: Offset(
                                      0,
                                      diameter * (.0125 - .045 * lift),
                                    ),
                                    child: Transform.scale(
                                      alignment: const Alignment(0, .76),
                                      scaleX: 1 + squash * .72,
                                      scaleY: 1 - squash,
                                      child: child,
                                    ),
                                  );
                                },
                                child: SizedBox.square(
                                  dimension: diameter * .76,
                                  child: CustomPaint(
                                    foregroundPainter: JellyOutfitPainter(
                                      JellyWardrobe.of(context),
                                    ),
                                    child: const GuideAssistantStill(
                                      key: ValueKey('guide-report-assistant'),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            builder: (context, assistant) {
                              final percent = (_progressFraction * 100).round();
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox.square(
                                    dimension: diameter,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Positioned.fill(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                width: stroke,
                                                color: dark
                                                    ? const Color(0xff41455c)
                                                    : const Color(0xffdfe3f2),
                                              ),
                                            ),
                                            child: ShaderMask(
                                              blendMode: BlendMode.srcIn,
                                              shaderCallback: (bounds) =>
                                                  ringGradient.createShader(
                                                    bounds,
                                                  ),
                                              child: CircularProgressIndicator(
                                                key: const ValueKey(
                                                  'guide-report-progress',
                                                ),
                                                value: percent / 100,
                                                strokeWidth: stroke,
                                                strokeAlign: -1,
                                                strokeCap: StrokeCap.butt,
                                                backgroundColor:
                                                    Colors.transparent,
                                                color: Colors.white,
                                                semanticsLabel: context.uiLabel(
                                                  '正在生成报告',
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        assistant!,
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: gap),
                                  ExcludeSemantics(
                                    child: Text(
                                      '$percent%',
                                      key: const ValueKey(
                                        'guide-report-percent',
                                      ),
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700,
                                            color: dark
                                                ? const Color(0xffb9bdff)
                                                : const Color(0xff585bb1),
                                          ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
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
