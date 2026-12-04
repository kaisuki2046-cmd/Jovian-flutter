import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart'
    show DragStartBehavior, PointerDeviceKind;
import 'package:flutter/services.dart' show KeyUpEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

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
  static const _choices = SynastryEdition.choices;

  String _label(SynastryEdition value) =>
      value == SynastryEdition.collaboration ? '事业' : value.label;

  Future<void> _open() async {
    final anchor = _anchor.currentContext!.findRenderObject()! as RenderBox;
    final overlay = Navigator.of(context, rootNavigator: true).overlay!;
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
    widget.onPreview(initial.toDouble());
    try {
      final result = await showGeneralDialog<SynastryEdition>(
        context: context,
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
                              context.uiLabel(_label(choice)),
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
              ],
            );
          },
        ),
      );
      acceptingPreview = false;
      final choice =
          result ?? (movedToAnotherChoice ? _choices[centered] : null);
      if (mounted && choice != null && choice != widget.value) {
        widget.onChanged?.call(choice);
      }
    } finally {
      acceptingPreview = false;
      audio.dispose();
      if (mounted) widget.onPreview(null);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Center(
      child: SizedBox(
        width: math.min(208.0, bounds.maxWidth * .69),
        child: OutlinedButton(
          key: _anchor,
          onPressed: widget.onChanged == null ? null : _open,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: UiText(switch (widget.value) {
                    final value? => _label(value),
                    null => '选择关系',
                  }, textAlign: TextAlign.center),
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
  static final _glassBlur = ImageFilter.blur(sigmaX: 12, sigmaY: 12);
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final behavior = ScrollConfiguration.of(context);
    return Material(
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: ScrollConfiguration(
          behavior: behavior.copyWith(
            dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
          ),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: BackdropFilter(
                    filter: _glassBlur,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(
                            alpha: dark ? .14 : .82,
                          ),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, .46, .78, 1],
                          colors: [
                            colors.surface.withValues(alpha: .99),
                            colors.surface.withValues(alpha: .97),
                            colors.surface.withValues(alpha: dark ? .75 : .78),
                            colors.surface.withValues(alpha: dark ? .64 : .67),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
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
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: colors.onSurface
                                                  .withValues(alpha: emphasis),
                                              fontWeight: index == _selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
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
                        reversed:
                            Directionality.of(context) == TextDirection.rtl,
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
