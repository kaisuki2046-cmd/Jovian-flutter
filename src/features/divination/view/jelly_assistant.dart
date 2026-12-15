import 'dart:async';
import 'dart:math' as math;

// Keep the SDK Material import for host projects on Flutter 3.27 and later.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../ui/interface_language.dart';

part 'jelly_painter.dart';

/// Interactive regions of the roundie's fixed front view.
enum JellyTouchZone {
  leftCheek('左脸颊'),
  rightCheek('右脸颊'),
  forehead('脑门'),
  feet('小脚');

  const JellyTouchZone(this.label);

  final String label;
}

enum _JellyExpression {
  idle(Duration.zero),
  squint(Duration(milliseconds: 1850)),
  cry(Duration(milliseconds: 2200)),
  happy(Duration(milliseconds: 2250)),
  surprise(Duration(milliseconds: 1900));

  const _JellyExpression(this.duration);

  final Duration duration;
}

/// The divination assistant keeps its silhouette and touch targets fixed.
class JellyAssistant extends StatefulWidget {
  const JellyAssistant({
    super.key,
    this.onTouch,
    this.onContact,
    this.ambientMotion = true,
  });

  static const stageAspectRatio = 1.13;

  final ValueChanged<JellyTouchZone>? onTouch;

  /// The touched region and position as fractions of the assistant's bounds.
  final void Function(JellyTouchZone zone, Offset position)? onContact;
  final bool ambientMotion;

  @override
  State<JellyAssistant> createState() => _JellyAssistantState();
}

