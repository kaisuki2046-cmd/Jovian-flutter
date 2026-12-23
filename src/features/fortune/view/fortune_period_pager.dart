import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/report_glass_surface.dart';
import 'fortune_period_palette.dart';

class FortunePeriodPager extends StatefulWidget {
  const FortunePeriodPager({
    super.key,
    required this.period,
    required this.onSelect,
    required this.content,
    required this.preview,
    this.embedded = false,
  });

  final FortunePeriod period;
  final ValueChanged<FortunePeriod> onSelect;
  final Widget content;
  final Widget Function(FortunePeriod period) preview;
  final bool embedded;

  @override
  State<FortunePeriodPager> createState() => _FortunePeriodPagerState();
}

class _FortunePeriodPagerState extends State<FortunePeriodPager>
    with SingleTickerProviderStateMixin {
  static const _periods = FortunePeriod.values;
  late final _position = AnimationController.unbounded(
    vsync: this,
    value: widget.period.index.toDouble(),
  );
  late double _dragStart;
  late double _startPosition;
  double _distance = 0;

  @override
  void didUpdateWidget(covariant FortunePeriodPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.period != oldWidget.period) {
      _position.value = widget.period.index.toDouble();
    }
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _beginDrag(DragStartDetails details) {
    _position.stop();
    _startPosition = _position.value;
    _dragStart = details.localPosition.dx;
    _distance = 0;
  }

  void _beginStripDrag(DragStartDetails details, double slotWidth) {
    _beginDrag(details);
    final touchedPosition = _dragStart / slotWidth - .5;
    // Keep the grab point within the thumb when the drag starts on it.
    if ((touchedPosition - _startPosition).abs() > .5) {
      _startPosition = touchedPosition;
    }
  }

  void _track(DragUpdateDetails details, double width, {required bool strip}) {
    _distance = details.localPosition.dx - _dragStart;
    final target = strip
        ? _startPosition + _distance / (width / _periods.length)
        : _startPosition - _distance / width;
    _position.value = target.clamp(0, _periods.length - 1).toDouble();
  }

  void _finishContentDrag(DragEndDetails details) {
    var target = _position.value.round();
    final speed = details.primaryVelocity ?? 0;
    if (target == widget.period.index && _distance.abs() >= 18) {
      if (speed.abs() >= 420 || _distance.abs() >= 68) {
        target -= _distance.sign.toInt();
      }
    }
    _snap(target);
  }

  Future<void> _snap(int index) async {
    final target = index.clamp(0, _periods.length - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _position.value = target.toDouble();
    } else {
      try {
        await _position
            .animateTo(
              target.toDouble(),
              duration: const Duration(milliseconds: 230),
              curve: Curves.easeOutCubic,
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (mounted && target != widget.period.index) {
      widget.onSelect(_periods[target]);
    }
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
          _snap(widget.period.index - 1),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
          _snap(widget.period.index + 1),
    },
    child: Focus(
      autofocus: true,
      skipTraversal: true,
      child: LayoutBuilder(
        builder: (context, viewport) => Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: viewport.maxHeight),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: viewport.maxWidth,
                  child: _strip(context),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, bounds) => GestureDetector(
                  key: const ValueKey('fortune-period-swipe'),
                  behavior: HitTestBehavior.opaque,
                  dragStartBehavior: DragStartBehavior.down,
                  onHorizontalDragStart: _beginDrag,
                  onHorizontalDragUpdate: (details) =>
                      _track(details, bounds.maxWidth, strip: false),
                  onHorizontalDragEnd: _finishContentDrag,
                  onHorizontalDragCancel: () => _snap(widget.period.index),
                  child: ClipRect(
                    child: AnimatedBuilder(
                      animation: _position,
                      child: widget.content,
                      builder: (context, active) {
                        final index = widget.period.index;
                        final position = _position.value;
                        final visible = {position.floor(), position.ceil()}
                          ..remove(index);
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            for (final index in visible)
                              Positioned.fill(
                                key: ValueKey(_periods[index]),
                                child: Transform.translate(
                                  offset: Offset(
                                    (index - position) * bounds.maxWidth,
                                    0,
                                  ),
                                  child: IgnorePointer(
                                    child: ExcludeSemantics(
                                      child: widget.preview(_periods[index]),
                                    ),
                                  ),
                                ),
                              ),
                            Transform.translate(
                              key: const ValueKey('fortune-period-active'),
                              offset: Offset(
                                (index - position) * bounds.maxWidth,
                                0,
                              ),
                              child: active,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _strip(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return Padding(
      padding: widget.embedded
          ? const EdgeInsets.symmetric(horizontal: 16)
          : const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: SizedBox(
        key: const ValueKey('fortune-period-switcher'),
        width: 312,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: dark
                ? colors.surfaceContainerLow
                : ReportGlassSurface.translucentFill,
            border: Border.all(
              color: dark
                  ? colors.onSurface.withValues(alpha: .09)
                  : ReportGlassSurface.lightBorder,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: LayoutBuilder(
              builder: (context, bounds) => MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  dragStartBehavior: DragStartBehavior.down,
                  onHorizontalDragStart: (details) => _beginStripDrag(
                    details,
                    bounds.maxWidth / _periods.length,
                  ),
                  onHorizontalDragUpdate: (details) =>
                      _track(details, bounds.maxWidth, strip: true),
                  onHorizontalDragEnd: (_) => _snap(_position.value.round()),
                  onHorizontalDragCancel: () => _snap(widget.period.index),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _position,
                          builder: (context, _) {
                            final position = _position.value;
                            final left = fortunePeriodColors(
                              _periods[position.floor()],
                              theme.brightness,
                            );
                            final right = fortunePeriodColors(
                              _periods[position.ceil()],
                              theme.brightness,
                            );
                            final fraction = position - position.floor();
                            final accent = Color.lerp(
                              left.ink,
                              right.ink,
                              fraction,
                            )!;
                            return Align(
                              alignment: Alignment(
                                2 * position / (_periods.length - 1) - 1,
                                0,
                              ),
                              child: FractionallySizedBox(
                                widthFactor: 1 / _periods.length,
                                heightFactor: 1,
                                child: DecoratedBox(
                                  key: const ValueKey('fortune-period-thumb'),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(11),
                                    color: Color.lerp(
                                      left.lead,
                                      right.lead,
                                      fraction,
                                    ),
                                    border: Border.all(
                                      color: accent.withValues(
                                        alpha: dark ? .64 : .27,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Row(
                        children: [
                          for (final (index, period) in _periods.indexed)
                            Expanded(
                              child: Semantics(
                                selected: period == widget.period,
                                inMutuallyExclusiveGroup: true,
                                child: TextButton(
                                  key: ValueKey(('fortune-period-tab', period)),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                      vertical: 7,
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(11),
                                      ),
                                    ),
                                    foregroundColor: period == widget.period
                                        ? fortunePeriodColors(
                                            period,
                                            theme.brightness,
                                          ).ink
                                        : colors.onSurfaceVariant,
                                  ),
                                  onPressed: () => _snap(index),
                                  child: UiText(
                                    const ['今日', '本周', '本月', '本年'][index],
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.2,
                                      fontWeight: period == widget.period
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
