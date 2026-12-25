import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart'
    show HapticFeedback, KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import 'ritual_haptics.dart';
import 'tarot_deck.dart' show tarotBackCrop;

part 'tarot_cut_scene.dart';

// Milliseconds, centimetres and angles in degrees. The camera looks along -Z.
const _minimum = 6;
const _dragPerCard = 2.5;
const _minimumTravel = 120.0;
const _tickInterval = Duration(milliseconds: 50);
const _autoAimMs = 220;
const _flashMs = 60;
const _liftMs = _flashMs + 50;
const _fallMs = 310;
const _landMs = 140;
const _resetMs = 600;
const _holdMs = 60;
const _placeMs = 210;
const _settleMs = 20;
const _centerMs = 180;
const _gatherMs = _holdMs + 2 * _placeMs + _settleMs + _centerMs;
const _reducedMs = 90;
const _cutMs = _liftMs + _fallMs + _landMs;
const _width = 12.0;
const _depth = 6.8;
const _paper = .045;
const _releaseHeight = .24;
const _slot = 13.5;
const _yaw = 5 * math.pi / 180;
const _fov = 35 * math.pi / 180;
const _tilt = 36.0;
const _focusTilt = 32.0;
const _focusPerspective = .22;
const _dim = .18;
const _desaturate = .32;
const _ease = Curves.easeInOutCubic;

/// The last painted card is face down on top. From the base up the shuffled
/// deck splits into middle, far, near. Stacking far onto middle, then both onto
/// near puts far, middle, near in drawing order, keeping every slot intact.
List<T> tarotCutOrder<T>(List<T> shuffled, List<int> piles) {
  final [bottom, middle, top] = piles;
  assert(bottom + middle + top == shuffled.length);
  return [
    for (int i = middle + top - 1; i >= 0; i--) shuffled[i],
    for (int i = shuffled.length - 1; i >= middle + top; i--) shuffled[i],
  ];
}

/// A gathered deck can start another full round. Only a finished round
/// can advance to drawing.
enum TarotCutPhase {
  idle,
  cutting1,
  ready2,
  cutting2,
  gathering,
  done,
  resetting;

  bool get canCut => this == idle || this == ready2 || this == done;
  bool get cutting => this == cutting1 || this == cutting2;
  bool get canReset => this == ready2 || this == done;
}

class TarotCutStage extends StatefulWidget {
  const TarotCutStage({
    super.key,
    this.cardCount = 78,
    this.initialPiles = const [],
    this.backTexture,
    this.verticalInset = 0,
    this.guide,
    this.enabled = true,
    this.onPhaseChange,
    this.onCutComplete,
    this.onLand,
  }) : assert(cardCount >= 3 * _minimum);

  final int cardCount;
  final List<int> initialPiles;
  final ui.Image? backTexture;
  // Reserve space for the controls without clipping the soft table shadows.
  final double verticalInset;
  final Widget? guide;
  final bool enabled;
  final ValueChanged<TarotCutPhase>? onPhaseChange;

  /// Counts from near to far, in the order bottom, middle, top.
  final ValueChanged<List<int>>? onCutComplete;
  final VoidCallback? onLand;

  @override
  TarotCutStageState createState() => TarotCutStageState();
}