class _JellyAssistantState extends State<JellyAssistant>
    with TickerProviderStateMixin {
  final _random = math.Random();
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  )..addStatusListener(_blinkStatus);
  late final _reaction = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(_clearReaction);
    });
  late final AppLifecycleListener _lifecycle;
  Timer? _blinkTimer;
  Timer? _stillTimer;
  _JellyExpression _expression = _JellyExpression.idle;
  JellyTouchZone? _focus;
  bool _reduced = false;
  bool _secondBlink = false;
  bool _visibleRoute = true;
  bool _keyboardOpen = false;
  bool _hover = false;

  bool get _visible =>
      _visibleRoute &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  bool get _canAnimate => _visible && !_reduced && !_keyboardOpen;
  bool get _canBlink => _canAnimate && widget.ambientMotion;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (_) => setState(_syncActivity),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.of(context);
    _reduced = media.disableAnimations || media.accessibleNavigation;
    _keyboardOpen = media.viewInsets.bottom > 0;
    _visibleRoute =
        ModalRoute.isCurrentOf(context) != false &&
        // ignore: deprecated_member_use
        TickerMode.of(context);
    _syncActivity();
  }

  @override
  void didUpdateWidget(covariant JellyAssistant oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ambientMotion != oldWidget.ambientMotion) _syncActivity();
  }

  void _syncActivity() {
    if (_canBlink) {
      _scheduleBlink();
    } else {
      _blinkTimer?.cancel();
      _blinkTimer = null;
      _secondBlink = false;
      if (_blink.isAnimating) {
        _blink.stop();
        _blink.value = 1;
      }
    }
    if (!_visible) {
      _clearReaction();
    } else if (!_canAnimate && _reaction.isAnimating) {
      _reaction.stop();
      _showStaticReaction();
    }
  }

  void _scheduleBlink({bool immediate = false}) {
    if (!_canBlink || _blinkTimer != null || _blink.isAnimating) return;
    _blinkTimer = Timer(
      Duration(milliseconds: immediate ? 90 : 2000 + _random.nextInt(3001)),
      () {
        _blinkTimer = null;
        if (_canBlink) _blink.forward(from: 0);
      },
    );
  }

  void _blinkStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_canBlink) return;
    _secondBlink = !_secondBlink && _random.nextDouble() < .15;
    _scheduleBlink(immediate: _secondBlink);
  }

  void _react(JellyTouchZone zone, Offset position) {
    _stillTimer?.cancel();
    _reaction.stop();
    setState(() {
      _expression = switch (zone) {
        JellyTouchZone.leftCheek => _JellyExpression.squint,
        JellyTouchZone.rightCheek => _JellyExpression.happy,
        JellyTouchZone.forehead => _JellyExpression.surprise,
        JellyTouchZone.feet => _JellyExpression.cry,
      };
    });
    if (_canAnimate) {
      _reaction.duration = _expression.duration;
      _reaction.forward(from: 0);
    } else {
      _showStaticReaction();
    }
    widget.onTouch?.call(zone);
    widget.onContact?.call(zone, position);
  }

  void _showStaticReaction() {
    _stillTimer?.cancel();
    _stillTimer = Timer(const Duration(milliseconds: 1350), () {
      if (mounted) setState(_clearReaction);
    });
  }

  void _clearReaction() {
    _stillTimer?.cancel();
    _stillTimer = null;
    _reaction.stop();
    _expression = _JellyExpression.idle;
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _stillTimer?.cancel();
    _lifecycle.dispose();
    _blink.dispose();
    _reaction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AspectRatio(
      aspectRatio: JellyAssistant.stageAspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final bounds = _portraitBounds(size);
          void react(JellyTouchZone zone, Offset point) => _react(
            zone,
            Offset(point.dx / size.width, point.dy / size.height),
          );

          return MouseRegion(
            cursor: _hover
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onHover: (event) {
              final inside =
                  _hitZone(_normalize(event.localPosition, bounds)) != null;
              if (_hover != inside) setState(() => _hover = inside);
            },
            onExit: (_) {
              if (_hover) setState(() => _hover = false);
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (details) {
                final point = details.localPosition;
                if (_hitZone(_normalize(point, bounds)) case final zone?) {
                  react(zone, point);
                }
              },
              child: Stack(
                children: [
                  Positioned.fromRect(
                    rect: bounds,
                    child: const RepaintBoundary(
                      child: Image(
                        image: AssetImage(
                          'src/features/divination/assets/assistant/roundie-fixed.png',
                        ),
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  Positioned.fromRect(
                    rect: bounds,
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          key: ValueKey(('jelly-expression', _expression.name)),
                          painter: _JellyFacePainter(
                            expression: _expression,
                            reaction: _reaction,
                            blink: _blink,
                            still: !_canAnimate,
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final entry in _zones.entries)
                    Positioned.fromRect(
                      rect: Rect.fromPoints(
                        _project(entry.value.topLeft, bounds),
                        _project(entry.value.bottomRight, bounds),
                      ),
                      child: _keyboardZone(entry.key, dark, () {
                        react(entry.key, _project(entry.value.center, bounds));
                      }),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _keyboardZone(JellyTouchZone zone, bool dark, VoidCallback activate) =>
      Semantics(
        label: context.uiLabel('点助手的${zone.label}'),
        button: true,
        onTap: activate,
        child: FocusableActionDetector(
          onShowFocusHighlight: (visible) {
            if (visible) {
              setState(() => _focus = zone);
            } else if (_focus == zone) {
              setState(() => _focus = null);
            }
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => activate(),
            ),
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: _focus == zone
                  ? Border.all(
                      color: dark
                          ? const Color(0xffffc9df)
                          : const Color(0xff744160),
                      width: 2,
                    )
                  : null,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      );
}

const _zones = {
  JellyTouchZone.forehead: Rect.fromLTRB(.29, .27, .71, .50),
  JellyTouchZone.leftCheek: Rect.fromLTRB(.20, .52, .47, .73),
  JellyTouchZone.rightCheek: Rect.fromLTRB(.53, .52, .80, .73),
  JellyTouchZone.feet: Rect.fromLTRB(.32, .72, .68, .82),
};

JellyTouchZone? _hitZone(Offset point) {
  if (_zones[JellyTouchZone.feet]!.contains(point)) return JellyTouchZone.feet;
  final x = (point.dx - .5) / .351;
  final y = (point.dy - .495) / .282;
  if (x * x + y * y > 1 || point.dy < .224) return null;
  if (point.dy < .52) return JellyTouchZone.forehead;
  return point.dx < .5 ? JellyTouchZone.leftCheek : JellyTouchZone.rightCheek;
}

Rect _portraitBounds(Size size) {
  final extent = math.min(size.width * .84, size.height * .94);
  return Rect.fromCenter(
    center: Offset(size.width / 2, size.height * .47),
    width: extent,
    height: extent,
  );
}

Offset _project(Offset point, Rect bounds) =>
    bounds.topLeft + Offset(point.dx * bounds.width, point.dy * bounds.height);

Offset _normalize(Offset point, Rect bounds) => Offset(
  (point.dx - bounds.left) / bounds.width,
  (point.dy - bounds.top) / bounds.height,
);
