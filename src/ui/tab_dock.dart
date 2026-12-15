import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import 'frosted_glass.dart';
import 'tab_dock_appearance.dart';
import 'tab_glyph.dart';
import 'tab_lens.dart';
import 'theme.dart' show jovianPageWidth;

const tabDockMargin = 14.0;
const tabDockSnapDuration = Duration(milliseconds: 235);
const _iconBounceDuration = Duration(milliseconds: 270);
const _bodySwipeIconBounceDuration = Duration(milliseconds: 75);
const _trayPadding = 5.0;
const _verticalMargin = 12.0;
const _bottomMargin = 4.0;
const _rowHeight = 56.0;
const _trayHeight = _rowHeight + 2 * _trayPadding;
const _minSlotWidth = 48.0;
const _lensAspectRatio = 1.36;
// Dock-only Shu glass; do not change shared controls on the new pages.
final _shuDockBlur = ui.ImageFilter.blur(sigmaX: 11, sigmaY: 11);
const _travelRelaxDelay = Duration(milliseconds: 32);
const _travelRelaxDuration = Duration(milliseconds: 128);

double tabDockHeightWithSafeArea(double bottomInset) =>
    _trayHeight + _verticalMargin + math.max(_bottomMargin, bottomInset);

/// Keep the real system navigation zone clear on installed phones. The local
/// simulator draws only a status bar, so its synthetic bottom inset must not
/// lift the dock away from the visible screen edge.
double tabDockBottomInsetOf(BuildContext context) {
  final simulatedPhone =
      kIsWeb &&
      const {'localhost', '127.0.0.1', '::1'}.contains(Uri.base.host) &&
      const {
        'ios',
        'android',
      }.contains(Uri.base.queryParameters['previewPhone']);
  final media = MediaQuery.of(context);
  return math.max(
    simulatedPhone ? 0.0 : media.viewPadding.bottom,
    media.systemGestureInsets.bottom,
  );
}

typedef _LensContact = ({double x, double travel, double? page, Duration time});

class JovianTabDock extends StatefulWidget {
  const JovianTabDock({
    super.key,
    required this.selected,
    required this.destinations,
    required this.select,
    this.collapse = 0,
    this.selectionFromBodySwipe = false,
    this.previewPage,
    this.bodyPage,
    this.softBackdrop = false,
  });

  final int selected;
  final List<NavigationDestination> destinations;
  final ValueChanged<int> select;
  final double collapse;
  final bool selectionFromBodySwipe;
  final ValueChanged<double?>? previewPage;
  final ValueListenable<double?>? bodyPage;
  final bool softBackdrop;

  @override
  State<JovianTabDock> createState() => _JovianTabDockState();
}

