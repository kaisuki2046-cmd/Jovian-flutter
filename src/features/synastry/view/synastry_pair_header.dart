import 'dart:math' as math;
import 'dart:ui' show ImageFilter, PathMetric;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../model/synastry_relationship.dart';
import 'synastry_connection_paint.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;

const synastryRelationshipPassDuration = Duration(milliseconds: 3400);

class SynastryPairHeader extends StatelessWidget {
  const SynastryPairHeader({
    super.key,
    required this.owner,
    required this.partner,
    required this.onOwnerPressed,
    required this.onPartnerPressed,
    required this.diameter,
    required this.gap,
    required this.relationships,
    this.active = true,
    this.traceRings = true,
    this.compact = false,
    this.ownerAvatar,
    this.partnerAvatar,
  });

  final String owner;
  final String? partner;
  final ImageProvider? ownerAvatar;
  final ImageProvider? partnerAvatar;

  final VoidCallback? onOwnerPressed;
  final VoidCallback? onPartnerPressed;
  final double diameter;
  final double gap;
  final Set<SynastryRelationship> relationships;
  final bool active;
  final bool traceRings;
  final bool compact;

  // Keep the dial size stable even when a longer name replaces a short one.
  static double nameAreaHeight(BuildContext context, {required bool compact}) {
    final style = Theme.of(context).textTheme.titleSmall;
    final fontSize = MediaQuery.textScalerOf(
      context,
    ).scale(style?.fontSize ?? 14);
    final lineHeight = compact ? 1.14 : style?.height ?? 20 / 14;
    return compact ? 6 + fontSize * lineHeight : 14 + 2 * fontSize * lineHeight;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            _PersonBadge(
              diameter: diameter,
              compact: compact,
              name: owner,
              avatar: ownerAvatar,
              tooltip: '选择 A 方',
              onPressed: onOwnerPressed,
            ),
            _PersonBadge(
              diameter: diameter,
              compact: compact,
              name: partner,
              avatar: partnerAvatar,
              tooltip: '选择 B 方',
              onPressed: onPartnerPressed,
            ),
          ],
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: _PairConnection(
              diameter: diameter,
              gap: gap,
              relationships: relationships,
              active: active,
              traceRings: traceRings,
            ),
          ),
        ),
      ],
    );
  }
}

class _PersonBadge extends StatelessWidget {
  const _PersonBadge({
    required this.diameter,
    required this.compact,
    required this.name,
    required this.tooltip,
    required this.onPressed,
    this.avatar,
  });

  final double diameter;
  final bool compact;
  final String? name;
  final ImageProvider? avatar;
  final String tooltip;
  final VoidCallback? onPressed;

