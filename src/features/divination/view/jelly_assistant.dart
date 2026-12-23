import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

// Keep the SDK Material import for host projects on Flutter 3.27 and later.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../ui/interface_language.dart';

import 'jelly_outfit.dart';

part 'jelly_expression.dart';
part 'jelly_expression_effects.dart';
part 'jelly_face_motion.dart';
part 'jelly_motion.dart';
part 'jelly_painter.dart';
part 'jelly_precipitation.dart';

enum JellyPrecipitation { rain, storm, snow }

/// Interactive regions of Jovian's original jelly octopus artwork.
enum JellyTouchZone {
  leftCheek('左脸颊'),
  rightCheek('右脸颊'),
  forehead('脑门'),
  feet('小脚');

  const JellyTouchZone(this.label);

  final String label;
}

/// A self-contained assistant for the landing page or another Flutter screen.
class JellyAssistant extends StatefulWidget {
  const JellyAssistant({
    super.key,
    this.onTouch,
    this.onContact,
    this.onExpression,
    this.greeting,
    this.ambientMotion = true,
    this.precipitation,
    this.sunlit = false,
    this.outfit = plainJelly,
  });

  static const stageAspectRatio = 1.13;
  static const portrait = AssetImage(
    'src/features/divination/assets/assistant/jelly_assistant.png',
  );

  final ValueChanged<JellyTouchZone>? onTouch;

  /// The touched region and position as fractions of the assistant's bounds.
  final void Function(JellyTouchZone zone, Offset position)? onContact;

  /// A null zone means the assistant switched to a happy face while idle.
  final void Function(
    JellyExpression face,
    JellyTouchZone? zone,
    Offset position,
  )?
  onExpression;
  final JellyExpression? greeting;
  final bool ambientMotion;
  final JellyPrecipitation? precipitation;
  final bool sunlit;
  final JellyOutfit outfit;

  @override
  State<JellyAssistant> createState() => _JellyAssistantState();
}