class TarotCutStageState extends State<TarotCutStage>
    with SingleTickerProviderStateMixin {
  // Remember the last automatic seam across new deals and remounted dialogs.
  static final _lastAutoFirstBySize = <int, int>{};
  final _random = math.Random.secure();
  late final _clock =
      AnimationController(
          vsync: this,
          animationBehavior: AnimationBehavior.preserve,
        )
        ..addListener(_checkCut)
        ..addStatusListener(_finish);
  TarotCutPhase _phase = TarotCutPhase.idle;
  int _bottom = 0, _middle = 0;
  int? _pointer;
  double? _touchStartY;
  Duration? _lastTick;
  bool _awaitingLift = false;
  bool _visible = true;
  int? _blade;
  bool _landed = false, _reduced = false;
  ({int first, int second})? _autoCuts;
  bool get _automatic => _autoCuts != null;

  int get _top => widget.cardCount - _bottom - _middle;
  int get _available =>
      _phase == TarotCutPhase.ready2 ? _top : widget.cardCount;
  int get _centerCut => (_available / 2).round();
  TarotCutPhase get phase => _phase;
  bool get _interactive => _phase.canCut && widget.enabled;
  List<int> get piles => [
    if (_bottom > 0) _bottom,
    if (_middle > 0) _middle,
    _top,
  ];

  @override
  void initState() {
    super.initState();
    _restore();
  }

  void _restore() {
    final saved = widget.initialPiles;
    _bottom = _middle = 0;
    _autoCuts = null;
    _phase = TarotCutPhase.idle;
    if (saved.length < 2 ||
        saved.length > 3 ||
        saved.any((n) => n < _minimum) ||
        saved.reduce((a, b) => a + b) != widget.cardCount ||
        (saved.length == 2 && saved.last < 2 * _minimum))
      return;
    _middle = saved[saved.length - 2];
    if (saved.length == 3) _bottom = saved.first;
    _phase = _bottom == 0 ? TarotCutPhase.ready2 : TarotCutPhase.done;
  }

  @override
  void didUpdateWidget(TarotCutStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cardCount != widget.cardCount) {
      _clock.stop();
      _restore();
    }
    if (!widget.enabled || widget.cardCount != oldWidget.cardCount) {
      _pointer = null;
      _blade = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    _visible =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _enter(TarotCutPhase next) {
    setState(() {
      _phase = next;
      _pointer = null;
      if (!next.cutting) _blade = null;
    });
    widget.onPhaseChange?.call(next);
  }

  void _play(TarotCutPhase phase, int ms) {
    _landed = false;
    _enter(phase);
    _clock.duration = Duration(milliseconds: _reduced ? _reducedMs : ms);
    _clock.forward(from: 0);
  }

  // The blade and the actual split use the same integer number of cards below
  // the seam. The first cut must leave two legal packets in the lifted stack.
  int _maxBelow(int count, bool second) =>
      count - (second ? _minimum : 2 * _minimum);

  int _legalCut(int below) => below.clamp(
    _minimum,
    _maxBelow(_available, _phase == TarotCutPhase.ready2),
  );

  void _cut(int below) {
    if (!_interactive || _pointer != null) return;
    _autoCuts = null;
    _split(_legalCut(below), second: _phase == TarotCutPhase.ready2);
  }

  void autoCut() {
    if (!_interactive || _pointer != null) return;
    final lastAuto = _lastAutoFirstBySize[widget.cardCount];
    final previous = _middle > 0 ? _middle : lastAuto;
    final maxFirst = widget.cardCount - 2 * _minimum;
    // Sample pairs of absolute seams uniformly. Choosing the first seam
    // independently would favour a very thin last packet.
    final manual = {
      if (!_automatic && _middle > 0) _middle,
      if (!_automatic && _bottom > 0) _middle + _top,
    };
    final pairs = [
      for (var a = _minimum; a <= maxFirst; a++)
        // Even the short-deck fallback must change the first seam whenever
        // possible. At exactly 18 cards the only valid split is 6 / 6 / 6.
        if (a != previous || maxFirst == _minimum)
          for (var b = a + _minimum; b <= widget.cardCount - _minimum; b++)
            (first: a, second: b),
    ];
    final fresh = pairs
        .where((p) => !manual.contains(p.first) && !manual.contains(p.second))
        .toList();
    final legal = fresh.isEmpty ? pairs : fresh;
    // A one-card shift is barely visible. Prefer at least six cards of
    // separation, including after a manual cut interrupts automatic rounds.
    const visibleGap = 6;
    final spaced = legal
        .where(
          (p) =>
              (previous == null || (p.first - previous).abs() >= visibleGap) &&
              (lastAuto == null || (p.first - lastAuto).abs() >= visibleGap),
        )
        .toList();
    final choices = spaced.isEmpty ? legal : spaced;
    _autoCuts = choices[_random.nextInt(choices.length)];
    if (_phase == TarotCutPhase.ready2) {
      _play(TarotCutPhase.resetting, _resetMs);
    } else {
      _split(_autoCuts!.first, second: false);
    }
  }

  void _split(int below, {required bool second}) {
    // Automatic cuts first show the seam. Wait for the actual split.
    _awaitingLift = _automatic && !_reduced;
    if (!_awaitingLift && widget.enabled && _visible) ritualImpact();
    _blade = below;
    if (second) {
      _bottom = _top - below;
    } else {
      if (_automatic) _lastAutoFirstBySize[widget.cardCount] = below;
      _bottom = 0;
      _middle = below;
    }
    _play(
      second ? TarotCutPhase.cutting2 : TarotCutPhase.cutting1,
      _cutMs + (_automatic ? _autoAimMs : 0),
    );
  }

  // Show each randomly chosen cut briefly before lifting the packet.
  double get _progress => _phase.cutting && _automatic && !_reduced
      ? _span(
          _clock.value * (_autoAimMs + _cutMs),
          _autoAimMs,
          _autoAimMs + _cutMs,
        )
      : _clock.value;

  void reset() {
    if (!_phase.canReset) return;
    _autoCuts = null;
    _play(TarotCutPhase.resetting, _resetMs);
  }

  void _checkCut() {
    if (_landed || !_phase.cutting) return;
    if (_awaitingLift && _progress > 0) {
      _awaitingLift = false;
      if (widget.enabled && _visible) ritualImpact();
    }
    if (_progress * _cutMs >= _liftMs + _fallMs) {
      _landed = true;
      widget.onLand?.call();
    }
  }

  void _finish(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    switch (_phase) {
      case TarotCutPhase.cutting1:
        if (_autoCuts case final cuts?) {
          _split(cuts.second - cuts.first, second: true);
        } else {
          _enter(TarotCutPhase.ready2);
        }
      case TarotCutPhase.cutting2:
        _play(TarotCutPhase.gathering, _gatherMs);
      case TarotCutPhase.gathering:
        _enter(TarotCutPhase.done);
        widget.onCutComplete?.call(piles);
      case TarotCutPhase.resetting:
        _bottom = _middle = 0;
        if (_autoCuts case final cuts?) {
          _split(cuts.first, second: false);
        } else {
          _enter(TarotCutPhase.idle);
        }
      default:
        break;
    }
  }

  Widget _target(_ProjectedPile pile) {
    final bounds = pile.bounds;
    int? mouseCut(Offset p) {
      final point = bounds.topLeft + p;
      if (!pile.outline.contains(point)) return null;
      // Crossing the back must not force a minimum cut on the thin upper stack.
      if (!pile.paperSide.contains(point))
        return _blade ?? _legalCut(_centerCut);
      return _legalCut(((1 - pile.cutFraction(point)) * pile.count).round());
    }

    // Touch uses relative vertical travel, even beyond the silhouette of a
    // thin stack. Only moving off the left or right edge cancels the cut.
    int? dragCut(Offset p) {
      final origin = _touchStartY;
      if (origin == null) return mouseCut(p);
      if (p.dx < 0 || p.dx > bounds.width) return null;
      final travel = math.max(_minimumTravel, pile.count * _dragPerCard);
      final delta = ((p.dy - origin) * pile.count / travel).round();
      return _legalCut(_centerCut - delta);
    }

    void show(int? value) {
      if (_interactive && value != _blade) setState(() => _blade = value);
    }

    void select() => _cut(_blade ?? _centerCut);
    final label = _phase == TarotCutPhase.ready2 ? '轻触上方牌堆再切一次' : '轻触牌堆切牌';
    return Positioned.fromRect(
      rect: bounds,
      child: Semantics(
        button: true,
        label: context.uiLabel(label),
        onTap: select,
        child: Focus(
          autofocus: true,
          onKeyEvent: (_, event) {
            if (event is! KeyDownEvent || !_interactive || _pointer != null)
              return KeyEventResult.ignored;
            final key = event.logicalKey;
            if (key == LogicalKeyboardKey.enter ||
                key == LogicalKeyboardKey.space) {
              select();
            } else if (key == LogicalKeyboardKey.arrowDown ||
                key == LogicalKeyboardKey.arrowUp) {
              final step = key == LogicalKeyboardKey.arrowDown ? -1 : 1;
              show(_legalCut((_blade ?? _centerCut) + step));
            } else {
              return KeyEventResult.ignored;
            }
            return KeyEventResult.handled;
          },
          child: MouseRegion(
            cursor: _blade != null
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onEnter: (e) {
              // The camera can put the second packet under a stationary
              // cursor. Keep the hint until the user actually moves or taps.
              if (_pointer == null && _phase != TarotCutPhase.ready2) {
                show(mouseCut(e.localPosition));
              }
            },
            onHover: (e) {
              if (_pointer == null) show(mouseCut(e.localPosition));
            },
            onExit: (_) {
              if (_pointer == null) show(null);
            },
            child: Listener(
              key: const ValueKey('tarot-cut-pile'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (!_interactive || _pointer != null || e.buttons != 1) return;
                if (!pile.outline.contains(bounds.topLeft + e.localPosition))
                  return;
                _pointer = e.pointer;
                _touchStartY = e.kind == ui.PointerDeviceKind.mouse
                    ? null
                    : e.localPosition.dy;
                _lastTick = null;
                show(dragCut(e.localPosition));
              },
              onPointerMove: (e) {
                if (_pointer != e.pointer) return;
                final cut = dragCut(e.localPosition);
                if (_touchStartY != null &&
                    _visible &&
                    !_reduced &&
                    cut != null &&
                    cut != _blade &&
                    (_lastTick == null ||
                        e.timeStamp - _lastTick! >= _tickInterval)) {
                  _lastTick = e.timeStamp;
                  unawaited(
                    HapticFeedback.selectionClick().catchError((Object _) {}),
                  );
                }
                show(cut);
              },
              onPointerCancel: (e) {
                if (_pointer != e.pointer) return;
                _pointer = null;
                show(null);
              },
              onPointerUp: (e) {
                if (_pointer != e.pointer) return;
                _pointer = null;
                final value = dragCut(e.localPosition);
                if (value == null) {
                  show(null);
                } else {
                  _cut(value);
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) => AnimatedBuilder(
          animation: _clock,
          builder: (context, _) {
            final scene = _Scene(
              EdgeInsets.symmetric(
                vertical: widget.verticalInset,
              ).deflateRect(Offset.zero & constraints.biggest),
              _phase,
              _progress,
              _bottom,
              _middle,
              _top,
              _reduced,
              _blade,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  key: const ValueKey('tarot-cut'),
                  painter: _CutPainter(scene, widget.backTexture),
                  willChange: _clock.isAnimating,
                ),
                if (_interactive) _target(scene.packets.last),
                if (_interactive && _blade == null && widget.guide != null)
                  Positioned.fromRect(
                    rect: _phase == TarotCutPhase.ready2
                        ? scene.packets.last.sideGuide(_centerCut)
                        : scene.packets.last.slideGuide,
                    child: IgnorePointer(child: widget.guide),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
