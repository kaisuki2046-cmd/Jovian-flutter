import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/tab_dock.dart' show tabDockHeightWithSafeArea;
import 'guide_assistant_sprite.dart';
import 'guide_glow.dart';

const _portrait = 'src/features/divination/assets/assistant/portrait.png';

class GuideLanding extends StatefulWidget {
  const GuideLanding({super.key, required this.center, this.belowBubble});

  final Widget center;
  final Widget? belowBubble;

  @override
  State<GuideLanding> createState() => _GuideLandingState();
}

class _GuideLandingState extends State<GuideLanding>
    with SingleTickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: guideGlowPeriod,
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _syncMotion());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  void _syncMotion() {
    if (guideMotionEnabled(context) &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
        MediaQuery.viewInsetsOf(context).bottom == 0) {
      if (!_drift.isAnimating) _drift.repeat();
    } else {
      _drift.stop();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final largeText = theme.textTheme.apply(fontSizeFactor: 2);
    return Theme(
      data: theme.copyWith(textTheme: largeText),
      child: DefaultTextStyle.merge(
        style: largeText.bodyMedium,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final sceneWidth = math.min(constraints.maxWidth, 540.0);
            final glow = guideGlowSize(constraints.biggest);
            final glowHeight = math.min(glow.height, height * .52);
            final questionHeight = (height * .20).clamp(92.0, 148.0);
            final questionTop = math.max(
              8.0,
              height * .29 - questionHeight / 2,
            );
            final portraitSize =
                math.min(sceneWidth * 1.07, height * .62) * .76;
            // The extended Scaffold body puts the visible dock in padding.
            // Use the device safe area to reserve it while the keyboard is up.
            final dockHeight = math.max(
              MediaQuery.paddingOf(context).bottom,
              tabDockHeightWithSafeArea(
                MediaQuery.viewPaddingOf(context).bottom,
              ),
            );
            // The bottom of the eyes sits 60% down the cropped portrait.
            final assistantTop = math.max(
              questionTop + questionHeight,
              math.min(
                height * .65,
                height - dockHeight - portraitSize * .60 - 20,
              ),
            );

            return SingleChildScrollView(
              key: const ValueKey('guide-landing-scroll'),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              child: Column(
                children: [
                  SizedBox(height: questionTop),
                  SizedBox(
                    width: sceneWidth,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: IgnorePointer(
                            child: OverflowBox(
                              minWidth: glow.width,
                              maxWidth: glow.width,
                              minHeight: glowHeight,
                              maxHeight: glowHeight,
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  key: const ValueKey('guide-question-glow'),
                                  painter: GuideGlow(
                                    dark: theme.brightness == Brightness.dark,
                                    drift: _drift,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        ConstrainedBox(
                          key: const ValueKey('guide-question-bubble'),
                          constraints: BoxConstraints(
                            maxWidth: math.max(0, sceneWidth - 30),
                            minHeight: questionHeight,
                          ),
                          child: Align(child: widget.center),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: math.max(
                      widget.belowBubble == null ? 0.0 : 44.0,
                      assistantTop - questionTop - questionHeight,
                    ),
                    child: widget.belowBubble == null
                        ? null
                        : Align(
                            alignment: Alignment.topCenter,
                            child: widget.belowBubble,
                          ),
                  ),
                  SizedBox(
                    width: sceneWidth,
                    height: height - assistantTop,
                    child: Semantics(
                      label: context.uiLabel('戴着蓝色耳机的果冻章鱼助手'),
                      image: true,
                      child: ClipRect(
                        child: AnimatedBuilder(
                          animation: _drift,
                          child: _AssistantHead(extent: portraitSize),
                          builder: (context, portrait) => Transform.translate(
                            offset: Offset(
                              0,
                              math.sin(_drift.value * math.pi * 12) * 3,
                            ),
                            child: portrait,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AssistantHead extends StatelessWidget {
  const _AssistantHead({required this.extent});

  final double extent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: const ValueKey('guide-assistant-head'),
      alignment: Alignment.topCenter,
      children: [
        ClipRect(
          child: SizedBox(
            height: extent * .70,
            width: extent,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Colors.white,
                  Color(0xf2ffffff),
                  Color(0x91ffffff),
                  Colors.transparent,
                ],
                stops: [0, .81, .89, .95, 1],
              ).createShader(bounds),
              child: Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: -extent * .055,
                    width: extent,
                    height: extent,
                    child: Image.asset(
                      _portrait,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
