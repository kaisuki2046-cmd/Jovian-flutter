import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../model/synastry_relationship.dart';

(Color ink, Color glow) synastryConnectionColors(
  ThemeData theme,
  SynastryRelationship? relationship,
) {
  final dark = theme.brightness == Brightness.dark;
  return switch (relationship) {
    SynastryRelationship.romance => (
      dark ? const Color(0xffff8fc6) : const Color(0xffbe225f),
      const Color(0xfff54798),
    ),
    SynastryRelationship.friendship => (
      dark ? const Color(0xffffcc89) : const Color(0xffa65816),
      const Color(0xffffa14c),
    ),
    SynastryRelationship.collaboration => (
      dark ? const Color(0xffa7c8ff) : const Color(0xff255ac5),
      const Color(0xff609bff),
    ),
    SynastryRelationship.family => (
      dark ? const Color(0xffdce0f0) : const Color(0xff626878),
      const Color(0xffb3bad5),
    ),
    null => (theme.colorScheme.onSurfaceVariant, Colors.transparent),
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
  bool loop = true,
}) {
  final line = synastryConnectionStroke(ink, 1.3);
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
      3.8,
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
