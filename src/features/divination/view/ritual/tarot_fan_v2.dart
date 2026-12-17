import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import 'tarot_daylight.dart';
import 'tarot_deck.dart';
import 'tarot_fan_v2_layout.dart';
import 'tarot_fan_spread.dart';
import 'tarot_orbit_art.dart';
import 'tarot_moon.dart';

class TarotRitualFanV2 extends StatefulWidget {
  const TarotRitualFanV2({
    super.key,
    required this.layout,
    required this.held,
    required this.busy,
    required this.reducedMotion,
    required this.playEntrance,
    required this.choose,
    this.active = true,
    this.spinning = true,
    this.returning = false,
    this.pile,
  });

  final TarotFanV2Layout layout;
  final Set<int> held;
  final bool busy, active, spinning, reducedMotion, playEntrance;
  final Rect? pile;
  final bool returning;
  final void Function(int slot, TarotCardOrigin origin) choose;

  @override
  TarotRitualFanV2State createState() => TarotRitualFanV2State();
}

enum _Intent { undecided, spin, draw, adjust }

class _Grip {
  _Grip(this.pointer, this.slot, this.down, this.origin, this.normal, this.time)
    : last = down,
      position = origin;

  final int pointer, slot;
  final Offset down, normal;
  final FanCardPose origin;
  final Duration firstFrame =
      SchedulerBinding.instance.currentSystemFrameTimeStamp;
  int? adjusted;
  Duration time;
  Offset last;
  FanCardPose position;
  _Intent intent = _Intent.undecided;
  double velocity = 0;
  double emphasis = 0;
  Offset linearVelocity = Offset.zero;
  bool armed = false;
}

