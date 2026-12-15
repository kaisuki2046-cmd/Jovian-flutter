import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/jovian_icon.dart';
import '../../../../ui/interface_language.dart';
import '../tarot_cards.dart';
import 'tarot_deck.dart';
import 'tarot_foil.dart';
import 'tarot_fan_v2.dart';
import 'tarot_fan_v2_layout.dart';
import 'tarot_table.dart';

const tarotPositionLabels = ['现状', '关键影响', '趋势'];
const _transferMs = 430;
const _flightCurve = Cubic(.28, .28, .22, 1);
const _cardTextGap = 24.0;

TextStyle? _positionStyle(ThemeData theme) =>
    theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      letterSpacing: .5,
      fontWeight: FontWeight.w600,
    );

typedef _CardPose = ({Rect frame, double roll, double yaw, double opacity});

class TarotRitualPanel extends StatefulWidget {
  const TarotRitualPanel({
    super.key,
    required this.slotCount,
    required this.selectedSlots,
    required this.draw,
    required this.revealed,
    required this.busy,
    required this.selectionBlocked,
    required this.active,
    required this.reducedMotion,
    required this.choose,
    required this.reveal,
    required this.finish,
    required this.revealTargets,
    required this.captureDocks,
    required this.trailSeed,
    this.pile,
    this.playEntrance = true,
    this.spinning = true,
    this.hideFaces = false,
    this.finishLabel = '查看解读',
    this.preparation,
    this.cardFlight,
  });

  final int slotCount;
  final int trailSeed;
  final List<int> selectedSlots;
  final TarotDraw? draw;
  final Set<int> revealed;
  final bool busy;
  final bool selectionBlocked;
  final bool active;
  final bool reducedMotion;
  final ValueChanged<int> choose;
  final ValueChanged<int?> reveal;
  final VoidCallback finish;
  final String finishLabel;
  final Widget? preparation;
  final ValueChanged<bool>? cardFlight;
  final List<GlobalKey> revealTargets;
  final ValueChanged<List<Rect>> captureDocks;
  final Rect? pile;
  final bool playEntrance, hideFaces, spinning;

  @override
  State<TarotRitualPanel> createState() => _TarotRitualPanelState();
}