  static final _blur = ImageFilter.blur(sigmaX: 8, sigmaY: 8);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final photo = avatar;
    final label = context.uiLabel(tooltip);
    final disc = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .68)),
        image: photo == null
            ? null
            : DecorationImage(image: photo, fit: BoxFit.cover),
        gradient: photo == null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.surface.withValues(alpha: .78),
                  colors.surfaceContainerHighest.withValues(alpha: .56),
                ],
              )
            : null,
      ),
      child: photo == null
          ? JovianIcon(
              Icons.add_rounded,
              size: diameter * .34,
              color: colors.onSurfaceVariant,
            )
          : null,
    );
    return SizedBox(
      width: diameter,
      child: Semantics(
        label: label,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: EdgeInsets.only(top: 7, bottom: compact ? 3 : 7),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: diameter,
                      height: diameter,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.outline.withValues(alpha: .48),
                        ),
                      ),
                      child: photo == null
                          ? ClipOval(
                              child: BackdropFilter(filter: _blur, child: disc),
                            )
                          : disc,
                    ),
                    SizedBox(height: compact ? 3 : 7),
                    if (compact)
                      OverflowBox(
                        fit: OverflowBoxFit.deferToChild,
                        maxWidth: diameter + 24,
                        child: Text(
                          name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall?.copyWith(
                            height: 1.14,
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                          name ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

double _connectionCenter(double diameter) => 9 + diameter / 2;

class _PairConnection extends StatefulWidget {
  const _PairConnection({
    required this.diameter,
    required this.gap,
    required this.relationships,
    required this.active,
    required this.traceRings,
  });

  final double diameter;
  final double gap;
  final Set<SynastryRelationship> relationships;
  final bool active;
  final bool traceRings;

  @override
  State<_PairConnection> createState() => _PairConnectionState();
}

class _PairConnectionState extends State<_PairConnection>
    with SingleTickerProviderStateMixin {
  late final _trace = AnimationController(
    vsync: this,
    duration: synastryRelationshipPassDuration,
  )..addStatusListener(_finishPass);
  late List<SynastryRelationship> _ordered = _selectedInOrder();
  int _index = 0;

  List<SynastryRelationship> _selectedInOrder() => [
    for (final relationship in SynastryRelationship.values)
      if (widget.relationships.contains(relationship)) relationship,
  ];

  bool get _moving =>
      _ordered.isNotEmpty &&
      widget.active &&
      !synastryReduceMotion(context) &&
      ModalRoute.isCurrentOf(context) != false;

  void _finishPass(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (_ordered.length > 1) {
      setState(() => _index = (_index + 1) % _ordered.length);
    }
    _trace.forward(from: 0);
  }

  void _updateTrace() {
    if (_moving && !_trace.isAnimating) {
      _trace.duration = _ordered.length == 1
          ? const Duration(milliseconds: 6900)
          : synastryRelationshipPassDuration;
      _trace.forward();
    } else if (!_moving && _trace.isAnimating) {
      _trace.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTrace();
  }

  @override
  void didUpdateWidget(covariant _PairConnection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!setEquals(oldWidget.relationships, widget.relationships)) {
      _ordered = _selectedInOrder();
      _index = 0;
      _trace.reset();
    }
    _updateTrace();
  }

  @override
  void dispose() {
    _trace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final relationship = _ordered.isEmpty ? null : _ordered[_index];
    final (ink, glow) = synastryConnectionColors(theme, relationship);
    final motion = _moving ? _trace : null;
    final markSize = (widget.gap * .86).clamp(10.0, 16.0) * 2;

    return RepaintBoundary(
      child: CustomPaint(
        key: const ValueKey('synastry-pair-connection'),
        painter: _PairConnector(
          diameter: widget.diameter,
          gap: widget.gap,
          ink: ink,
          glow: glow,
          trace: widget.traceRings ? motion : null,
          markSize: relationship == null ? 0 : markSize,
        ),
        child: relationship == null
            ? null
            : Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: _connectionCenter(widget.diameter) - markSize / 2,
                  ),
                  child: SizedBox.square(
                    dimension: markSize,
                    child: CustomPaint(
                      key: ValueKey((
                        'synastry-relationship-mark',
                        relationship,
                      )),
                      painter: _RelationshipMark(
                        relationship: relationship,
                        trace: motion,
                        ink: ink,
                        glow: glow,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _PairConnector extends CustomPainter {
  _PairConnector({
    required this.diameter,
    required this.gap,
    required this.ink,
    required this.glow,
    required this.trace,
    required this.markSize,
  }) : super(repaint: trace);

  final double diameter;
  final double gap;
  final Color ink;
  final Color glow;
  final Animation<double>? trace;
  final double markSize;

  late final _geometry = _buildGeometry();

  (Path, PathMetric?) _buildGeometry() {
    final center = diameter + gap / 2;
    final radius = diameter / 2 - .5;
    final connection = _connectionCenter(diameter);
    final mid = connection - 2;
    const angle = .57;
    final left = Offset(diameter / 2, mid);
    final right = Offset(diameter * 1.5 + gap, mid);
    final inset = Offset(math.cos(angle), math.sin(angle)) * radius;
    final start = left + inset;
    final end = right + Offset(-inset.dx, inset.dy);
    final joint = Offset(center, connection + markSize * .375);
    final bend = mid + radius * .89;
    final wire = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(center - 11, bend, joint.dx, joint.dy)
      ..quadraticBezierTo(center + 11, bend, end.dx, end.dy);

    if (markSize == 0) {
      wire
        ..moveTo(center, connection - 5)
        ..lineTo(center + 4, connection)
        ..lineTo(center, connection + 5)
        ..lineTo(center - 4, connection)
        ..close();
      return (wire, null);
    }

    final route = Path()..moveTo(start.dx, start.dy);
    final leftRing = Rect.fromCircle(center: left, radius: radius);
    final rightRing = Rect.fromCircle(center: right, radius: radius);
    const rightAngle = math.pi - angle;
    route
      ..arcTo(leftRing, angle, math.pi, false)
      ..arcTo(leftRing, angle + math.pi, math.pi, false)
      ..extendWithPath(wire, Offset.zero)
      ..arcTo(rightRing, rightAngle, -math.pi, false)
      ..arcTo(rightRing, rightAngle - math.pi, -math.pi, false)
      ..quadraticBezierTo(center + 11, bend, joint.dx, joint.dy)
      ..quadraticBezierTo(center - 11, bend, start.dx, start.dy)
      ..close();
    return (route, route.computeMetrics().first);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (outline, route) = _geometry;
    canvas.drawPath(
      outline,
      synastryConnectionStroke(ink.withValues(alpha: .34), 1.6),
    );
    if (route == null || trace == null) return;
    paintSynastryConnectionTrail(
      canvas,
      route,
      ink,
      glow,
      head: trace!.value,
      length: .24,
      width: 1.8,
    );
  }

  @override
  bool shouldRepaint(_PairConnector oldDelegate) =>
      diameter != oldDelegate.diameter ||
      gap != oldDelegate.gap ||
      ink != oldDelegate.ink ||
      glow != oldDelegate.glow ||
      trace != oldDelegate.trace ||
      markSize != oldDelegate.markSize;
}

class _RelationshipMark extends CustomPainter {
  _RelationshipMark({
    required this.relationship,
    required this.trace,
    required this.ink,
    required this.glow,
  }) : super(repaint: trace);

  final SynastryRelationship relationship;
  final Animation<double>? trace;
  final Color ink;
  final Color glow;

  static final _paths = {
    SynastryRelationship.romance: Path()
      ..moveTo(8, 14)
      ..cubicTo(9.8, 12.15, 14.6, 8.75, 14.6, 5.45)
      ..cubicTo(14.6, 1.65, 10.3, .7, 8, 4.2)
      ..cubicTo(5.7, .7, 1.4, 1.65, 1.4, 5.45)
      ..cubicTo(1.4, 8.75, 6.2, 12.15, 8, 14),
    SynastryRelationship.friendship: Path()
      ..moveTo(8, 14)
      ..quadraticBezierTo(8.4, 8.5, 1.4, 7.8)
      ..quadraticBezierTo(8.4, 7.1, 8, 2)
      ..quadraticBezierTo(7.6, 7.1, 14.6, 7.8)
      ..quadraticBezierTo(7.6, 8.5, 8, 14),
    SynastryRelationship.collaboration: Path()
      ..moveTo(8, 14)
      ..lineTo(6.3, 14)
      ..lineTo(6.3, 7.8)
      ..lineTo(1.4, 7.8)
      ..lineTo(8, 2)
      ..lineTo(14.6, 7.8)
      ..lineTo(9.7, 7.8)
      ..lineTo(9.7, 14)
      ..close(),
    SynastryRelationship.family: Path()
      ..moveTo(8, 14)
      ..lineTo(3.7, 14)
      ..lineTo(3.7, 7.5)
      ..lineTo(1.4, 7.5)
      ..lineTo(8, 2)
      ..lineTo(14.6, 7.5)
      ..lineTo(12.3, 7.5)
      ..lineTo(12.3, 14)
      ..close(),
  };
  late final _path = _paths[relationship]!;
  late final _metric = _path.computeMetrics().first;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 16);
    canvas.drawPath(
      _path,
      synastryConnectionStroke(
        ink.withValues(alpha: trace == null ? .9 : .46),
        1.45,
      ),
    );
    if (trace case final motion?) {
      final head = motion.value * 1.88;
      paintSynastryConnectionTrail(
        canvas,
        _metric,
        ink,
        glow,
        head: head,
        length: .85,
        loop: false,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RelationshipMark oldDelegate) =>
      relationship != oldDelegate.relationship ||
      trace != oldDelegate.trace ||
      ink != oldDelegate.ink ||
      glow != oldDelegate.glow;
}
