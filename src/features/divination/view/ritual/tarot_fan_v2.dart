import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import 'tarot_deck.dart';
import 'tarot_fan_v2_layout.dart';

class TarotRitualFanV2 extends StatefulWidget {
  const TarotRitualFanV2({
    super.key,
    required this.layout,
    required this.held,
    required this.busy,
    required this.reducedMotion,
    required this.playEntrance,
    required this.choose,
    this.pile,
  });

  final TarotFanV2Layout layout;
  final Set<int> held;
  final bool busy, reducedMotion, playEntrance;
  final Rect? pile;
  final void Function(int slot, TarotCardOrigin origin) choose;

  @override
  State<TarotRitualFanV2> createState() => _TarotRitualFanV2State();
}

class _TarotRitualFanV2State extends State<TarotRitualFanV2>
    with SingleTickerProviderStateMixin {
  final _surface = GlobalKey();
  final _keyboard = FocusNode();
  final _frames = ValueNotifier(0);
  late final Ticker _ticker = createTicker(_tick);
  final _backs = <(int, int), Widget>{};
  late List<int> _slots;
  late List<double> _units;
  List<double>? _closingFrom;
  Duration _elapsed = Duration.zero;
  double _entrance = 0, _closingTime = 0;
  double _focus = 0, _peak = 0, _target = 0, _fade = 0;
  final _spread = _Spring();
  bool _show = false, _keyboardMode = false;
  bool _touching = false;
  int? _pointerId, _grippedSlot;
  Offset? _downAt, _waitAt, _mouseAt;
  FanCardPose? _grabbed, _returnFrom;
  Offset _dragTarget = Offset.zero, _following = Offset.zero;
  double _returnTime = 0, _wheel = 0;
  Timer? _dwellTimer;

  bool get _dragging => _grabbed != null;
  bool get _ready => !widget.busy && _entrance >= 1 && _returnFrom == null;
  RenderBox? get _box =>
      _surface.currentContext?.findRenderObject() as RenderBox?;
  TarotFanV2Layout get _layout => widget.layout;

  @override
  void initState() {
    super.initState();
    _slots = _available();
    _units = _layout.units(_slots.length, 0, 0);
    _entrance = widget.playEntrance && !widget.reducedMotion ? 0 : 1;
    if (_entrance < 1) _wake();
  }

  List<int> _available() => [
    for (var i = 0; i < _layout.capacity; i++)
      if (!widget.held.contains(i)) i,
  ];

  @override
  void didUpdateWidget(TarotRitualFanV2 oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!setEquals(oldWidget.held, widget.held) ||
        oldWidget.layout.capacity != _layout.capacity) {
      final previousCount = _slots.length;
      final oldUnits = Map.fromIterables(_slots, _units);
      _slots = _available();
      _units = [
        for (final (i, slot) in _slots.indexed)
          oldUnits[slot] ?? i / _slots.length,
      ];
      _closingFrom = _units;
      _closingTime = 0;
      _clearGrab();
      _show = false;
      _target = _focus = _peak = previousCount == 0 ? 0 : _peak % previousCount;
      _wake();
    }
    if (oldWidget.layout != widget.layout) {
      _mouseAt = null;
      _dwellTimer?.cancel();
      _clearGrab();
      _show = _keyboardMode && _show;
      _wake();
    }
    if (widget.busy && !oldWidget.busy) {
      _dwellTimer?.cancel();
      _clearGrab();
      _show = false;
      _wake();
    }
    final pointer = _mouseAt;
    if (!widget.busy && oldWidget.busy && pointer != null) {
      _inspect(pointer, const Duration(milliseconds: 140));
    }
    if (oldWidget.reducedMotion != widget.reducedMotion) _wake();
  }

  void _wake() {
    if (!_ticker.isActive) {
      _elapsed = Duration.zero;
      _ticker.start();
    }
  }

  double _follow(double current, double target, double dt, double tau) =>
      current + (target - current) * (1 - math.exp(-dt / tau));

  void _tick(Duration elapsed) {
    final dt = ((elapsed - _elapsed).inMicroseconds / 1e6).clamp(.001, .08);
    _elapsed = elapsed;
    final direct = widget.reducedMotion;
    _entrance = direct ? 1 : math.min(1, _entrance + dt / 1.08);

    if (!_dragging) {
      _focus = direct ? _target : _follow(_focus, _target, dt, .060);
      _peak = direct ? _focus : _follow(_peak, _focus, dt, .026);
      if ((_focus - _target).abs() < .004) _focus = _target;
      if ((_peak - _focus).abs() < .004) _peak = _focus;
      final change = dt / (_show ? .18 : .22);
      _fade = direct
          ? (_show ? 1 : 0)
          : (_fade + (_show ? change : -change)).clamp(0.0, 1.0);
      final target = _show
          ? Curves.easeOutCubic.transform(_fade)
          : _fade * _fade * _fade;
      if (direct) {
        _spread.snap(target);
      } else {
        _spread.advance(target, dt, frequency: 22, damping: .92);
      }
    } else {
      _following = direct
          ? _dragTarget
          : Offset(
              _follow(_following.dx, _dragTarget.dx, dt, .065),
              _follow(_following.dy, _dragTarget.dy, dt, .065),
            );
      if ((_following - _dragTarget).distance < .25) _following = _dragTarget;
    }
    if (_returnFrom != null) {
      _returnTime += dt;
      if (direct || _returnTime >= .30) {
        _returnFrom = null;
        _grippedSlot = null;
        if (_mouseAt case final point?)
          _inspect(point, const Duration(milliseconds: 140));
      }
    }

    final units = _layout.units(
      _slots.length,
      _peak,
      _spread.value.clamp(0.0, 1.0),
    );
    final startUnits = _closingFrom;
    if (startUnits != null) {
      _closingTime += dt;
      if (direct || _closingTime >= .26) {
        _closingFrom = null;
      } else {
        final mix =
            1 -
            _Spring.residual(
              _closingTime,
              frequency: 26,
              damping: .92,
            ).clamp(0.0, 1.0);
        for (var i = 0; i < units.length; i++) {
          units[i] = lerpDouble(startUnits[i], units[i], mix)!;
        }
      }
    }
    _units = units;
    _frames.value++;

    final settled =
        _peak == _focus &&
        _focus == _target &&
        _fade == (_show ? 1 : 0) &&
        _spread.resting;
    if (_entrance >= 1 &&
        (settled || _dragging) &&
        _following == _dragTarget &&
        _returnFrom == null &&
        _closingFrom == null) {
      _ticker.stop();
    }
  }

  void _setFocus(double value) {
    if (!_show && _spread.value < .01) {
      _target = _focus = _peak = value;
    } else {
      _target += TarotFanV2Layout.indexOffset(value - _target, _slots.length);
    }
    _show = true;
    _wake();
  }

  void _leave() {
    _mouseAt = null;
    _waitAt = null;
    _dwellTimer?.cancel();
    if (_pointerId == null && !_keyboardMode) {
      _show = false;
      _wake();
    }
  }

  void _pointAt(Offset point) {
    if (_pointerId != null) return;
    _keyboardMode = false;
    if (!_inspect(point, const Duration(milliseconds: 140))) {
      _leave();
      return;
    }
    _mouseAt = point;
  }

  int? _hit(Offset point) => _layout.hit(
    point,
    _units,
    focus: _peak,
    amount: _spread.value.clamp(0.0, 1.0),
  );

  bool _inspect(Offset point, Duration dwell) {
    final index = _hit(point);
    if (index == null) return false;
    if (widget.busy) return true;
    final focus = index.toDouble();
    if (_show && _ready) {
      _setFocus(focus);
      return true;
    }
    if (_dwellTimer?.isActive == true && (_waitAt! - point).distance <= 3)
      return true;
    _waitAt = point;
    _dwellTimer?.cancel();
    _dwellTimer = Timer(dwell, () {
      if (!mounted || widget.busy || _dragging) return;
      if (!_ready) {
        _inspect(point, dwell);
        return;
      }
      _setFocus(focus);
    });
    return true;
  }

  void _down(PointerDownEvent event) {
    if (!_ready || _pointerId != null || (event.buttons & kPrimaryButton) == 0)
      return;
    final hit = _hit(event.localPosition);
    final touching = event.kind != PointerDeviceKind.mouse;
    if (hit == null && !touching) return;
    _pointerId = event.pointer;
    _touching = touching;
    _keyboardMode = false;
    _keyboard.requestFocus();
    if (touching) {
      _dwellTimer?.cancel();
      _mouseAt = null;
      if (hit != null) _previewTouch(hit, event.localPosition);
    } else {
      _grippedSlot = _slots[hit!];
      _downAt = event.localPosition;
      if (!_show)
        _inspect(event.localPosition, const Duration(milliseconds: 140));
    }
  }

  void _previewTouch(int index, Offset point) {
    _grippedSlot = _slots[index];
    _downAt = point;
    _setFocus(index.toDouble());
  }

  double _pullDistance(Offset delta, int index) {
    final normal = _layout.outward(_units[index]);
    return delta.dx * normal.dx + delta.dy * normal.dy;
  }

  FanCardPose _pose(int index) => _layout.pose(
    index,
    _slots.length,
    _units[index],
    _peak,
    _spread.value.clamp(0.0, 1.0),
  );

  FanCardPose _dragPose(Offset offset) {
    final initial = _grabbed!;
    final power = Curves.easeOut.transform(
      (offset.distance / (_layout.height * .55)).clamp(0.0, 1.0),
    );
    return (
      center: initial.center + offset,
      width: lerpDouble(initial.width, _layout.width * 1.10, power)!,
      angle: initial.angle + (offset.dx * .00025).clamp(-.06, .06),
      lift: math.max(initial.lift, power),
    );
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _pointerId || !_ready) return;
    final point = event.localPosition;
    final anchor = _downAt;
    if (anchor == null) {
      if (_hit(point) case final index?) _previewTouch(index, point);
      return;
    }
    final delta = point - anchor;
    if (!_dragging) {
      final index = _slots.indexOf(_grippedSlot!);
      if (index < 0) return;
      if (_touching) {
        // Follow the row until the finger clearly pulls across it.
        final next = _hit(point);
        final pull = _pullDistance(delta, index).abs();
        final slide = math.sqrt(
          math.max(0, delta.distanceSquared - pull * pull),
        );
        final skipsAlongRing =
            next != null &&
            TarotFanV2Layout.indexOffset(
                  (next - index).toDouble(),
                  _slots.length,
                ).abs() >=
                3;
        if (skipsAlongRing ||
            pull < math.max(9, _layout.height * .14) ||
            pull < slide * 1.25) {
          if (next != null && (next != index || slide > 6)) {
            _previewTouch(next, point);
          }
          return;
        }
      } else if (delta.distance <= 6) {
        return;
      }
      _dwellTimer?.cancel();
      _grabbed = _pose(index);
      _following = delta * (1 - math.exp(-.016 / .065));
    }
    _dragTarget = delta;
    _wake();
  }

  void _release(PointerEvent event, {bool cancelled = false}) {
    if (_pointerId != event.pointer) return;
    final position = event.localPosition;
    final mouse = event.kind == PointerDeviceKind.mouse;
    _mouseAt = mouse ? position : null;
    _dwellTimer?.cancel();
    if (_dragging) {
      final slot = _grippedSlot!;
      final index = _slots.indexOf(slot);
      final distance = position - _downAt!;
      final along = _pullDistance(distance, index);
      final quarter = MediaQuery.sizeOf(context).height * .25;
      final enteredTop =
          event.position.dy <= quarter &&
          event.position.dy - distance.dy > quarter;
      final submit =
          !cancelled &&
          (_touching
              ? along.abs() > .30 * _layout.height
              : along > .30 * _layout.height ||
                    distance.distance > .55 * _layout.height ||
                    enteredTop);
      final pose = _dragPose(widget.reducedMotion ? distance : _following);
      _clearGrab();
      _show = false;
      if (submit) {
        _choose(slot, pose);
      } else if (!widget.reducedMotion) {
        _grippedSlot = slot;
        _returnFrom = pose;
        _returnTime = 0;
      }
    } else {
      _clearGrab();
      if (!mouse) {
        _show = false;
      } else if (!cancelled) {
        _inspect(position, const Duration(milliseconds: 140));
      }
    }
    if (cancelled) _leave();
    _wake();
  }

  void _clearGrab() {
    _pointerId = null;
    _touching = false;
    _grippedSlot = null;
    _grabbed = null;
    _returnFrom = null;
    _downAt = null;
    _dragTarget = _following = Offset.zero;
  }

  void _choose(int slot, FanCardPose pose) {
    final box = _box;
    if (box == null || !box.hasSize || !box.attached || !_ready) return;
    widget.choose(slot, (
      frame: Rect.fromCenter(
        center: box.localToGlobal(pose.center),
        width: pose.width,
        height: pose.width / tarotAspectRatio,
      ),
      angle: pose.angle,
      opacity: 1,
    ));
  }

  int get _activeSlot => _target.round() % _slots.length;

  void _nudge(int step) {
    if (_slots.isEmpty) return;
    _keyboardMode = true;
    _dwellTimer?.cancel();
    final from = _show ? _activeSlot : (step > 0 ? -1 : _slots.length);
    _setFocus(((from + step) % _slots.length).toDouble());
  }

  void _scroll(PointerSignalEvent signal) {
    if (!_ready ||
        _dragging ||
        signal is! PointerScrollEvent ||
        _hit(signal.localPosition) == null)
      return;
    GestureBinding.instance.pointerSignalResolver.register(signal, (_) {
      final delta = signal.scrollDelta;
      _wheel += delta.dy.abs() >= delta.dx.abs() ? delta.dy : delta.dx;
      final steps = _wheel ~/ 40;
      if (steps != 0) {
        _wheel -= steps * 40;
        _nudge(steps);
      }
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (!_ready || _pointerId != null || _slots.isEmpty || event is KeyUpEvent)
      return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      _nudge(key == LogicalKeyboardKey.arrowLeft ? -1 : 1);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) {
        final index = _show ? _activeSlot : 0;
        _choose(_slots[index], _pose(index));
      }
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _dwellTimer?.cancel();
    _ticker.dispose();
    _frames.dispose();
    _keyboard.dispose();
    super.dispose();
  }

  Widget _staticBack(int slot, int decode) => _backs.putIfAbsent(
    (slot, decode),
    () => RepaintBoundary(
      child: Material(
        elevation: 3,
        shape: const TarotCardShape(),
        clipBehavior: Clip.antiAlias,
        child: TarotBackArt(cacheWidth: decode),
      ),
    ),
  );

  Widget _card(BuildContext context, int index, int decode, bool raised) {
    final slot = _slots[index];
    var pose = _pose(index);
    if (raised && _dragging) {
      pose = _dragPose(_following);
    } else if (raised && _returnFrom != null) {
      final first = _returnFrom!;
      final remaining = _Spring.residual(
        _returnTime,
        frequency: 26,
        damping: .80,
      );
      final delta = first.center - pose.center;
      final limited = math.max(remaining, -2 / math.max(2, delta.distance));
      pose = (
        center: pose.center + delta * limited,
        width: lerpDouble(pose.width, first.width, limited)!,
        angle: lerpDouble(pose.angle, first.angle, limited)!,
        lift: lerpDouble(pose.lift, first.lift, remaining.clamp(0.0, 1.0))!,
      );
    }
    if (_entrance < 1) {
      final phase = Curves.easeOutCubic.transform(
        ((_entrance * 1080 - index * 3) /
                math.max(1, 1080 - (_slots.length - 1) * 3))
            .clamp(0.0, 1.0),
      );
      final box = _box, pile = widget.pile;
      final from = pile != null && box != null && box.hasSize && box.attached
          ? box.globalToLocal(pile.center)
          : _layout.pointAt(0);
      pose = (
        center: Offset.lerp(from, pose.center, phase)!,
        width: lerpDouble(pile?.width ?? _layout.width, pose.width, phase)!,
        angle: lerpDouble(TarotTableLayout.initialAngle, pose.angle, phase)!,
        lift: 0,
      );
    }
    final lift = pose.lift;
    final back = _staticBack(slot, decode);
    final decorated = lift < .025
        ? back
        : DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(pose.width * .041),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .45 * lift),
                  blurRadius: (raised ? 12 : 8) * lift,
                  offset: Offset(0, 4 * lift),
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                back,
                IgnorePointer(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(pose.width * .041),
                    child: Opacity(
                      opacity: .28 * lift,
                      child: Image.asset(
                        'src/features/divination/assets/tarot/star-trail-hover.webp',
                        cacheWidth: decode,
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
    return Positioned.fromRect(
      key: ValueKey('tarot-slot-$slot'),
      rect: Rect.fromCenter(
        center: pose.center,
        width: pose.width,
        height: pose.width / tarotAspectRatio,
      ),
      child: Transform.rotate(
        angle: pose.angle,
        child: Semantics(
          container: true,
          sortKey: OrdinalSortKey(slot.toDouble()),
          label: context
              .uiLabel('选取第 {index} 张牌')
              .replaceFirst('{index}', '${slot + 1}'),
          onTap: _ready ? () => _choose(slot, pose) : null,
          child: decorated,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final decode = math.max(
      1,
      (_layout.width * 1.10 * MediaQuery.devicePixelRatioOf(context)).ceil(),
    );
    _backs.removeWhere((key, _) => key.$2 != decode);
    return Focus(
      focusNode: _keyboard,
      autofocus: true,
      onKeyEvent: _key,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        hint: context.uiLabel('停留展开牌缝，向外拖出一张'),
        label: context
            .uiLabel('{count} 张塔罗牌阵')
            .replaceFirst('{count}', '${_slots.length}'),
        child: MouseRegion(
          onEnter: (event) => _pointAt(event.localPosition),
          onExit: (_) => _leave(),
          child: Listener(
            key: _surface,
            behavior: HitTestBehavior.translucent,
            onPointerHover: (event) => _pointAt(event.localPosition),
            onPointerDown: _down,
            onPointerMove: _move,
            onPointerUp: _release,
            onPointerCancel: (event) => _release(event, cancelled: true),
            onPointerSignal: _scroll,
            child: ListenableBuilder(
              listenable: _frames,
              builder: (context, _) {
                final raised = _dragging || _returnFrom != null
                    ? _slots.indexOf(_grippedSlot!)
                    : -1;
                return Stack(
                  key: const ValueKey('tarot-arc'),
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: _dragging ? .92 : 1,
                        child: Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [
                            for (var layer = 0; layer < _slots.length; layer++)
                              if (_layout.cardAtLayer(layer, _slots.length)
                                  case final i when i != raised)
                                _card(context, i, decode, false),
                          ],
                        ),
                      ),
                    ),
                    if (raised >= 0) _card(context, raised, decode, true),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Spring {
  double value = 0, _speed = 0;
  bool get resting => _speed == 0;

  void snap(double target) {
    value = target;
    _speed = 0;
  }

  void advance(
    double target,
    double dt, {
    required double frequency,
    required double damping,
  }) {
    final decay = damping * frequency;
    final angular = frequency * math.sqrt(1 - damping * damping);
    final displacement = value - target;
    final sine = math.sin(angular * dt), cosine = math.cos(angular * dt);
    final exponential = math.exp(-decay * dt);
    final wave = (_speed + decay * displacement) / angular;
    final next = exponential * (displacement * cosine + wave * sine);
    _speed =
        exponential * angular * (-displacement * sine + wave * cosine) -
        decay * next;
    value = target + next;
    if (next.abs() < .001 && _speed.abs() < .015) snap(target);
  }

  static double residual(
    double time, {
    required double frequency,
    required double damping,
  }) {
    final decay = frequency * damping;
    final angular = frequency * math.sqrt(1 - damping * damping);
    return math.exp(-time * decay) *
        (math.cos(angular * time) + decay / angular * math.sin(angular * time));
  }
}
