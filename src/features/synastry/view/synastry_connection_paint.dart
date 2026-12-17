import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';

const synastryFamilyGlow = Color(0xffffbd86);
const synastryFriendshipGlow = Color(0xff79cfa1);
const synastryRomanceGlow = Color(0xfff480b1);
const synastryCollaborationGlow = Color(0xff78a5fa);

Color synastryIris(bool dark) =>
    dark ? const Color(0xffd6dade) : const Color(0xff545e67);

void paintSynastryStar(Canvas canvas, Offset center, double radius, Color ink) {
  final r = radius;
  final k = r * .14;
  final star = Path()
    ..moveTo(0, -r)
    ..cubicTo(k, -k, k, -k, r * .85, 0)
    ..cubicTo(k, k, k, k, 0, r)
    ..cubicTo(-k, k, -k, k, -r * .85, 0)
    ..cubicTo(-k, -k, -k, -k, 0, -r);
  canvas.drawPath(star.shift(center), Paint()..color = ink);
}

(Color ink, Color glow) synastryConnectionColors(
  ThemeData theme,
  SynastryRelationship? relationship,
) {
  final dark = theme.brightness == Brightness.dark;
  return switch (relationship) {
    SynastryRelationship.romance => (
      dark ? const Color(0xffff8fc6) : const Color(0xffbe225f),
      synastryRomanceGlow,
    ),
    SynastryRelationship.friendship => (
      dark ? const Color(0xffa0e5bf) : const Color(0xff2e805a),
      synastryFriendshipGlow,
    ),
    SynastryRelationship.collaboration => (
      dark ? const Color(0xffa7c8ff) : const Color(0xff255ac5),
      synastryCollaborationGlow,
    ),
    SynastryRelationship.family => (
      dark ? const Color(0xffffd3a9) : const Color(0xffb86b31),
      synastryFamilyGlow,
    ),
    null => (synastryIris(dark), const Color(0xffb4bfc7)),
  };
}

Paint synastryConnectionStroke(Color color, double width) => Paint()
  ..color = color
  ..strokeWidth = width
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void paintSynastryConnectionTrail(
  Canvas canvas,
  PathMetric metric,
  Color ink,
  Color glow, {
  required double head,
  required double length,
  double width = 1.3,
  bool loop = true,
}) {
  final line = synastryConnectionStroke(ink, width);
  final tail = head - length;
  final start = loop ? tail : math.max(0.0, tail);
  final end = loop ? head : math.min(1.0, head);
  if (end <= start) return;

  final haloStart = loop ? start % 1 : start;
  final haloEnd = haloStart + end - start;
  final haloPath = metric.extractPath(
    haloStart * metric.length,
    math.min(1.0, haloEnd) * metric.length,
  );
  if (haloEnd > 1) {
    haloPath.addPath(
      metric.extractPath(0, (haloEnd - 1) * metric.length),
      Offset.zero,
    );
  }
  canvas.drawPath(
    haloPath,
    synastryConnectionStroke(
      glow.withValues(alpha: .46 * ((end - tail) / length).clamp(0.0, 1.0)),
      width + 2.5,
    )..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
  );

  const segments = 15;
  final step = (end - start) / segments;
  for (var i = 0; i < segments; i++) {
    final from = start + step * i;
    final strength = ((from + step - tail) / length).clamp(0.0, 1.0);
    final first = loop ? from % 1 : from;
    final last = first + step;
    final slice = metric.extractPath(
      first * metric.length,
      math.min(1.0, last) * metric.length,
    );
    if (loop && last > 1) {
      slice.addPath(
        metric.extractPath(0, (last - 1) * metric.length),
        Offset.zero,
      );
    }
    canvas.drawPath(slice, line..color = ink.withValues(alpha: strength));
  }
}
