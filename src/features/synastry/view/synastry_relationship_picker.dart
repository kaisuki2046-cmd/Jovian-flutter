import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart'
    show DragStartBehavior, PointerDeviceKind;
import 'package:flutter/services.dart' show KeyUpEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../../ui/choice_glass.dart';
import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';
import '../model/synastry_relationship.dart';
import 'relationship_wheel_audio.dart'
    if (dart.library.js_interop) 'relationship_wheel_audio_web.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;

const _toothSpacing = 10.0;

class SynastryRelationshipPicker extends StatefulWidget {
  const SynastryRelationshipPicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onPreview,
  });

  final SynastryEdition? value;
  final ValueChanged<SynastryEdition>? onChanged;
  final ValueChanged<double?> onPreview;

  @override
  State<SynastryRelationshipPicker> createState() =>
      _SynastryRelationshipPickerState();
}

class _SynastryRelationshipPickerState
    extends State<SynastryRelationshipPicker> {
  final _anchor = GlobalKey();
  var _showing = false;
  static const _choices = SynastryEdition.choices;

  Future<void> _open() async {
    if (_showing) return;
    final anchor = _anchor.currentContext!.findRenderObject()! as RenderBox;
    final navigator = Navigator.of(context, rootNavigator: true);
    final overlay = navigator.overlay!;
    final overlayBox = overlay.context.findRenderObject()! as RenderBox;
    final center = anchor.localToGlobal(
      anchor.size.center(Offset.zero),
      ancestor: overlayBox,
    );
    final width = anchor.size.width;
    final closedHeight = anchor.size.height;
    final current = _choices.indexOf(
      widget.value ?? SynastryEdition.friendship,
    );
    final initial = current < 0 ? 1 : current;
    final motion = !synastryReduceMotion(context);
    final audio = RelationshipWheelAudio(
      asset: 'src/features/synastry/assets/gear-tick.wav',
      volume: .23,
    )..prepare();
    var acceptingPreview = true;
    var centered = initial;
    var movedToAnotherChoice = false;
    setState(() => _showing = true);
    widget.onPreview(initial.toDouble());
    try {
      final route = RawDialogRoute<SynastryEdition>(
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        barrierDismissible: true,
        barrierColor: Colors.transparent,
        transitionDuration: motion
            ? const Duration(milliseconds: 220)
            : Duration.zero,
        pageBuilder: (context, animation, _) => LayoutBuilder(
          builder: (context, bounds) {
            final rowHeight = MediaQuery.textScalerOf(
              context,
            ).scale(38).clamp(42.0, 64.0);
            if (bounds.maxHeight <= 20 || bounds.maxWidth < width) {
              return const SizedBox.shrink();
            }
            final height = (rowHeight * 5).clamp(0.0, bounds.maxHeight - 20);
            final top = (center.dy - height / 2).clamp(
              10.0,
              bounds.maxHeight - height - 10,
            );
            return Stack(
              children: [
                Positioned(
                  left: (center.dx - width / 2).clamp(
                    0.0,
                    bounds.maxWidth - width,
                  ),
                  top: top,
                  width: width,
                  height: height,
                  child: Center(
                    child: ChoiceGlass.frosted(
                      key: const ValueKey('synastry-relationship-glass'),
                      child: SizeTransition(
                        alignment: Alignment.center,
                        sizeFactor: animation
                            .drive(CurveTween(curve: Curves.easeInOutCubic))
                            .drive(
                              Tween(
                                begin: (closedHeight / height).clamp(0.0, 1.0),
                                end: 1.0,
                              ),
                            ),
                        child: SizedBox(
                          width: width,
                          height: height,
                          child: _RelationshipWheel(
                            initial: initial,
                            rowHeight: rowHeight,
                            labels: [
                              for (final choice in _choices)
                                context.uiLabel(choice.label),
                            ],
                            onPreview: (value) {
                              if (!mounted || !acceptingPreview) return;
                              centered = value.round();
                              if (centered != initial)
                                movedToAnotherChoice = true;
                              widget.onPreview(value);
                            },
                            onChosen: (index) =>
                                Navigator.of(context).pop(_choices[index]),
                            onTick: audio.tick,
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
      );
      final result = await navigator.push(route);
      acceptingPreview = false;
      final choice =
          result ?? (movedToAnotherChoice ? _choices[centered] : null);
      if (mounted && choice != null && choice != widget.value) {
        widget.onChanged?.call(choice);
      }
      if (mounted) widget.onPreview(null);
      await route.completed;
    } finally {
      acceptingPreview = false;
      audio.dispose();
      if (mounted) setState(() => _showing = false);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Center(
      child: SizedBox(
        width: math.min(208.0, bounds.maxWidth * .69),
        child: Visibility(
          visible: !_showing,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: FrostedGlass(
            borderRadius: const BorderRadius.all(Radius.circular(40)),
            hasShadow: true,
            child: OutlinedButton(
              key: _anchor,
              onPressed: widget.onChanged == null ? null : _open,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: UiText(
                        widget.value?.label ?? '选择关系',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const PositionedDirectional(
                    start: 0,
                    child: Icon(Icons.play_arrow_rounded, size: 15),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _RelationshipWheel extends StatefulWidget {
  const _RelationshipWheel({
    required this.initial,
    required this.rowHeight,
    required this.labels,
    required this.onPreview,
    required this.onChosen,
    required this.onTick,
  });

  final int initial;
  final double rowHeight;
  final List<String> labels;
  final ValueChanged<double> onPreview;
  final ValueChanged<int> onChosen;
  final VoidCallback onTick;

  @override
  State<_RelationshipWheel> createState() => _RelationshipWheelState();
}

class _RelationshipWheelState extends State<_RelationshipWheel> {
  late int _selected = widget.initial;
  late int _tooth = (widget.initial * widget.rowHeight / _toothSpacing).floor();
  final _tickClock = Stopwatch()..start();
  int _lastTick = -42;
  late final _scroll = FixedExtentScrollController(initialItem: widget.initial)
    ..addListener(_publishPosition);

  double get _position => _scroll.hasClients
      ? (_scroll.offset / widget.rowHeight).clamp(
          0.0,
          widget.labels.length - 1.0,
        )
      : widget.initial.toDouble();

  void _publishPosition() {
    final position = _position;
    widget.onPreview(position);
    final tooth = (position * widget.rowHeight / _toothSpacing).floor();
    if (tooth == _tooth) return;
    _tooth = tooth;
    final now = _tickClock.elapsedMilliseconds;
    if (now - _lastTick < 42) return;
    _lastTick = now;
    widget.onTick();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      widget.onChosen(_selected);
      return KeyEventResult.handled;
    }
    final index = switch (key) {
      LogicalKeyboardKey.arrowUp => _selected - 1,
      LogicalKeyboardKey.arrowDown => _selected + 1,
      _ => null,
    };
    if (index == null) return KeyEventResult.ignored;
    final next = index.clamp(0, widget.labels.length - 1);
    if (synastryReduceMotion(context)) {
      _scroll.jumpToItem(next);
    } else {
      unawaited(
        _scroll.animateToItem(
          next,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
        ),
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final behavior = ScrollConfiguration.of(context);
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: ScrollConfiguration(
        behavior: behavior.copyWith(
          scrollbars: false,
          overscroll: false,
          dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
        ),
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            ListWheelScrollView(
              controller: _scroll,
              physics: const FixedExtentScrollPhysics(),
              itemExtent: widget.rowHeight,
              diameterRatio: 18,
              perspective: .0003,
              dragStartBehavior: DragStartBehavior.down,
              onSelectedItemChanged: (index) =>
                  setState(() => _selected = index),
              children: [
                for (final (index, label) in widget.labels.indexed)
                  Semantics(
                    button: true,
                    selected: index == _selected,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onChosen(index),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 32,
                          end: 10,
                          top: 3,
                          bottom: 3,
                        ),
                        child: AnimatedBuilder(
                          animation: _scroll,
                          builder: (context, _) {
                            final distance = (_position - index).abs();
                            final emphasis = (1 - distance * .31).clamp(
                              .19,
                              1.0,
                            );
                            return DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.onSurface.withValues(
                                  alpha:
                                      ((1 - distance).clamp(0.0, 1.0)) * .065,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 9),
                                  Icon(
                                    const [
                                      Icons.people_outline_rounded,
                                      Icons.handshake_outlined,
                                      Icons.favorite_border_rounded,
                                      Icons.work_outline_rounded,
                                    ][index],
                                    size: 16,
                                    color: colors.onSurface.withValues(
                                      alpha: emphasis,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      label,
                                      style: choiceLabelStyle(
                                        context,
                                        emphasis: emphasis,
                                        selected: index == _selected,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            PositionedDirectional(
              start: 0,
              width: 15,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _scroll,
                  builder: (context, _) => CustomPaint(
                    painter: _WheelGear(
                      distance: _position * widget.rowHeight,
                      ink: colors.onSurfaceVariant,
                      reversed: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: 12,
              child: IgnorePointer(
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 15,
                  color: colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WheelGear extends CustomPainter {
  const _WheelGear({
    required this.distance,
    required this.ink,
    required this.reversed,
  });

  final double distance;
  final Color ink;
  final bool reversed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final radius = size.height * .98;
    final center = Offset(size.width - radius - 4, size.height / 2);
    const sweep = .51;
    final pitch = _toothSpacing / radius;
    final rotation = (distance % _toothSpacing) / radius;
    final paint = Paint();

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (reversed) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -sweep,
      sweep * 2,
      false,
      paint
        ..color = ink.withValues(alpha: .19)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    paint.style = PaintingStyle.fill;

    for (var angle = -sweep + rotation; angle < sweep; angle += pitch) {
      final normal = Offset(math.cos(angle), math.sin(angle));
      final tangent = Offset(-normal.dy, normal.dx);
      final root = center + normal * (radius - .5);
      final tip = center + normal * (radius + 3.2);
      final tooth = Path()
        ..addPolygon([
          root - tangent * 2.2,
          tip - tangent * 1.35,
          tip + tangent * 1.35,
          root + tangent * 2.2,
        ], true);
      final strength = 1 - angle.abs() / sweep;
      canvas.drawPath(
        tooth,
        paint..color = ink.withValues(alpha: .12 + .29 * strength),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WheelGear previous) =>
      distance != previous.distance ||
      ink != previous.ink ||
      reversed != previous.reversed;
}
