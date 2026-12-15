import 'dart:async' show unawaited;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/gestures.dart'
    show PointerScrollEvent, PointerScaleEvent;
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../tarot_cards.dart';
import 'tarot_daylight.dart';
import 'tarot_deck.dart';

part 'tarot_motion.dart';
part 'tarot_sequence_art.dart';
part 'tarot_sequence_panels.dart';

enum _Step { shuffle, cut, help, draw }

/// Kept by the reading while the dialog is paused. Slots are the original
/// indices expected by the reading service, even after rotating the wheel.
class TarotSequenceState {
  _Step _step = _Step.shuffle;
  _DeckMotion? _deck;
  bool _cutDone = false, _touchedFan = false;
  int _offset = 0;
  List<int>? _order;
  int _hint = 0;
  bool _dismissTips = true;
  double _angle = 1.5 * math.pi + .09, _zoom = 1;
  int reviewPage = 0;
  static bool? _tipsSeen;
  static const _store = FlutterSecureStorage();
  static const _pref = 'jovian.tarot.wheel_tutorial.v1';

  static Future<void> _loadTips() async {
    if (_tipsSeen != null) return;
    try {
      final saved = await _store.read(key: _pref);
      _tipsSeen ??= saved == 'seen';
    } catch (_) {
      // Private browsing or unavailable platform storage. Keep the session choice.
      _tipsSeen ??= false;
    }
  }

  static Future<void> _saveTips(bool seen) async {
    _tipsSeen = seen;
    if (!seen) return;
    try {
      await _store.write(key: _pref, value: 'seen');
    } catch (_) {
      // The in-memory preference remains in effect.
    }
  }
}

const _ink = Color(0xff302923);
const _gold = Color(0xff967e49);
const _paper = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xffefded5),
      Color(0xfff1ebd9),
      Color(0xfff2eddf),
      Color(0xffecdfd1),
    ],
    stops: [0, .37, .62, 1],
  ),
);
const _roles = ['现状', '关键影响', '趋势'];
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
    required this.draw,
    required this.revealed,
    required this.reveal,
    required this.finish,
  });
  final TarotSequenceState state;
  final int seed, count;
  final List<int> selected;
  final bool active, blocked;
  final ValueChanged<int> choose, reveal;
  final ValueChanged<bool> flight;
  final VoidCallback pause, finish;
  final List<Widget> notices;
  final TarotDraw? draw;
  final Set<int> revealed;

  @override
  State<TarotSequence> createState() => _TarotSequenceState();
}

