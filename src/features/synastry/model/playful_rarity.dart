import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

enum PlayfulRarity {
  n('N', '大块纯色，只有少量线条'),
  r('R', '轮廓简洁，花纹较少'),
  sr('SR', '有辨识度的配色或局部纹样'),
  ssr('SSR', '花纹丰富，细节分布在多处'),
  ur('UR', '密集纹样和多层配色同时突出');

  const PlayfulRarity(this.label, this.description);
  final String label;
  final String description;
}

/// The same thumbnail supplies both the grade and the occupied-area map.
/// Coordinates passed to [coverage] are fractions of the original picture.
class DrawingAnalysis {
  const DrawingAnalysis._(
    this.rarity,
    this.size,
    this.inkBounds,
    this.expression,
    this.roundOutline,
    this.longEars,
    this._sums,
    this._stride,
  );

  final PlayfulRarity rarity;
  final ui.Size size;
  // Normalized bounds of all marks, including disconnected details.
  final ui.Rect inkBounds;
  final ui.Rect? expression;
  final bool roundOutline;
  final bool longEars;
  final Uint32List _sums;
  final int _stride;

  double coverage(ui.Rect rect) {
    if (_sums.last == 0) return 0;
    final rows = _sums.length ~/ _stride - 1;
    int sum(double x, double y) =>
        _sums[(y.clamp(0, 1) * rows).round() * _stride +
            (x.clamp(0, 1) * (_stride - 1)).round()];
    return (sum(rect.right, rect.bottom) -
            sum(rect.left, rect.bottom) -
            sum(rect.right, rect.top) +
            sum(rect.left, rect.top)) /
        _sums.last;
  }
}

Future<DrawingAnalysis> analyzeDrawing(Uint8List png) async {
  late ui.Size original;
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(png),
    getTargetSize: (width, height) {
      original = ui.Size(width.toDouble(), height.toDouble());
      return const ui.TargetImageSize(width: 96, height: 96);
    },
  );
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      final bytes = await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      if (bytes == null) throw StateError('无法读取手绘像素');
      return analyzeDrawingPixels(
        Uint8List.sublistView(bytes),
        image.width,
        image.height,
        size: original,
      );
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

PlayfulRarity classifyDrawingRarity(Uint8List rgba, int width, int height) =>
    analyzeDrawingPixels(rgba, width, height).rarity;

// Detect a pair of compact, level dark marks with a smaller mark underneath.
// This is only a layout/wording hint. It never modifies recognition or pixels.
ui.Rect? _expression(Uint8List rgba, int w, int h, ui.Size original) {
  if (w < 16 || h < 16) return null;
  final dark = Uint8List(w * h);
  for (var p = 0; p < dark.length; p++) {
    final i = p * 4;
    if (rgba[i + 3] >= 160 && rgba[i] + rgba[i + 1] + rgba[i + 2] < 320)
      dark[p] = 1;
  }
  final spots = <ui.Rect>[];
  final stack = <int>[];
  void visit(int p) {
    if (dark[p] != 1) return;
    dark[p] = 2;
    stack.add(p);
  }

  for (var p = 0; p < dark.length; p++) {
    if (dark[p] != 1) continue;
    visit(p);
    var left = w, right = 0, top = h, bottom = 0, count = 0;
    while (stack.isNotEmpty) {
      final i = stack.removeLast(), x = i % w, y = i ~/ w;
      left = math.min(left, x);
      right = math.max(right, x + 1);
      top = math.min(top, y);
      bottom = math.max(bottom, y + 1);
      count++;
      if (x > 0) visit(i - 1);
      if (x + 1 < w) visit(i + 1);
      if (y > 0) visit(i - w);
      if (y + 1 < h) visit(i + w);
    }
    final rect = ui.Rect.fromLTRB(left / w, top / h, right / w, bottom / h);
    final ratio = rect.width / rect.height * original.aspectRatio;
    if (count < 7 ||
        count < (right - left) * (bottom - top) * .32 ||
        ratio < .42 ||
        ratio > 2 ||
        rect.width > .18 ||
        rect.height > .18 ||
        rect.center.dy < .14 ||
        rect.center.dy > .77)
      continue;
    spots.add(rect);
  }
  ui.Rect? best;
  var score = 0.0;
  for (final a in spots) {
    for (final b in spots) {
      final gap = b.center.dx - a.center.dx;
      if (gap < .12 ||
          gap > .55 ||
          gap < math.max(a.width, b.width) * 1.8 ||
          (a.center.dy - b.center.dy).abs() >
              .13 * gap * original.aspectRatio ||
          (a.width / b.width - 1).abs() > .45 ||
          (a.height / b.height - 1).abs() > .45)
        continue;
      final pair = a.expandToInclude(b);
      final cx = pair.center.dx, unit = gap * original.aspectRatio;
      if ((cx - .5).abs() > .19 ||
          pair.height < .11 * unit ||
          pair.height > .62 * unit)
        continue;
      final y0 = math.max(pair.bottom, pair.center.dy + unit * .22);
      final y1 = math.min(.95, pair.center.dy + unit * .86);
      var mouth = 0;
      for (var y = (y0 * h).round(); y < (y1 * h).round(); y++) {
        for (
          var x = ((cx - gap * .16) * w).round();
          x < ((cx + gap * .16) * w).round();
          x++
        ) {
          if (dark[y * w + x] != 0) mouth++;
        }
      }
      final weight = a.width * b.width;
      if (mouth >= 3 && mouth < weight * w * h * 2 && weight > score) {
        score = weight;
        best = ui.Rect.fromLTRB(pair.left, pair.top, pair.right, y1);
      }
    }
  }
  return best;
}

