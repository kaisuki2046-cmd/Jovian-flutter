import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import 'reading_glass.dart';
import 'tab_dock_appearance.dart';
import 'tab_glyph.dart';
import 'tab_lens.dart';
import 'tab_lens_glass.dart';
import 'theme.dart' show jovianPageWidth;

const tabDockMargin = 14.0;
const tabDockSnapDuration = Duration(milliseconds: 235);
const _iconBounceDuration = Duration(milliseconds: 270);
const _bodySwipeIconBounceDuration = Duration(milliseconds: 75);
const _trayPadding = 5.0;
const _verticalMargin = 12.0;
const _bottomMargin = 4.0;
const _rowHeight = 56.0;
const _inlineRowHeight = 48.0;
const _trayHeight = _rowHeight + 2 * _trayPadding;
const _minSlotWidth = 48.0;
const _lensAspectRatio = 1.36;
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

/// Allows a dock to hold its page view between pages during a drag.
class DockPagePhysics extends PageScrollPhysics {
  const DockPagePhysics(this.isPreviewing, {super.parent});

  final bool Function() isPreviewing;

  @override
  DockPagePhysics applyTo(ScrollPhysics? ancestor) =>
      DockPagePhysics(isPreviewing, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // The dock supplies fractional positions until the finger is released.
    if (isPreviewing()) return null;
    return super.createBallisticSimulation(position, velocity);
  }
}

class JovianTabDock extends StatefulWidget {
  const JovianTabDock({
    super.key,
    required this.selected,
    required this.destinations,
    required this.select,
    this.selectionFromBodySwipe = false,
    this.previewPage,
    this.bodyPage,
    this.softBackdrop = false,
    this.lightFrost = false,
    this.trayColor,
    this.lensColor,
    this.inline = false,
    this.lensKey = const ValueKey('tab-glass-lens'),
  });

  static const trayHeight = _trayHeight;
  // Inline sections share the dock, but the parent owns their padding and
  // screen insets. They must not expose a second app NavigationBar.
  final bool inline;
  final Key lensKey;
  final int selected;
  final List<NavigationDestination> destinations;
  final ValueChanged<int> select;
  final bool selectionFromBodySwipe;
  final ValueChanged<double?>? previewPage;
  final ValueListenable<double?>? bodyPage;
  final bool softBackdrop;
  final bool lightFrost;

  /// Optional backing beneath the glass tint, preserving the supplied opacity.
  final Color? trayColor;

  /// Optional local tint for the moving selection, independent of the tray.
  final Color? lensColor;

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
        if (widget.inline && delta.dy.abs() > _dragSlop) {
          _interruptDrag();
          return;
        }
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