class TarotRitualFanV2State extends State<TarotRitualFanV2>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _turn = 2 * math.pi;
  static const _launchSeconds = .62;
  static const _returnSeconds = .24;

  final _keyboard = FocusNode();
  final _frames = ValueNotifier(0);
  final _closure = ValueNotifier(1.0);
  Map<int, double>? _from;
  late Set<int> _spacing;
  double _closeTime = 1;
  final _spread = TarotFanSpread();
  double _brake = 0, _pace = 1;
  int? _taken;
  late final Ticker _ticker = createTicker(_tick);
  late final _small = TarotBackTexture(_imageLoaded),
      _large = TarotBackTexture(_imageLoaded);
  Duration _elapsed = Duration.zero;
  double _seconds = 0, _entrance = 1, _bounce = 0, _wheel = 0;
  double _outer = 0, _inner = 0, _coast = 0, _energy = 0;
  int _focus = -1;
  bool _keyboardMode = false,
      _coastOuter = true,
      _resumed = true,
      _submitted = false;
  bool? _dark;
  _Grip? _grip, _returning;

  double get outerAngle => _outer;
  double get innerAngle => _inner;
  int get focusedSlot => _focus;
  TarotFanV2Layout get _layout => widget.layout;
  bool get _moving => _resumed && widget.active && !widget.reducedMotion;
  bool get _auto =>
      widget.spinning && _ready && !_keyboardMode && _grip == null;
  bool get _ready =>
      _resumed &&
      widget.active &&
      !widget.busy &&
      _returning == null &&
      _closure.value >= 1 &&
      _focus >= 0;

  FanCardPose poseOf(int slot) => _pose(slot);
  Offset exposedPoint(int slot) => _layout.exposedCenter(slot, _pose(slot));

  FanCardPose _pose(int slot, {bool local = false}) =>
      _spread.apply(_layout, slot, _basePose(slot, local: local));

  FanCardPose _basePose(int slot, {bool local = false}) => _layout.pose(
    slot,
    outerAngle: local ? 0 : _outer,
    innerAngle: local ? 0 : _inner,
    held: _spacing,
    from: _from,
    progress: _closure.value,
  );

  void _redistribute(Set<int> target) {
    if (setEquals(target, _spacing)) return;
    _from = {
      for (int slot = 0; slot < _layout.capacity; slot++)
        if (!_spacing.contains(slot)) slot: _pose(slot, local: true).angle,
    };
    _closeTime = 0;
    _closure.value = 0;
    _spacing = target;
  }

  @override
  void initState() {
    super.initState();
    _spacing = widget.held;
    WidgetsBinding.instance.addObserver(this);
    _focus = _available(0);
    _entrance = widget.playEntrance && _moving ? 0 : 1;
    _syncTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (dark == _dark) return;
    _dark = dark;
    final config = createLocalImageConfiguration(context);
    _small.load(tarotRingImage, config, daylight: !dark);
    _large.load(tarotBackImage, config, daylight: !dark);
  }

  void _imageLoaded() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(TarotRitualFanV2 oldWidget) {
    super.didUpdateWidget(oldWidget);
    final resized = oldWidget.layout.capacity != _layout.capacity;
    final changed = !setEquals(oldWidget.held, widget.held) || resized;
    final reset =
        changed ||
        widget.busy ||
        !widget.active ||
        oldWidget.layout.safe != _layout.safe ||
        oldWidget.reducedMotion != widget.reducedMotion;
    if (reset) _resetMotion();
    if (changed) _focus = _available(0);
    if (resized || !_moving) {
      _from = null;
      _closure.value = 1;
      _spacing = widget.held;
    } else {
      final target = widget.returning && _taken != null
          ? (Set<int>.of(widget.held)..remove(_taken))
          : widget.held;
      _redistribute(target);
    }
    // Snapshot the open gap in _redistribute before clearing it on a draw.
    if (reset) _spread.clear();
    if (oldWidget.spinning != widget.spinning) {
      _keyboardMode = false;
      _brake = 0;
      _aim(null);
    }
    if (!widget.spinning) _coast = 0;
    _syncTicker();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (_resumed == active) return;
    setState(() {
      _resumed = active;
      if (!_resumed) {
        _resetMotion();
        _spread.clear();
      }
    });
    _syncTicker();
  }

  void _resetMotion() {
    _grip = _returning = null;
    _keyboardMode = false;
    _energy = _coast = _brake = 0;
    _pace = 1;
    _entrance = 1;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _small.dispose();
    _large.dispose();
    _frames.dispose();
    _closure.dispose();
    _spread.dispose();
    _keyboard.dispose();
    super.dispose();
  }

  int _available(int slot, [int step = 1]) {
    final n = _layout.capacity;
    for (int i = 0; i < n; i++) {
      final candidate = (slot + step * i) % n;
      if (!widget.held.contains(candidate)) return candidate;
    }
    return -1;
  }

  void _syncTicker() {
    final animate =
        _moving &&
        (_auto ||
            _entrance < 1 ||
            _closure.value < 1 ||
            _spread.animating ||
            _returning != null ||
            _energy > .002 ||
            _grip?.intent == _Intent.draw);
    if (animate && !_ticker.isActive) {
      _elapsed = Duration.zero;
      _ticker.start();
    } else if (!animate && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _refresh() {
    _frames.value++;
    _syncTicker();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _elapsed).inMicroseconds / 1e6;
    _elapsed = elapsed;
    if (dt <= 0) return;
    final step = math.min(.05, dt);
    _seconds += step;
    if (_entrance < 1) _entrance = math.min(1, _entrance + dt / _launchSeconds);
    if (_closure.value < 1) {
      _closeTime = math.min(
        1,
        _closeTime + dt / (widget.returning ? .23 : .28),
      );
      _closure.value = Curves.easeInOutCubic.transform(_closeTime);
      if (_closeTime >= 1) {
        _from = null;
        setState(() {});
      }
    }
    _spread.advance(dt);
    if (_returning != null) {
      _bounce += dt / _returnSeconds;
      if (_bounce >= 1) setState(() => _returning = null);
    }
    if (_auto) {
      final target = 1 - _brake;
      final drag = target < _pace ? 24.0 : 9.5;
      final decay = math.exp(-step * drag);
      final travel = target * step + (_pace - target) * (1 - decay) / drag;
      _pace = target + (_pace - target) * decay;
      _outer += travel * _turn / 56;
      _inner -= travel * _turn / 41;
      if (_coast != 0) {
        // Integrate exponential friction, independent of the refresh rate.
        final decay = math.exp(-step * 5.7);
        _rotate(_coastOuter, _coast * (1 - decay) / 5.7);
        _coast *= decay;
        if (_coast.abs() < .015) _coast = 0;
      }
    }
    _energy *= math.exp(-step * 4.9);
    _refresh();
  }

  void _rotate(bool outer, double delta) {
    if (outer) {
      _outer += delta;
    } else {
      _inner += delta;
    }
    _energy = math.min(1, _energy + delta.abs() * 1.15);
  }

  // Hit test against displayed paper, including the two ends of the ring.
  // Lifting a card must not cause the next pointer sample to pick its neighbour.
  bool _covers(Offset point, FanCardPose card, {double margin = 0}) {
    final v = point - card.center;
    final c = math.cos(card.angle), s = math.sin(card.angle);
    return (c * v.dx + s * v.dy).abs() <= card.width * .5 + margin &&
        (c * v.dy - s * v.dx).abs() <= _cardHeight(card) * .5 + margin;
  }

  int? _hit(Offset point, {bool browsing = false}) {
    final top = _spread.focus;
    if (top != null &&
        _spread.lift(top) > 0 &&
        _covers(point, _pose(top), margin: browsing ? 1.8 : 0))
      return top;
    if (!_spread.isEmpty) {
      for (final slot in _spread.raised) {
        if (slot != top && _covers(point, _pose(slot))) return slot;
      }
    }
    return _layout.hit(
      point,
      outerAngle: _outer,
      innerAngle: _inner,
      held: widget.held,
      displayedAngle: _spread.isEmpty ? null : (slot) => _pose(slot).angle,
    );
  }

  void _aim(int? slot, {double amount = 1}) {
    _spread.aim(
      _layout,
      widget.held,
      slot,
      reduced: widget.reducedMotion,
      amount: amount,
    );
    if (slot != null) _focus = slot;
    _syncTicker();
  }

  void _leave() {
    if (_grip != null || _keyboardMode) return;
    _brake = 0;
    _aim(null);
    _refresh();
  }

  void _hover(PointerHoverEvent event) {
    if (!_ready || _grip != null || _entrance < 1 || _submitted) return;
    _keyboardMode = false;
    final point = event.localPosition;
    final r = point - _layout.center;
    final distance = r.distance;
    final radius = distance > (_layout.outerRadius + _layout.innerRadius) / 2
        ? _layout.outerRadius
        : _layout.innerRadius;
    final edge = (distance - radius).abs() - _layout.height * .5;
    int? slot = _hit(point, browsing: true);
    final proximity = math.min(24.0, _layout.diameter * .075);
    if (slot == null && (edge > proximity || distance == 0 || proximity == 0)) {
      _leave();
      return;
    }
    // A nearby cursor slows the deck before it touches paper. Only a real
    // card cover can be clicked, never a point in the approach band.
    _brake = slot != null ? 1 : 1 - (edge / proximity).clamp(0.0, 1.0);
    if (_brake > .15) _coast = 0;
    if (slot == null && _brake > .42) {
      slot = _hit(_layout.center + r * (radius / distance), browsing: true);
    }
    _aim(slot, amount: _brake < .83 ? .37 : .69);
  }

  void _down(PointerDownEvent event) {
    if (!_ready ||
        _submitted ||
        _grip != null ||
        (event.buttons & kPrimaryButton) == 0)
      return;
    // The dealt cards have not reached the ring's hit positions yet.
    // A tap here completes the deal without taking a hidden card.
    if (_entrance < 1) {
      _entrance = 1;
      _refresh();
      return;
    }
    final point = event.localPosition;
    final slot = _hit(point);
    if (slot == null) {
      _leave();
      return;
    }
    _keyboard.requestFocus();
    _keyboardMode = false;
    _entrance = 1;
    _focus = slot;
    _coast = 0;
    final origin = _basePose(slot);
    _brake = 0;
    _pace = 0;
    _grip = _Grip(
      event.pointer,
      slot,
      point,
      origin,
      Offset(math.sin(origin.angle), -math.cos(origin.angle)),
      event.timeStamp,
    );
    _aim(slot);
    setState(() {});
    _refresh();
  }

  void _move(PointerMoveEvent event) {
    final grip = _grip;
    if (grip == null || grip.pointer != event.pointer || !_ready) return;
    final point = event.localPosition, delta = point - grip.down;
    if (grip.intent == _Intent.undecided) {
      if (delta.distanceSquared < 64) return;
      final radial = (delta.dx * grip.normal.dx + delta.dy * grip.normal.dy)
          .abs();
      // A gesture locks to one axis. A fast sweep must never become a pick,
      // even when the finger leaves the circular track at the end.
      final radiusChange =
          ((point - _layout.center).distance -
                  (grip.down - _layout.center).distance)
              .abs();
      final elapsed =
          event.timeStamp == Duration.zero && grip.time == Duration.zero
          ? SchedulerBinding.instance.currentSystemFrameTimeStamp -
                grip.firstFrame
          : event.timeStamp - grip.time;
      if (radial > delta.distance * .72 && radiusChange > 4) {
        grip.intent = _Intent.draw;
      } else if (elapsed >= const Duration(milliseconds: 280)) {
        grip.intent = _Intent.adjust;
        grip.adjusted = grip.slot;
      } else {
        grip.intent = _Intent.spin;
        _aim(null);
      }
      setState(() {});
    }
    if (grip.intent == _Intent.adjust) {
      final hit = _hit(point);
      final next =
          hit != null && _layout.isOuter(hit) == _layout.isOuter(grip.slot)
          ? hit
          : null;
      if (next != grip.adjusted) {
        grip.adjusted = next;
        _aim(next);
        if (next != null) {
          if (!widget.reducedMotion) HapticFeedback.selectionClick();
        }
        setState(() {});
      }
    } else if (grip.intent == _Intent.spin) {
      final a = grip.last - _layout.center, b = point - _layout.center;
      if (a.distance > _layout.diameter * .15 &&
          b.distance > _layout.diameter * .15) {
        final angle = math.atan2(
          a.dx * b.dy - a.dy * b.dx,
          a.dx * b.dx + a.dy * b.dy,
        );
        final dt = ((event.timeStamp - grip.time).inMicroseconds / 1e6).clamp(
          .003,
          .12,
        );
        final sample = (angle / dt).clamp(-6.0, 6.0);
        grip.velocity += (sample - grip.velocity) * (1 - math.exp(-dt * 24));
        _rotate(_layout.isOuter(grip.slot), angle);
      }
    } else {
      final dt = (event.timeStamp - grip.time).inMicroseconds / 1e6;
      if (dt > 0 && dt < .12) {
        final instant = (point - grip.last) / dt;
        grip.linearVelocity +=
            (instant - grip.linearVelocity) * (1 - math.exp(-dt * 32));
      } else {
        grip.linearVelocity = Offset.zero;
      }
      _follow(grip, delta);
    }
    grip.last = point;
    grip.time = event.timeStamp;
    _refresh();
  }

  void _follow(_Grip grip, Offset delta) {
    // Continue from the current lift, including a partially completed press.
    final from = _pressed(grip);
    final t = Curves.easeInOutSine.transform(
      ((delta.distance - 8) / 46).clamp(0.0, 1.0),
    );
    final reach = (delta.dx * grip.normal.dx + delta.dy * grip.normal.dy).abs();
    if (!grip.armed && reach >= 24) {
      grip.armed = true;
      _energy = 1;
      if (!widget.reducedMotion) HapticFeedback.selectionClick();
    } else if (reach < 12) {
      grip.armed = false;
    }
    grip.emphasis = ui.lerpDouble(
      _spread.lift(grip.slot),
      1,
      Curves.easeOut.transform(((delta.distance - 8) / 16).clamp(0.0, 1.0)),
    )!;
    grip.position = (
      center: Offset.lerp(from.center, grip.origin.center, t)! + delta,
      width: ui.lerpDouble(from.width, _layout.diameter * .128, t)!,
      angle: from.angle * (1 - t),
      lift: ui.lerpDouble(from.lift, 1, t)!,
    );
  }

  void _release(PointerEvent event, {bool cancelled = false}) {
    final grip = _grip;
    if (grip == null || grip.pointer != event.pointer) return;
    _grip = null;
    setState(() {});
    final delta = event.localPosition - grip.down;
    switch (grip.intent) {
      case _Intent.spin:
        final recent =
            event.timeStamp - grip.time < const Duration(milliseconds: 90);
        if (!cancelled && _moving && _auto && recent) {
          _pace = 1;
          _coast = grip.velocity;
          _coastOuter = _layout.isOuter(grip.slot);
        }
      case _Intent.undecided:
        if (!cancelled && delta.distanceSquared < 64)
          _choose(grip.slot, _pressed(grip), home: grip.origin);
      case _Intent.adjust:
        final slot = grip.adjusted;
        // Settling neighbours may move under a stationary finger.
        if (!cancelled &&
            slot != null &&
            ((event.localPosition - grip.last).distanceSquared < 4 ||
                _hit(event.localPosition) == slot)) {
          _choose(slot, _pressed(grip), home: _basePose(slot));
        }
      case _Intent.draw:
        if (!cancelled) _follow(grip, delta);
        if (!cancelled && grip.armed) {
          _choose(
            grip.slot,
            grip.position,
            flash: 0.0,
            home: grip.origin,
            velocity:
                event.timeStamp - grip.time < const Duration(milliseconds: 90)
                ? grip.linearVelocity
                : Offset.zero,
          );
        } else if (_moving) {
          _returning = grip;
          _bounce = 0;
        }
    }
    _aim(null);
    _refresh();
  }

  FanCardPose _pressed(_Grip grip) => _pose(grip.adjusted ?? grip.slot);

  void _choose(
    int slot,
    FanCardPose pose, {
    double? flash,
    FanCardPose? home,
    Offset velocity = Offset.zero,
  }) {
    if (!_ready ||
        _submitted ||
        _grip != null ||
        !_layout.contains(slot) ||
        widget.held.contains(slot))
      return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    _submitted = true;
    _taken = slot;
    _entrance = 1;
    _coast = 0;
    // Guard the event-to-build interval before the host reports busy / held.
    WidgetsBinding.instance.addPostFrameCallback((_) => _submitted = false);
    if (!widget.reducedMotion && flash == null) HapticFeedback.selectionClick();
    _refresh();
    Rect frame(FanCardPose card) => Rect.fromCenter(
      center: box.localToGlobal(card.center),
      width: card.width,
      height: _cardHeight(card),
    );
    widget.choose(slot, (
      frame: frame(pose),
      velocity: velocity,
      homeFrame: frame(home ?? pose),
      homeAngle: (home ?? pose).angle,
      angle: pose.angle,
      opacity: 1,
      pullFlash: flash,
    ));
  }

  void _nudge(int step, {bool crossRing = false}) {
    if (!_ready || _grip != null) return;
    _keyboardMode = true;
    _brake = 0;
    _entrance = 1;
    _coast = 0;
    if (crossRing && _layout.innerCount > 0) {
      final outer = !_layout.isOuter(_focus);
      _focus = _available(
        _layout.closestSlot(
          _pose(_focus).angle,
          outer: outer,
          phase: outer ? _outer : _inner,
          held: widget.held,
        ),
        step,
      );
    } else {
      _focus = _available(_focus + step, step);
    }
    _aim(_focus, amount: .69);
    _refresh();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (!_ready || _grip != null || event is KeyUpEvent)
      return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      _nudge(key == LogicalKeyboardKey.arrowLeft ? -1 : 1);
    } else if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown) {
      _nudge(key == LogicalKeyboardKey.arrowUp ? -1 : 1, crossRing: true);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent)
        _choose(_focus, _pose(_focus), home: _basePose(_focus));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _scroll(PointerSignalEvent signal) {
    if (!_ready ||
        _grip != null ||
        signal is! PointerScrollEvent ||
        _hit(signal.localPosition) == null)
      return;
    GestureBinding.instance.pointerSignalResolver.register(signal, (_) {
      final delta = signal.scrollDelta;
      _wheel += delta.dy.abs() >= delta.dx.abs() ? delta.dy : delta.dx;
      final steps = _wheel ~/ 34;
      if (steps != 0) {
        _wheel -= steps * 34;
        _nudge(steps.sign);
      }
    });
  }

  Widget _ring(bool outer) {
    final start = outer ? 0 : _layout.innerStart;
    final end = outer ? _layout.innerStart : _layout.capacity;
    final lifted = _pull?.slot;
    final hidden = lifted != null && _layout.isOuter(lifted) == outer
        ? lifted
        : null;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          painter: _RingArt(
            this,
            _layout,
            _small.image,
            _dark!,
            start,
            end,
            widget.held,
            hidden,
          ),
          isComplex: true,
        ),
        for (int i = start; i < end; i++)
          if (!widget.held.contains(i)) _selector(i, _pose(i, local: true)),
      ],
    );
  }

  Widget _selector(int slot, FanCardPose pose) => Positioned.fromRect(
    key: ValueKey('tarot-slot-$slot'),
    rect: Rect.fromCenter(
      center: _layout.exposedCenter(slot, pose),
      width: pose.width * .61,
      height: TarotFanV2Layout.heightForWidth(pose.width),
    ),
    child: Transform.rotate(
      angle: pose.angle,
      child: Semantics(
        container: true,
        button: true,
        sortKey: OrdinalSortKey(slot.toDouble()),
        label: context
            .uiLabel('选取第 {index} 张牌')
            .replaceFirst('{index}', '${slot + 1}'),
        onTap: _ready ? () => _choose(slot, _pose(slot)) : null,
      ),
    ),
  );

  _Grip? get _pull =>
      _returning ?? (_grip?.intent == _Intent.draw ? _grip : null);

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _keyboard,
    autofocus: true,
    onKeyEvent: _key,
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      hint: context.uiLabel('拨动牌环或轻触一张牌'),
      label: context
          .uiLabel('{count} 张塔罗牌阵')
          .replaceFirst('{count}', '${_layout.capacity - widget.held.length}'),
      child: MouseRegion(
        onExit: (_) => _leave(),
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerHover: _hover,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _release,
          onPointerCancel: (event) => _release(event, cancelled: true),
          onPointerSignal: _scroll,
          child: Stack(
            key: const ValueKey('tarot-arc'),
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  painter: _BaseArt(_layout, _dark!),
                  child: TarotMoon(diameter: _layout.diameter, dark: _dark!),
                ),
              ),
              Flow(
                delegate: _Rings(this),
                clipBehavior: Clip.none,
                children: [_ring(true), _ring(false)],
              ),
              RepaintBoundary(child: CustomPaint(painter: _Foreground(this))),
            ],
          ),
        ),
      ),
    ),
  );
}