/// Count repeated internal edges and meaningful color groups. The transparent
/// silhouette and exterior paper are ignored. White inside printed patterns
/// still counts, including on genuinely black-and-white objects.
DrawingAnalysis analyzeDrawingPixels(
  Uint8List rgba,
  int width,
  int height, {
  ui.Size? size,
}) {
  final stride = width + 1;
  final sums = Uint32List(stride * (height + 1));
  var x0 = width, y0 = height, x1 = 0, y1 = 0;
  // Leave a thumbnail pixel around the ink to protect antialiased edges.
  ui.Rect inkBounds() => x1 <= x0 || y1 <= y0
      ? const ui.Rect.fromLTWH(0, 0, 1, 1)
      : ui.Rect.fromLTRB(
          math.max(0, x0 - 1) / width,
          math.max(0, y0 - 1) / height,
          math.min(width, x1 + 1) / width,
          math.min(height, y1 + 1) / height,
        );
  final original = size ?? ui.Size(width.toDouble(), height.toDouble());
  var roundOutline = false, longEars = false;
  DrawingAnalysis result(PlayfulRarity grade) => DrawingAnalysis._(
    grade,
    original,
    inkBounds(),
    _expression(rgba, width, height, original),
    roundOutline,
    longEars,
    sums,
    stride,
  );
  final palette = List<int>.filled(15, 0);
  final pairs = List<int>.filled(16, 0);
  final edges = List<int>.filled(16, 0);
  final visible = Uint8List(width * height);
  final left = List.filled(height, width), right = List.filled(height, -1);
  final top = List.filled(width, height), bottom = List.filled(width, -1);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = 4 * (y * width + x);
      if (rgba[i + 3] >= 16 &&
          math.min(rgba[i], math.min(rgba[i + 1], rgba[i + 2])) < 253) {
        x0 = math.min(x0, x);
        y0 = math.min(y0, y);
        x1 = math.max(x1, x + 1);
        y1 = math.max(y1, y + 1);
      }
      if (rgba[i + 3] < 160 ||
          math.min(rgba[i], math.min(rgba[i + 1], rgba[i + 2])) > 245)
        continue;
      left[y] = math.min(left[y], x);
      right[y] = x;
      top[x] = math.min(top[x], y);
      bottom[x] = y;
    }
  }
  // Check the outline, not the color of a round patch or a single head.
  final dx = x1 - x0, dy = y1 - y0;
  if (dx > 5 && dy > 5) {
    final aspect = original.aspectRatio * (dx / width) / (dy / height);
    double span(int y) => math.max(0, right[y] - left[y] + 1) / dx;
    var ellipseError = 0.0, topSpan = 0.0, middleSpan = 0.0;
    for (var y = y0; y < y1; y++) {
      final v = (y - y0 + .5) / dy;
      final radius = math.sqrt(v * (1 - v));
      ellipseError +=
          ((left[y] - x0) / dx - (.5 - radius)).abs() +
          ((right[y] + 1 - x0) / dx - (.5 + radius)).abs();
      if (v < .2) topSpan += span(y);
      if (v >= .3 && v < .5) middleSpan += span(y);
    }
    roundOutline = aspect > .76 && aspect < 1.31 && ellipseError / dy < .135;
    // Only used after a toy prediction. Long narrow stems on their own
    // are not sufficient to classify an animal.
    longEars =
        aspect < .7 &&
        middleSpan > dy * .15 &&
        topSpan < middleSpan * .80 &&
        topSpan > dy * .055;
  }
  var count = 0;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final p = y * width + x, i = p * 4;
      final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
      final low = math.min(r, math.min(g, b)),
          high = math.max(r, math.max(g, b));
      final inside =
          (x >= left[y] && x <= right[y]) || (y >= top[x] && y <= bottom[x]);
      final index = (y + 1) * stride + x + 1;
      sums[index] =
          sums[index - 1] + sums[index - stride] - sums[index - stride - 1];
      if (rgba[i + 3] < 160 || !inside) continue;
      // Enclosed whites can be eyes or lettering. Weight high-contrast
      // strokes more heavily than flat fills when avoiding the subject.
      final enclosed =
          x >= left[y] && x <= right[y] && y >= top[x] && y <= bottom[x];
      if (low <= 245 || enclosed) sums[index]++;
      visible[p] = 1;
      count++;
      final delta = high - low;
      if (delta < 28 || high < 40) {
        palette[12 + (high ~/ 86)]++;
      } else {
        final hue = high == r
            ? (g - b) / delta
            : high == g
            ? 2 + (b - r) / delta
            : 4 + (r - g) / delta;
        palette[(hue * 2).round() % 12]++;
      }
      final tile = (4 * y ~/ height) * 4 + 4 * x ~/ width;
      void compare(int neighbor) {
        if (visible[neighbor] == 0) return;
        final j = 4 * neighbor;
        pairs[tile]++;
        if ((r - rgba[j]).abs() +
                (g - rgba[j + 1]).abs() +
                (b - rgba[j + 2]).abs() >=
            100) {
          edges[tile]++;
          sums[index] += 2;
        }
      }

      if (x > 0) compare(p - 1);
      if (y > 0) compare(p - width);
    }
  }
  if (count < 24) return result(PlayfulRarity.n);
  final occupied = [
    for (var i = 0; i < 16; i++)
      if (pairs[i] >= 12) i,
  ];
  if (occupied.isEmpty) return result(PlayfulRarity.n);
  var comparisons = 0, edgeCount = 0, detailedTiles = 0;
  for (final i in occupied) {
    comparisons += pairs[i];
    edgeCount += edges[i];
    if (edges[i] / pairs[i] >= .14) detailedTiles++;
  }
  final density = edgeCount / comparisons;
  final spread = detailedTiles / occupied.length;
  final colors = palette.where((n) => n >= count * .04).length;
  final hues = palette.take(12).where((n) => n >= count * .04).length;
  // Calibrated on 137 local drawings. A few sharp outlines alone should
  // not promote ordinary stickers into either of the two rare tiers.
  if (density >= .28 && spread >= .80 && hues >= 5) {
    return result(PlayfulRarity.ur);
  }
  if (spread >= .70 && (density >= .31 || (density >= .21 && colors >= 6))) {
    return result(PlayfulRarity.ssr);
  }
  if (density >= .20 || colors >= 5 || hues >= 3)
    return result(PlayfulRarity.sr);
  return result(density < .105 ? PlayfulRarity.n : PlayfulRarity.r);
}