class _TarotSequenceState extends State<TarotSequence>
    with TickerProviderStateMixin {
  TarotSequenceState get s => widget.state;
  bool get _still => MediaQuery.disableAnimationsOf(context);
  late final _deck = s._deck ??= _DeckMotion(
    math.max(1, widget.count),
    widget.seed,
  );
  late final _motion = AnimationController(vsync: this)
    ..addListener(_advance)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _settle();
    });
  late final _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 285),
  );
  late final _lift =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1250),
        reverseDuration: const Duration(milliseconds: 540),
      )..addStatusListener((status) {
        if (status == AnimationStatus.dismissed && _flying != null) _land();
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
  _CutWave? _cut;
  int _split = 1;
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

  @override
  void initState() {
    super.initState();
    unawaited(TarotSequenceState._loadTips());
    if (widget.selected.isNotEmpty) s._step = _Step.draw;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_dark != dark) {
      _dark = dark;
      _texture.load(
        tarotBackImage,
        createLocalImageConfiguration(context),
        daylight: !dark,
      );
    }
    if (!_started) {
      _started = true;
      if (s._step == _Step.shuffle && s._deck == null) {
        _play(_Move.deal, 1340);
      } else if (s._step == _Step.cut && !s._cutDone) {
        _automaticCut();
      }
    }
  }

  @override
  void dispose() {
    _lift.dispose();
    _motion.dispose();
    _wave.dispose();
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
    _move = _Move.idle;
    if (finished == _Move.gather) {
      s._step = _Step.cut;
      _automaticCut();
    } else if (finished == _Move.autoCut || finished == _Move.exchange) {
      s._cutDone = true;
      s._offset = (s._offset + _split) % _deck.cards.length;
      _cut = null;
    } else if (finished == _Move.depart) {
      s._step = TarotSequenceState._tipsSeen == true ? _Step.draw : _Step.help;
      if (s._step == _Step.draw) _play(_Move.wheel, 610);
    }
    if (mounted && !_still) setState(() {});
  }

  void _automaticCut() {
    final n = _deck.cards.length;
    _split = (n * (.32 + .40 * _deck.random.nextDouble())).round();
    _cut = _CutWave(_split.toDouble());
    _wave.value = 1;
    _play(
      s._cutDone ? _Move.exchange : _Move.autoCut,
      s._cutDone ? 1410 : 2040,
    );
  }

  void _next() {
    if (!_ready) return;
    setState(() {
      if (s._step == _Step.shuffle) {
        _play(_Move.gather, 565);
      } else if (s._step == _Step.cut) {
        // Keep each position on the wheel attached to its original server slot.
        final cards = _deck.cards;
        s._order = List.generate(
          cards.length,
          (i) => cards[(i + s._offset) % cards.length].slot,
        );
        _play(_Move.depart, 1840);
      }
    });
  }

  void _closeHelp() {
    setState(() {
      unawaited(TarotSequenceState._saveTips(s._dismissTips));
      s._step = _Step.draw;
      _play(_Move.wheel, 610);
    });
  }

  void _again() {
    if (!_ready) return;
    setState(() {
      if (s._step == _Step.shuffle) {
        _deck.direction = 1;
        _play(_Move.mix, 1030);
      } else {
        _automaticCut();
      }
    });
  }

  void _start(int id, Offset p, _Layout l) {
    if (!_ready && !(_move == _Move.coast && widget.active)) return;
    final shuffle = s._step == _Step.shuffle;
    if (shuffle ? (p - l.pile).distance > l.side * .52 : !l.inFan(p)) return;
    setState(() {
      _motion.stop();
      _move = _Move.idle;
      _pointer = id;
      _previous = p;
      if (shuffle) {
        _deck.finger = (p - l.pile) / l.side;
        _deck.advance(.085);
      } else {
        s._touchedFan = true;
        _cut = _CutWave(l.cutAt(p));
        _wave.forward(from: _still ? 1 : 0);
      }
    });
  }

  void _moveFinger(int id, Offset p, _Layout l) {
    if (id != _pointer) return;
    final old = _previous!;
    if (s._step == _Step.shuffle) {
      if ((p - l.pile).distance > l.side * .57) return;
      _deck.drag((old - l.pile) / l.side, (p - l.pile) / l.side);
      setState(() {});
    } else {
      _cut!.slide(l.cutAt(p), _wave.value);
      _wave.forward(from: _still ? 1 : 0);
    }
    _previous = p;
  }

  void _end(int id, {bool cancel = false}) {
    if (id != _pointer) return;
    setState(() {
      _pointer = null;
      _previous = null;
      if (_cut != null) {
        if (cancel) {
          _cut = null;
          return;
        }
        _split = _cut!.target.round();
        _play(_Move.exchange, 1080);
      } else {
        _play(_Move.coast, 235);
      }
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

  Widget _zoomButtons(_Layout l) => Positioned(
    right: l.w * .055,
    top: math.max(MediaQuery.paddingOf(context).top, l.h * .087 - 22),
    child: Material(
      color: const Color(0x99fffcf4),
      shape: const StadiumBorder(side: BorderSide(color: Color(0x44746241))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final plus in [false, true])
            IconButton(
              key: ValueKey(plus ? 'tarot-zoom-in' : 'tarot-zoom-out'),
              tooltip: context.uiLabel(plus ? '放大牌轮' : '缩小牌轮'),
              icon: Icon(
                plus ? Icons.add_rounded : Icons.remove_rounded,
                size: 21,
              ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent,
                side: BorderSide.none,
              ),
              color: _ink,
              disabledColor: const Color(0x55402f1b),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              onPressed:
                  !_ready ||
                      widget.blocked ||
                      (plus ? s._zoom >= _maxZoom : s._zoom <= 1)
                  ? null
                  : () => _zoom(plus ? _maxZoom : 1),
            ),
        ],
      ),
    ),
  );

  void _rotate(int sign) =>
      setState(() => s._angle += sign * 2 * math.pi / widget.count);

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
      child: Focus(
        autofocus: true,
        canRequestFocus: s._step == _Step.draw,
        onKeyEvent: (_, e) {
          if (!enabled || e is! KeyDownEvent) return KeyEventResult.ignored;
          final key = e.logicalKey;
          if (key == LogicalKeyboardKey.arrowLeft ||
              key == LogicalKeyboardKey.arrowRight) {
            _rotate(key == LogicalKeyboardKey.arrowLeft ? -1 : 1);
          } else if (key == LogicalKeyboardKey.enter ||
              key == LogicalKeyboardKey.space) {
            tap(l.hub - Offset(l.orbit, 0));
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

  Widget _table(_Layout l) {
    final wash = s._step == _Step.shuffle;
    final prep = wash || s._step == _Step.cut;
    final held = {...widget.selected, ?_flying};
    final ready = _ready;
    final flying = _flying != null;
    final gathering = _move == _Move.gather;
    final art = RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_motion, _wave]),
        builder: (context, _) => CustomPaint(
          painter: _TableArt(
            l,
            s._step,
            _texture.image,
            held,
            _deck,
            _move,
            _motion.value,
            _cut,
            _wave.value,
            _split,
          ),
        ),
      ),
    );
    final title = wash
        ? '洗牌'
        : prep
        ? '切牌'
        : const ['抽取第一张牌', '抽取第二张牌', '抽取第三张牌'][widget.selected.length.clamp(
            0,
            2,
          )];
    return Stack(
      fit: StackFit.expand,
      children: [
        if (prep)
          Semantics(
            button: true,
            label: context.uiLabel(wash ? '在牌堆上画圈洗牌' : '切牌'),
            onTap: ready ? _again : null,
            child: Listener(
              key: ValueKey(wash ? 'tarot-shuffle' : 'tarot-cut'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => _start(e.pointer, e.localPosition, l),
              onPointerMove: (e) => _moveFinger(e.pointer, e.localPosition, l),
              onPointerUp: (e) => _end(e.pointer),
              onPointerCancel: (e) => _end(e.pointer, cancel: true),

              child: art,
            ),
          )
        else if (s._step == _Step.draw)
          _wheel(l, held, art),
        if (s._step == _Step.draw && !flying && _desktop) _zoomButtons(l),
        if (!flying)
          _centered(
            l,
            wash
                ? .161
                : prep
                ? .143
                : .17,
            .069,
            ExcludeSemantics(
              excluding: !prep,
              child: AnimatedOpacity(
                duration: Duration(milliseconds: _still ? 0 : 290),
                opacity: prep || s._zoom < 1.04 ? 1 : 0,
                child: _title(title, l.w * (prep ? .073 : .049)),
              ),
            ),
          ),
        if (prep) ...[
          if (wash && !gathering)
            _centered(
              l,
              .255,
              .043,
              DecoratedBox(
                decoration: const ShapeDecoration(
                  color: Color(0x18907847),
                  shape: StadiumBorder(),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: l.w * .036,
                    vertical: l.w * .014,
                  ),
                  child: UiText(
                    '塔罗问事 · 三张牌阵',
                    style: TextStyle(
                      fontSize: l.w * .034,
                      color: const Color(0xff897444),
                    ),
                  ),
                ),
              ),
            ),
          if (_move != _Move.deal)
            _centered(
              l,
              wash ? .211 : .197,
              wash ? .043 : .065,
              UiText(
                wash ? '在牌堆上画圈洗牌' : '轻触牌堆选切牌位置，滑动可调整\n松手即可切牌',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _ink.withValues(alpha: .82),
                  fontSize: l.w * .041,
                  height: 1.42,
                  letterSpacing: .35,
                ),
              ),
            ),
          if (!wash && ready && !s._touchedFan)
            _centered(
              l,
              .526,
              .10,
              Icon(
                Icons.touch_app_rounded,
                size: l.side * .105,
                color: Colors.white,
                shadows: const [
                  Shadow(blurRadius: 8, color: Color(0x9035271d)),
                ],
              ),
            ),
          if (!gathering)
            _centered(
              l,
              wash ? .788 : .817,
              .064,
              InkWell(
                key: const ValueKey('tarot-repeat'),
                onTap: ready ? _again : null,
                customBorder: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 6,
                  ),
                  child: DecoratedBox(
                    decoration: const ShapeDecoration(
                      shape: StadiumBorder(
                        side: BorderSide(color: Color(0x88746652), width: .8),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: l.w * .031,
                        vertical: l.w * .011,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.touch_app_outlined,
                            color: const Color(0xff746652),
                            size: l.w * .04,
                          ),
                          const SizedBox(width: 4),
                          UiText(
                            wash ? '再次洗牌' : '再切一次',
                            style: TextStyle(
                              color: const Color(0xff746652),
                              fontSize: l.w * .033,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              interactive: true,
            ),
          if (!gathering) _primary(l, .881, '下一步', ready ? _next : null),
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
    return DecoratedBox(
      decoration: _paper,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final l = _Layout(
                  bounds.biggest,
                  math.max(1, widget.count),
                  s._angle,
                  s._zoom,
                  s._order,
                );
                final review = widget.draw;
                return TickerMode(
                  enabled: widget.active,
                  child: Stack(
                    key: const ValueKey('guide-ritual-surface'),
                    fit: StackFit.expand,
                    clipBehavior: Clip.hardEdge,
                    children: [
                      if (review != null)
                        _Review(
                          layout: l,
                          draw: review,
                          state: s,
                          revealed: widget.revealed,
                          reveal: widget.reveal,
                          finish: widget.finish,
                          blocked: widget.blocked,
                        )
                      else
                        _table(l),
                      Positioned(
                        left: l.w * .078 - 22,

                        top: math.max(
                          MediaQuery.paddingOf(context).top,
                          l.h * .087 - 22,
                        ),
                        child: Tooltip(
                          message: context.uiLabel('暂停仪式'),
                          child: SizedBox.square(
                            dimension: 44,
                            child: InkResponse(
                              radius: 20,
                              onTap: widget.pause,
                              child: Icon(
                                Icons.close,
                                color: _ink,
                                size: l.w * .054,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.notices.isNotEmpty)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Material(
                            color: const Color(0xfffcf7ed),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: widget.notices,
                              ),
                            ),
                          ),
                        ),
                      if (s._step == _Step.help && review == null)
                        _Help(
                          layout: l,
                          state: s,
                          onClose: _closeHelp,
                          onChange: () => setState(() {}),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
