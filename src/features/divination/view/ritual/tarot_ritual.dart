import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import 'tarot_deck.dart';
import 'tarot_foil.dart';
import 'tarot_fan_v2.dart';
import 'tarot_fan_v2_layout.dart';

const tarotPositionLabels = ['现状', '关键影响', '趋势'];
const _approachMs = 400;
const _hoverMs = 1000;
const _dropMs = 165;
const _transferMs = _approachMs + _hoverMs + _dropMs;
const _flightCurve = Cubic(.28, .28, .22, 1);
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
    this.pile,
    this.playEntrance = true,
    this.hideFaces = false,
    this.finishLabel = '查看解读',
    this.preparation,
    this.cardFlight,
  });

  final int slotCount;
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
  final bool playEntrance, hideFaces;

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
  (Size, int, EdgeInsets)? _fanGeometryKey;
  TarotFanV2Layout? _fanGeometry;

  TarotFanV2Layout _fanLayout(BuildContext context, Size size) {
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final padding = EdgeInsets.only(
      left: viewPadding.left,
      right: viewPadding.right,
      bottom: MediaQuery.paddingOf(context).bottom,
    );
    final key = (size, widget.slotCount, padding);
    if (_fanGeometryKey != key) {
      _fanGeometry = TarotFanV2Layout.fit(
        size,
        capacity: key.$2,
        padding: padding,
      );
      _fanGeometryKey = key;
    }
    return _fanGeometry!;
  }

  final _highlight = _RevealHighlight();
  bool _preloadedReflection = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_preloadedReflection) return;
    _preloadedReflection = true;
    unawaited(precacheImage(tarotFoilStillImage, context));
    if (!widget.reducedMotion) {
      unawaited(precacheImage(tarotFoilEngraving, context));
    }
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
        _finalHold = Timer(const Duration(milliseconds: 210), _finishFlight);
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
      final from = origin.frame.shift(-root.localToGlobal(Offset.zero));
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
          to: to,
          angle: origin.angle,
          opacity: origin.opacity,
        );
      });
      widget.cardFlight?.call(true);
      _motion.animateTo(1, duration: const Duration(milliseconds: _transferMs));
    }
    widget.choose(slot);
  }

  Widget _positions() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, label) in tarotPositionLabels.indexed)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _TarotPosition(
              frame: widget.revealTargets[index],
              label: label,
              card: widget.draw!.cards[index],
              revealed: widget.revealed.contains(
                widget.draw!.cards[index].slot,
              ),
              active: widget.active,
              reducedMotion: widget.reducedMotion,
              highlight: _highlight,
              hideFace: widget.hideFaces,
              reveal: widget.reveal,
            ),
          ),
        ),
    ],
  );

  Widget _docks(int occupied, double width) => Center(
    heightFactor: 1,
    child: SizedBox(
      width: math.min(460, width),
      child: Row(
        children: [
          for (final (i, label) in tarotPositionLabels.indexed)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: math.min(46, width * .095),
                    child: AspectRatio(
                      key: _targets[i],
                      aspectRatio: tarotAspectRatio,
                      child: Semantics(
                        container: true,
                        excludeSemantics: true,
                        label: context
                            .uiLabel(
                              i < occupied ? '{position}已选牌' : '{position}空白卡位',
                            )
                            .replaceFirst('{position}', context.uiLabel(label)),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.outlineVariant,
                            ),
                          ),
                          child: i < occupied
                              ? const ClipRRect(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(3),
                                  ),
                                  child: TarotBackArt(),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  UiText(
                    label,
                    style: Theme.of(context).textTheme.labelSmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Widget _pickFooter(BuildContext context, int heldCount) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      UiText(
        '停留展开牌缝，向外拖出一张',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelMedium,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
      ),
      Semantics(
        liveRegion: true,
        child: Text(
          context
              .uiLabel('已选 {count} / 3 张')
              .replaceFirst('{count}', '$heldCount'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final preparation = widget.preparation;
    if (preparation != null) return preparation;
    final draw = widget.draw;
    if (draw != null) {
      final theme = Theme.of(context);
      final revealed = draw.cards.every(
        (card) => widget.revealed.contains(card.slot),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UiText(
            '轻触牌面逐张翻开',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Semantics(
            container: true,
            explicitChildNodes: true,
            customSemanticsActions:
                !revealed && !widget.hideFaces && widget.active
                ? {
                    CustomSemanticsAction(label: context.uiLabel('全部翻开')): () =>
                        widget.reveal(null),
                  }
                : null,
            child: _positions(),
          ),
          if (revealed)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: widget.reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 8 * (1 - t)),
                  child: child,
                ),
              ),
              child: Semantics(
                liveRegion: true,
                container: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Semantics(
                      header: true,
                      child: UiText('三张牌简读', style: theme.textTheme.titleSmall),
                    ),
                    for (final (index, card) in draw.cards.indexed)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    '${context.uiLabel(tarotPositionLabels[index])}  ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(text: card.face.traditionalMeaning),
                            ],
                          ),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    _ContinueHint(
                      label: widget.finishLabel == '继续六爻起卦'
                          ? '上滑继续六爻起卦'
                          : '上滑查看解读',
                      reducedMotion: widget.reducedMotion,
                    ),
                  ],
                ),
              ),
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
        LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: _docks(heldCount, constraints.maxWidth),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, fan) {
                      final layout = _fanLayout(context, fan.biggest);
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          RepaintBoundary(
                            child: TarotRitualFanV2(
                              layout: layout,
                              held: held,
                              busy: disabled,
                              reducedMotion: widget.reducedMotion,
                              pile: widget.pile,
                              playEntrance: widget.playEntrance,
                              choose: _choose,
                            ),
                          ),
                          Center(
                            child: IgnorePointer(
                              child: SizedBox(
                                width: layout.footerWidth,
                                child: _pickFooter(context, heldCount),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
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
                                  elevation: 3,
                                  shape: const TarotCardShape(),
                                  clipBehavior: Clip.antiAlias,
                                  child: TarotFoilBack(
                                    flightAngle: -pose.yaw * 180 / math.pi,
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
    required this.to,
    required this.angle,
    required this.opacity,
  });

  final int slot;
  final int index;
  final Rect from;
  final Rect to;
  final double angle;
  final double opacity;

  _CardPose returnToFan(_CardPose start, double progress) => (
    frame: Rect.lerp(start.frame, from, progress)!,
    roll: lerpDouble(start.roll, angle, progress)!,
    yaw: start.yaw * (1 - progress),
    opacity: lerpDouble(start.opacity, opacity, progress)!,
  );

  _CardPose poseAt(double t) {
    final elapsed = t * _transferMs;
    final hover = to.shift(Offset(0, -(to.width * .12).clamp(8.0, 14.0)));
    if (elapsed < _approachMs) {
      final approach = _flightCurve.transform(elapsed / _approachMs);
      final bend = approach * (1 - approach);
      final delta = hover.center - from.center;
      return (
        frame: Rect.fromCenter(
          center:
              from.center +
              Offset(
                delta.dx * (approach - .66 * bend),
                delta.dy * (approach + .44 * bend),
              ),
          width: lerpDouble(from.width, hover.width, approach)!,
          height: lerpDouble(from.height, hover.height, approach)!,
        ),
        roll: angle * (1 - approach),
        yaw: 0,
        opacity: lerpDouble(opacity, 1, approach)!,
      );
    }
    final hoverProgress = ((elapsed - _approachMs) / _hoverMs).clamp(0.0, 1.0);
    final drop = ((elapsed - _approachMs - _hoverMs) / _dropMs).clamp(0.0, 1.0);
    return (
      frame: Rect.lerp(hover, to, Curves.easeInCubic.transform(drop))!,
      roll: 0,
      // As in the HTML, the yaw is the inverse of the -24° to +24° view angle.
      yaw: math.sin(hoverProgress * 2 * math.pi) * (24 * math.pi / 180),
      opacity: 1,
    );
  }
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
    padding: const EdgeInsets.only(top: 160, bottom: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FadeTransition(
          opacity: _pulse,
          child: const Icon(Icons.keyboard_arrow_up, size: 20),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: UiText(
            widget.label,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ],
    ),
  );
}

class _TarotPosition extends StatelessWidget {
  const _TarotPosition({
    required this.frame,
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

    final face = Material(
      shape: const TarotCardShape(),
      clipBehavior: Clip.antiAlias,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: revealed ? 1 : 0),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 330),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          final turned = progress >= .5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .0018)
              ..rotateY((turned ? progress - 1 : progress) * math.pi),
            child: turned
                ? RotatedBox(
                    quarterTurns:
                        card.face.orientation == TarotOrientation.reversed
                        ? 2
                        : 0,
                    child: Image.asset(
                      'src/features/divination/assets/tarot/${card.face.card.id}.jpg',
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  )
                : TarotFoilBack(active: active && !reducedMotion && !hideFace),
          );
        },
      ),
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
                            ).withValues(alpha: .5 * g),
                            blurRadius: bounds.maxWidth * .35 * g,
                          ),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        child!,
                        if (g > 0)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ClipPath(
                                clipper: const ShapeBorderClipper(
                                  shape: TarotCardShape(),
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Keep the moving foil visible beneath the star-trail reflection.
                                    Opacity(
                                      opacity: g * .4,
                                      child: TarotBackArt(hoverProgress: g),
                                    ),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          width: 1.5,
                                          color: const Color(
                                            0xffffdda2,
                                          ).withValues(alpha: g),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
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
        const SizedBox(height: 6),
        Text(
          position,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium,
        ),
        if (revealed) ...[
          Text(
            card.face.card.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          UiText(
            card.face.orientation == TarotOrientation.reversed ? '逆位' : '正位',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ],
    );
  }
}
