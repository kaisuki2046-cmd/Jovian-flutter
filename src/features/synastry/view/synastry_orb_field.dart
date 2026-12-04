import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';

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
    this.relationship,
    this.preview,
  });

  final Animation<double> merge;
  final bool merging;
  final bool active;
  final SynastryRelationship? relationship;
  final ValueListenable<double?>? preview;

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
  double? _lastPreview;

  static const _orbRelationships = [
    SynastryRelationship.friendship,
    SynastryRelationship.collaboration,
    SynastryRelationship.romance,
    SynastryRelationship.family,
  ];
  static final _wheelSlots = [
    for (final relationship in _orbRelationships)
      SynastryEdition.choices.indexWhere(
        (item) => item.relationship == relationship,
      ),
  ];

  double _previewReach(int index, double position) =>
      (1 - (_wheelSlots[index] - position).abs()).clamp(0.0, 1.0);

  double _reach(
    int index,
    SynastryRelationship? relationship,
    double? preview,
  ) {
    final end = preview == null
        ? (_orbRelationships[index] == relationship ? 1.0 : 0.0)
        : _previewReach(index, preview);
    return _start[index] +
        (end - _start[index]) *
            Curves.easeInOutCubic.transform(_selection.value);
  }

  void _animateSelection({Duration duration = _selectionDuration}) {
    if (synastryReduceMotion(context)) {
      _selection.value = 1;
    } else {
      _selection.duration = duration;
      _selection.forward(from: 0);
    }
  }

  void _previewChanged() {
    final next = widget.preview?.value;
    final last = _lastPreview;
    final openingOrClosing = (last == null) != (next == null);
    if (openingOrClosing) {
      _start = List.generate(
        4,
        (index) => _reach(index, widget.relationship, last),
      );
    }
    _lastPreview = next;
    if (openingOrClosing) {
      _animateSelection(
        duration: next != null && widget.relationship == null
            ? _firstSelectionDuration
            : _selectionDuration,
      );
    }
    _syncDrift();
  }

  @override
  void initState() {
    super.initState();
    _lastPreview = widget.preview?.value;
    widget.preview?.addListener(_previewChanged);
  }

  void _syncDrift() {
    final moving =
        widget.active &&
        !widget.merging &&
        !synastryReduceMotion(context) &&
        TickerMode.valuesOf(context).enabled &&
        (_lastPreview != null || ModalRoute.isCurrentOf(context) != false);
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
    if (oldWidget.preview != widget.preview) {
      oldWidget.preview?.removeListener(_previewChanged);
      widget.preview?.addListener(_previewChanged);
      _previewChanged();
    }
    _syncDrift();
    if (widget.relationship != oldWidget.relationship) {
      _start = List.generate(
        4,
        (index) => _reach(index, oldWidget.relationship, _lastPreview),
      );
      _animateSelection(
        duration: oldWidget.relationship == null && widget.relationship != null
            ? _firstSelectionDuration
            : _selectionDuration,
      );
    }
  }

  @override
  void dispose() {
    widget.preview?.removeListener(_previewChanged);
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
            preview: widget.preview,
            reach: (index) => _reach(index, widget.relationship, _lastPreview),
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
    required this.preview,
    required this.reach,
    required this.dark,
  }) : super(repaint: Listenable.merge([drift, merge, selection, preview]));

  final Animation<double> drift;
  final Animation<double> merge;
  final Animation<double> selection;
  final ValueListenable<double?>? preview;
  final double Function(int) reach;
  final bool dark;

  static const _layers = [
    (Alignment.topCenter, Color(0xffee761e)),
    (Alignment.centerRight, Color(0xff4269e9)),
    (Alignment.bottomCenter, Color(0xffc349d4)),
    (Alignment.centerLeft, Color(0xffaaaabf)),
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
    // Paint the four ambient arcs below the relationship orbs.
    for (final index in const [4, 5, 6, 7, 0, 1, 2, 3]) {
      final beat = drift.value * _tau + index * .78;
      final (edge, tint) = _layers[index];
      final primary = index < 4;
      final vertical = edge.x == 0;
      final direction = vertical ? Offset(0, edge.y) : Offset(edge.x, 0);
      final halfAxis = vertical ? center.dy : center.dx;
      final radius = primary ? primaryRadius : unit * .35;
      final restingReach = primary
          ? halfAxis * (2 * synastryOrbRestingInsetFraction)
          : unit * .21;
      final driftDistance = math.sin(beat) * unit * .023;
      final restingCenter =
          edge.alongSize(size) +
          direction * (radius - restingReach + driftDistance);
      // At full selection the inward rim touches the exact screen center.
      final selectionReach = primary ? reach(index) : 0.0;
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
      final restingContrast =
          (1 - selectionReach) * (1 - pull) * (dark ? .22 : .40);
      final opacity =
          strength * (1 + restingContrast) * (1 - _phase(t, .92, 1));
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