// Flow retains two composited layers and their accessibility targets. The
// ticker changes only their transforms; no card is rebuilt on an idle frame.
class _Rings extends FlowDelegate {
  _Rings(this.state) : super(repaint: state._frames);
  final TarotRitualFanV2State state;

  @override
  void paintChildren(FlowPaintingContext context) {
    final center = state._layout.center;
    for (final i in [0, 1]) {
      final matrix = Matrix4.identity()
        ..translateByDouble(center.dx, center.dy, 0, 1)
        ..rotateZ(i == 0 ? state._outer : state._inner)
        ..translateByDouble(-center.dx, -center.dy, 0, 1);
      context.paintChild(
        i,
        transform: matrix,
        opacity: state._entrance < 1 ? 0 : 1,
      );
    }
  }

  @override
  bool shouldRepaint(_Rings oldDelegate) => true;
}

class _BaseArt extends CustomPainter {
  _BaseArt(this.layout, this.dark);
  final TarotFanV2Layout layout;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    paintOrbitBase(canvas, layout.center, layout.diameter, dark);
  }

  @override
  bool shouldRepaint(_BaseArt old) => layout != old.layout || dark != old.dark;
}

double _cardHeight(FanCardPose pose) => ui.lerpDouble(
  TarotFanV2Layout.heightForWidth(pose.width),
  pose.width / tarotAspectRatio,
  pose.lift,
)!;

