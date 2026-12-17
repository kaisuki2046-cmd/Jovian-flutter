import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

enum PlayfulRarity {
  r('R', '轮廓简洁，花纹较少'),
  sr('SR', '有辨识度的配色或局部纹样'),
  ssr('SSR', '花纹丰富，细节分布在多处'),
  ur('UR', '密集纹样和多层配色同时突出');

  const PlayfulRarity(this.label, this.description);
  final String label;
  final String description;
}

Future<PlayfulRarity> readDrawingRarity(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(
    png,
    targetWidth: 96,
    targetHeight: 96,
  );
  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;
    try {
      final bytes = await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      if (bytes == null) throw StateError('无法读取手绘像素');
      return classifyDrawingRarity(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        image.width,
        image.height,
      );
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

/// Count repeated internal edges and meaningful color groups. The transparent
/// silhouette and exterior paper are ignored. White inside printed patterns
/// still counts, including on genuinely black-and-white objects.
PlayfulRarity classifyDrawingRarity(Uint8List rgba, int width, int height) {
  final palette = List<int>.filled(15, 0);
  final pairs = List<int>.filled(16, 0);
  final edges = List<int>.filled(16, 0);
  final visible = Uint8List(width * height);
  final left = List.filled(height, width), right = List.filled(height, -1);
  final top = List.filled(width, height), bottom = List.filled(width, -1);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = 4 * (y * width + x);
      if (rgba[i + 3] < 160 ||
          math.min(rgba[i], math.min(rgba[i + 1], rgba[i + 2])) > 245)
        continue;
      left[y] = math.min(left[y], x);
      right[y] = x;
      top[x] = math.min(top[x], y);
      bottom[x] = y;
    }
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
      if (rgba[i + 3] < 160 || !inside) continue;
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
        }
      }

      if (x > 0) compare(p - 1);
      if (y > 0) compare(p - width);
    }
  }
  if (count < 24) return PlayfulRarity.r;
  final occupied = [
    for (var i = 0; i < 16; i++)
      if (pairs[i] >= 12) i,
  ];
  if (occupied.isEmpty) return PlayfulRarity.r;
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
  if (density >= .28 && spread >= .75 && hues >= 5) return PlayfulRarity.ur;
  if (density >= .16 && spread >= .45) return PlayfulRarity.ssr;
  if (density >= .075 || colors >= 3) return PlayfulRarity.sr;
  return PlayfulRarity.r;
}