class _TarotRitualPanelState extends State<TarotRitualPanel>
    with SingleTickerProviderStateMixin {
  final _area = GlobalKey();
  final _targets = List.generate(
    tarotPositionLabels.length,
    (_) => GlobalKey(),
  );
  late final _motion = AnimationController(vsync: this)
    ..addStatusListener(_motionChanged);
  _CardFlight? _flight;
  Timer? _finalHold;
  ({_CardPose pose, double start})? _returning;
  bool _landed = false;
  (Size, int)? _fanGeometryKey;
  TarotFanV2Layout? _fanGeometry;

  TarotFanV2Layout _fanLayout(Size size) {
    final key = (size, widget.slotCount);
    if (_fanGeometryKey != key) {
      _fanGeometry = TarotFanV2Layout.fit(size, capacity: widget.slotCount);
      _fanGeometryKey = key;
    }
    return _fanGeometry!;
  }

  final _highlight = _RevealHighlight();
  bool _preloaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_preloaded) return;
    _preloaded = true;
    unawaited(precacheImage(tarotRingImage, context));
    unawaited(precacheImage(tarotBackImage, context));
    unawaited(precacheImage(tarotFaceImage, context));
  }

  @override
  void didUpdateWidget(TarotRitualPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_flight == null) return;
    if (!widget.active || widget.reducedMotion) {
      _finishFlight();
    } else {
      _syncFlight();
    }
  }

  @override
  void dispose() {
    _finalHold?.cancel();
    _highlight.dispose();
    _motion.dispose();
    super.dispose();
  }

  void _motionChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) _syncFlight();
    if (status == AnimationStatus.dismissed && _returning != null) {
      _finishFlight();
    }
  }

  void _syncFlight() {
    final flight = _flight;
    if (flight == null || _returning != null || _landed) return;
    final accepted =
        widget.selectedSlots.elementAtOrNull(flight.index) == flight.slot;
    if (!accepted && !widget.busy) {
      final start = _motion.value;
      _returning = (pose: flight.poseAt(start), start: start);
      _motion.animateBack(
        0,
        duration: const Duration(milliseconds: 230),
        curve: _flightCurve,
      );
    } else if (accepted && _motion.isCompleted) {
      if (flight.index < tarotPositionLabels.length - 1) {
        _finishFlight();
      } else {
        setState(() => _landed = true);
        _finalHold = Timer(const Duration(milliseconds: 145), _finishFlight);
      }
    }
  }

  void _finishFlight() {
    if (_landed && widget.active && !widget.reducedMotion) {
      final boxes = _targets
          .map((key) => key.currentContext?.findRenderObject())
          .whereType<RenderBox>()
          .toList();
      if (boxes.length == 3 && boxes.every((b) => b.attached && b.hasSize)) {
        widget.captureDocks([
          for (final b in boxes)
            Rect.fromPoints(
              b.localToGlobal(Offset.zero),
              b.localToGlobal(b.size.bottomRight(Offset.zero)),
            ),
        ]);
      }
    }
    _finalHold?.cancel();
    _finalHold = null;
    _motion.stop();
    setState(() {
      _flight = null;
      _returning = null;
      _landed = false;
    });
    // The controller can finish a transfer while this dialog is rebuilding.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _flight == null) widget.cardFlight?.call(false);
    });
  }

  void _choose(int slot, TarotCardOrigin origin) {
    final index = widget.selectedSlots.length;
    if (widget.busy ||
        widget.selectionBlocked ||
        _flight != null ||
        !widget.active ||
        slot < 0 ||
        slot >= widget.slotCount ||
        widget.selectedSlots.contains(slot) ||
        index >= tarotPositionLabels.length) {
      return;
    }
    final targetContext = _targets[index].currentContext;
    final root = _area.currentContext?.findRenderObject();
    final target = targetContext?.findRenderObject();
    if (!widget.reducedMotion &&
        targetContext != null &&
        root is RenderBox &&
        target is RenderBox) {
      final from = Rect.fromPoints(
        root.globalToLocal(origin.frame.topLeft),
        root.globalToLocal(origin.frame.bottomRight),
      );
      final to = Rect.fromPoints(
        target.localToGlobal(Offset.zero, ancestor: root),
        target.localToGlobal(
          target.size.bottomRight(Offset.zero),
          ancestor: root,
        ),
      );
      _motion.value = 0;
      setState(() {
        _flight = _CardFlight(
          slot: slot,
          index: index,
          from: from,
          home: Rect.fromPoints(
            root.globalToLocal(origin.homeFrame.topLeft),
            root.globalToLocal(origin.homeFrame.bottomRight),
          ),
          homeAngle: origin.homeAngle,
          velocity: origin.velocity,
          to: to,
          angle: origin.angle,
          opacity: origin.opacity,
          pullFlash: origin.pullFlash,
        );
      });
      widget.cardFlight?.call(true);
      _motion.animateTo(1, duration: const Duration(milliseconds: _transferMs));
    }
    widget.choose(slot);
  }

  Widget _positions() => LayoutBuilder(
    builder: (context, bounds) {
      const gap = 14.0;
      final cards = widget.draw!.cards;
      final height =
          math.max(1.0, bounds.maxHeight - gap * (cards.length - 1)) /
          cards.length;
      final width = math.min(
        124.0,
        math.min(bounds.maxWidth * .47, height * tarotAspectRatio),
      );
      final material = Theme.of(context);
      final theme = material.textTheme;
      final painter = TextPainter(
        locale: Localizations.maybeLocaleOf(context),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      );
      // Reserve the same text column before and after flipping each card.
      var textWidth = 0.0;
      for (final (label, style) in [
        for (final label in tarotPositionLabels)
          (context.uiLabel(label), _positionStyle(material)),
        for (final card in cards) (card.face.card.name, theme.titleMedium),
        (context.uiLabel('正位'), theme.bodySmall),
        (context.uiLabel('逆位'), theme.bodySmall),
      ]) {
        painter.text = TextSpan(
          text: label,
          style: DefaultTextStyle.of(context).style.merge(style),
        );
        painter.layout();
        textWidth = math.max(textWidth, painter.width.ceilToDouble() + 2);
      }
      painter.dispose();
      return Center(
        child: SizedBox(
          width: width + _cardTextGap + textWidth,
          child: Column(
            key: const ValueKey('tarot-reveal-positions'),
            spacing: gap,
            children: [
              for (final (index, label) in tarotPositionLabels.indexed)
                Expanded(
                  child: _TarotPosition(
                    frame: widget.revealTargets[index],
                    width: width,
                    label: label,
                    card: cards[index],
                    revealed: widget.revealed.contains(cards[index].slot),
                    active: widget.active,
                    reducedMotion: widget.reducedMotion,
                    highlight: _highlight,
                    hideFace: widget.hideFaces,
                    reveal: widget.reveal,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final preparation = widget.preparation;
    final draw = widget.draw;
    if (draw != null) {
      final theme = Theme.of(context);
      final revealed = draw.cards.every(
        (card) => widget.revealed.contains(card.slot),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              customSemanticsActions:
                  !revealed && !widget.hideFaces && widget.active
                  ? {
                      CustomSemanticsAction(
                        label: context.uiLabel('全部翻开'),
                      ): () =>
                          widget.reveal(null),
                    }
                  : null,
              child: _positions(),
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              AnimatedOpacity(
                opacity: revealed ? 1 : 0,
                duration: widget.reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                child: ExcludeSemantics(
                  excluding: !revealed,
                  child: Semantics(
                    liveRegion: true,
                    child: _ContinueHint(
                      label: widget.finishLabel == '继续六爻起卦'
                          ? '上滑继续六爻起卦'
                          : '上滑查看解读',
                      reducedMotion: widget.reducedMotion || !revealed,
                    ),
                  ),
                ),
              ),
              if (!revealed)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: UiText(
                    '轻触牌面逐张翻开',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ],
      );
    }
    final flight = _flight;
    final heldCount = flight == null || _landed
        ? widget.selectedSlots.length
        : flight.index;
    final disabled =
        widget.busy ||
        widget.selectionBlocked ||
        !widget.active ||
        flight != null;
    final held = {...widget.selectedSlots, if (flight != null) flight.slot};
    return Stack(
      key: _area,
      fit: StackFit.expand,
      children: [
        TarotTable(
          targets: _targets,
          positions: tarotPositionLabels,
          occupied: heldCount,
          reducedMotion: widget.reducedMotion,
          deck: (size) =>
              preparation ??
              TarotRitualFanV2(
                layout: _fanLayout(size),
                returning: _returning != null,
                held: held,
                busy: disabled,
                active: widget.active,
                spinning: widget.spinning,
                reducedMotion: widget.reducedMotion,
                pile: widget.pile,
                playEntrance: widget.playEntrance,
                choose: _choose,
              ),
        ),
        if (flight != null && !_landed)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _motion,
                  builder: (context, _) {
                    final pose = switch (_returning) {
                      final returning? => flight.returnToFan(
                        returning.pose,
                        returning.start == 0
                            ? 1
                            : 1 - _motion.value / returning.start,
                      ),
                      null => flight.poseAt(_motion.value),
                    };
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (_returning == null &&
                            _motion.value > 0 &&
                            _motion.value < 1)
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _DrawWake(
                                flight,
                                _motion.value,
                                Theme.of(context).brightness == Brightness.dark,
                              ),
                            ),
                          ),
                        Positioned.fromRect(
                          key: const ValueKey('tarot-card-flight'),
                          rect: pose.frame,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, -430 / (980 * pose.frame.width))
                              ..rotateZ(pose.roll)
                              ..rotateY(pose.yaw),
                            child: Opacity(
                              opacity: pose.opacity,
                              child: RepaintBoundary(
                                child: Material(
                                  elevation: 4,
                                  shadowColor: const Color(0x60513820),
                                  shape: const TarotCardShape(),
                                  clipBehavior: Clip.antiAlias,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      TarotFoilBack(
                                        flightAngle: -pose.yaw * 180 / math.pi,
                                      ),
                                      if (flight.pullFlash case final start?
                                          when _returning == null)
                                        TarotPullFlash(
                                          progress:
                                              start +
                                              _motion.value *
                                                  _transferMs /
                                                  (tarotPullFlashSeconds *
                                                      1000),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CardFlight {
  const _CardFlight({
    required this.slot,
    required this.index,
    required this.from,
    required this.home,
    required this.homeAngle,
    required this.velocity,
    required this.to,
    required this.angle,
    required this.opacity,
    this.pullFlash,
  });

  final int slot;
  final int index;
  final Rect from;
  final Rect home;
  final double homeAngle;
  final Offset velocity;
  final Rect to;
  final double angle;
  final double opacity;
  final double? pullFlash;

  _CardPose returnToFan(_CardPose start, double progress) => (
    frame: Rect.lerp(start.frame, home, progress)!,
    roll:
        start.roll +
        ((homeAngle - start.roll + math.pi) % (2 * math.pi) - math.pi) *
            progress,
    yaw: start.yaw * (1 - progress),
    opacity: lerpDouble(start.opacity, opacity, progress)!,
  );

  _CardPose poseAt(double t) {
    // Keep a short, velocity-continuous lead out of a drag. Attenuate it
    // close to the landing slot so releasing on target never throws it past.
    final u = const Cubic(.28, .0, .23, 1).transform(t);
    final delta = to.center - from.center;
    final amount = (delta.distance / 330).clamp(0.0, 1.0);
    final speed = velocity.distance;
    final carry =
        velocity *
        (1100 / math.max(1100, speed)) *
        (delta.distance / 90).clamp(0.0, 1.0) *
        (_transferMs / 1000 * t * math.pow(1 - t, 4));
    final bow = math.sin(math.pi * u);
    final lift = math.sin(math.pi * math.pow(t, .78)) * (.37 + .63 * amount);
    final center =
        Offset.lerp(from.center, to.center, u)! +
        carry +
        Offset(delta.dx * .065 * bow, -42 * amount * bow) +
        Offset(0, 1.3 * math.sin(math.pi * ((t - .77) / .23).clamp(0.0, 1.0)));
    final width = lerpDouble(from.width, to.width, u)!;
    final height = lerpDouble(from.height, to.height, u)!;
    final turn = (angle + math.pi) % (math.pi * 2) - math.pi;
    final scale = 1 + .23 * lift;
    return (
      frame: Rect.fromCenter(
        center: center,
        width: width * scale,
        height: height * scale,
      ),
      roll: turn * (1 - u) + (delta.dx / 120).clamp(-1.0, 1.0) * .085 * bow,
      yaw: lift * .26,
      opacity: lerpDouble(opacity, 1, u)!,
    );
  }
}

class _DrawWake extends CustomPainter {
  const _DrawWake(this.flight, this.progress, this.dark);
  final _CardFlight flight;
  final double progress;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint();
    final gold = dark ? const Color(0xffffe7a7) : const Color(0xffab7330);
    for (int i = 0; i < 15; i++) {
      final t = progress - (i + 1) * .019;
      if (t <= 0) continue;
      final pose = flight.poseAt(t);
      final age = i / 15.0;
      final spread = (i.isEven ? 1 : -1) * (.47 + age * .39);
      final pos =
          pose.frame.center +
          Offset(pose.frame.width * spread, math.sin(i * 2.2) * 9);
      final weight = (1 - age) * math.sin(progress * math.pi);
      final radius = (i % 4 == 0 ? 2.2 : 1.1) * weight;
      ink.color = gold.withValues(alpha: weight * .88);
      canvas.drawCircle(pos, radius, ink);
      if (i % 4 == 0) {
        ink.strokeWidth = .85;
        canvas.drawLine(
          pos - Offset(0, radius * 2.6),
          pos + Offset(0, radius * 2.6),
          ink,
        );
        canvas.drawLine(
          pos - Offset(radius * 1.8, 0),
          pos + Offset(radius * 1.8, 0),
          ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DrawWake old) =>
      progress != old.progress || dark != old.dark || flight != old.flight;
}

// The three slots share a single highlight. Once a press leaves its slot,
// returning to the same slot cannot complete that press.
class _RevealHighlight extends ValueNotifier<int?> {
  _RevealHighlight() : super(null);
  int? _pressed;

  void enter(int slot) {
    if (_pressed == null) value = slot;
  }

  void press(int slot) {
    _pressed = slot;
    value = slot;
  }

  void leave(int slot) {
    if (_pressed == slot) _pressed = null;
    if (value == slot) value = null;
  }

  bool release(int slot) {
    final matched = _pressed == slot;
    leave(slot);
    return matched;
  }
}

// Show contact feedback on the first turn, while the normal tap recognizer
// still yields to the scroll view or foil drag when the finger travels.
class _RevealTap extends TapGestureRecognizer {
  @override
  Duration get deadline => Duration.zero;
}

class _ContinueHint extends StatefulWidget {
  const _ContinueHint({required this.label, required this.reducedMotion});
  final String label;
  final bool reducedMotion;

  @override
  State<_ContinueHint> createState() => _ContinueHintState();
}

class _ContinueHintState extends State<_ContinueHint>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    value: 1,
    lowerBound: .45,
    upperBound: 1,
  );

  void _syncMotion() {
    if (widget.reducedMotion) {
      _pulse.stop();
      _pulse.value = 1;
    } else {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void initState() {
    super.initState();
    _syncMotion();
  }

  @override
  void didUpdateWidget(_ContinueHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion != oldWidget.reducedMotion) _syncMotion();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FadeTransition(
          opacity: _pulse,
          child: const JovianIcon(Icons.keyboard_arrow_up, size: 26),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: UiText(
            widget.label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _TarotPosition extends StatelessWidget {
  const _TarotPosition({
    required this.frame,
    required this.width,
    required this.label,
    required this.card,
    required this.revealed,
    required this.active,
    required this.reducedMotion,
    required this.highlight,
    required this.reveal,
    required this.hideFace,
  });
  final GlobalKey frame;
  final double width;
  final String label;
  final TarotDrawnCard card;
  final bool revealed, active, reducedMotion, hideFace;
  final _RevealHighlight highlight;
  final ValueChanged<int> reveal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final position = context.uiLabel(label);
    final enabled = active && !revealed && !hideFace;
    final slot = card.slot;
    bool contains(Offset point) {
      final box = frame.currentContext?.findRenderObject();
      return box is RenderBox &&
          box.attached &&
          box.hasSize &&
          (Offset.zero & box.size).contains(box.globalToLocal(point));
    }

    void flip() {
      if (enabled) {
        highlight.leave(slot);
        reveal(slot);
      }
    }

    final face = TarotTurningCard(
      card: card,
      revealed: revealed,
      reducedMotion: reducedMotion,
      animateBack: active && !hideFace,
    );
    final glow = LayoutBuilder(
      builder: (context, bounds) {
        return ValueListenableBuilder<int?>(
          valueListenable: highlight,
          child: face,
          builder: (context, lit, child) {
            final otherIsLit = lit != null && lit != slot;
            return TweenAnimationBuilder<double>(
              tween: Tween(end: enabled && lit == slot ? 1 : 0),
              duration: reducedMotion || !enabled || otherIsLit
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              child: child,
              builder: (context, progress, child) {
                final g = enabled && !otherIsLit ? progress : 0.0;
                return Transform.scale(
                  scale: 1 + .04 * g,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: [
                        if (g > 0)
                          BoxShadow(
                            color: const Color(
                              0xffefc57c,
                            ).withValues(alpha: .23 * g),
                            blurRadius: bounds.maxWidth * .19 * g,
                          ),
                      ],
                    ),
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          TarotCardShape.corner(bounds.maxWidth),
                        ),
                        border: g == 0
                            ? null
                            : Border.all(
                                color: const Color(
                                  0xffead4ac,
                                ).withValues(alpha: .55 * g),
                              ),
                      ),
                      child: child,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
    final touch = RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        if (enabled)
          _RevealTap: GestureRecognizerFactoryWithHandlers<_RevealTap>(
            _RevealTap.new,
            (tap) {
              tap.onTapDown = (_) => highlight.press(slot);
              tap.onTapMove = (e) {
                if (!contains(e.globalPosition)) highlight.leave(slot);
              };
              tap.onTapCancel = () => highlight.leave(slot);
              tap.onTapUp = (e) {
                if (highlight.release(slot) && contains(e.globalPosition))
                  flip();
              };
            },
          ),
      },
      child: glow,
    );
    final interactive = Focus(
      canRequestFocus: enabled,
      onFocusChange: (focused) {
        if (focused && enabled) highlight.enter(slot);
        if (!focused) highlight.leave(slot);
      },
      onKeyEvent: (_, e) {
        if (!enabled ||
            (e.logicalKey != LogicalKeyboardKey.enter &&
                e.logicalKey != LogicalKeyboardKey.space))
          return KeyEventResult.ignored;
        if (e is KeyDownEvent) flip();
        return KeyEventResult.handled;
      },
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: enabled ? (_) => highlight.enter(slot) : null,
        // A card can become interactive under a stationary pointer after the
        // handoff. The next movement must light it even without a new enter.
        onHover: enabled ? (_) => highlight.enter(slot) : null,
        onExit: enabled ? (_) => highlight.leave(slot) : null,
        child: touch,
      ),
    );
    return Row(
      children: [
        SizedBox(
          width: width,
          child: AspectRatio(
            key: frame,
            aspectRatio: tarotAspectRatio,
            child: Opacity(
              opacity: hideFace ? 0 : 1,
              child: Semantics(
                button: enabled,
                label: revealed
                    ? card.face.card.name
                    : context
                          .uiLabel('翻开{position}牌')
                          .replaceFirst('{position}', position),
                onTap: enabled ? flip : null,
                excludeSemantics: true,
                child: interactive,
              ),
            ),
          ),
        ),
        const SizedBox(width: _cardTextGap),
        Expanded(
          child: LayoutBuilder(
            builder: (context, bounds) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: bounds.maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(position, style: _positionStyle(theme)),
                    if (revealed) ...[
                      const SizedBox(height: 3),
                      Text(
                        card.face.card.name,
                        style: theme.textTheme.titleMedium,
                      ),
                      UiText(
                        card.face.orientation == TarotOrientation.reversed
                            ? '逆位'
                            : '正位',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