class _JovianTabDockState extends State<JovianTabDock>
    with SingleTickerProviderStateMixin {
  final _pointers = <int>{};
  final _paintSpace = GlobalKey();
  late List<GlobalKey> _anchors = _makeAnchors();
  final _contact = ValueNotifier<_LensContact?>(null);
  late final _confirmation = AnimationController(
    vsync: this,
    duration: _iconBounceDuration,
    value: 1,
  );
  _LensContact? _latest;
  int? _frame;
  Duration? _motionStart;
  double? _heldCollapse;
  Offset _dragOrigin = Offset.zero;
  double _dragSlop = 0;
  ({
    TextDirection direction,
    TextStyle? style,
    List<NavigationDestination> items,
  })?
  _labelMeasurement;
  double _widestLabel = 1;
  bool _cancelled = false;
  bool _suppressTap = false;

  List<GlobalKey> _makeAnchors() =>
      List.generate(widget.destinations.length, (_) => GlobalKey());

  bool get _reducedMotion =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);

  Duration _selectionDuration(Duration normal) =>
      widget.selectionFromBodySwipe ? normal ~/ 2 : normal;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_observePointer);
  }

  @override
  void didUpdateWidget(JovianTabDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.destinations.length != _anchors.length)
      _anchors = _makeAnchors();
    if (widget.selected != oldWidget.selected && !_reducedMotion) {
      _confirmation.duration = widget.selectionFromBodySwipe
          ? _bodySwipeIconBounceDuration
          : _iconBounceDuration;
      _confirmation.forward(from: 0);
    }
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_observePointer);
    if (_frame case final frame?)
      SchedulerBinding.instance.cancelFrameCallbackWithId(frame);
    _confirmation.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _press(PointerDownEvent event) {
    if ((event.buttons & kPrimaryButton) == 0) return;
    _pointers.add(event.pointer);
    if (_pointers.length > 1) {
      _interruptDrag();
      return;
    }
    _cancelled = false;
    _suppressTap = false;
    Tooltip.dismissAllToolTips();
    _heldCollapse = widget.collapse;
    _dragOrigin = event.localPosition;
    _dragSlop = math.max(
      7,
      computeHitSlop(event.kind, MediaQuery.gestureSettingsOf(context)),
    );
    _latest = (x: _dragOrigin.dx, travel: 0, page: null, time: event.timeStamp);
    _contact.value = _latest;
  }

  void _observePointer(PointerEvent event) {
    if (event is PointerDownEvent &&
        !_cancelled &&
        _pointers.isNotEmpty &&
        !_pointers.contains(event.pointer)) {
      _interruptDrag();
    }
  }

  void _interruptDrag() {
    _cancelled = true;
    _suppressTap = true;
    final wasDragging = _latest?.page != null;
    _clear();
    if (wasDragging) widget.previewPage?.call(null);
  }

  void _end(PointerEvent event, int Function(double) slotAt) {
    if (!_pointers.remove(event.pointer)) return;
    final page = _latest?.page;
    final confirmed = !_cancelled && page != null && event is PointerUpEvent;
    if (event is PointerCancelEvent) _suppressTap = true;
    if (confirmed && page != _contact.value?.page) {
      widget.previewPage?.call(page);
    }
    _clear();
    if (confirmed) _confirmTab(slotAt(event.localPosition.dx));
    if (page != null) widget.previewPage?.call(null);
    if (_pointers.isEmpty) {
      final held = _heldCollapse;
      _heldCollapse = null;
      if (held != widget.collapse) setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pointers.isEmpty) _suppressTap = false;
      });
      SchedulerBinding.instance.ensureVisualUpdate();
    }
  }

  void _move(PointerMoveEvent event, double Function(double) pageAt) {
    final previous = _latest;
    if (_cancelled || previous == null || !_pointers.contains(event.pointer))
      return;
    final x = event.localPosition.dx;
    if (previous.page == null) {
      final delta = event.localPosition - _dragOrigin;
      if (delta.dy.abs() > delta.dx.abs()) {
        if (delta.dy.abs() > _dragSlop) _dragOrigin = event.localPosition;
        return;
      }
      if (delta.dx.abs() <= _dragSlop) return;
    }
    _suppressTap = true;
    final elapsed = ((event.timeStamp - previous.time).inMicroseconds / 1000)
        .clamp(8.0, double.infinity);
    final speed = ((x - previous.x) / elapsed / .75).clamp(-1.0, 1.0);
    final carriedTravel = elapsed > _travelRelaxDelay.inMilliseconds
        ? _contact.value?.travel ?? 0.0
        : previous.travel;
    _latest = (
      x: x,
      travel: .30 * carriedTravel + .70 * speed,
      page: pageAt(x),
      time: event.timeStamp,
    );
    _motionStart = null;
    _queuePaint();
  }

  void _queuePaint() {
    _frame ??= SchedulerBinding.instance.scheduleFrameCallback(_paintDrag);
  }

  void _paintDrag(Duration time) {
    _frame = null;
    final latest = _latest;
    if (latest == null) return;
    final start = _motionStart ??= time;
    final elapsed = time - start - _travelRelaxDelay;
    final progress =
        (elapsed.inMicroseconds / _travelRelaxDuration.inMicroseconds).clamp(
          0.0,
          1.0,
        );
    final travel =
        latest.travel * (1 - Curves.easeOutCubic.transform(progress));
    final previousPage = _contact.value?.page;
    _contact.value = (
      x: latest.x,
      travel: travel,
      page: latest.page,
      time: latest.time,
    );
    // Publish the lens and the page together once per rendered frame.
    if (latest.page != previousPage) widget.previewPage?.call(latest.page);
    if (travel != 0 && !_reducedMotion) _queuePaint();
  }

  void _clear() {
    if (_frame case final frame?)
      SchedulerBinding.instance.cancelFrameCallbackWithId(frame);
    _frame = null;
    _motionStart = null;
    _latest = null;
    _contact.value = null;
  }

  void _select(int index) {
    if (!_suppressTap) _confirmTab(index);
  }

  void _confirmTab(int index) {
    if (!widget.destinations[index].enabled) return;
    widget.select(index);
    final platform = Theme.of(context).platform;
    if (index != widget.selected &&
        !kIsWeb &&
        (platform == TargetPlatform.iOS ||
            platform == TargetPlatform.android)) {
      HapticFeedback.selectionClick();
    }
  }

  Widget _destination(int index, NavigationDestination item) {
    final destination = item.icon is TabGlyph
        ? NavigationDestination(
            key: item.key,
            label: item.label,
            tooltip: item.tooltip,
            enabled: item.enabled,
            icon: SizedBox.square(key: _anchors[index], dimension: 24),
          )
        : item;
    final fullLabel = item.tooltip;
    if (fullLabel == null || fullLabel == item.label) return destination;

    // Keep the full destination name readable even when the caption is short.
    return Focus(
      canRequestFocus: false,
      includeSemantics: false,
      child: Builder(
        builder: (context) {
          final focus = Focus.of(context);
          return Semantics(
            label: fullLabel,
            button: true,
            enabled: item.enabled,
            focused: item.enabled ? focus.hasFocus : null,
            onFocus: item.enabled
                ? () => focus.traversalDescendants.firstOrNull?.requestFocus()
                : null,
            onTap: item.enabled ? () => _select(index) : null,
            excludeSemantics: true,
            child: destination,
          );
        },
      ),
    );
  }

  double _maxLabelScale(BuildContext context, double slotWidth) {
    final theme = Theme.of(context);
    final style =
        NavigationBarTheme.of(
          context,
        ).labelTextStyle?.resolve({WidgetState.selected}) ??
        theme.textTheme.labelMedium;
    final direction = Directionality.of(context);
    final measurement = (
      direction: direction,
      style: style,
      items: widget.destinations,
    );
    if (_labelMeasurement != measurement) {
      _widestLabel = _measureWidestLabel(direction, style);
      _labelMeasurement = measurement;
    }
    return ((slotWidth - 4) / _widestLabel).clamp(0.0, 1.3);
  }

  double _measureWidestLabel(TextDirection direction, TextStyle? style) {
    final measure = TextPainter(textDirection: direction, maxLines: 1);
    var widest = 1.0;
    try {
      for (final item in widget.destinations) {
        measure.text = TextSpan(text: item.label, style: style);
        measure.layout();
        widest = math.max(widest, measure.width);
      }
    } finally {
      measure.dispose();
    }
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final appearance =
        TabDockAppearanceScope.maybeOf(context)?.value ??
        const TabDockAppearance();
    final reduced = _reducedMotion;
    final canCompact =
        !reduced && MediaQuery.textScalerOf(context).scale(12) <= 14;
    final collapse = canCompact
        ? (_heldCollapse ?? widget.collapse).clamp(0.0, 1.0)
        : 0.0;
    final rowHeight = ui.lerpDouble(_rowHeight, 44, collapse)!;
    final trayHeight = rowHeight + 2 * _trayPadding;
    final hitHeight = Theme.of(context).platform == TargetPlatform.android
        ? math.max(48.0, rowHeight)
        : rowHeight;
    final length = widget.destinations.length;
    final safePadding = MediaQuery.paddingOf(context);
    final bottomInset = tabDockBottomInsetOf(context);
    final frameWidth =
        MediaQuery.sizeOf(context).width - safePadding.horizontal;
    final margin =
        ((frameWidth - 2 * _trayPadding - length * _minSlotWidth) / 2).clamp(
          4.0,
          tabDockMargin,
        );
    final dock = SafeArea(
      top: false,
      bottom: false,
      minimum: EdgeInsets.fromLTRB(
        margin,
        _verticalMargin,
        margin,
        math.max(_bottomMargin, bottomInset),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dockWidth = math.min(
            constraints.maxWidth,
            jovianPageWidth - 2 * tabDockMargin,
          );
          final slotWidth = (dockWidth - 2 * _trayPadding) / length;
          final baseWidth = (slotWidth - 8).clamp(
            1.0,
            rowHeight * _lensAspectRatio,
          );
          final resting = Size(
            baseWidth,
            (baseWidth / _lensAspectRatio).clamp(22.0, rowHeight),
          );
          double slotCenter(num index) =>
              _trayPadding + (index + .5) * slotWidth;
          int slotAt(double x) =>
              ((x - _trayPadding) / slotWidth).floor().clamp(0, length - 1);
          double pageAt(double x) =>
              ((x - _trayPadding) / slotWidth - .5).clamp(0.0, length - 1.0);
          return SizedBox(
            height: _trayHeight,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _press,
                onPointerMove: (event) => _move(event, pageAt),
                onPointerUp: (event) => _end(event, slotAt),
                onPointerCancel: (event) => _end(event, slotAt),
                child: SizedBox(
                  width: dockWidth,
                  height: trayHeight,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_contact, widget.bodyPage]),
                    child: Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: _trayPadding,
                          vertical: (trayHeight - hitHeight) / 2,
                        ),
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: _maxLabelScale(context, slotWidth),
                          child: NavigationBar(
                            height: hitHeight,
                            backgroundColor: Colors.transparent,
                            surfaceTintColor: Colors.transparent,
                            indicatorColor: Colors.transparent,
                            overlayColor: WidgetStateProperty.resolveWith(
                              (states) => states.contains(WidgetState.focused)
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primary.withValues(alpha: .18)
                                  : Colors.transparent,
                            ),
                            animationDuration: reduced
                                ? Duration.zero
                                : _selectionDuration(tabDockSnapDuration),
                            selectedIndex: widget.selected,
                            onDestinationSelected: _select,
                            destinations: [
                              for (final (index, item)
                                  in widget.destinations.indexed)
                                _destination(index, item),
                            ],
                          ),
                        ),
                      ),
                    ),
                    builder: (context, navigation) {
                      final contact = _contact.value;
                      final dragging = contact?.page != null;
                      final bodyPage = widget.bodyPage?.value;
                      final index = contact == null
                          ? bodyPage ?? widget.selected
                          : slotAt(contact.x);
                      final target = TabLensPose(
                        dragging ? contact!.x : slotCenter(index),
                        press: reduced || contact == null ? 0 : 1,
                        travel: reduced ? 0 : contact?.travel ?? 0,
                      );
                      return TweenAnimationBuilder<TabLensPose>(
                        tween: _LensPoseTween(target),
                        duration: reduced || dragging || bodyPage != null
                            ? Duration.zero
                            : contact != null
                            ? const Duration(milliseconds: 108)
                            : _confirmation.isAnimating
                            ? _selectionDuration(tabDockSnapDuration)
                            : tabDockSnapDuration,
                        curve: Curves.easeOutCubic,
                        child: navigation,
                        builder: (context, pose, navigation) {
                          final outline = tabLensOutline(
                            pose: pose,
                            tray: Size(dockWidth, trayHeight),
                            resting: resting,
                          );
                          final tint = appearance.fillFor(brightness);
                          final lens = Positioned.fromRect(
                            key: const ValueKey('tab-glass-lens'),
                            rect: outline.bounds,
                            child: CustomPaint(
                              key: const ValueKey('tab-glass-rim'),
                              painter: _GlassShadow(
                                color: Colors.black.withValues(
                                  alpha: (dark ? .30 : .15) * pose.press,
                                ),
                                blur: 7,
                                drop: 3,
                                outline: outline,
                              ),
                              foregroundPainter: _SelectionRim(
                                outline,
                                dark: dark,
                                lift: pose.press,
                              ),
                              child: ClipPath(
                                clipper: _SelectionClip(outline),
                                child: ColoredBox(
                                  color: tint.withValues(
                                    alpha: tint.a * (1 - pose.press),
                                  ),
                                ),
                              ),
                            ),
                          );
                          return Stack(
                            key: _paintSpace,
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: _Tray(
                                  dark: dark,
                                  softBackdrop: widget.softBackdrop,
                                  selection: lens,
                                ),
                              ),
                              // Changing tooltip visibility here would remount
                              // the destination while it owns a pending tap.
                              navigation!,
                              Positioned.fill(
                                child: ExcludeSemantics(
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      key: const ValueKey('tab-dock-artwork'),
                                      painter: _DockArtwork(
                                        paintSpace: _paintSpace,
                                        anchors: _anchors,
                                        items: widget.destinations,
                                        selected: widget.selected,
                                        confirmation: _confirmation,
                                        brightness: brightness,
                                        reduced: reduced,
                                        outline: pose.press > 0
                                            ? outline
                                            : null,
                                        lift: pose.press,
                                        travel: pose.travel,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    // The dock owns the bottom inset. Prevent the underlying Material
    // NavigationBar from adding the consumed system padding a second time.
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: dock,
    );
  }
}

class _LensPoseTween extends Tween<TabLensPose> {
  _LensPoseTween(TabLensPose end) : super(end: end);

  @override
  TabLensPose lerp(double t) => TabLensPose.lerp(begin!, end!, t);
}

class _DockArtwork extends CustomPainter {
  _DockArtwork({
    required this.paintSpace,
    required this.anchors,
    required this.items,
    required this.selected,
    required this.confirmation,
    required this.brightness,
    required this.outline,
    required this.lift,
    required this.travel,
    required this.reduced,
  }) : super(repaint: confirmation);

  final GlobalKey paintSpace;
  final List<GlobalKey> anchors;
  final List<NavigationDestination> items;
  final int selected;
  final Animation<double> confirmation;
  final Brightness brightness;
  final TabLensOutline? outline;
  final double lift;
  final double travel;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final root = paintSpace.currentContext?.findRenderObject();
    if (root is! RenderBox) return;
    final lens = outline;
    final glass = lens?.path().shift(lens.bounds.topLeft);
    final inset = lens == null
        ? 0.0
        : (lens.bounds.shortestSide * .12).clamp(3.0, 7.0);
    final face = lens?.path(inset: inset).shift(lens.bounds.topLeft);
    final rim = glass == null
        ? null
        : (Path()
            ..fillType = PathFillType.evenOdd
            ..addPath(glass, Offset.zero)
            ..addPath(face!, Offset.zero));
    final exterior = glass == null
        ? null
        : (Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(Offset.zero & size)
            ..addPath(glass, Offset.zero));
    // Keep a little pull visible even when the finger moves slowly.
    final extension = .12 * math.sqrt(travel.abs()) * lift;
    final widthScale = 1 + extension;
    final pull = 12 * extension * travel.sign;

    for (final (i, item) in items.indexed) {
      final icon = item.icon;
      final anchor = anchors[i].currentContext?.findRenderObject();
      if (icon is! TabGlyph || anchor is! RenderBox || !anchor.hasSize)
        continue;
      final center = anchor.localToGlobal(
        anchor.size.center(Offset.zero),
        ancestor: root,
      );
      final current = i == selected;
      final selectedGlyph = item.selectedIcon;
      final normal =
          (current && selectedGlyph is TabGlyph ? selectedGlyph : icon).artwork(
            brightness,
            filled: current,
          );
      final phase = reduced || !current ? 1.0 : confirmation.value;
      final scale = phase < .38
          ? ui.lerpDouble(1, 1.17, phase / .38)!
          : phase < .72
          ? ui.lerpDouble(1.17, .97, (phase - .38) / .34)!
          : ui.lerpDouble(.97, 1, (phase - .72) / .28)!;
      final iconCenter = center.translate(0, -math.sin(phase * math.pi) * 2.5);
      final covered =
          lens != null &&
          lens.bounds.overlaps(
            Rect.fromCenter(center: center, width: 36, height: 32),
          );
      if (covered) {
        canvas.save();
        canvas.clipPath(exterior!);
      }
      _drawGlyph(canvas, normal, iconCenter, scale: scale);
      if (!covered) continue;
      canvas.restore();

      final filled = icon.artwork(brightness, filled: true);
      final relative = center - lens.bounds.center;
      canvas.save();
      canvas.clipPath(face!);
      _drawGlyph(
        canvas,
        filled,
        center.translate(pull, 0),
        scale: 1,
        widthScale: widthScale,
      );
      canvas.restore();

      final nx = relative.dx / lens.bounds.width;
      final ny = relative.dy / lens.bounds.height;
      final distance = math.sqrt(nx * nx + ny * ny);
      final influence = math.max(0.0, 1 - 1.7 * distance);
      final rimCenter =
          center + relative * (.22 * influence * influence * lift);
      final angle = math.atan2(ny, nx);
      final drift = distance > 0 ? 2.8 * lift / distance : 0.0;
      canvas.save();
      canvas.clipPath(rim!);
      canvas.translate(
        rimCenter.dx - nx * drift + pull,
        rimCenter.dy - ny * drift,
      );
      if (extension > 0) canvas.scale(widthScale, 1);
      canvas.rotate(angle);
      canvas.scale(1 + .52 * lift, 1 - .17 * lift);
      canvas.rotate(-angle);
      _drawGlyph(canvas, filled, Offset.zero, scale: 1 + .24 * lift);
      canvas.restore();
    }
  }

  void _drawGlyph(
    Canvas canvas,
    CustomPainter glyph,
    Offset center, {
    required double scale,
    double widthScale = 1,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale * widthScale, scale);
    canvas.translate(-12, -12);
    glyph.paint(canvas, const Size.square(24));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DockArtwork old) =>
      old.items != items ||
      old.anchors != anchors ||
      old.outline != outline ||
      old.travel != travel ||
      old.brightness != brightness ||
      old.selected != selected ||
      old.reduced != reduced;
}

const _capsule = BorderRadius.all(Radius.circular(999));

class _Tray extends StatelessWidget {
  const _Tray({
    required this.dark,
    required this.softBackdrop,
    required this.selection,
  });

  final bool dark;
  final bool softBackdrop;
  final Widget selection;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: _capsule,
    child: BackdropFilter(
      filter: _shuDockBlur,
      child: DecoratedBox(
        key: const ValueKey('tab-dock-glass-surface'),
        decoration: frostedGlassDecoration(
          dark: dark,
          borderRadius: _capsule,
          tintOpacity: dark && softBackdrop ? subtleDarkGlassOpacity : null,
        ),
        child: Stack(fit: StackFit.expand, children: [selection]),
      ),
    ),
  );
}

class _SelectionClip extends CustomClipper<Path> {
  const _SelectionClip(this.outline);

  final TabLensOutline outline;

  @override
  Path getClip(Size size) => outline.path();

  @override
  bool shouldReclip(_SelectionClip oldClipper) => outline != oldClipper.outline;
}

class _SelectionRim extends CustomPainter {
  const _SelectionRim(this.outline, {required this.dark, required this.lift});

  final TabLensOutline outline;
  final bool dark;
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    // Keep one backdrop sample and paint the lifted glass edge over it.
    final rim = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: (dark ? .20 : .62) + lift * .34),
        Colors.white.withValues(alpha: dark ? .08 : .24),
        Colors.black.withValues(alpha: (dark ? .10 : .085) + lift * .22),
      ],
      stops: const [0, .52, 1],
    );
    if (lift > 0) {
      canvas.drawPath(
        outline.path(inset: 1.8),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1)
          ..color = Colors.white.withValues(alpha: (dark ? .12 : .48) * lift),
      );
    }
    canvas.drawPath(
      outline.path(inset: 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15 + lift * .65
        ..shader = rim.createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_SelectionRim oldDelegate) =>
      outline != oldDelegate.outline ||
      dark != oldDelegate.dark ||
      lift != oldDelegate.lift;
}

class _GlassShadow extends CustomPainter {
  const _GlassShadow({
    required this.color,
    required this.blur,
    required this.drop,
    required this.outline,
  });

  final Color color;
  final double blur;
  final double drop;
  final TabLensOutline outline;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    final bounds = Offset.zero & size;
    final glass = outline.path();
    final exterior = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(bounds.inflate(2 * blur + drop))
      ..addPath(glass, Offset.zero);
    // Keep the shadow outside the glass lens itself.
    canvas.save();
    canvas.clipPath(exterior);
    canvas.drawPath(
      glass.shift(Offset(0, drop)),
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          ui.Shadow.convertRadiusToSigma(blur),
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassShadow oldDelegate) =>
      color != oldDelegate.color ||
      blur != oldDelegate.blur ||
      drop != oldDelegate.drop ||
      outline != oldDelegate.outline;
}
