import 'package:flutter/rendering.dart'
    show RenderAbstractViewport, MatrixUtils;
import 'package:material_ui/material_ui.dart';

/// A repeating illustration only ticks while its report card is visible.
abstract class ReportMotionState<T extends StatefulWidget> extends State<T>
    with SingleTickerProviderStateMixin<T> {
  Duration get period;
  late final motion = AnimationController(vsync: this, duration: period);
  Listenable? _scroll;
  bool _pending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(_checkVisibility);
    if (MediaQuery.maybeDisableAnimationsOf(context) == true ||
        ModalRoute.isCurrentOf(context) == false ||
        !TickerMode.valuesOf(context).enabled) {
      _scroll = null;
      motion.stop();
      return;
    }
    // On the dashboard the note deck and the report scroll independently.
    _scroll = Listenable.merge([
      Scrollable.maybeOf(context, axis: Axis.vertical)?.position,
      context.findAncestorStateOfType<NestedScrollViewState>()?.outerController,
    ])..addListener(_checkVisibility);
    _checkVisibility();
  }

  void _checkVisibility() {
    if (_pending) return;
    _pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      if (!mounted || _scroll == null) return;
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) return;
      for (var parent = box.parent; parent != null; parent = parent.parent) {
        if (parent is RenderAbstractViewport) {
          final bounds = MatrixUtils.transformRect(
            box.getTransformTo(parent),
            box.paintBounds,
          );
          if (!parent.paintBounds.overlaps(bounds)) {
            motion.stop();
            return;
          }
        }
      }
      if (!motion.isAnimating) motion.repeat();
    });
  }

  @override
  void dispose() {
    _scroll?.removeListener(_checkVisibility);
    motion.dispose();
    super.dispose();
  }
}