  Widget _inlineTabs(BuildContext context) {
    final style = NavigationBarTheme.of(context).labelTextStyle;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in widget.destinations.indexed)
          Expanded(
            child: Semantics(
              selected: i == widget.selected,
              button: true,
              child: InkWell(
                onTap: item.enabled ? () => _select(i) : null,
                overlayColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.focused)
                      ? Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: .18)
                      : Colors.transparent,
                ),
                borderRadius: _capsule,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [
                    SizedBox.square(key: _anchors[i], dimension: 24),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style?.resolve({
                        if (i == widget.selected) WidgetState.selected,
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _trayFrame(BuildContext context, {required Widget child}) {
    if (widget.inline) {
      // Claim horizontal drags before the enclosing page's swipe-back gesture.
      // The listener still supplies the same continuous lens position as the dock.
      return GestureDetector(
        excludeFromSemantics: true,
        onHorizontalDragStart: (_) {},
        child: child,
      );
    }
    final safePadding = MediaQuery.paddingOf(context);
    final frameWidth =
        MediaQuery.sizeOf(context).width - safePadding.horizontal;
    final margin =
        ((frameWidth -
                    2 * _trayPadding -
                    widget.destinations.length * _minSlotWidth) /
                2)
            .clamp(4.0, tabDockMargin);
    return SafeArea(
      top: false,
      bottom: false,
      minimum: EdgeInsets.fromLTRB(
        margin,
        _verticalMargin,
        margin,
        math.max(_bottomMargin, tabDockBottomInsetOf(context)),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final appearance =
        TabDockAppearanceScope.maybeOf(context)?.value ??
        const TabDockAppearance();
    final tint = widget.lensColor ?? appearance.fillFor(brightness);
    final reduced = _reducedMotion;
    final length = widget.destinations.length;
    final rowHeight = widget.inline ? _inlineRowHeight : _rowHeight;
    final trayHeight = widget.inline ? rowHeight + 8 : _trayHeight;
    final dock = _trayFrame(
      context,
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
            height: trayHeight,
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
                          vertical: (trayHeight - rowHeight) / 2,
                        ),
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: _maxLabelScale(context, slotWidth),
                          child: widget.inline
                              ? _inlineTabs(context)
                              : NavigationBar(
                                  height: rowHeight,
                                  backgroundColor: Colors.transparent,
                                  surfaceTintColor: Colors.transparent,
                                  indicatorColor: Colors.transparent,
                                  overlayColor: WidgetStateProperty.resolveWith(
                                    (states) =>
                                        states.contains(WidgetState.focused)
                                        ? Theme.of(context).colorScheme.primary
                                              .withValues(alpha: .18)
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
                      final page = widget.bodyPage?.value;
                      final bodyPage = widget.inline && page == widget.selected
                          ? null
                          : page;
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
                          final inTransit =
                              pose.press > 0 ||
                              (pose.x - slotCenter(widget.selected)).abs() >
                                  .01;
                          final lens = Positioned.fromRect(
                            key: widget.lensKey,
                            rect: outline.bounds,
                            child: TabLensGlass(
                              paintKey: const ValueKey('tab-glass-rim'),
                              clipper: _SelectionClip(outline),
                              tint: tint,
                              dark: dark,
                              lift: pose.press,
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
                                  lightFrost: widget.lightFrost,
                                  color: widget.trayColor,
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
                                        outline: inTransit ? outline : null,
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
      // While crossing tabs the lens alone owns colour. This also erases
      // the previous selection progressively as the trailing edge leaves.
      final current = i == selected;
      final showFill = current && lens == null;
      final selectedGlyph = item.selectedIcon;
      final normal =
          (showFill && selectedGlyph is TabGlyph ? selectedGlyph : icon)
              .artwork(brightness, filled: showFill);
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
      if (!covered) {
        _drawGlyph(canvas, normal, iconCenter, scale: scale);
        continue;
      }

      // Transform both halves together. A separate magnified strip at the
      // edge of the lens would break the outline where it meets the colour.
      final offset = iconCenter.translate(pull, 0);
      canvas.save();
      canvas.clipPath(exterior!);
      _drawGlyph(canvas, normal, offset, scale: scale, widthScale: widthScale);
      canvas.restore();

      canvas.save();
      canvas.clipPath(glass!);
      _drawGlyph(
        canvas,
        icon.artwork(brightness, filled: true),
        offset,
        scale: scale,
        widthScale: widthScale,
      );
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
  static final _lightBlur = ui.ImageFilter.blur(sigmaX: 1.8, sigmaY: 1.8);

  const _Tray({
    required this.dark,
    required this.softBackdrop,
    required this.lightFrost,
    required this.color,
    required this.selection,
  });

  final bool dark;
  final bool softBackdrop;
  final bool lightFrost;
  final Color? color;
  final Widget selection;

  @override
  Widget build(BuildContext context) {
    final glass = DecoratedBox(
      key: const ValueKey('tab-dock-glass-surface'),
      decoration: frostedGlassDecoration(
        dark: dark,
        borderRadius: _capsule,
        softBackdrop: softBackdrop,
        tintOpacity: lightFrost ? (dark ? .30 : .08) : null,
      ),
      child: Stack(fit: StackFit.expand, children: [selection]),
    );
    final fill = color;
    return ClipRRect(
      borderRadius: _capsule,
      child: fill == null
          ? BackdropFilter(
              filter: lightFrost ? _lightBlur : frostedGlassBlur,
              child: glass,
            )
          : ColoredBox(
              key: const ValueKey('tab-dock-solid-surface'),
              color: fill,
              child: glass,
            ),
    );
  }
}

class _SelectionClip extends TabLensClipper {
  const _SelectionClip(this.outline);

  final TabLensOutline outline;

  @override
  Path getClip(Size size, {double inset = 0}) => outline.path(inset: inset);

  @override
  bool shouldReclip(_SelectionClip oldClipper) => outline != oldClipper.outline;
}
