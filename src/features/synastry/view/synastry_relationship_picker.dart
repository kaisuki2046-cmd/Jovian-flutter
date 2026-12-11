import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/tab_dock.dart' show tabDockSnapDuration;
import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';
import 'synastry_relationship_rim.dart';

class SynastryRelationshipPicker extends StatefulWidget {
  const SynastryRelationshipPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.onPreview,
  });

  final SynastryRelationship? selected;
  final ValueChanged<SynastryRelationship>? onSelected;
  final ValueChanged<SynastryRelationship?>? onPreview;

  @override
  State<SynastryRelationshipPicker> createState() =>
      _SynastryRelationshipPickerState();
}

class _SynastryRelationshipPickerState extends State<SynastryRelationshipPicker>
    with SingleTickerProviderStateMixin {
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
  double? _snapTarget;
  SynastryRelationship? _preview;
  SynastryRelationship? _focused;

  @override
  void didUpdateWidget(SynastryRelationshipPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((_dragging && widget.onSelected == null) ||
        widget.selected != oldWidget.selected) {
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
        turn.abs() < .001) {
      _snapTarget = null;
      _angle.value = target;
    } else if (!_angle.isAnimating ||
        _snapTarget == null ||
        (_snapTarget! - target).abs() >= .001) {
      _snapTarget = target;
      _angle.animateTo(
        target,
        duration: tabDockSnapDuration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _confirm(SynastryRelationship relationship) {
    final select = widget.onSelected;
    if (select == null) return;
    if (_dragging) setState(() => _dragging = false);
    _snapTo(relationship);
    select(relationship);
    _clearPreview();
  }

  void _cancelDrag() {
    if (!_dragging) return;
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
          setState(() => _dragging = true);
          _follow(details.localPosition, radius);
        }
        ..onUpdate = (details) {
          if (_dragging) _follow(details.localPosition, radius);
        }
        ..onEnd = (_) {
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
    final contour = _preview ?? widget.selected;
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(172.0, constraints.biggest.shortestSide);
        final radius = diameter / 2;
        final center = Offset(radius, radius);
        final quarters = <Rect>[
          Rect.fromLTWH(0, 0, diameter, radius),
          Rect.fromLTWH(radius, 0, radius, diameter),
          Rect.fromLTWH(0, radius, diameter, radius),
          Rect.fromLTWH(0, 0, radius, diameter),
        ];
        return SizedBox.square(
          key: const ValueKey('synastry-relationship-glass'),
          dimension: diameter,
          child: Semantics(
            label: context.uiLabel('选择关系'),
            explicitChildNodes: true,
            child: FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: ClipPath(
                clipper: _RingSurfaceClip(contour),
                child: RawGestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  gestures: _dragGesture(radius),
                  child: AnimatedBuilder(
                    animation: _angle,
                    child: Positioned.fill(
                      child: IgnorePointer(
                        child: ClipPath(
                          key: const ValueKey('synastry-relationship-contour'),
                          clipper: _RingClip(
                            radius,
                            center,
                            relationship: contour,
                          ),
                          child: BackdropFilter(
                            key: const ValueKey('synastry-relationship-track'),
                            filter: frostedGlassBlur,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: frostedGlassDecoration(
                                  dark: dark,
                                  borderRadius: BorderRadius.zero,
                                ).color,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    builder: (context, backdrop) {
                      final angle = _angle.value;
                      final chosen = _dragging || widget.selected != null;
                      final preview = chosen ? _relationshipAt(angle) : null;
                      final motion = MediaQuery.disableAnimationsOf(context)
                          ? 0.0
                          : _dragging
                          ? 1.0
                          : (((_snapTarget ?? angle) - angle).abs() /
                                    (_quarterSweep / 2))
                                .clamp(0.0, 1.0);
                      return Listener(
                        // An accepted pan also ends when the system cancels a touch.
                        onPointerCancel: (_) => _cancelDrag(),
                        child: Stack(
                          children: [
                            backdrop!,
                            Positioned.fill(
                              child: IgnorePointer(
                                child: ClipPath(
                                  clipper: _RingClip(
                                    radius,
                                    center,
                                    relationship: contour,
                                  ),
                                  child: _GlassThumb(
                                    key: const ValueKey(
                                      'synastry-relationship-thumb',
                                    ),
                                    dark: dark,
                                    angle: angle,
                                    lifted: _dragging,
                                    hasSelection: chosen,
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: IgnorePointer(
                                child: Transform.rotate(
                                  key: const ValueKey(
                                    'synastry-relationship-needle',
                                  ),
                                  angle: angle + math.pi / 2,
                                  child: CustomPaint(
                                    size: Size.square(radius * .42),
                                    painter: _RelationshipNeedle(
                                      synastryConnectionColors(
                                        theme,
                                        preview,
                                      ).$1,
                                      active: chosen,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            for (final (index, edition)
                                in SynastryEdition.choices.indexed)
                              Positioned.fromRect(
                                key: ValueKey(edition.relationship),
                                rect: quarters[index],
                                child: FocusTraversalOrder(
                                  order: NumericFocusOrder(index.toDouble()),
                                  child: ClipPath(
                                    clipper: _RingClip(
                                      radius,
                                      center - quarters[index].topLeft,
                                      angle: _quarterAngle(index),
                                    ),
                                    child: _option(
                                      context,
                                      edition.relationship,
                                      radius,
                                      index,
                                      distance: _shortestTurn(
                                        angle - _quarterAngle(index),
                                      ),
                                      motion: motion,
                                      heartContour:
                                          contour ==
                                          SynastryRelationship.romance,
                                      highlighted:
                                          preview == edition.relationship &&
                                          _shortestTurn(
                                                angle - _quarterAngle(index),
                                              ).abs() <
                                              .70,
                                    ),
                                  ),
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
          ),
        );
      },
    );
  }

  Widget _option(
    BuildContext context,
    SynastryRelationship relationship,
    double radius,
    int quarter, {
    required double distance,
    required double motion,
    required bool heartContour,
    required bool highlighted,
  }) {
    final theme = Theme.of(context);
    final foreground = highlighted
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;
    final (outline, filled) = _icons[relationship]!;
    final angle = _quarterAngle(quarter);
    final inset = heartContour
        ? switch (relationship) {
            SynastryRelationship.family => .125,
            SynastryRelationship.romance => .08,
            _ => .055,
          }
        : 0.0;
    final proximity = (1 - distance.abs() / _quarterSweep).clamp(0.0, 1.0);
    final influence = motion * proximity * proximity;
    final iconOffset =
        Offset.fromDirection(angle, radius * .046 * influence) +
        Offset.fromDirection(
          angle + _quarterSweep,
          radius * .21 * influence * distance,
        );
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
        ),
        child: Transform.translate(
          offset: Offset.fromDirection(
            _quarterAngle(quarter),
            radius * (_holeRatio / 2 - inset),
          ),
          child: CustomPaint(
            foregroundPainter:
                _focused == relationship &&
                    FocusManager.instance.highlightMode ==
                        FocusHighlightMode.traditional
                ? _OptionFocusRing(foreground)
                : null,
            child: SizedBox(
              width: radius * (quarter.isEven ? .92 : .52),
              height: radius * .5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  Transform.translate(
                    offset: iconOffset,
                    child: Transform.scale(
                      scale: 1 + .21 * influence,
                      child: Icon(
                        highlighted ? filled : outline,
                        color: highlighted
                            ? synastryConnectionColors(theme, relationship).$1
                            : foreground,
                        size: math.min(17.0, radius * .22),
                      ),
                    ),
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: UiText(
                        relationship.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: highlighted
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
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

class _OptionFocusRing extends CustomPainter {
  const _OptionFocusRing(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      size.shortestSide * .54,
      synastryConnectionStroke(color.withValues(alpha: .78), 1.1),
    );
  }

  @override
  bool shouldRepaint(_OptionFocusRing old) => color != old.color;
}

class _RelationshipNeedle extends CustomPainter {
  const _RelationshipNeedle(this.ink, {required this.active});

  final Color ink;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final unit = size.shortestSide;
    final point = center - Offset(0, unit * .35);
    final heel = center + Offset(0, unit * .17);
    final left = center.translate(-unit * .12, unit * .05);
    final right = center.translate(unit * .12, unit * .05);
    final color = ink.withValues(alpha: active ? .71 : .48);
    final needle = Path()
      ..moveTo(point.dx, point.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(heel.dx, heel.dy)
      ..lineTo(left.dx, left.dy)
      ..close();
    canvas.drawPath(
      Path()
        ..moveTo(point.dx, point.dy)
        ..lineTo(heel.dx, heel.dy)
        ..lineTo(left.dx, left.dy)
        ..close(),
      Paint()..color = color.withValues(alpha: active ? .45 : .26),
    );
    canvas.drawPath(needle, synastryConnectionStroke(color, 1.45));
    canvas.drawCircle(
      center + Offset(0, unit * .31),
      unit * .027,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_RelationshipNeedle old) =>
      ink != old.ink || active != old.active;
}

const _holeRatio = .40;
const _quarterSweep = math.pi / 2;

double _quarterAngle(int index) => (index - 1) * _quarterSweep;

double _angleFor(SynastryRelationship? relationship) =>
    _quarterAngle(relationship?.index ?? 0);

double _shortestTurn(double delta) =>
    (delta + math.pi) % (2 * math.pi) - math.pi;

double _wheelPosition(double angle) =>
    (angle / _quarterSweep + 1) % SynastryRelationship.values.length;

SynastryRelationship _relationshipAt(double angle) =>
    SynastryRelationship.values[_wheelPosition(angle).round() %
        SynastryRelationship.values.length];

class _GlassThumb extends StatelessWidget {
  const _GlassThumb({
    super.key,
    required this.dark,
    required this.angle,
    required this.lifted,
    required this.hasSelection,
  });

  final bool dark;
  final double angle;
  final bool lifted, hasSelection;

  static final _blur = ImageFilter.blur(sigmaX: 2.4, sigmaY: 2.4);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: lifted ? 1 : 0),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 130),
    curve: Curves.easeOutCubic,
    builder: (context, lift, _) {
      final lens = _ArcLens(angle, lift);
      final gray = dark ? const Color(0xffd7d8dd) : const Color(0xff62656a);
      final opacity = hasSelection ? (dark ? .17 : .105) : .065;
      final tint = hasSelection
          ? synastryConnectionColors(
              Theme.of(context),
              _relationshipAt(angle),
            ).$2
          : null;
      return CustomPaint(
        foregroundPainter: _GlassEdge(lens, dark),
        child: ClipPath(
          key: const ValueKey('synastry-relationship-thumb-clip'),
          clipper: lens,
          child: BackdropFilter(
            filter: _blur,
            child: ColoredBox(
              key: const ValueKey('synastry-relationship-thumb-face'),
              color: (tint ?? gray).withValues(
                alpha: (tint == null ? opacity : .30) * (1 - lift),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _ArcLens extends CustomClipper<Path> {
  const _ArcLens(this.angle, this.lift);

  final double angle, lift;

  @override
  Path getClip(Size size) {
    final r = size.shortestSide / 2;
    final center = size.center(Offset.zero);
    final outer = r * (.964 + .012 * lift);
    final inner = r * (.458 - .027 * lift);
    final half = .61 + .13 * lift;
    const corner = .15;
    final round = r * .105;
    final start = angle - half;
    final end = angle + half;
    final outside = Rect.fromCircle(center: center, radius: outer);
    final inside = Rect.fromCircle(center: center, radius: inner);
    Offset at(double a, double distance) =>
        center + Offset.fromDirection(a, distance);
    void cornerTo(Path path, Offset via, Offset to) =>
        path.quadraticBezierTo(via.dx, via.dy, to.dx, to.dy);
    final path = Path()
      ..arcTo(outside, start + corner, 2 * (half - corner), true);
    cornerTo(path, at(end, outer), at(end, outer - round));
    final farInner = at(end, inner + round);
    path.lineTo(farInner.dx, farInner.dy);
    cornerTo(path, at(end, inner), at(end - corner, inner));
    path.arcTo(inside, end - corner, -2 * (half - corner), false);
    cornerTo(path, at(start, inner), at(start, inner + round));
    final farOuter = at(start, outer - round);
    path.lineTo(farOuter.dx, farOuter.dy);
    cornerTo(path, at(start, outer), at(start + corner, outer));
    return path..close();
  }

  @override
  bool shouldReclip(_ArcLens old) => angle != old.angle || lift != old.lift;
}

class _GlassEdge extends CustomPainter {
  const _GlassEdge(this.lens, this.dark);

  final _ArcLens lens;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final path = lens.getClip(size);
    final lift = lens.lift;
    final bounds = path.getBounds();
    final bevel = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: (dark ? .19 : .58) + lift * .27),
        Colors.white.withValues(alpha: dark ? .08 : .24),
        Colors.black.withValues(alpha: (dark ? .25 : .12) + lift * .10),
      ],
      stops: const [0, .53, 1],
    );
    if (lift > 0) {
      canvas.drawPath(
        path,
        synastryConnectionStroke(
          Colors.white.withValues(alpha: .58 * lift),
          3.5,
        )..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.3),
      );
    }
    canvas.drawPath(
      path,
      synastryConnectionStroke(Colors.white, 1 + .65 * lift)
        ..shader = bevel.createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_GlassEdge old) =>
      dark != old.dark || lens.shouldReclip(old.lens);
}

class _RingSurfaceClip extends CustomClipper<Path> {
  const _RingSurfaceClip(this.relationship);

  final SynastryRelationship? relationship;

  @override
  Path getClip(Size size) {
    final bounds = Offset.zero & size;
    final disc = Path()..addOval(bounds);
    if (relationship == null) return disc;
    // Keep the circular drag area even when an outline has a narrow point.
    return Path.combine(
      PathOperation.union,
      disc,
      SynastryRelationshipRim(bounds, relationship).outline(),
    );
  }

  @override
  bool shouldReclip(_RingSurfaceClip old) => relationship != old.relationship;
}

class _RingClip extends CustomClipper<Path> {
  const _RingClip(this.radius, this.center, {this.angle, this.relationship});

  final double radius;
  final Offset center;
  final double? angle;
  final SynastryRelationship? relationship;

  @override
  Path getClip(Size size) {
    final outer = Rect.fromCircle(center: center, radius: radius);
    final inner = Rect.fromCircle(center: center, radius: radius * _holeRatio);
    final arc = angle;
    if (arc == null) {
      return Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(
          SynastryRelationshipRim(outer, relationship).outline(),
          Offset.zero,
        )
        ..addOval(inner);
    }
    final start = arc - _quarterSweep / 2;
    return Path()
      ..arcTo(outer, start, _quarterSweep, true)
      ..arcTo(inner, start + _quarterSweep, -_quarterSweep, false)
      ..close();
  }

  @override
  bool shouldReclip(_RingClip oldClipper) =>
      radius != oldClipper.radius ||
      center != oldClipper.center ||
      angle != oldClipper.angle ||
      relationship != oldClipper.relationship;
}