void _drawCard(
  Canvas canvas,
  FanCardPose pose,
  ui.Image? image,
  bool dark,
  double focus,
  double seconds, {
  double exposure = 0,
}) {
  canvas.save();
  canvas.translate(pose.center.dx, pose.center.dy);
  canvas.rotate(pose.angle);
  paintOrbitCard(
    canvas,
    Rect.fromCenter(
      center: Offset.zero,
      width: pose.width,
      height: _cardHeight(pose),
    ),
    image,
    dark,
    focus,
    seconds,
    exposure: exposure,
  );
  canvas.restore();
}

class _RingArt extends CustomPainter {
  _RingArt(
    this.state,
    this.layout,
    this.image,
    this.dark,
    this.start,
    this.end,
    this.held,
    this.hidden,
  ) : super(
        repaint: Listenable.merge([
          state._closure,
          start == 0 ? state._spread.outer : state._spread.inner,
        ]),
      );
  final TarotRitualFanV2State state;
  final TarotFanV2Layout layout;
  final ui.Image? image;
  final bool dark;
  final int start, end;
  final Set<int> held;
  final int? hidden;

  @override
  void paint(Canvas canvas, Size size) {
    final count = end - start;
    if (count == 0) return;
    final cards = List<FanCardPose?>.generate(count, (index) {
      final slot = start + index;
      return slot == hidden ||
              held.contains(slot) ||
              state._spread.lift(slot) > 0
          ? null
          : state._pose(slot, local: true);
    });
    // Split the disc at its centre, painting each half from the far side.
    // The cut in z-order stays outside its clip. Neither end gets a double edge.
    for (final right in [true, false]) {
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(
          right ? layout.center.dx : 0,
          0,
          right ? size.width : layout.center.dx,
          size.height,
        ),
        doAntiAlias: false,
      );
      final first = right ? -count ~/ 4 : count ~/ 4;
      for (int i = 0; i < count; i++) {
        final index = (i + first) % count;
        final card = cards[index];
        if (card == null) continue;
        final x = card.center.dx - layout.center.dx;
        if ((right ? -x : x) > layout.width * 1.25) continue;
        // As the next paper lifts, the rest of this print is uncovered.
        var nextIndex = (index + 1) % count;
        while (nextIndex != index && held.contains(start + nextIndex)) {
          nextIndex = (nextIndex + 1) % count;
        }
        final next = cards[nextIndex];
        final radius = start == 0 ? layout.outerRadius : layout.innerRadius;
        final pitch = next == null
            ? hidden == start + nextIndex
                  ? 1.0
                  : .65 + .5 * state._spread.lift(start + nextIndex)
            : (next.angle - card.angle) % (2 * math.pi) * radius / card.width;
        _drawCard(
          canvas,
          card,
          image,
          dark,
          0,
          0,
          exposure: ((pitch - .65) / .35).clamp(0.0, 1.0),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RingArt old) =>
      layout != old.layout ||
      image != old.image ||
      dark != old.dark ||
      hidden != old.hidden ||
      !setEquals(held, old.held);
}

class _Foreground extends CustomPainter {
  _Foreground(this.state) : super(repaint: state._frames);
  final TarotRitualFanV2State state;

  void _deal(Canvas canvas) {
    final layout = state._layout;
    final box = state.context.findRenderObject() as RenderBox;
    final pile = state.widget.pile;
    final from = pile == null ? layout.center : box.globalToLocal(pile.center);
    bool pileDrawn = false;
    for (int slot = 0; slot < layout.capacity; slot++) {
      if (state.widget.held.contains(slot)) continue;
      final outer = layout.isOuter(slot);
      final delay = outer
          ? slot / layout.outerCount
          : (layout.capacity - slot) % layout.innerCount / layout.innerCount;
      final u = Curves.easeOutCubic.transform(
        ((state._entrance - delay * .29) / .71).clamp(0.0, 1.0),
      );
      // Unreleased cards still share the cut position.
      if (u == 0) {
        if (pileDrawn) continue;
        pileDrawn = true;
      }
      final to = state._pose(slot);
      final arc = (1 - u) * (outer ? -.65 : .65);
      final target =
          layout.center +
          Offset.fromDirection(
            to.angle + arc - math.pi / 2,
            outer ? layout.outerRadius : layout.innerRadius,
          );
      _drawCard(
        canvas,
        (
          center: Offset.lerp(from, target, u)!,
          width: ui.lerpDouble(
            pile?.width ?? layout.diameter * .128,
            to.width,
            u,
          )!,
          angle: to.angle * u,
          lift: 0.0,
        ),
        u < .5 ? state._large.image : state._small.image,
        state._dark!,
        0,
        0,
        exposure: 1 - u,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final layout = state._layout, dark = state._dark!;
    final pull = state._pull;
    final seconds = state._seconds;
    if (layout.diameter <= 0) return;
    if (state._entrance < 1) {
      _deal(canvas);
    } else {
      final current = state._spread.focus;
      void raised(int slot) {
        if (slot == pull?.slot || state.widget.held.contains(slot)) return;
        final pose = state._pose(slot);
        _drawCard(canvas, pose, state._large.image, dark, pose.lift, seconds);
      }

      for (final slot in state._spread.raised) {
        if (slot != current) raised(slot);
      }
      if (current != null && state._spread.lift(current) > 0) raised(current);
    }
    paintOrbitDust(
      canvas,
      layout.center,
      layout.diameter,
      dark,
      seconds,
      state._energy,
    );
    if (pull == null) return;
    final to = pull.origin, from = pull.position;
    // A near-critically damped spring with zero initial velocity. Limit
    // the overshoot to 2 logical pixels even on a cancelled long pull.
    final t = state._returning == null ? 0.0 : state._bounce.clamp(0.0, 1.0);
    final residual =
        math.exp(-7 * t) * (math.cos(5 * t) + 1.4 * math.sin(5 * t));
    final retraction =
        1.0 -
        math.max(
          -2.0 / math.max(2.0, (from.center - to.center).distance),
          residual,
        );
    final pose = (
      center: Offset.lerp(from.center, to.center, retraction)!,
      width: ui.lerpDouble(from.width, to.width, retraction)!,
      angle: ui.lerpDouble(from.angle, to.angle, retraction)!,
      lift: from.lift * (1.0 - retraction).clamp(0.0, 1.0),
    );
    _drawCard(
      canvas,
      pose,
      state._large.image,
      dark,
      pull.emphasis * (1.0 - retraction).clamp(0.0, 1.0),
      seconds,
    );
  }

  @override
  bool shouldRepaint(_Foreground oldDelegate) => true;
}
