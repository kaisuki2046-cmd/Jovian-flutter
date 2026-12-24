import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/gestures.dart'
    show PointerScrollEvent, PointerScaleEvent;
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../../../../ui/jovian_icon.dart';
import 'ritual_haptics.dart';
import 'ritual_dialog.dart';
import 'ritual_finger.dart';
import 'tarot_cut_stage.dart';
import 'tarot_daylight.dart';
import 'tarot_deck.dart';
import 'tarot_parchment.dart';

part 'tarot_motion.dart';
part 'tarot_sequence_art.dart';
part 'tarot_sequence_panels.dart';
part 'tarot_shuffle_guide.dart';

enum _Step { shuffle, cut, draw }

/// Kept by the reading while the dialog is paused. Slots are the original
/// indices expected by the reading service, even after rotating the wheel.
class TarotSequenceState {
  Offset? entryCenter;
  _Step _step = _Step.shuffle;
  _DeckMotion? _deck;
  List<int> _cuts = const [];
  List<int>? _order;
  double _angle = _startAngle, _zoom = 1;
}

const _ink = Color(0xff30283e);
const _indigo = Color(0xff605b92);
const _instructions = ['选取第一张牌', '选取第二张牌', '选取第三张牌'];

class TarotSequence extends StatefulWidget {
  const TarotSequence({
    super.key,
    required this.state,
    required this.seed,
    required this.count,
    required this.selected,
    required this.active,
    required this.blocked,
    required this.choose,
    required this.pause,
    required this.flight,
    required this.notices,
  });
  final TarotSequenceState state;
  final int seed, count;
  final List<int> selected;
  final bool active, blocked;
  final ValueChanged<int> choose;
  final ValueChanged<bool> flight;
  final VoidCallback pause;
  final List<Widget> notices;

  @override
  State<TarotSequence> createState() => _TarotSequenceState();
}

