import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/rendering.dart' show RenderBox;
import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;
import 'synastry_relationship_rim.dart';

class SynastryCircuit extends StatefulWidget {
  const SynastryCircuit({
    super.key,
    required this.avatarDiameter,
    required this.relationship,
    required this.active,
    required this.builder,
  });

  final double avatarDiameter;
  final SynastryRelationship? relationship;
  final bool active;
  final Widget Function(Key avatars, Key wheel, Key fingerprint) builder;

  @override
  State<SynastryCircuit> createState() => _SynastryCircuitState();
}

class _SynastryCircuitState extends State<SynastryCircuit>
    with TickerProviderStateMixin {
  final _stage = GlobalKey();
  final _avatars = GlobalKey();
  final _wheel = GlobalKey();
  final _fingerprint = GlobalKey();
  late final _trace = AnimationController(vsync: this);
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  bool get _moving =>
      widget.active &&
      !synastryReduceMotion(context) &&
      TickerMode.valuesOf(context).enabled &&
      ModalRoute.isCurrentOf(context) != false;

  void _syncMotion({bool restart = false}) {
    final moving = _moving;
    if (!moving) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat();
    }
    if (!moving || widget.relationship == null) {
      _trace.stop();
    } else if (restart || !_trace.isAnimating) {
      if (restart) _trace.value = 0;
      _trace.repeat(period: const Duration(milliseconds: 3800));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(SynastryCircuit oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion(
      restart:
          (oldWidget.relationship == null) != (widget.relationship == null),
    );
  }

  @override
  void dispose() {
    _trace.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (ink, glow) = synastryConnectionColors(theme, widget.relationship);
    return Stack(
      key: _stage,
      fit: StackFit.passthrough,
      alignment: Alignment.topCenter,
      children: [
        widget.builder(_avatars, _wheel, _fingerprint),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                key: const ValueKey('synastry-circuit-artwork'),
                painter: _CircuitPainter(
                  stage: _stage,
                  avatars: _avatars,
                  wheel: _wheel,
                  fingerprint: _fingerprint,
                  avatarDiameter: widget.avatarDiameter,
                  ink: ink,
                  glow: glow,
                  relationship: widget.relationship,
                  phase: _moving && widget.relationship != null ? _trace : null,
                  breathPhase: _moving ? _breath : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CircuitPainter extends CustomPainter {
  _CircuitPainter({
    required this.stage,
    required this.avatars,
    required this.wheel,
    required this.fingerprint,
    required this.avatarDiameter,
    required this.ink,
    required this.glow,
    required this.relationship,
    required this.phase,
    required this.breathPhase,
  }) : super(repaint: Listenable.merge([phase, breathPhase]));

  final GlobalKey stage, avatars, wheel, fingerprint;
  final double avatarDiameter;
  final Color ink, glow;
  final SynastryRelationship? relationship;
  bool get powered => relationship != null;
  final Animation<double>? phase;
  final Animation<double>? breathPhase;
  (Rect, Rect, Rect)? _anchors;
  List<(Path, PathMetric)>? _paths;

  Rect? _bounds(GlobalKey key, RenderBox root) {
    final box = key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: root) & box.size;
  }

  List<(Path, PathMetric)> _geometry(Rect pair, Rect ring, Rect sensor) {
    final r = avatarDiameter / 2;
    final center = ring.center.dx;
    final rim = SynastryRelationshipRim(ring, relationship);
    final topJunction = ring.topCenter;
    final lowerJunction = rim.bottom;
    final chip = Offset(center, sensor.center.dy);
    final routes = <Path>[];

    for (final side in [-1.0, 1.0]) {
      final origin = Offset(
        side < 0 ? pair.left + r : pair.right - r,
        pair.top + 7 + r,
      );
      final loop = Rect.fromCircle(center: origin, radius: r);
      const exitTilt = .42;
      final exit = side < 0 ? math.pi + exitTilt : -exitTilt;
      final endpoint = origin + Offset.fromDirection(exit, r);
      final tangent =
          endpoint + Offset.fromDirection(exit + side * math.pi / 2, r * .96);
      final shoulder = Offset(
        origin.dx + side * r * .86,
        pair.bottom - r * .28,
      );
      final shoulderTangent = Offset(-side * .31, .30) * r;
      final approach = Offset(
        center + side * r * .74,
        topJunction.dy - (topJunction.dy - shoulder.dy) * .18,
      );
      final route = Path()
        ..arcTo(loop, exit, side * math.pi, true)
        ..arcTo(loop, exit + side * math.pi, side * math.pi, false)
        ..cubicTo(
          tangent.dx,
          tangent.dy,
          shoulder.dx - shoulderTangent.dx,
          shoulder.dy - shoulderTangent.dy,
          shoulder.dx,
          shoulder.dy,
        )
        ..cubicTo(
          shoulder.dx + shoulderTangent.dx,
          shoulder.dy + shoulderTangent.dy,
          approach.dx,
          approach.dy,
          topJunction.dx,
          topJunction.dy,
        )
        ..extendWithPath(rim.half(side), Offset.zero);
      routes.add(route);
    }

    // Split the short top ridge at the contact so the light spreads both ways.
    final ridges = <Path>[];
    Path ridge(double x, double y) {
      final path = Path()..moveTo(x, y);
      ridges.add(path);
      return path;
    }

    ridge(50, 8)..cubicTo(41, 8, 32, 10, 24, 14);
    ridge(50, 8)..cubicTo(59, 8, 68, 10, 76, 14);
    ridge(12, 37)
      ..cubicTo(23, 24, 37, 19, 50, 19)
      ..cubicTo(63, 19, 77, 24, 88, 37);
    ridge(18, 78)
      ..cubicTo(13, 67, 14, 52, 20, 44)
      ..cubicTo(27, 34, 38, 29, 50, 29)
      ..cubicTo(70, 29, 84, 44, 84, 61)
      ..cubicTo(84, 75, 62, 77, 61, 61)
      ..cubicTo(60, 54, 56, 50, 50, 50)
      ..cubicTo(44, 50, 38, 54, 38, 63)
      ..cubicTo(38, 77, 48, 88, 63, 92);
    ridge(40, 91)
      ..cubicTo(31, 81, 27, 72, 27, 62)
      ..cubicTo(27, 48, 37, 39, 50, 39)
      ..cubicTo(63, 39, 73, 49, 73, 61);
    ridge(50, 61)..cubicTo(51, 75, 64, 85, 77, 82);
    final scale = sensor.shortestSide * .0093;
    final transform = Matrix4.identity()
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale)
      ..setEntry(0, 3, chip.dx - 50 * scale)
      ..setEntry(1, 3, chip.dy - 50 * scale);
    final art = ridges
        .map((ridge) => ridge.transform(transform.storage))
        .toList();
    final contact = Offset(center, chip.dy - 42 * scale);
    routes.add(
      Path()
        ..moveTo(lowerJunction.dx, lowerJunction.dy)
        ..lineTo(contact.dx, contact.dy),
    );
    return [
      for (final route in [...routes, ...art])
        (route, route.computeMetrics().first),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final root = stage.currentContext?.findRenderObject();
    if (root is! RenderBox) return;
    final pair = _bounds(avatars, root);
    final ring = _bounds(wheel, root);
    final sensor = _bounds(fingerprint, root);
    if (pair == null || ring == null || sensor == null) return;
    final anchors = (pair, ring, sensor);
    if (anchors != _anchors) {
      _anchors = anchors;
      _paths = _geometry(pair, ring, sensor);
    }
    final paths = _paths!;
    final t = phase?.value;
    final breath = switch (breathPhase?.value) {
      final phase? => .5 - .5 * math.cos(phase * 2 * math.pi),
      null => .68,
    };
    final arrival = paths.first.$2.length + paths[2].$2.length;
    final distance = (t ?? 0) * (arrival + 285);
    final fingerWidth = sensor.shortestSide * .022;
    for (final (i, (line, path)) in paths.indexed) {
      final finger = i >= 3;
      final strength = finger
          ? (powered ? .33 : .31) + .45 * breath
          : (powered ? .42 : .23);
      if (finger) {
        canvas.drawPath(
          line,
          synastryConnectionStroke(
            (powered ? glow : ink).withValues(
              alpha: .06 + (powered ? .22 : .13) * breath,
            ),
            fingerWidth + 1.2,
          )..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
        );
      }
      canvas.drawPath(
        line,
        synastryConnectionStroke(
          ink.withValues(alpha: strength),
          finger ? fingerWidth : synastryConnectorWidth,
        ),
      );
      if (!powered || t == null) continue;
      final offset = switch (i) {
        0 || 1 => 0.0,
        2 => paths.first.$2.length,
        3 || 4 => arrival,
        _ => arrival + 18.0 * (i - 4),
      };
      paintSynastryConnectionTrail(
        canvas,
        path,
        ink,
        glow,
        head: (distance - offset) / path.length,
        length: (finger ? 61 : 72) / path.length,
        width: finger ? fingerWidth * .75 : synastryConnectorWidth + .15,
        loop: false,
      );
    }
  }

  @override
  bool shouldRepaint(_CircuitPainter old) =>
      avatarDiameter != old.avatarDiameter ||
      ink != old.ink ||
      glow != old.glow ||
      relationship != old.relationship ||
      phase != old.phase ||
      breathPhase != old.breathPhase;
}
