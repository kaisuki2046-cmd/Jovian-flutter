import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

part 'orbit_dial_art.dart';
part 'orbit_dial_zodiac.dart';

typedef OrbitColors = ({
  Color disc,
  Color core,
  Color ring,
  Color planet,
  Color star,
  Color glint,
});

enum _OrbitLayer { base, outer, inner, foreground }

typedef OrbitPainters = ({
  CustomPainter base,
  CustomPainter outer,
  CustomPainter inner,
  CustomPainter foreground,
});

/// A square dial. The static motif and rotating tracks share the same center.
class OrbitDial extends StatefulWidget {
  const OrbitDial.compass({super.key, required OrbitColors colors})
    : _compassColors = colors,
      _painters = null,
      zodiac = null;

  const OrbitDial.zodiac(ZodiacOrbit sign, {super.key})
    : zodiac = sign,
      _painters = null,
      _compassColors = null;

  const OrbitDial.layers(OrbitPainters painters, {super.key})
    : _painters = painters,
      zodiac = null,
      _compassColors = null;

  final OrbitPainters? _painters;
  final ZodiacOrbit? zodiac;
  final OrbitColors? _compassColors;

  @override
  State<OrbitDial> createState() => _OrbitDialState();
}

class _OrbitDialState extends State<OrbitDial>
    with SingleTickerProviderStateMixin {
  static const _period = Duration(seconds: 12);
  late final _turn = AnimationController(vsync: this, duration: _period);
  // Both tracks share one timeline so the moon and planets never drift apart.
  late final _inner = _turn.drive(Tween<double>(begin: 0, end: -2));
  AppLifecycleListener? _lifecycle;
  Listenable? _scroll;
  bool _checkPending = false;
  bool _visible = false;
  bool _motion = false;

  @override
  void didUpdateWidget(covariant OrbitDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.zodiac == null) != (widget.zodiac == null)) {
      _configureMotion();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _configureMotion();
  }

  void _configureMotion() {
    _scroll?.removeListener(_checkVisibility);
    _scroll = null;
    if (widget.zodiac != null) {
      _lifecycle?.dispose();
      _lifecycle = null;
      // A visible report can lose window focus or move in a nested scroll
      // view. Let Flutter mute offstage ticks without stopping the timeline.
      if (MediaQuery.disableAnimationsOf(context)) {
        _turn.stop();
      } else if (!_turn.isAnimating) {
        // Newly mounted cards join the same phase as the report overview.
        final now =
            WidgetsBinding.instance.currentFrameTimeStamp.inMicroseconds;
        final period = _period.inMicroseconds;
        _turn.value = (now % period) / period;
        _turn.repeat();
      }
      return;
    }
    _lifecycle ??= AppLifecycleListener(onStateChange: (_) => _syncAnimation());
    _motion =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context);
    // The dashboard scrolls its header separately from the fortune list.
    _scroll = Listenable.merge([
      Scrollable.maybeOf(context, axis: Axis.vertical)?.position,
      context.findAncestorStateOfType<NestedScrollViewState>()?.outerController,
    ])..addListener(_checkVisibility);
    _syncAnimation();
    _checkVisibility();
  }

  void _checkVisibility() {
    if (_checkPending) return;
    _checkPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPending = false;
      if (!mounted || widget.zodiac != null) return;
      final box = context.findRenderObject()! as RenderBox;
      _visible = box.attached && box.hasSize && _inView(box);
      _syncAnimation();
    });
  }

  bool _inView(RenderBox box) {
    for (var parent = box.parent; parent != null; parent = parent.parent) {
      if (parent is RenderAbstractViewport) {
        final origin = box.localToGlobal(Offset.zero, ancestor: parent);
        if (!parent.paintBounds.overlaps(origin & box.size)) return false;
      }
    }
    return true;
  }

  void _syncAnimation() {
    final playing =
        _motion &&
        _visible &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (playing == _turn.isAnimating) return;
    if (playing) {
      _turn.repeat();
    } else {
      _turn.stop();
    }
  }

  @override
  void dispose() {
    _scroll?.removeListener(_checkVisibility);
    _lifecycle?.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.zodiac?._resolve(Theme.of(context).brightness);
    CustomPainter artwork(_OrbitLayer layer) {
      if (widget._painters case final painters?) {
        return switch (layer) {
          _OrbitLayer.base => painters.base,
          _OrbitLayer.outer => painters.outer,
          _OrbitLayer.inner => painters.inner,
          _OrbitLayer.foreground => painters.foreground,
        };
      }
      final colors = widget._compassColors ?? style!.colors;
      return _OrbitArt(layer, colors, widget.zodiac, style);
    }

    Widget layer(_OrbitLayer layer) =>
        RepaintBoundary(child: CustomPaint(painter: artwork(layer)));

    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              layer(_OrbitLayer.base),
              RotationTransition(turns: _turn, child: layer(_OrbitLayer.outer)),
              RotationTransition(
                turns: _inner,
                child: layer(_OrbitLayer.inner),
              ),
              layer(_OrbitLayer.foreground),
            ],
          ),
        ),
      ),
    );
  }
}
