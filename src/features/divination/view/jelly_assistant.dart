import 'dart:math' as math;
import 'dart:ui' as ui;

// Keep the SDK Material import for host projects on Flutter 3.27 and later.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../ui/interface_language.dart';

part 'jelly_motion.dart';
part 'jelly_painter.dart';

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
  static const _portrait = AssetImage(
    'src/features/divination/assets/assistant/jelly_assistant.png',
  );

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
  late final _repaint = Listenable.merge([_idle, _reaction]);
  late final AppLifecycleListener _lifecycle;
  late final _imageListener = ImageStreamListener(_loaded);
  ImageStream? _stream;
  ImageInfo? _image;
  ui.ImageShader? _shader;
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
    final stream = _portrait.resolve(createLocalImageConfiguration(context));
    if (stream.key != _stream?.key) {
      _stream?.removeListener(_imageListener);
      _stream = stream..addListener(_imageListener);
    }
    _sync();
  }

  @override
  void didUpdateWidget(covariant JellyAssistant oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ambientMotion != widget.ambientMotion) _sync();
  }

  void _loaded(ImageInfo info, bool synchronous) {
    _shader?.dispose();
    _image?.dispose();
    _image = info;
    _shader = ui.ImageShader(
      info.image,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.medium,
    );
    if (!synchronous && mounted) setState(() {});
  }

  void _sync() {
    if (!mounted) return;
    final visible =
        _visibleRoute &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    final drift = visible && widget.ambientMotion && !_reduce && !_keyboardOpen;
    if (drift && !_idle.isAnimating) {
      _idle.repeat();
    } else if (!drift) {
      _idle.stop();
    }
    if (!visible) _reaction.value = 1;
  }

  _JellyPose get _pose =>
      _JellyPose(_zone, _contact, _reduce ? 1 : _reaction.value);

  _JellyFrame _frame() => _JellyFrame(
    pose: _pose,
    previous: _reduce ? null : _previous,
    idle: _idle.value,
    feedback: _reaction.value,
    reduced: _reduce,
  );

  void _react(JellyTouchZone zone, Offset contact, Offset position) {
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
  }

  @override
  void dispose() {
    _stream?.removeListener(_imageListener);
    _shader?.dispose();
    _image?.dispose();
    _lifecycle.dispose();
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
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _JellyStagePainter(
                        image: _image?.image,
                        imageShader: _shader,
                        frame: _frame,
                        dark: dark,
                        repaint: _repaint,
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
