import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';

class NavigatorSwipeBack extends StatefulWidget {
  const NavigatorSwipeBack({
    super.key,
    required this.navigator,
    this.enabled = true,
    this.onFallback,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigator;
  final bool enabled;
  final VoidCallback? onFallback;
  final Widget child;

  @override
  State<NavigatorSwipeBack> createState() => _NavigatorSwipeBackState();
}

class _NavigatorSwipeBackState extends State<NavigatorSwipeBack> {
  bool _canHandlePop = false;
  bool _goingBack = false;

  Future<void> _back() async {
    if (_goingBack || !widget.enabled) return;
    final navigator = widget.navigator.currentState;
    if (navigator == null) return;
    _goingBack = true;
    try {
      if (!await navigator.maybePop() && mounted && widget.enabled) {
        widget.onFallback?.call();
      }
    } finally {
      _goingBack = false;
    }
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<NavigationNotification>(
        onNotification: (notification) {
          if (_canHandlePop != notification.canHandlePop) {
            setState(() => _canHandlePop = notification.canHandlePop);
          }
          return false;
        },
        child: SwipeBack(
          onBack: widget.enabled && (_canHandlePop || widget.onFallback != null)
              ? _back
              : null,
          child: widget.child,
        ),
      );
}

class SwipeBack extends StatefulWidget {
  const SwipeBack({super.key, required this.child, this.onBack});

  final Widget child;
  final VoidCallback? onBack;

  @override
  State<SwipeBack> createState() => _SwipeBackState();
}

class _SwipeBackState extends State<SwipeBack> {
  double _travel = 0;
  final _locks = <Object>{};
  bool get _enabled => widget.onBack != null && _locks.isEmpty;

  // A dialog can be inserted and removed while its navigator is building.
  // Refresh both drag recognizers together after that frame.
  void _lock(Object owner, bool locked) {
    if (!mounted) return;
    final changed = locked ? _locks.add(owner) : _locks.remove(owner);
    if (!changed) return;
    _travel = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  Widget _gesture(Widget child) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    dragStartBehavior: DragStartBehavior.down,
    onHorizontalDragStart: !_enabled ? null : (_) => _travel = 0,
    onHorizontalDragUpdate: !_enabled
        ? null
        : (details) => _travel += details.delta.dx,
    onHorizontalDragEnd: !_enabled
        ? null
        : (details) {
            if (!_enabled) return;
            if (_travel >= 64 ||
                (_travel >= 28 && (details.primaryVelocity ?? 0) > 550)) {
              widget.onBack?.call();
            }
          },
    child: child,
  );

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      _gesture(widget.child),
      // Reserve the left edge over horizontal carousels and shelves.
      if (_enabled)
        Positioned(
          top: 0,
          left: 0,
          bottom: 0,
          width: 22,
          child: _gesture(const SizedBox.expand()),
        ),
    ],
  );
}

/// Suspend edge and content swipes only while the enclosed modal is mounted.
/// Explicit close actions still use Navigator.pop, while maybePop is blocked.
class BlockSwipeBack extends StatefulWidget {
  const BlockSwipeBack({super.key, required this.child});
  final Widget child;

  @override
  State<BlockSwipeBack> createState() => _BlockSwipeBackState();
}

class _BlockSwipeBackState extends State<BlockSwipeBack> {
  final _owners = <_SwipeBackState>[];

  @override
  void initState() {
    super.initState();
    context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is _SwipeBackState) {
        final owner = element.state as _SwipeBackState;
        _owners.add(owner);
        owner._lock(this, true);
      }
      return true;
    });
  }

  @override
  void dispose() {
    for (final owner in _owners) {
      owner._lock(this, false);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      PopScope(canPop: false, child: widget.child);
}