class _TarotSequenceState extends State<TarotSequence>
    with TickerProviderStateMixin {
  TarotSequenceState get s => widget.state;
  bool get _still =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);
  late final _deck = s._deck ??= _DeckMotion(
    math.max(1, widget.count),
    widget.seed,
  );
  // A separate stream keeps the visual spacing independent of shuffle order.
  late final _spacing = _wheelSpacing(widget.seed, math.max(1, widget.count));
  late final _motion = AnimationController(vsync: this)
    ..addListener(_advance)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _settle();
    });
  late final _lift =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1250),
        reverseDuration: const Duration(milliseconds: 540),
      )..addStatusListener((status) {
        if (status == AnimationStatus.dismissed && _flying != null) _land();
      });
  // Fade the wheel alone so the paper stays continuous under the header.
  late final _wheelOpacity = ReverseAnimation(
    _lift.drive(CurveTween(curve: _liftToCenter)),
  );
  // The hint has its own clock so the wheel accepts input for all two seconds.
  late final AnimationController _wheelGuide =
      AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
        animationBehavior: AnimationBehavior.preserve,
      )..addListener(() {
        if (_wheelGuide.value == 1) setState(_wheelGuide.stop);
      });
  late final AnimationController _glide =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 450),
      )..addListener(() {
        if (mounted)
          setState(
            () => s._angle =
                _glideFrom +
                _glideBy * Curves.easeOutCubic.transform(_glide.value),
          );
      });
  double _glideFrom = 0, _glideBy = 0;
  _Move _move = _Move.idle;
  double _last = 0;
  final _cutKey = GlobalKey<TarotCutStageState>();
  late TarotCutPhase _phase = switch (s._cuts.length) {
    2 => TarotCutPhase.ready2,
    3 => TarotCutPhase.done,
    _ => TarotCutPhase.idle,
  };
  bool _confirming = false, _pinching = false;
  bool get _ready => _move == _Move.idle && _pointer == null && widget.active;
  late final _texture = TarotBackTexture(() {
    if (mounted) setState(() {});
  });
  bool? _dark;
  bool _started = false;
  int? _pointer, _flying;
  Offset? _previous;
  _Pose? _origin;
  double _startScale = 1;

  bool _guidePending = true;
  final _shuffleHaptics = ShuffleHaptics();
  bool _visible = true;

  void _checkShuffle() {
    if (_visible && widget.active && !widget.blocked) return;
    _shuffleHaptics.stop();
    _pointer = null;
    _previous = null;
  }

  @override
  void didUpdateWidget(TarotSequence oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkShuffle();
  }

  @override
  void initState() {
    super.initState();
    if (widget.selected.isNotEmpty) s._step = _Step.draw;
  }

  // Only a settled, interactive deck can teach the gesture.
  bool get _showGuide =>
      s._step == _Step.shuffle && _ready && !widget.blocked && _guidePending;

  void _acceptGuide() => _guidePending = false;

  // Let the question and toolbar disappear before their replacements arrive.
  // The moving deck stays visible as the landing page fades into the paper.
  late final _dealHeading = _motion.drive(
    CurveTween(curve: const Interval(.27, .46, curve: Curves.easeOut)),
  );
  Animation<double> get _headingOpacity =>
      _move == _Move.deal && s.entryCenter != null
      ? _dealHeading
      : kAlwaysCompleteAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    _checkShuffle();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_dark != dark) {
      _dark = dark;
      _texture.load(
        tarotBackImage,
        createLocalImageConfiguration(context),
        daylight: !dark,
        cool: true,
      );
    }
    if (!_started) {
      _started = true;
      if (s._step == _Step.shuffle && s._deck == null) {
        _play(_Move.deal, 1340);
      }
    }
  }

  @override
  void dispose() {
    _wheelGuide.dispose();
    _shuffleHaptics.stop();
    _lift.dispose();
    _motion.dispose();
    _glide.dispose();
    _texture.dispose();
    super.dispose();
  }

  void _play(_Move move, int ms) {
    _move = move;
    _last = 0;
    if (_still) {
      if (move == _Move.mix) _deck.advance(3);
      _settle();
      return;
    }
    _motion.duration = Duration(milliseconds: ms);
    _motion.forward(from: 0);
  }

  void _advance() {
    final t = _motion.value;
    final dt = t - _last;
    _last = t;
    if (dt <= 0) return;
    if (_move == _Move.coast) {
      _deck.advance(.48 * dt * (1 - t + dt / 2));
    } else if (_move == _Move.mix) {
      _deck.finger = Offset.fromDirection(2 * math.pi * t, .20);
      _deck.advance(5.8 * dt * math.sin(math.pi * (t - dt / 2)));
    }
  }

  void _settle() {
    final finished = _move;
    if (finished == _Move.mix) _shuffleHaptics.stop();
    _move = _Move.idle;
    if (finished == _Move.gather) {
      s._step = _Step.cut;
    } else if (finished == _Move.depart) {
      s._step = _Step.draw;
      _play(_Move.wheel, 820);
    } else if (finished == _Move.wheel) {
      _wheelGuide.forward(from: 0);
    }
    if (mounted && !_still) setState(() {});
  }

  void _next() {
    if (!_ready) return;
    setState(() {
      if (s._step == _Step.shuffle) {
        _acceptGuide();
        _play(_Move.gather, 565);
      } else if (s._step == _Step.cut && _phase == TarotCutPhase.done) {
        _play(_Move.depart, 340);
      }
    });
  }

  void _again() {
    if (!_ready || widget.blocked || !_visible) return;
    if (_still) {
      shufflePulse();
    } else {
      _shuffleHaptics.start();
    }
    setState(() {
      _acceptGuide();
      _deck.direction = 1;
      _play(_Move.mix, 1030);
    });
  }

  void _start(int id, Offset p, _Layout l) {
    if (widget.blocked || !_visible) return;
    if (!_ready && !(_move == _Move.coast && widget.active)) return;
    // Accept contact just outside the cards on the narrower dialog table.
    if (l.toDeck(p).distance > .60) return;
    setState(() {
      _motion.stop();
      _move = _Move.idle;
      _pointer = id;
      _previous = p;
      _acceptGuide();
      _deck.finger = l.toDeck(p);
      _deck.advance(.085);
    });
  }

  void _moveFinger(int id, Offset p, _Layout l) {
    if (id != _pointer) return;
    if (l.toDeck(p).distance > .61) {
      _shuffleHaptics.stop();
      return;
    }
    if (p == _previous) return;
    _shuffleHaptics.stroke();
    _deck.drag(l.toDeck(_previous!), l.toDeck(p));
    _previous = p;
    setState(() {});
  }

  void _end(int id) {
    if (id != _pointer) return;
    _shuffleHaptics.stop();
    setState(() {
      _pointer = null;
      _previous = null;
      _play(_Move.coast, 235);
    });
  }

  void _pick(int slot, _Pose pose) {
    if (!_ready ||
        widget.blocked ||
        _flying != null ||
        widget.selected.contains(slot) ||
        widget.selected.length >= 3)
      return;
    _glide.stop();
    _wheelGuide.stop();
    setState(() {
      _origin = pose;
      _flying = slot;
      _confirming = false;
    });
    if (_still) {
      _lift.value = 1;
    } else {
      _lift.forward(from: 0);
    }
  }

  void _decide(bool confirm) {
    final slot = _flying;
    if (slot == null || !_lift.isCompleted || _confirming || !widget.active)
      return;
    if (confirm) {
      if (widget.blocked || widget.selected.contains(slot)) return;
      _confirming = true;
      if (!_still) widget.flight(true);
      widget.choose(slot);
    }
    if (_still) {
      _land();
    } else {
      _lift.reverseDuration = Duration(milliseconds: confirm ? 395 : 540);
      _lift.reverse();
    }
  }

  void _land() {
    if (_flying == null || !mounted) return;
    setState(() => _flying = null);
    if (_confirming && !_still) widget.flight(false);
    _confirming = false;
  }

  static const _maxZoom = 1.18;
  static bool get _desktop => switch (defaultTargetPlatform) {
    TargetPlatform.windows ||
    TargetPlatform.macOS ||
    TargetPlatform.linux => true,
    _ => false,
  };

  void _zoom(double value) {
    _glide.stop();
    setState(() => s._zoom = value.clamp(1.0, _maxZoom));
  }

  void _rotate(_Layout layout, int sign) {
    _glide.stop();
    final current = layout.hit(layout.wheelFocus, const {});
    if (current == null) return;
    final index = layout.number[current]! - 1;
    final next = layout.slots[(index + sign) % layout.count];
    final spoke = layout.exposed(next) - layout.hub;
    setState(() => s._angle += _delta(math.pi - spoke.direction));
  }

  Widget _wheel(_Layout l, Set<int> held, Widget art) {
    final free = widget.count - widget.selected.length;
    final step = _instructions[widget.selected.length.clamp(0, 2)];
    final enabled =
        s._step == _Step.draw && _ready && !widget.blocked && _flying == null;
    void tap(Offset p) {
      final slot = l.hit(p, held);
      if (slot != null) _pick(slot, l.card(slot));
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.uiLabel('{count} 张塔罗牌阵').replaceFirst('{count}', '$free'),
      hint: [
        context.uiLabel('双指开合，缩放牌轮'),
        if (_desktop) context.uiLabel('也可滚动鼠标滚轮缩放'),
        context.uiLabel('滑动浏览全部卡片'),
        context.uiLabel('轻点一张牌即可抽取'),
      ].join('\n'),
      child: Focus(
        autofocus: true,
        canRequestFocus: s._step == _Step.draw,
        onKeyEvent: (_, e) {
          if (!enabled || e is! KeyDownEvent) return KeyEventResult.ignored;
          final key = e.logicalKey;
          if (key == LogicalKeyboardKey.arrowLeft ||
              key == LogicalKeyboardKey.arrowRight) {
            _rotate(l, key == LogicalKeyboardKey.arrowLeft ? -1 : 1);
          } else if (key == LogicalKeyboardKey.enter ||
              key == LogicalKeyboardKey.space) {
            tap(l.wheelFocus);
          } else if (key == LogicalKeyboardKey.equal ||
              key == LogicalKeyboardKey.numpadAdd ||
              key == LogicalKeyboardKey.add) {
            _zoom(_maxZoom);
          } else if (key == LogicalKeyboardKey.minus ||
              key == LogicalKeyboardKey.numpadSubtract) {
            _zoom(1);
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: Listener(
          onPointerDown: (_) => _glide.stop(),
          onPointerSignal: (e) {
            if (!enabled) return;
            if (e is PointerScrollEvent) {
              _zoom(s._zoom - e.scrollDelta.dy * .002);
            } else if (e is PointerScaleEvent) {
              _zoom(s._zoom * e.scale);
            }
          },
          child: GestureDetector(
            key: const ValueKey('tarot-wheel'),
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: enabled ? (d) => tap(d.localPosition) : null,
            onScaleStart: (d) {
              _startScale = s._zoom;
              _pinching = d.pointerCount > 1;
            },
            onScaleUpdate: (d) {
              if (!enabled) return;
              if (d.pointerCount > 1 || d.scale != 1) {
                _pinching = true;
                _zoom(_startScale * d.scale);
              } else {
                final v = d.localFocalPoint - l.hub;
                if (v.distance < l.side * .15) return;
                setState(
                  () => s._angle += _delta(
                    v.direction - (v - d.focalPointDelta).direction,
                  ),
                );
              }
            },
            onScaleEnd: (d) {
              if (!enabled || _pinching || _still) return;
              final speed = -d.velocity.pixelsPerSecond.dy / l.orbit;
              if (speed.abs() < .42) return;
              _glideFrom = s._angle;
              _glideBy = speed.clamp(-9.0, 9.0) * .145;
              _glide.forward(from: 0);
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                art,
                Semantics(
                  container: true,
                  liveRegion: true,
                  label: [
                    context.uiLabel('三张牌阵'),
                    context.uiLabel(step),
                  ].join('\n'),
                ),
                Semantics(
                  container: true,
                  label: context
                      .uiLabel('已选 {count} / 3 张')
                      .replaceFirst('{count}', '${widget.selected.length}'),
                ),
                for (final i in l.visible)
                  if (!held.contains(i))
                    Positioned.fromRect(
                      rect: Rect.fromCenter(
                        center: l.exposed(i),
                        width: l.side * .05,
                        height: l.side * .05,
                      ),
                      child: Semantics(
                        key: ValueKey('tarot-slot-$i'),
                        button: true,
                        label: context
                            .uiLabel('选取第 {index} 张牌')
                            .replaceFirst('{index}', '${l.number[i]}'),
                        onTap: enabled ? () => _pick(i, l.card(i)) : null,
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cutTable(_Layout l) {
    final touchHint = !_desktop && l.h > 455;
    final hint = switch (_phase) {
      TarotCutPhase.idle when touchHint => '按住牌堆，上下滑动选择切牌位置\n松手即可切牌',
      TarotCutPhase.ready2 when touchHint => '按住上方牌堆，上下滑动选择切牌位置\n松手即可切牌',
      TarotCutPhase.idle when !_desktop => '上下滑动选位，松手切牌',
      TarotCutPhase.ready2 when !_desktop => '按住上方牌堆滑动，松手切牌',
      TarotCutPhase.idle => '轻触牌堆切牌',
      TarotCutPhase.cutting1 => '将第一摞放到上方',
      TarotCutPhase.ready2 => '轻触上方牌堆再切一次',
      TarotCutPhase.cutting2 => '将第二摞放到下方',
      TarotCutPhase.gathering => '从上往下合牌',
      TarotCutPhase.done => _desktop ? '切牌完成，轻触牌堆可再切一轮' : '切牌完成，按住牌堆可再切一轮',
      TarotCutPhase.resetting => '正在整理牌堆…',
    };
    final enabled = _ready && !widget.blocked;
    final stage = Stack(
      fit: StackFit.expand,
      children: [
        TarotCutStage(
          key: _cutKey,
          verticalInset: math.min(l.h * .16, 106.0),
          cardCount: widget.count,
          initialPiles: s._cuts,
          backTexture: _texture.image,
          guide: _phase == TarotCutPhase.idle || _phase == TarotCutPhase.ready2
              ? _CutGuide(
                  key: ValueKey(_phase),
                  still: _still,
                  second: _phase == TarotCutPhase.ready2,
                )
              : null,
          enabled: enabled,
          onPhaseChange: (phase) {
            setState(() {
              _phase = phase;
              if (phase == TarotCutPhase.cutting1)
                s._cuts = _cutKey.currentState!.piles;
              if (phase == TarotCutPhase.resetting) s._cuts = const [];
            });
          },
          onCutComplete: (piles) {
            // A recut starts with the previous result, in bottom-up order.
            final stack =
                s._order?.reversed.toList() ??
                [for (final card in _deck.cards) card.slot];
            s._order = tarotCutOrder(stack, piles);
            s._cuts = piles;
          },
        ),
        _tableHint(l, hint: hint),
        if (_phase.canCut)
          _centered(
            l,
            _phase == TarotCutPhase.done ? .82 : .908,
            .10,
            TextButton.icon(
              key: const ValueKey('tarot-auto-cut'),
              style: TextButton.styleFrom(foregroundColor: l.accent),
              onPressed: enabled ? () => _cutKey.currentState?.autoCut() : null,
              icon: JovianIcon(
                Icons.auto_awesome_rounded,
                size: 17,
                outlineColor: l.accent,
              ),
              label: const UiText('自动切牌'),
            ),
            interactive: true,
          ),
        if (_phase == TarotCutPhase.done)
          _primary(l, .924, '下一步', enabled ? _next : null),
      ],
    );
    if (_move != _Move.depart) return stage;
    return FadeTransition(
      opacity: ReverseAnimation(_motion),
      child: IgnorePointer(child: stage),
    );
  }

  Widget _table(_Layout l) {
    if (s._step == _Step.cut) return _cutTable(l);
    final wash = s._step == _Step.shuffle;
    final guide = _showGuide;
    final held = {...widget.selected, ?_flying};
    final ready = _ready;
    final flying = _flying != null;
    final gathering = _move == _Move.gather;
    final art = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, _) => CustomPaint(
          painter: _TableArt(
            l,
            s._step,
            _texture.image,
            held,
            _deck,
            _move,
            _motion.value,
          ),
        ),
      ),
    );
    final title = const [
      '抽取第一张牌',
      '抽取第二张牌',
      '抽取第三张牌',
    ][widget.selected.length.clamp(0, 2)];
    return Stack(
      fit: StackFit.expand,
      children: [
        if (wash)
          Semantics(
            key: const ValueKey('tarot-preparation-surface'),
            button: true,
            label: context.uiLabel('在牌堆上画圈洗牌'),
            onTap: ready ? _again : null,
            child: Listener(
              key: const ValueKey('tarot-shuffle'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => _start(e.pointer, e.localPosition, l),
              onPointerMove: (e) => _moveFinger(e.pointer, e.localPosition, l),
              onPointerUp: (e) => _end(e.pointer),
              onPointerCancel: (e) => _end(e.pointer),
              child: art,
            ),
          )
        else if (s._step == _Step.draw)
          _wheel(l, held, FadeTransition(opacity: _wheelOpacity, child: art)),
        if (wash)
          _tableHint(
            l,
            hint: '在牌堆上画圈洗牌',
            opacity: _headingOpacity,
            showSpread: !_guidePending,
          )
        else if (!flying)
          _tableHint(l, hint: title, excludeSemantics: true),
        if (guide)
          _ShuffleGuide(layout: l, onClose: () => setState(_acceptGuide))
        else if (wash && !gathering && _move != _Move.deal) ...[
          _centered(
            l,
            .82,
            .10,
            InkWell(
              key: const ValueKey('tarot-repeat'),
              onTap: ready ? _again : null,
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: l.accent.withValues(alpha: .55),
                        width: .8,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        JovianIcon(
                          Icons.touch_app_outlined,
                          color: l.accent,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        UiText(
                          '再次洗牌',
                          style: TextStyle(color: l.accent, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            interactive: true,
          ),
          _primary(l, .924, '下一步', ready ? _next : null),
        ],
        if (flying)
          AnimatedBuilder(
            animation: _lift,
            builder: (context, _) =>
                _flight(l, _origin!, _lift.value, _confirming, _decide),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final night = _dark == true;
    final title = switch (s._step) {
      _Step.shuffle => '洗牌',
      _Step.cut => '切牌',
      _Step.draw => '请抽取三张塔罗牌',
    };
    return RitualDialog(
      title: title,
      titleOpacity: _headingOpacity,
      closeLabel: '暂停仪式',
      onClose: () {
        _shuffleHaptics.stop();
        widget.pause();
      },
      background: TarotParchment(night: night, drawing: s._step == _Step.draw),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final entry = s.entryCenter;
          final l = _Layout(
            bounds.biggest,
            math.max(1, widget.count),
            s._angle,
            s._zoom,
            s._order,
            _spacing,
            night,
            // Resolve at paint time, once the dialog has been positioned.
            entry == null
                ? null
                : () => (context.findRenderObject() as RenderBox).globalToLocal(
                    entry,
                  ),
          );
          return TickerMode(
            enabled: widget.active,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                _table(l),
                if (_wheelGuide.isAnimating)
                  _wheelGestureGuide(l, _wheelGuide, still: _still),
                if (widget.notices.isNotEmpty)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Material(
                      color: TarotParchment.baseColor(context, night),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: widget.notices,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
