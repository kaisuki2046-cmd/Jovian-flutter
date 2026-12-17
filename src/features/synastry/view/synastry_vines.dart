import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'synastry_connection_paint.dart' show synastryConnectionStroke;

// Draw one shoot in the 425 x 862 frame, starting on the inner rule at
// (13, 148). Reflect it at the other three corners. The final split wraps
// a small bead where the descending and ascending tips meet.
// These numeric paths also feed the archived Flutter Web preview.
// dart format off
// Start, end, stroke width, root x/y, then cubic control points and endpoints.
// Break the lower strand at each crossing so the two vines weave over and
// under each other. Each continuation starts as the tip clears the crossing.
const _stems = <List<double>>[
  [0.018, 0.545, 2.85, 0, 0, 0, 39, 64, 54, 64, 99, 64, 129, 40.9, 143.9, 25.5, 163.2],
  [0.563, 0.808, 2.85, 20.6, 170, 15.5, 177.9, 12, 186.9, 12, 198, 12, 229, 44, 240, 24, 269],
  [0.164, 0.453, 2.25, 12.7, 28.8, 39, 62, 2, 85, 16, 119, 20.2, 129, 27.4, 137.5, 34.7, 145.6],
  [0.467, 0.8, 2.25, 41.1, 152.8, 57.6, 171.3, 70.2, 190.1, 44, 224, 31, 241, 14, 252, 24, 269],
  [0.222, 0.432, 2.65, 32, 47.3, 64, 79, 91, 78, 104, 45, 104.7, 87.1, 54.9, 98.8, 27.5, 130.3],
  [0.447, 0.58, 2.65, 21.7, 137.7, 11.7, 152.4, 6.6, 171.2, 12, 198],
  [0.295, 0.506, 1.55, 54, 70, 81, 111, 83, 46, 104, 45],
  [0.357, 0.492, 1.55, 13.3, 95, 9.5, 115.9, 10.1, 132.4, 13.9, 145.6],
  [0.506, 0.59, 1.55, 17.1, 154.5, 20.5, 162.1, 25, 168.3, 30.5, 173.5],
  [0.657, 0.825, 1.55, 37.1, 179.1, 45.3, 185.1, 54.9, 189.5, 65, 193, 94, 203, 99, 169, 88, 152],
  [0.59, 0.686, 2.55, 12, 198, 17.6, 179.2, 34.3, 175, 50, 170.6],
  [0.7, 0.812, 2.55, 57.9, 168.3, 72.2, 163.6, 83.8, 156.5, 82, 134],
  [0.705, 0.897, 1.9, 18, 220.8, 39, 254, 88, 223, 68, 209],
  [0.809, 0.923, 1.6, 24, 269, 23, 275, 17, 277, 16, 283],
  [0.809, 0.923, 1.6, 24, 269, 25, 275, 31, 277, 32, 283],
];

// Start, end, attachment x/y, axis dx/dy and signed breadth. The sign
// alternates the direction of the leaf's curl. Each starts after its node.
const _leaves = <List<double>>[
  [0.158, 0.322, 7, 21.7, 27, 1, 11],
  [0.275, 0.438, 22, 49, -16, 24, 10],
  [0.332, 0.504, 66, 69.4, 12, -31, -13],
  [0.328, 0.49, 60, 80.5, -24, -14, 10],
  [0.368, 0.53, 12.7, 105, 30, -18, 12],
  [0.403, 0.553, 77, 91, 24, -2, 9],
  [0.416, 0.579, 53, 132, 34, -17, 12],
  [0.599, 0.728, 12, 198, 18, 18, -9],
  [0.672, 0.786, 51, 214, -10, -20, 10],
  [0.734, 0.855, 62, 166.8, 0, -25, -10],
  [0.775, 0.897, 29.5, 258, 30, -15, -12],
  [0.765, 0.895, 21, 258, -15, -25, 10],
  [0.812, 0.909, 82, 135, 19, -19, 11],
];

// Start, end, x/y and radius of the buds at the ends of the tendrils.
const _buds = <List<double>>[
  [0.825, 0.89, 88, 152, 2.4],
  [0.897, 0.951, 68, 209, 2.85],
  [0.915, 0.956, 24, 283, 3.25],
];
// dart format on

class _Stem {
  _Stem(List<double> data) : start = data[0], end = data[1], width = data[2] {
    path.moveTo(data[3], data[4]);
    for (var i = 5; i < data.length; i += 6) {
      path.cubicTo(
        data[i],
        data[i + 1],
        data[i + 2],
        data[i + 3],
        data[i + 4],
        data[i + 5],
      );
    }
  }

