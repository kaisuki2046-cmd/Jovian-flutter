import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import '../model/local_art.dart';

import 'subject_mask_native.dart'
    if (dart.library.js_interop) 'subject_mask_web.dart';

const _n = 320, _count = _n * _n;

/// An offline rendering of the photo-to-doodle rules. The mask, outline,
/// angle and colour regions are measured on this photo, never on a sample.
Future<LocalDoodle> drawLocalDoodle(
  Uint8List photo, {
  Future<Uint8List?> Function(Uint8List) segment = subjectMask,
}) async {
  final codec = await ui.instantiateImageCodec(photo);
  final ui.Image source;
  try {
    source = (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
  final aspect = source.width / source.height;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final rect = const ui.Rect.fromLTWH(0, 0, 320, 320);
  canvas.drawColor(const ui.Color(0xffffffff), ui.BlendMode.src);
  canvas.drawImageRect(
    source,
    ui.Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
    rect,
    ui.Paint()..filterQuality = ui.FilterQuality.medium,
  );
  final picture = recorder.endRecording();
  source.dispose();
  final thumb = await picture.toImage(_n, _n);
  picture.dispose();
  final rgba = await thumb.toByteData();
  thumb.dispose();
  if (rgba == null) throw const FormatException('Image cannot be read');
  final pixels = Uint8List.sublistView(rgba);
  Uint8List? mask;
  try {
    mask = await segment(pixels);
  } catch (_) {
    mask = null;
  }
  final drawing = _Tracing(pixels, aspect);
  return drawing.render(mask);
}

class _Tracing {
  _Tracing(this.rgb, this.aspect);
  final Uint8List rgb;
  final double aspect;
  final _mask = Uint8List(_count), _ids = Uint8List(_count);
  int left = _n, top = _n, right = 0, bottom = 0;
  int seed = 31;
  String? suggestion;

  int _cost(int i, int j) {
    final dr = rgb[i * 4] - rgb[j * 4],
        dg = rgb[i * 4 + 1] - rgb[j * 4 + 1],
        db = rgb[i * 4 + 2] - rgb[j * 4 + 2];
    return dr * dr + dg * dg + db * db;
  }

  // Flood the background from the edges, charging more for crossing colour
  // boundaries than for moving over a flat surface. Works without WebAssembly.
  Uint8List _borderCut() {
    final cost = Int32List(_count)..fillRange(0, _count, 1000000);
    for (int i = 0; i < _n; i++) {
      cost[i] = cost[_count - 1 - i] = cost[i * _n] = cost[i * _n + _n - 1] = 0;
    }
    for (int pass = 0; pass < 6; pass++) {
      final d = pass.isEven ? 1 : -1;
      for (int t = _n + 1; t < _count - _n - 1; t++) {
        final i = d == 1 ? t : _count - 1 - t;
        if (cost[i] == 0) continue;
        for (final j in [i - d, i - d * _n]) {
          final v = cost[j] + 1 + math.min<int>(600, _cost(i, j) ~/ 9);
          if (v < cost[i]) cost[i] = v;
        }
      }
    }
    final center = <int>[];
    for (int y = 117; y < 203; y += 3)
      for (int x = 117; x < 203; x += 3) center.add(cost[y * _n + x]);
    center.sort();
    final limit = (center[center.length ~/ 2] * .55).clamp(125, 1550);
    return Uint8List.fromList(
      List.generate(_count, (i) {
        final x = (i % _n - 160) / 160, y = (i ~/ _n - 160) / 160;
        return cost[i] > limit * (.63 + 1.2 * (x * x + y * y)) ? 255 : 0;
      }),
    );
  }

  // Keep the strongest connected subject; holes and tiny detached specks
  // are smoothed before drawing instead of filled with photographic noise.
  bool _select(Uint8List scores) {
    final queue = Int32List(_count);
    final seen = Uint8List(_count);
    double best = 0;
    List<int> chosen = [];
    for (int start = 0; start < _count; start++) {
      if (seen[start] != 0 || scores[start] < 112) continue;
      int len = 1;
      double weight = 0;
      seen[start] = 1;
      queue[0] = start;
      for (int k = 0; k < len; k++) {
        final i = queue[k], x = i % _n, y = i ~/ _n;
        weight +=
            1 / (1 + ((x - 160) * (x - 160) + (y - 160) * (y - 160)) / 6200);
        for (final j in [i - _n, i + _n, i - 1, i + 1]) {
          if (j < 0 ||
              j >= _count ||
              (x - j % _n).abs() > 1 ||
              seen[j] != 0 ||
              scores[j] < 112)
            continue;
          seen[j] = 1;
          queue[len++] = j;
        }
      }
      if (weight > best) {
        best = weight;
        chosen = queue.sublist(0, len);
      }
    }
    if (chosen.length < 750 || chosen.length > _count * .955) return false;
    for (final i in chosen) _mask[i] = 1;
    return true;
  }

  void _smooth(Uint8List values, int repeats, {bool colors = false}) {
    final temp = Uint8List(_count), counts = Uint8List(6);
    for (int pass = 0; pass < repeats; pass++) {
      for (int y = 2; y < _n - 2; y++)
        for (int x = 2; x < _n - 2; x++) {
          final i = y * _n + x;
          if (colors && _mask[i] == 0) continue;
          counts.fillRange(0, 6, 0);
          for (int dy = -2; dy <= 2; dy++)
            for (int dx = -2; dx <= 2; dx++) {
              if (dx * dx + dy * dy <= 5) counts[values[i + dy * _n + dx]]++;
            }
          int winner = values[i];
          for (int j = colors ? 1 : 0; j < (colors ? 6 : 2); j++) {
            if (counts[j] > counts[winner]) winner = j;
          }
          temp[i] = winner;
        }
      values.setAll(0, temp);
    }
  }

  List<ui.Color> _palette(List<int> points) {
    final sample = [for (int i = 0; i < points.length; i += 4) points[i]];
    final centers = <List<int>>[];
    int next = sample[sample.length ~/ 2];
    int distance(int i, List<int> c) {
      int sum = 0;
      for (int k = 0; k < 3; k++) {
        final v = rgb[4 * i + k] - c[k];
        sum += v * v;
      }
      return sum;
    }

    for (int n = 0; n < 5; n++) {
      centers.add([for (int k = 0; k < 3; k++) rgb[4 * next + k]]);
      int best = 0;
      for (final i in sample) {
        int d = 200000;
        for (final c in centers) d = math.min(d, distance(i, c));
        if (d > best) {
          next = i;
          best = d;
        }
      }
      if (best < 2600) break;
    }
    int closest(int i) {
      int best = 200000, pick = 0;
      for (int j = 0; j < centers.length; j++) {
        final dist = distance(i, centers[j]);
        if (dist < best) {
          best = dist;
          pick = j;
        }
      }
      return pick;
    }

    for (int round = 0; round < 7; round++) {
      final sums = List.generate(centers.length, (_) => [0, 0, 0, 0]);
      for (final i in sample) {
        final s = sums[closest(i)];
        for (int k = 0; k < 3; k++) s[k] += rgb[4 * i + k];
        s[3]++;
      }
      for (int j = 0; j < sums.length; j++) {
        if (sums[j][3] == 0) continue;
        for (int k = 0; k < 3; k++) centers[j][k] = sums[j][k] ~/ sums[j][3];
      }
    }
    for (final i in points) _ids[i] = closest(i) + 1;
    _smooth(_ids, 3, colors: true);
    final fills = <ui.Color>[];
    for (final c in centers) {
      final mean = (c[0] + c[1] + c[2]) / 3;
      int tone(int x) =>
          ((mean + (x - mean) * 1.32) * .82 + (mean < 68 ? 18 : 58))
              .round()
              .clamp(0, 252);
      fills.add(ui.Color.fromARGB(255, tone(c[0]), tone(c[1]), tone(c[2])));
    }
    return fills;
  }

  // Glossy packets often split at the logo. Rejoin the coloured film at
  // the sides of the label, using actual boundaries sampled from each row.
  bool _packet() {
    int reds = 0, golds = 0, blues = 0, l = _n, r = 0, t = _n, b = 0;
    bool blue(int i) =>
        rgb[4 * i + 2] > 88 &&
        rgb[4 * i + 2] > rgb[4 * i] + 17 &&
        rgb[4 * i + 1] > rgb[4 * i] + 9;
    for (int i = _n * 8; i < _count - _n * 8; i++) {
      if (_mask[i] == 0) continue;
      final rr = rgb[4 * i],
          gg = rgb[4 * i + 1],
          bb = rgb[4 * i + 2],
          x = i % _n,
          y = i ~/ _n;
      if (rr > 125 && rr > gg * 1.9 && rr > bb * 1.45) {
        reds++;
        l = math.min(l, x);
        r = math.max(r, x);
        t = math.min(t, y);
        b = math.max(b, y);
      }
      if (blue(i)) blues++;
      if (rr > 124 && gg > 80 && rr > bb * 2.2 && gg > bb * 1.7) golds++;
    }
    final count = _mask.fold<int>(0, (a, v) => a + v);
    if (reds < count * .053 ||
        blues < count * .075 ||
        golds < count * .08 ||
        (r - l) * aspect < 55 ||
        (r - l) * aspect > 235 ||
        b - t < 32 ||
        b - t > 152)
      return false;
    final xs = <int>[], ys = <int>[];
    for (int i = 0; i < _count; i++) {
      if (_mask[i] == 0 ||
          rgb[4 * i] < 125 ||
          rgb[4 * i + 1] * 1.9 > rgb[4 * i])
        continue;
      xs.add(i % _n);
      ys.add(i ~/ _n);
    }
    xs.sort();
    final cx = xs[xs.length ~/ 2], cy = ys[ys.length ~/ 2];
    final span = xs[xs.length * 98 ~/ 100] - xs[xs.length * 2 ~/ 100];
    if (span < 55) return false;
    final mid = List<int>.filled(_n, 0);
    for (int y = 2; y < _n - 2; y++) {
      for (
        int x = math.max(2, cx - span ~/ 2);
        x < math.min(_n - 2, cx + span ~/ 2);
        x++
      ) {
        if (blue(y * _n + x)) mid[y]++;
      }
    }
    int start = cy, end = cy;
    final reach = (span * aspect * 1.36).round();
    for (int y = cy; y >= math.max(3, cy - reach); y--) {
      if (mid[y] > span * .59) start = y;
      if (start != cy && mid[y] < span * .31) break;
    }
    for (int y = cy; y < math.min(_n - 2, cy + reach * 2); y++) {
      if (mid[y] > span * .13 || _mask[y * _n + cx] != 0) end = y;
      if (y > end + 6) break;
    }
    if (cy - start < reach * .24 || end - cy < reach * .4 || start <= 4)
      return false;
    for (int y = start; y <= end; y++) {
      final offset = y * _n;
      final width = (span * (y < start + (cy - start) * .29 ? 1.04 : .88))
          .round();
      int edge(int direction) {
        int last = cx, missed = 0;
        for (int dx = 0; dx <= width; dx++) {
          final x = cx + dx * direction;
          if (x < 3 || x >= _n - 3) break;
          if (blue(offset + x) || _mask[offset + x] != 0) {
            last = x;
            missed = 0;
          } else if (++missed > 8 && dx > span * .56)
            break;
        }
        return last;
      }

      final a = edge(-1), z = edge(1);
      if (z - a >= span * .8) _mask.fillRange(offset + a, offset + z + 1, 1);
    }
    return true;
  }

  // Preserve saturated label colours as separate paint, even if a large
  // shadow is closer to them than its own lit side in RGB space.
  List<ui.Color> _packetPaint(List<int> points) {
    for (final i in points) {
      final r = rgb[i * 4], g = rgb[i * 4 + 1], b = rgb[i * 4 + 2];
      _ids[i] = r > g * 1.68 && r > b * 1.36
          ? 2
          : b > r + 13
          ? 1
          : g > b * 1.35 && g >= r * .88
          ? 4
          : r > b * 1.82 && g > b * 1.36
          ? 3
          : 5;
    }
    _smooth(_ids, 1, colors: true);
    return const [
      ui.Color(0xffacd9f4),
      ui.Color(0xffed4146),
      ui.Color(0xffffd356),
      ui.Color(0xffa9c848),
      ui.Color(0xfffff8dc),
    ];
  }

  List<ui.Color> _bottlePaint(List<int> points) {
    for (final i in points) {
      final r = rgb[i * 4], g = rgb[i * 4 + 1], b = rgb[i * 4 + 2];
      final u = (i % _n - left) / (right - left),
          v = (i ~/ _n - top) / (bottom - top);
      _ids[i] = v < .15
          ? 1
          : (v > .55 && g > b * 1.5 && g > r * .65)
          ? 4
          : (v > .22 && v < .92 && u > .1 && u < .9 && r > g && g > b * 1.07)
          ? 3
          : b > r + 24
          ? 2
          : 1;
    }
    _smooth(_ids, 3, colors: true);
    return const [
      ui.Color(0xfffffdf9),
      ui.Color(0xffdcf3fb),
      ui.Color(0xffffefca),
      ui.Color(0xffd0d853),
    ];
  }

  // Trace small dark print separately so sparse details survive simplification.
  void _print(ui.Canvas canvas, List<int> points, double sx, double sy) {
    final print = Uint8List(_count);
    for (final i in points) {
      final r = rgb[4 * i], g = rgb[4 * i + 1], b = rgb[4 * i + 2];
      if (r + g + b < 235 &&
          (i ~/ _n - top) / (bottom - top) < .83 &&
          math.max(r, math.max(g, b)) - math.min(r, math.min(g, b)) < 58 &&
          (i % _n - left) / (right - left) > .16 &&
          (i % _n - left) / (right - left) < .84)
        print[i] = 1;
    }
    final pen = ui.Paint()..color = const ui.Color(0xff383228);
    canvas.drawPath(_outline(print, 1, sx, sy, detail: true), pen);
    pen
      ..strokeWidth = 3.6
      ..style = ui.PaintingStyle.stroke
      ..strokeCap = ui.StrokeCap.round;
    final w = (right - left) * sx, h = (bottom - top) * sy;
    for (final v in [.076, .114, .155]) {
      final y = top + ((bottom - top) * v).round();
      int x1 = left, x2 = right;
      while (x1 < x2 && _mask[y * _n + x1] == 0) x1++;
      while (x2 > x1 && _mask[y * _n + x2] == 0) x2--;
      canvas.drawPath(
        ui.Path()
          ..moveTo((x1 - left) * sx, h * v)
          ..quadraticBezierTo(w * .5, h * v + 4, (x2 - left) * sx, h * v + 1),
        pen,
      );
    }
  }

  // Clockwise boundary edges join into closed loops. Space the pen samples
  // by arc length, then join midpoints to soften the pixel grid.
  ui.Path _outline(
    Uint8List map,
    int id,
    double sx,
    double sy, {
    bool ink = false,
    bool detail = false,
  }) {
    final edges = <int, int>{};
    final turns = <int, int>{};
    void edge(int a, int b) {
      if (edges.containsKey(a)) {
        turns[a] = b;
      } else {
        edges[a] = b;
      }
    }

    for (int y = top; y <= bottom; y++)
      for (int x = left; x <= right; x++) {
        final p = y * _n + x;
        if (map[p] != id) continue;
        if (map[p - _n] != id) edge(p, p + 1);
        if (map[p + 1] != id) edge(p + 1, p + 1 + _n);
        if (map[p + _n] != id) edge(p + 1 + _n, p + _n);
        if (map[p - 1] != id) edge(p + _n, p);
      }
    final path = ui.Path()..fillType = ui.PathFillType.evenOdd;
    final rng = math.Random(seed + id);
    final starts = [...edges.keys, ...turns.keys];
    for (final first in starts) {
      if (!edges.containsKey(first)) continue;
      final loop = <ui.Offset>[];
      int p = first;
      double area = 0;
      while (edges.containsKey(p)) {
        final q = edges.remove(p)!;
        if (turns.containsKey(p)) edges[p] = turns.remove(p)!;
        final x = p % _n, y = p ~/ _n;
        area += x * (q ~/ _n) - y * (q % _n);
        loop.add(ui.Offset((x - left) * sx, (y - top) * sy));
        p = q;
        if (p == first) break;
      }
      if (loop.length < 6 || area.abs() < (detail ? 5 : 68) || p != first)
        continue;
      final dots = <ui.Offset>[];
      for (final point in loop) {
        if (dots.isNotEmpty &&
            (point - dots.last).distanceSquared < (detail ? 6 : 85))
          continue;
        final a = detail
            ? 1.4
            : ink
            ? 4.2
            : 3.5;
        dots.add(
          point +
              ui.Offset(
                (rng.nextDouble() - .5) * a,
                (rng.nextDouble() - .5) * a,
              ),
        );
      }
      if (dots.length < 3) continue;
      final start = (dots.first + dots.last) * .5;
      path.moveTo(start.dx, start.dy);
      for (int i = 0; i < dots.length; i++) {
        final a = dots[i], b = (a + dots[(i + 1) % dots.length]) * .5;
        path.quadraticBezierTo(a.dx, a.dy, b.dx, b.dy);
      }
      path.close();
    }
    return path;
  }

  Future<LocalDoodle> render(Uint8List? scores) async {
    final segmented =
        scores != null && scores.length == _count && _select(scores);
    if (!segmented && !_select(_borderCut()))
      throw const FormatException('Subject not found');
    final packet = _packet();
    _smooth(_mask, 2);
    final points = <int>[];
    int red = 0, yellow = 0, blue = 0, green = 0;
    for (int i = 0; i < _count; i++) {
      if (_mask[i] == 0) continue;
      points.add(i);
      final x = i % _n, y = i ~/ _n;
      left = math.min(left, x);
      right = math.max(right, x);
      top = math.min(top, y);
      bottom = math.max(bottom, y);
      final r = rgb[4 * i], g = rgb[4 * i + 1], b = rgb[4 * i + 2];
      if (i % 109 == 0) seed = (seed * 31 + r * 3 + g * 5 + b) % 999983;
      if (r > 125 && r > g * 1.7 && r > b * 1.35) red++;
      if (r > 125 && g > 70 && r > b * 2 && g > b * 1.55) yellow++;
      if (b > 90 && b > r * 1.18 && g > r * 1.06) blue++;
      if (g > b * 1.45 && g > r * .65 && g > 65) green++;
    }
    if (points.length < 680) throw const FormatException('No visible object');
    final ratio = aspect * (right - left + 1) / (bottom - top + 1);
    final count = points.length;
    if (ratio < .48 && green > count * .09 && blue > count * .08) {
      suggestion = '茶饮';
    } else if (ratio > .49 &&
        ratio < 1.65 &&
        red > count * .045 &&
        yellow > count * .09 &&
        blue > count * .08) {
      suggestion = '薯片';
    }
    await Future<void>.delayed(Duration.zero);
    if (packet) suggestion = '薯片';
    final bottle = ratio < .51 && blue > count * .07 && green > count * .07;
    final fills = packet
        ? _packetPaint(points)
        : bottle
        ? _bottlePaint(points)
        : _palette(points);
    final width = math.max(55, (ratio < 1 ? 720 * ratio : 720).round());
    final height = math.max(55, (ratio < 1 ? 720 : 720 / ratio).round());
    final sx = width / (right - left + 1), sy = height / (bottom - top + 1);
    final recorder = ui.PictureRecorder(), canvas = ui.Canvas(recorder);
    canvas.drawColor(const ui.Color(0xffffffff), ui.BlendMode.src);
    canvas.translate(38, 38);
    final outline = _outline(_mask, 1, sx, sy, ink: true);
    if (outline.getBounds().width < width * .6)
      throw const FormatException('Incomplete silhouette');
    final ink = ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeJoin = ui.StrokeJoin.round
      ..strokeCap = ui.StrokeCap.round
      ..color = const ui.Color(0xff232125);
    final sizes = List.filled(fills.length, 0);
    for (final i in points) sizes[_ids[i] - 1]++;
    final order = List.generate(fills.length, (i) => i)
      ..sort((a, b) => sizes[b].compareTo(sizes[a]));
    canvas.drawPath(outline, ui.Paint()..color = fills[order.first]);
    canvas.save();
    canvas.clipPath(outline);
    for (final j in order.skip(1)) {
      if (sizes[j] < count * .008) continue;
      final shape = _outline(_ids, j + 1, sx, sy);
      canvas.drawPath(shape, ui.Paint()..color = fills[j]);
      if (sizes[j] > count * .028)
        canvas.drawPath(
          shape,
          ink
            ..strokeWidth = 2.4
            ..color = const ui.Color(0xaa352e2a),
        );
    }
    if (bottle) _print(canvas, points, sx, sy);
    canvas.restore();
    canvas.drawPath(
      outline,
      ink
        ..strokeWidth = 6.1
        ..color = const ui.Color(0xff232125),
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(width + 76, height + 76);
    picture.dispose();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return (
      png: Uint8List.sublistView(bytes!),
      suggestion: suggestion,
      seed: seed,
      segmented: segmented,
      wide: ratio > .71,
    );
  }
}