class _JellyAssistantState extends State<JellyAssistant>
    with TickerProviderStateMixin {
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  late final _reaction = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    animationBehavior: AnimationBehavior.preserve,
    value: 1,
  );
  late final _faceEffect = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3900),
    value: 1,
  );
  late final _repaint = Listenable.merge([_idle, _reaction, _faceEffect]);
  late final AppLifecycleListener _lifecycle;
  late final _imageListener = ImageStreamListener(_loaded);
  late final _faceListener = ImageStreamListener(_faceLoaded);
  ImageStream? _stream;
  ImageStream? _faceStream;
  ImageInfo? _body;
  ImageInfo? _face;
  ui.Image? _image;
  ui.ImageShader? _shader;
  JellyExpression _expression = JellyExpression.laugh;
  JellyExpression? _paintedFace;
  Timer? _idleFaceTimer;
  Timer? _tapWindow;
  int _consecutiveTaps = 0;
  JellyTouchZone _zone = JellyTouchZone.forehead;
  Offset _contact = _zones[JellyTouchZone.forehead]!.center;
  _JellyPose? _previous;
  JellyTouchZone? _focus;
  bool _reduce = false;
  bool _visibleRoute = true;
  bool _keyboardOpen = false;
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    _expression = widget.greeting ?? JellyExpression.laugh;
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _sync());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.of(context);
    _reduce = media.disableAnimations || media.accessibleNavigation;
    _keyboardOpen = media.viewInsets.bottom > 0;
    _visibleRoute =
        ModalRoute.isCurrentOf(context) != false &&
        // TickerMode.valuesOf is unavailable on older supported Flutter versions.
        // ignore: deprecated_member_use
        TickerMode.of(context);
    final stream = JellyAssistant.portrait.resolve(
      createLocalImageConfiguration(context),
    );
    if (stream.key != _stream?.key) {
      _stream?.removeListener(_imageListener);
      _stream = stream..addListener(_imageListener);
    }
    _resolveFace();
    _sync();
  }

  @override
  void didUpdateWidget(covariant JellyAssistant oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.outfit != oldWidget.outfit) _updatePortrait(true);
    if (oldWidget.ambientMotion != widget.ambientMotion) _sync();
    if (widget.greeting != null && widget.greeting != oldWidget.greeting) {
      _tapWindow?.cancel();
      _consecutiveTaps = 0;
      _expression = widget.greeting!;
      _resolveFace();
    }
  }

  void _loaded(ImageInfo info, bool synchronous) {
    _body?.dispose();
    _body = info;
    _updatePortrait(synchronous);
  }

  void _resolveFace() {
    final stream = _expression.asset.resolve(
      createLocalImageConfiguration(context),
    );
    if (stream.key == _faceStream?.key) return;
    _faceStream?.removeListener(_faceListener);
    _faceStream = stream..addListener(_faceListener);
    // Decode just the next likely reaction before another quick tap.
    unawaited(
      precacheImage(_expression.afterTap(_consecutiveTaps + 1).asset, context),
    );
  }

  void _faceLoaded(ImageInfo info, bool synchronous) {
    _face?.dispose();
    _face = info;
    _paintedFace = _expression;
    _startFaceEffect();
    _updatePortrait(synchronous);
  }

  bool get _cycles => _paintedFace == JellyExpression.sleepy;

  void _startFaceEffect() {
    if (!_canPlayEffect || !_expression._hasEffect) {
      _faceEffect.value = 1;
    } else if (widget.ambientMotion && _cycles) {
      _faceEffect
        ..value = 0
        ..repeat();
    } else {
      _faceEffect.forward(from: 0);
    }
  }

  void _updatePortrait(bool synchronous) {
    final body = _body?.image;
    if (body == null) return;
    final face = _face?.image;
    final portrait = face == null
        ? body.clone()
        : _paintedFace!.compose(body, face, widget.outfit);
    _shader?.dispose();
    _image?.dispose();
    _image = portrait;
    _shader = ui.ImageShader(
      portrait,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.medium,
    );
    if (!synchronous && mounted) setState(() {});
  }

  void _showExpression(JellyExpression next) {
    setState(() => _expression = next);
    _resolveFace();
  }

  void _startIdleFaces() {
    _idleFaceTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _showExpression(_expression.nextHappy);
      widget.onExpression?.call(_expression, null, const Offset(.5, .32));
    });
  }

  void _tapFace() {
    _tapWindow?.cancel();
    _tapWindow = Timer(const Duration(milliseconds: 1200), () {
      _consecutiveTaps = 0;
    });
    _showExpression(_expression.afterTap(++_consecutiveTaps));
    _idleFaceTimer?.cancel();
    _startIdleFaces();
  }

  bool get _visible =>
      _visibleRoute &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  bool get _canPlayEffect => _visible && !_reduce && !_keyboardOpen;

  void _sync() {
    if (!mounted) return;
    final drift = _canPlayEffect && widget.ambientMotion;
    if (drift && !_idle.isAnimating) {
      _idle.repeat();
      if (_cycles) _startFaceEffect();
    } else if (!drift && _idle.isAnimating) {
      _idle.stop();
      if (_cycles) _faceEffect.value = 1;
    }
    if (!_canPlayEffect) _faceEffect.value = 1;
    if (!_visible) {
      _reaction.value = 1;
      _tapWindow?.cancel();
      _consecutiveTaps = 0;
      _idleFaceTimer?.cancel();
      _idleFaceTimer = null;
    } else if (_idleFaceTimer == null) {
      _startIdleFaces();
    }
  }

  _JellyPose get _pose =>
      _JellyPose(_zone, _contact, _reduce ? 1 : _reaction.value);

  _JellyFrame _frame() => _JellyFrame(
    pose: _pose,
    previous: _reduce ? null : _previous,
    idle: _idle.value,
    feedback: _reaction.value,
    reduced: _reduce,
    blink: _idle.isAnimating && !_reaction.isAnimating
        ? _blinkAt(_idle.value)
        : 0,
    effect: _faceEffect.value,
  );

  void _react(JellyTouchZone zone, Offset contact, Offset position) {
    _tapFace();
    _previous = _reaction.isAnimating ? _pose : null;
    _zone = zone;
    _contact = contact;
    _reaction.duration = Duration(
      milliseconds: _reduce
          ? 310
          : switch (zone) {
              JellyTouchZone.leftCheek || JellyTouchZone.rightCheek => 760,
              JellyTouchZone.forehead => 780,
              JellyTouchZone.feet => 910,
            },
    );
    _reaction.forward(from: 0);
    widget.onTouch?.call(zone);
    widget.onContact?.call(zone, position);
    widget.onExpression?.call(_expression, zone, position);
  }

  @override
  void dispose() {
    _idleFaceTimer?.cancel();
    _tapWindow?.cancel();
    _stream?.removeListener(_imageListener);
    _faceStream?.removeListener(_faceListener);
    _face?.dispose();
    _body?.dispose();
    _shader?.dispose();
    _image?.dispose();
    _lifecycle.dispose();
    _faceEffect.dispose();
    _reaction.dispose();
    _idle.dispose();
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
          Offset hitPoint(Offset point) =>
              _frame().inverse(_normalize(point, bounds));
          void react(JellyTouchZone zone, Offset contact, Offset local) =>
              _react(
                zone,
                contact,
                Offset(local.dx / size.width, local.dy / size.height),
              );
          return MouseRegion(
            cursor: _hover
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onHover: (event) {
              final changed = _hitZone(hitPoint(event.localPosition)) != null;
              if (changed != _hover) setState(() => _hover = changed);
            },
            onExit: (_) {
              if (_hover) setState(() => _hover = false);
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (details) {
                final point = hitPoint(details.localPosition);
                final zone = _hitZone(point);
                if (zone != null) react(zone, point, details.localPosition);
              },
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      key: ValueKey('jelly-face-${_expression.name}'),
                      painter: _JellyStagePainter(
                        face: _paintedFace,
                        faceSheet: _paintedFace?._hasEffect == true
                            ? _face?.image
                            : null,
                        sunlit: widget.sunlit,
                        image: _image,
                        imageShader: _shader,
                        frame: _frame,
                        dark: dark,
                        repaint: _repaint,
                      ),
                    ),
                  ),
                  if (widget.precipitation case final weather?
                      when _image != null)
                    Positioned(
                      top: -bounds.width * .43,
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _JellyPrecipitationPainter(
                              weather,
                              bounds,
                              _frame,
                              _repaint,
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
                        final center = entry.value.center;
                        react(
                          entry.key,
                          center,
                          _project(_frame().project(center), bounds),
                        );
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
  JellyTouchZone.forehead: Rect.fromLTRB(.29, .20, .71, .52),
  JellyTouchZone.leftCheek: Rect.fromLTRB(.13, .56, .45, .76),
  JellyTouchZone.rightCheek: Rect.fromLTRB(.55, .56, .87, .76),
  JellyTouchZone.feet: Rect.fromLTRB(.27, .79, .73, .90),
};

JellyTouchZone? _hitZone(Offset p) {
  if (_zones[JellyTouchZone.feet]!.contains(p)) return JellyTouchZone.feet;
  // Reject the transparent area around the round silhouette and the headphone arch.
  final nx = (p.dx - .5) / .442;
  final ny = (p.dy - .51) / .33;
  if (nx * nx + ny * ny > 1 || p.dy < .225) return null;
  if (p.dy < .54) return JellyTouchZone.forehead;
  return p.dx < .5 ? JellyTouchZone.leftCheek : JellyTouchZone.rightCheek;
}

const _portraitCenterY = .47;
const _portraitHeight = .94;
// Keep the tips of the feet and crop away the shadow baked into the image.
const _portraitSourceBottom = .895;

Rect _portraitBounds(Size size) {
  final length = math.min(size.width * .84, size.height * _portraitHeight);
  return Rect.fromCenter(
    center: Offset(size.width / 2, size.height * _portraitCenterY),
    width: length,
    height: length,
  );
}

Offset _project(Offset p, Rect bounds) =>
    bounds.topLeft + Offset(p.dx * bounds.width, p.dy * bounds.height);

Offset _normalize(Offset p, Rect bounds) => Offset(
  (p.dx - bounds.left) / bounds.width,
  (p.dy - bounds.top) / bounds.height,
);