  final double start;
  final double end;
  final double width;
  final path = Path();
  late final ui.PathMetric metric = path.computeMetrics().single;

  Path portion(double amount) =>
      amount == 1 ? path : metric.extractPath(0, metric.length * amount);
}

final _branches = _stems.map(_Stem.new).toList(growable: false);

// The notch cuts the vein out of the silhouette, even on dark backgrounds.
final _leaf = Path()
  ..moveTo(0, 0)
  ..cubicTo(.2, -.65, .59, -.63, 1, 0)
  ..cubicTo(.64, -.06, .53, .46, .12, .09)
  ..cubicTo(.29, .08, .46, -.14, .69, -.14)
  ..cubicTo(.37, -.26, .21, .02, 0, 0)
  ..close();

double _grow(double t, double from, double to) {
  final u = ((t - from) / (to - from)).clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

void paintSynastryVines(
  Canvas canvas,
  Size size,
  double progress,
  Brightness brightness, {
  void Function(Offset, double)? onTip,
}) {
  if (progress <= 0 || size.isEmpty) return;
  final scale = size.width / 425;
  final height = size.height / scale;
  // Only the space between the fixed crests varies on shorter phones.
  final reach = (height / 2 - 148) / 283;
  if (reach <= 0) return;

  final ink = Colors.white.withValues(
    alpha: brightness == Brightness.dark ? .72 : 1,
  );
  final stroke = synastryConnectionStroke(ink, 1);
  final fill = Paint()..color = ink;
  canvas.save();
  canvas.scale(scale);
  for (final bottom in [false, true]) {
    // Let the lower pair follow the upper pair by just under a tenth of a second.
    final t = progress - (bottom ? .022 : 0);
    if (t <= _branches.first.start) continue;
    final strokes = <(Path, double)>[];
    // Build four moving highlights from the actual growing paths. The first
    // two strokes form the main strand before and after the crossing.
    final tips = <(Offset, double)>[];
    for (final (index, branch) in _branches.indexed) {
      final amount = _grow(t, branch.start, branch.end);
      if (amount <= 0) continue;
      strokes.add((branch.portion(amount), branch.width));
      if (onTip == null || amount == 1 || (index > 1 && branch.width < 2.55))
        continue;
      final tip = branch.metric.getTangentForOffset(
        branch.metric.length * amount,
      );
      if (tip == null) continue;
      final fade = math.sin(math.pi * amount);
      final strength = (index <= 1 ? 1.0 : .54) * math.sqrt(fade);
      tips.add((tip.position, strength));
    }
    // The two mirrored tips share one final spark at their meeting point.
    if (onTip != null && !bottom && progress > .80 && progress < 1) {
      tips.add((
        const Offset(24, 283),
        math.sin(math.pi * _grow(progress, .8, 1)),
      ));
    }
    for (final right in [false, true]) {
      canvas.save();
      canvas.translate(right ? 412 : 13, bottom ? height - 148 : 148);
      final spread = (1 + reach) / 2;
      canvas.scale(right ? -spread : spread, bottom ? -reach : reach);
      for (final (point, strength) in tips) {
        final dx = 13 + point.dx * spread;
        final dy = 148 + point.dy * reach;
        onTip?.call(
          Offset(right ? 425 - dx : dx, bottom ? height - dy : dy) * scale,
          strength,
        );
      }
      for (final (path, width) in strokes) {
        canvas.drawPath(path, stroke..strokeWidth = width);
      }
      for (final leaf in _leaves) {
        final growth = _grow(t, leaf[0], leaf[1]);
        if (growth <= 0) continue;
        final axis = Offset(leaf[4], leaf[5]);
        canvas.save();
        canvas.translate(leaf[2], leaf[3]);
        canvas.rotate(axis.direction);
        // A narrow tip emerges first, then the blade unfurls on its stem.
        canvas.scale(axis.distance * growth, leaf[6] * math.pow(growth, 1.5));
        canvas.drawPath(_leaf, fill);
        canvas.restore();
      }
      for (final bud in _buds) {
        final growth = _grow(t, bud[0], bud[1]);
        if (growth > 0) {
          canvas.drawCircle(Offset(bud[2], bud[3]), bud[4] * growth, fill);
        }
      }
      canvas.restore();
    }
  }
  canvas.restore();
}
