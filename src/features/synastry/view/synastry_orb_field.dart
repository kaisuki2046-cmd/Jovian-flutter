import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';

const synastryMergeDuration = Duration(milliseconds: 4300);
const synastryOrbRestingInsetFraction = .16;

bool synastryReduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    MediaQuery.accessibleNavigationOf(context);

class SynastryOrbField extends StatefulWidget {
  const SynastryOrbField({
    super.key,
    required this.merge,
    required this.merging,
    required this.active,
    this.relationships = const {},
    this.showSelection = true,
  });

  final Animation<double> merge;
  final bool merging;
  final bool active;
  final Set<SynastryRelationship> relationships;
  final bool showSelection;

  Set<SynastryRelationship> get _visibleSelection =>
      showSelection ? relationships : const {};

  @override
  State<SynastryOrbField> createState() => _SynastryOrbFieldState();
}

class _SynastryOrbFieldState extends State<SynastryOrbField>
    with TickerProviderStateMixin {
  static const _selectionDuration = Duration(milliseconds: 550);
  static const _firstSelectionDuration = Duration(milliseconds: 850);
  late final _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );
  late final _selection = AnimationController(
    vsync: this,
    duration: _selectionDuration,
    value: 1,
  );
  List<double> _start = const [0, 0, 0, 0];

  static const _orbRelationships = [
    SynastryRelationship.friendship,
    SynastryRelationship.collaboration,
    SynastryRelationship.romance,
    SynastryRelationship.family,
  ];
  double _reach(int index, Set<SynastryRelationship> relationships) {
    final end = relationships.contains(_orbRelationships[index]) ? 1.0 : 0.0;
    return _start[index] +
        (end - _start[index]) *
            Curves.easeInOutCubic.transform(_selection.value);
  }

  void _animateSelection({required Duration duration}) {
    if (synastryReduceMotion(context)) {
      _selection.value = 1;
    } else {
      _selection.duration = duration;
      _selection.forward(from: 0);
    }
  }

  void _syncDrift() {
    final moving =
        widget.active &&
        !widget.merging &&
        widget._visibleSelection.isNotEmpty &&
        !synastryReduceMotion(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (moving && !_drift.isAnimating) {
      _drift.repeat();
    } else if (!moving && _drift.isAnimating) {
      _drift.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncDrift();
    if (synastryReduceMotion(context)) _selection.value = 1;
  }

  @override
  void didUpdateWidget(covariant SynastryOrbField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncDrift();
    final previous = oldWidget._visibleSelection;
    if (!setEquals(widget._visibleSelection, previous)) {
      _start = List.generate(
        _orbRelationships.length,
        (index) => _reach(index, previous),
      );
      _animateSelection(
        duration: previous.isEmpty && !_selection.isAnimating
            ? _firstSelectionDuration
            : _selectionDuration,
      );
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _OrbPainter(
            drift: _drift,
            merge: widget.merge,
            selection: _selection,
            reach: (index) => _reach(index, widget._visibleSelection),
            dark: Theme.of(context).brightness == Brightness.dark,
          ),
          isComplex: true,
          willChange: true,
        ),
      ),
    ),
  );
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.drift,
    required this.merge,
    required this.selection,
    required this.reach,
    required this.dark,
  }) : super(repaint: Listenable.merge([drift, merge, selection]));

  final Animation<double> drift;
  final Animation<double> merge;
  final Animation<double> selection;
  final double Function(int) reach;
  final bool dark;

  static const _layers = [
    (Alignment.topCenter, synastryFriendshipGlow),
    (Alignment.centerRight, synastryCollaborationGlow),
    (Alignment.bottomCenter, synastryRomanceGlow),
    (Alignment.centerLeft, synastryFamilyGlow),
    (Alignment(1, -.74), Color(0xff8eaa2d)),
    (Alignment(1, .68), Color(0xff58b0d9)),
    (Alignment(-1, -.74), Color(0xff329c72)),
    (Alignment(-1, .70), Color(0xff1997a9)),
  ];
  static const _tau = 2 * math.pi;

  double _phase(double t, double start, double end) => Curves.easeInOutCubic
      .transform(((t - start) / (end - start)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final t = merge.value;
    if (size.isEmpty || t >= 1) return;

    final unit = size.shortestSide;
    final center = size.center(Offset.zero);
    final primaryRadius = size.longestSide * .34;
    final turn = _phase(t, .15, .86) * _tau * .68;
    final pulse = 1 + math.sin(_phase(t, .35, .85) * _tau * 2) * .23;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final index in const [4, 5, 6, 7, 0, 1, 2, 3]) {
      final beat = drift.value * _tau + index * .78;
      final (edge, tint) = _layers[index];
      final primary = index < 4;
      final vertical = edge.x == 0;
      final direction = vertical ? Offset(0, edge.y) : Offset(edge.x, 0);
      final radius = primary ? primaryRadius : unit * .35;
      final selectionReach = primary ? reach(index) : 0.0;
      final reveal = math.max(selectionReach, _phase(t, .012, .19));
      if (reveal <= 0) continue;
      final driftDistance = math.sin(beat) * unit * .018;
      final restingCenter =
          edge.alongSize(size) +
          direction * (radius + unit * .035 + driftDistance);
      // At full selection the inward rim touches the exact screen center.
      final start = primary
          ? Offset.lerp(
              restingCenter,
              center + direction * radius,
              selectionReach,
            )!
          : restingCenter + Offset(0, math.cos(beat) * unit * .028);
      final pull = _phase(t, .035 + (index % 3) * .031, .57);
      final shrink = 1 - _phase(t, .77 + (index % 4) * .013, 1);
      if (shrink <= 0) continue;
      final angle = math.atan2(edge.y, edge.x) + turn;
      final orbit = unit * .154 * pulse * shrink;
      final target = center + Offset(math.cos(angle), math.sin(angle)) * orbit;
      final position = Offset.lerp(start, target, pull)!;
      final mergeRadius = unit * .255 * pulse;
      final paintedRadius = (radius + (mergeRadius - radius) * pull) * shrink;
      final strength = primary ? 1.0 : .64 + .36 * pull;
      final opacity = strength * reveal * (1 - _phase(t, .92, 1));
      _paintOrb(canvas, position, paintedRadius, tint, opacity);
    }
    canvas.restore();
  }

  void _paintOrb(
    Canvas canvas,
    Offset at,
    double radius,
    Color tint,
    double opacity,
  ) {
    Color shade(double alpha) => tint.withValues(alpha: opacity * alpha);
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            shade(dark ? .76 : .42),
            shade(dark ? .59 : .30),
            shade(dark ? .42 : .18),
            shade(dark ? .30 : .12),
            shade(dark ? .22 : .09),
            shade(dark ? .14 : .06),
            shade(0),
          ],
          stops: const [0, .24, .45, .62, .79, .975, 1],
        ).createShader(Rect.fromCircle(center: at, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) =>
      oldDelegate.dark != dark ||
      oldDelegate.drift != drift ||
      oldDelegate.merge != merge ||
      oldDelegate.reach != reach;
}
