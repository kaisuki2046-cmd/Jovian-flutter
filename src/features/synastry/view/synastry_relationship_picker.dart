import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:material_ui/material_ui.dart';

import '../../../ui/glyph_style.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';
import '../model/synastry_relationship.dart';
import 'synastry_circuit.dart';
import 'synastry_connection_paint.dart';
import 'synastry_dial_shape.dart';
import 'synastry_relationship_rim.dart';

class SynastryRelationshipPicker extends StatefulWidget {
  static const maxDiameter = 276.0;

  const SynastryRelationshipPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.onPreview,
    this.active = true,
    this.light = const AlwaysStoppedAnimation(0.0),
    this.onStart,
  });

  final SynastryRelationship? selected;
  final ValueChanged<SynastryRelationship>? onSelected;
  final ValueChanged<SynastryRelationship?>? onPreview;
  final Animation<double> light;
  final bool active;
  final VoidCallback? onStart;

  @override
  State<SynastryRelationshipPicker> createState() =>
      _SynastryRelationshipPickerState();
}

class _SynastryRelationshipPickerState extends State<SynastryRelationshipPicker>
    with SingleTickerProviderStateMixin {
  // Preserve the narrow star rays under this lens, including on small dials.
  static final _compassBlur = ui.ImageFilter.blur(sigmaX: .55, sigmaY: .55);

  static const _icons = {
    SynastryRelationship.family: (
      Icons.people_outline_rounded,
      Icons.people_rounded,
    ),
    SynastryRelationship.friendship: (
      Icons.handshake_outlined,
      Icons.handshake_rounded,
    ),
    SynastryRelationship.romance: (
      Icons.favorite_border_rounded,
      Icons.favorite_rounded,
    ),
    SynastryRelationship.collaboration: (
      Icons.work_outline_rounded,
      Icons.work_rounded,
    ),
  };

  late final _angle = AnimationController.unbounded(
    vsync: this,
    value: _angleFor(widget.selected),
  );

  bool _dragging = false;
  late double _cueOrigin = widget.light.value;
  _InwardDrag? _pull;
  double? _snapTarget;
  SynastryRelationship? _preview;
  SynastryRelationship? _focused;

  @override
  void didUpdateWidget(SynastryRelationshipPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected ||
        oldWidget.onStart == null && widget.onStart != null ||
        !oldWidget.active && widget.active) {
      _cueOrigin = widget.light.value;
    }
    // Hold the completed disc in place while the page fades into the reading.
    if (!_dragging && widget.onStart != null) _pull = null;
    if ((_dragging &&
            (widget.onSelected == null ||
                (_pull != null && widget.onStart == null))) ||
        widget.selected != oldWidget.selected) {
      _pull = null;
      if (_preview != null) {
        _preview = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_dragging) widget.onPreview?.call(null);
        });
      }
      _dragging = false;
      _snapTo(widget.selected);
    }
  }

  @override
  void dispose() {
    _angle.dispose();
    super.dispose();
  }

  void _follow(Offset position, double radius) {
    final radial = position - Offset(radius, radius);
    if (radial.distance < radius * .16) return;
    _angle.value += _shortestTurn(radial.direction - _angle.value);
    final preview = _relationshipAt(_angle.value);
    if (preview != _preview) {
      setState(() => _preview = preview);
      widget.onPreview?.call(preview);
    }
  }

  void _snapTo(SynastryRelationship? relationship) {
    final turn = _shortestTurn(_angleFor(relationship) - _angle.value);
    final target = _angle.value + turn;
    if (relationship == null ||
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context) ||
        turn.abs() < .001) {
      _snapTarget = null;
      _angle.value = target;
    } else if (!_angle.isAnimating ||
        _snapTarget == null ||
        (_snapTarget! - target).abs() >= .001) {
      _snapTarget = target;
      _angle.animateTo(
        target,
        duration: Duration(milliseconds: (95 + turn.abs() * 26).round()),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _confirm(SynastryRelationship relationship) {
    final select = widget.onSelected;
    if (select == null) return;
    _pull = null;
    if (_dragging) setState(() => _dragging = false);
    _snapTo(relationship);
    select(relationship);
    _clearPreview();
  }

  void _cancelDrag() {
    if (!_dragging) return;
    _pull = null;
    setState(() => _dragging = false);
    _snapTo(widget.selected);
    _clearPreview();
  }

  void _clearPreview() {
    if (_preview == null) return;
    setState(() => _preview = null);
    widget.onPreview?.call(null);
  }

  Map<Type, GestureRecognizerFactory> _dragGesture(double radius) => {
    _RingDrag: GestureRecognizerFactoryWithHandlers<_RingDrag>(
      () => _RingDrag(debugOwner: this),
      (recognizer) => recognizer
        ..dragStartBehavior = DragStartBehavior.down
        ..onStart = (details) {
          if (widget.onSelected == null) return;
          _angle.stop();
          _snapTarget = null;
          final selected = widget.selected;
          _pull = selected != null && widget.onStart != null
              ? _InwardDrag.hit(selected, details.localPosition, radius)
              : null;
          setState(() => _dragging = true);
          if (_pull != null) {
            _angle.value = _angleFor(selected);
          } else {
            _follow(details.localPosition, radius);
          }
        }
        ..onUpdate = (details) {
          if (!_dragging) return;
          final pull = _pull;
          if (pull != null) {
            final start = widget.onStart;
            if (start == null) {
              _cancelDrag();
              return;
            }
            if (pull.update(details.localPosition)) {
              // Consume this gesture before the asynchronous route change.
              // Further updates and pointer-up must not submit a second time.
              final finished = pull.progress == 1;
              setState(() => _dragging = !finished);
              if (finished) start();
              return;
            }
            _pull = null;
          }
          _follow(details.localPosition, radius);
        }
        ..onEnd = (_) {
          if (!_dragging) return;
          if (_preview case final relationship?) {
            _confirm(relationship);
          } else {
            _cancelDrag();
          }
        }
        ..onCancel = _cancelDrag,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final relation = _preview ?? widget.selected;
    final (accent, halo) = synastryConnectionColors(theme, relation);
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    final light = widget.active && !reduceMotion && relation != null
        ? widget.light
        : const AlwaysStoppedAnimation(0.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(
          SynastryRelationshipPicker.maxDiameter,
          constraints.biggest.shortestSide,
        );
        final radius = diameter / 2;
        final center = Offset(radius, radius);
        final quarters = <Rect>[
          Rect.fromLTWH(0, 0, diameter, radius),
          Rect.fromLTWH(radius, 0, radius, diameter),
          Rect.fromLTWH(0, radius, diameter, radius),
          Rect.fromLTWH(0, 0, radius, diameter),
        ];
        return Center(
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox.square(
            key: const ValueKey('synastry-relationship-glass'),
            dimension: diameter,
            child: Semantics(
              label: context.uiLabel('选择关系'),
              explicitChildNodes: true,
              child: FocusTraversalGroup(
                policy: OrderedTraversalPolicy(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    IgnorePointer(
                      child: TweenAnimationBuilder<SynastryDialShape>(
                        tween: SynastryDialTween(
                          SynastryDialShape.forRelationship(relation),
                        ),
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 380),
                        curve: Curves.easeInOutCubic,
                        builder: (context, shape, _) {
                          final rim = relation == null
                              ? null
                              : SynastryRimWave(
                                  shape,
                                  accent,
                                  reduceMotion || !widget.active ? null : light,
                                );
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              CustomPaint(
                                foregroundPainter: rim,
                                child: ClipPath(
                                  clipper: SynastryGlassClip(shape, rim),
                                  child: BackdropFilter(
                                    filter: ui.ImageFilter.blur(
                                      sigmaX: 12,
                                      sigmaY: 12,
                                    ),
                                    child: relation == null
                                        ? const SizedBox.expand()
                                        : RepaintBoundary(
                                            child: CustomPaint(
                                              painter: SynastryRadiance(
                                                light,
                                                accent,
                                                halo,
                                                dark,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              RepaintBoundary(
                                child: CustomPaint(
                                  key: const ValueKey(
                                    'synastry-circuit-artwork',
                                  ),
                                  painter: SynastryCircuit(
                                    dark,
                                    shape,
                                    _dragging && _pull == null
                                        ? null
                                        : widget.selected,
                                    relation == null ? null : accent,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    // Keep the drag and tap areas stable throughout the morph.
                    ClipOval(
                      child: RawGestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        gestures: widget.onSelected == null
                            ? const {}
                            : _dragGesture(radius),
                        // A cancelled pan can still deliver onEnd. Drop its
                        // preview before the recognizer can commit it.
                        child: Listener(
                          onPointerCancel: (_) => _cancelDrag(),
                          child: AnimatedBuilder(
                            animation: _angle,
                            builder: (context, _) {
                              final angle = _angle.value;
                              final chosen =
                                  _dragging || widget.selected != null;
                              final preview = chosen
                                  ? _relationshipAt(angle)
                                  : null;
                              final (ink, glow) = synastryConnectionColors(
                                theme,
                                preview,
                              );
                              final progress =
                                  _dragging || widget.onStart == null
                                  ? _pull?.progress ?? 0.0
                                  : 0.0;
                              final offset = Offset.fromDirection(
                                angle,
                                -radius * synastryPullDistance * progress,
                              );
                              final compass = Center(
                                key: const ValueKey('synastry-compass-layer'),
                                child: FocusTraversalOrder(
                                  order: const NumericFocusOrder(4),
                                  child: _compass(
                                    context,
                                    radius,
                                    angle,
                                    dark,
                                    light,
                                    reduceMotion,
                                  ),
                                ),
                              );
                              return Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (progress > 0) compass,
                                  if (chosen)
                                    IgnorePointer(
                                      child: SynastrySelection(
                                        key: const ValueKey(
                                          'synastry-relationship-thumb',
                                        ),
                                        angle: angle,
                                        ink: ink,
                                        glow: glow,
                                        dark: dark,
                                        dragging: _dragging && progress == 0,
                                        progress: progress,
                                      ),
                                    ),
                                  for (final (index, edition)
                                      in SynastryEdition.choices.indexed)
                                    Positioned.fromRect(
                                      key: ValueKey(edition.relationship),
                                      rect: preview == edition.relationship
                                          ? quarters[index].shift(offset)
                                          : quarters[index],
                                      child: FocusTraversalOrder(
                                        order: NumericFocusOrder(
                                          index.toDouble(),
                                        ),
                                        child: ClipPath(
                                          clipper: _Sector(
                                            radius,
                                            center - quarters[index].topLeft,
                                            _quarterAngle(index),
                                          ),
                                          child: _option(
                                            context,
                                            edition.relationship,
                                            radius,
                                            index,
                                            highlighted:
                                                preview == edition.relationship,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (progress == 0) compass,
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Share the dial's drag recognizer: taps on the compass start a reading,
  // while a drag beginning on the needle still changes the selection.
  Widget _compass(
    BuildContext context,
    double radius,
    double angle,
    bool dark,
    Animation<double> light,
    bool reduceMotion,
  ) {
    final diameter = radius * SynastryCompass.diameterRatio;
    final relation = _preview ?? widget.selected;
    final (ink, glow) = synastryConnectionColors(Theme.of(context), relation);
    final border = SynastryCompassBorder(ink, glow, light, relation != null);
    // The dock's frosted surface sits behind the needle. Only the face
    // and its border scale, leaving the tap target and the star unchanged.
    return Stack(
      alignment: Alignment.center,
      children: [
        IgnorePointer(
          child: CustomPaint(
            foregroundPainter: border,
            child: Padding(
              padding: const EdgeInsets.all(SynastryCompassBorder.margin),
              child: SizedBox.square(
                dimension: diameter,
                child: AnimatedBuilder(
                  animation: light,
                  builder: (_, face) =>
                      Transform.scale(scale: border.scale, child: face),
                  child: FrostedGlass(
                    key: const ValueKey('synastry-compass-frost'),
                    blur: relation == null ? null : _compassBlur,
                    tintOpacity: relation == null ? null : (dark ? .16 : .08),
                    borderRadius: const BorderRadius.all(Radius.circular(999)),
                    hasShadow: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: switch ((relation != null, dark)) {
                            (true, false) => const [
                              Color(0x35ffffff),
                              Color(0x15e8edf0),
                            ],
                            (true, true) => const [
                              Color(0x253d4347),
                              Color(0x12272c31),
                            ],
                            (false, false) => const [
                              Color(0xb3ffffff),
                              Color(0x76e8edf0),
                            ],
                            (false, true) => const [
                              Color(0x883d4347),
                              Color(0x63272c31),
                            ],
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox.square(
          // Include the fingertip and palm without reaching any option.
          dimension: math.max(48.0, diameter * 1.36),
          child: ClipOval(
            child: Tooltip(
              message: context.uiLabel('开始合盘'),
              child: TextButton(
                key: const ValueKey('synastry-compass-start'),
                onPressed: widget.onStart,
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                  foregroundColor: synastryIris(dark),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ).copyWith(backgroundBuilder: useParentGlass),
                child: CustomPaint(
                  painter: SynastryCompass(dark),
                  child: Transform.rotate(
                    key: const ValueKey('synastry-relationship-needle'),
                    angle: angle + math.pi / 2,
                    child: CustomPaint(
                      size: Size.square(diameter),
                      painter: SynastryCompassNeedle(
                        dark,
                        ink,
                        glow,
                        light,
                        relation != null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.active &&
            widget.onStart != null &&
            relation != null &&
            !_dragging)
          IgnorePointer(
            child: CustomPaint(
              key: const ValueKey('synastry-compass-tap-cue'),
              size: Size.square(diameter + 2 * SynastryCompassBorder.margin),
              painter: SynastryTapCue(
                Color.lerp(ink, const Color(0xff342538), dark ? .62 : .18)!,
                light,
                _cueOrigin,
                reduceMotion,
              ),
            ),
          ),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    SynastryRelationship relationship,
    double radius,
    int quarter, {
    required bool highlighted,
  }) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final iris = synastryIris(dark);
    final ink = highlighted
        ? synastryConnectionColors(theme, relationship).$1
        : iris;
    final foreground = highlighted
        ? Color.lerp(ink, dark ? Colors.white : Colors.black, .24)!
        : dark
        ? const Color(0xffebedef)
        : const Color(0xff343b40);
    final (outline, filled) = _icons[relationship]!;
    final label = context.uiLabel(relationship.label);
    final longLabel = label.length > 4;
    final compact = radius < 101;
    final focus =
        _focused == relationship &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Semantics(
      selected: widget.selected == relationship,
      inMutuallyExclusiveGroup: true,
      sortKey: OrdinalSortKey(quarter.toDouble()),
      child: TextButton(
        key: ValueKey(('synastry-relationship-option', relationship)),
        onPressed: widget.onSelected == null
            ? null
            : () => _confirm(relationship),
        onFocusChange: (focused) {
          if (!mounted || (!focused && _focused != relationship)) return;
          setState(() => _focused = focused ? relationship : null);
        },
        style: TextButton.styleFrom(
          foregroundColor: foreground,
          overlayColor: Colors.transparent,
          minimumSize: Size.zero,
          padding: EdgeInsets.zero,
          shape: const RoundedRectangleBorder(),
          animationDuration: Duration.zero,
          splashFactory: NoSplash.splashFactory,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ).copyWith(backgroundBuilder: useParentGlass),
        child: Transform.translate(
          offset: Offset.fromDirection(
            _quarterAngle(quarter),
            radius * (synastryOrbit - .5),
          ),
          child: Container(
            width: radius * .55,
            height: radius * .55,
            decoration: focus
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ink, width: 2),
                  )
                : null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 2,
              children: [
                JovianIcon(
                  highlighted ? filled : outline,
                  selected: highlighted,
                  color: ink,
                  outlineColor: JovianPastels.outline(
                    theme.brightness,
                    switch (relationship) {
                      SynastryRelationship.family => JovianPastels.lilac,
                      SynastryRelationship.friendship => JovianPastels.teal,
                      SynastryRelationship.romance => JovianPastels.blush,
                      SynastryRelationship.collaboration => JovianPastels.blue,
                    },
                  ),
                  size:
                      (radius * .205).clamp(15.0, 25.0) *
                      (highlighted ? 1.06 : 1),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        height: 1.24,
                        letterSpacing: 0,
                        color: foreground,
                        fontSize: longLabel || radius < 86
                            ? 12
                            : compact
                            ? 14
                            : 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Only a drag that starts on the already selected disc can launch a reading.
/// Once a gesture turns the dial, it cannot become a launch on a later move.
class _InwardDrag {
  _InwardDrag(this.origin, this.outward, this.radius, this.threshold);

  final Offset origin;
  final Offset outward;
  final double radius;
  final double threshold;
  bool _locked = false;
  double progress = 0;

  static _InwardDrag? hit(
    SynastryRelationship selected,
    Offset start,
    double radius,
  ) {
    final outward = Offset.fromDirection(_angleFor(selected));
    final radial = start - Offset(radius, radius);
    final disc = outward * (radius * synastryOrbit);
    if ((radial - disc).distance > radius * synastrySatellite + 3) return null;

    // A press on the inner edge should still trigger before the finger
    // passes the compass center.
    final distance = radial.dx * outward.dx + radial.dy * outward.dy;
    return _InwardDrag(
      start,
      outward,
      radius,
      math.min(radius * synastryPullDistance, distance * .8),
    );
  }

  /// Returns false when the existing rotation gesture should take over.
  bool update(Offset position) {
    final delta = origin - position;
    final inward = delta.dx * outward.dx + delta.dy * outward.dy;
    final sideways = (delta.dx * outward.dy - delta.dy * outward.dx).abs();
    if (!_locked) {
      if (delta.distance < 5) return true;
      if (inward <= sideways * 1.2) return false;
      _locked = true;
    }
    progress = sideways > radius * .25
        ? 0.0
        : (inward / threshold).clamp(0.0, 1.0);
    return true;
  }
}

class _RingDrag extends PanGestureRecognizer {
  _RingDrag({super.debugOwner});

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) {
    // Handle drags from the full disc before the enclosing PageView can
    // take them. A tap still goes to the option's button.
    final slop = pointerDeviceKind == PointerDeviceKind.mouse
        ? .75
        : math.min(4.0, (deviceTouchSlop ?? kTouchSlop) * .5);
    return globalDistanceMoved.abs() > slop;
  }
}

const _quarterSweep = math.pi / 2;

double _quarterAngle(int index) => (index - 1) * _quarterSweep;

double _angleFor(SynastryRelationship? relationship) =>
    relationship == null ? -math.pi / 4 : _quarterAngle(relationship.index);

double _shortestTurn(double delta) =>
    (delta + math.pi) % (2 * math.pi) - math.pi;

double _wheelPosition(double angle) =>
    (angle / _quarterSweep + 1) % SynastryRelationship.values.length;

SynastryRelationship _relationshipAt(double angle) =>
    SynastryRelationship.values[_wheelPosition(angle).round() %
        SynastryRelationship.values.length];

class _Sector extends CustomClipper<Path> {
  const _Sector(this.radius, this.center, this.angle);
  final double radius;
  final Offset center;
  final double angle;

  @override
  Path getClip(Size size) {
    final outer = Rect.fromCircle(center: center, radius: radius);
    final inner = Rect.fromCircle(center: center, radius: radius * .25);
    final start = angle - _quarterSweep / 2;
    return Path()
      ..arcTo(outer, start, _quarterSweep, true)
      ..arcTo(inner, start + _quarterSweep, -_quarterSweep, false)
      ..close();
  }

  @override
  bool shouldReclip(_Sector old) =>
      radius != old.radius || center != old.center || angle != old.angle;
}

class SynastryRelationshipLabel extends StatelessWidget {
  const SynastryRelationshipLabel({super.key, this.selected});

  final SynastryRelationship? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final iris = synastryIris(dark);
    final label = context.uiLabel('选择你想测试的关系');
    Widget rule(bool right) => SizedBox(
      width: label.length > 10 ? 0 : 24,
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: right ? Alignment.centerLeft : Alignment.centerRight,
            end: right ? Alignment.centerRight : Alignment.centerLeft,
            colors: [iris.withValues(alpha: .44), iris.withValues(alpha: 0)],
          ),
        ),
      ),
    );
    final gem = Transform.rotate(
      angle: math.pi / 4,
      child: SizedBox.square(dimension: 4, child: ColoredBox(color: iris)),
    );
    // Reserve the same space so choosing a relationship never moves the dial.
    return Visibility(
      visible: selected == null,
      maintainSize: true,
      maintainState: true,
      maintainAnimation: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            rule(false),
            gem,
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    letterSpacing: label.length <= 4 ? 2 : 0,
                    color: dark
                        ? const Color(0xffd6dade)
                        : const Color(0xff555f66),
                  ),
                ),
              ),
            ),
            gem,
            rule(true),
          ],
        ),
      ),
    );
  }
}
