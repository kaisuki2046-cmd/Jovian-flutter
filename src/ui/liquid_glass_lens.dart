import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Distances in logical pixels, light direction in degrees and transmission
/// in percent. The same material can be applied to a pill or a circular lens.
typedef LiquidGlassOptics = ({
  double bevel,
  double thickness,
  double slope,
  double shade,
  double edgeWidth,
  double highlight,
  double blur,
  double dispersion,
  double direction,
  double refraction,
  double transmission,
});

/// Record only the part of a scene needed by the lens (or group of lenses).
ui.Image liquidGlassTexture(
  Size size,
  double blur,
  void Function(Canvas) paint, {
  double scale = 1,
}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  if (blur > 0) {
    canvas.saveLayer(
      Offset.zero & size,
      Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
          tileMode: TileMode.clamp,
        ),
    );
  }
  paint(canvas);
  if (blur > 0) canvas.restore();
  final picture = recorder.endRecording();
  final image = picture.toImageSync(
    (size.width * scale).ceil(),
    (size.height * scale).ceil(),
  );
  picture.dispose();
  return image;
}

// Optical profile adapted from VII-Cae/hyalite--liquid-glass (hyalite.js).
// MIT License
//
// Copyright (c) 2026 VII-Cae (VII)
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

// Follow the surface from the centre to the rim. The rate limit is on
// displacement, not on tilt. Above 1 the sample can reverse direction.
class _Profile {
  _Profile(double radius, LiquidGlassOptics tuning) {
    final bevel = math.min(
      tuning.bevel,
      math.max(1.0, radius.floorToDouble() - 1),
    );
    final thickness = tuning.thickness;
    final index = tuning.refraction;
    final slope = tuning.slope;
    final rim = tuning.highlight;
    final shade = tuning.shade;
    final edge = tuning.edgeWidth;
    final steps = (bevel * 4).ceil();
    final step = bevel / steps;
    var previous = 0.0;
    rings.add((depth: radius, shift: 0.0, tone: 0.0));
    for (var i = steps; i >= 0; i--) {
      final depth = i * step;
      final u = 1 - i / steps;
      // Derivative of a fourth-order superellipse. The optical path
      // follows the circular envelope, even at the steep outer lip.
      final angle = math.atan2(u * u * u, math.pow(1 - u * u * u * u, .75));
      final beta = math.asin(math.sin(angle) / index);
      final path = thickness + bevel * math.sqrt(1 - u * u);
      final shift = math.min(
        path * math.tan(angle - beta),
        previous + slope * step,
      );
      final gain = math.pow(
        math.max(.02, 1 + (previous - shift) / step),
        1 / 2.2,
      );
      final reflection = _fresnel(angle, beta, index);
      final light =
          rim * (reflection * .40 / 1.76 + math.pow(math.sin(angle), 44));
      final loss = shade * (1 - gain + reflection * .50 / .46);
      final tone = (light - loss) * math.exp(-2.5 * depth / edge);
      rings.add((depth: depth, shift: shift, tone: tone));
      peak = math.max(peak, shift);
      previous = shift;
    }
  }

  final rings = <({double depth, double shift, double tone})>[];
  double peak = 0;

  static double _fresnel(double a, double b, double index) {
    final c = math.cos(a), t = math.cos(b);
    final rs = (c - index * t) / (c + index * t);
    final rp = (index * c - t) / (index * c + t);
    return (rs * rs + rp * rp) / 2;
  }
}

// A capsule consists of straight spans and four quadrants. Each contour
// shares a single displacement and a single light intensity profile.
class LiquidGlassLens {
  final Size size;
  final LiquidGlassOptics tuning;
  LiquidGlassLens(this.size, this.tuning) {
    final radius = size.shortestSide / 2;
    final profile = _Profile(radius, tuning);
    final spread = tuning.dispersion;
    final direction = Offset.fromDirection(
      (tuning.direction - 90) * math.pi / 180,
    );
    final halfAxis = Offset(size.width / 2 - radius, size.height / 2 - radius);
    final center = size.center(Offset.zero);
    final positions = <Offset>[], samples = <Offset>[];
    final offsets = <Offset>[];
    final lighting = <Color>[];
    final indices = <int>[];
    const steps = 18;
    const count = 4 * (steps + 1);
    final normals = [
      for (var i = 0; i < count; i++)
        Offset.fromDirection((i - i ~/ (steps + 1)) * math.pi / (2 * steps)),
    ];
    for (final ring in profile.rings) {
      // The displacement is smooth away from the lip. Coarser geometry
      // there keeps the three cached colour passes small.
      if (ring.depth > 3 && ring.depth < radius && ring.depth % 1 != 0)
        continue;
      for (var i = 0; i < count; i++) {
        final quadrant = i ~/ (steps + 1);
        final normal = normals[i];
        final arc =
            center +
            Offset(
              quadrant == 0 || quadrant == 3 ? halfAxis.dx : -halfAxis.dx,
              quadrant < 2 ? halfAxis.dy : -halfAxis.dy,
            );
        final p = arc + normal * (radius - ring.depth);
        final j = positions.length;
        positions.add(p);
        samples.add(p - normal * ring.shift);
        if (spread > 0 && profile.peak > 0) {
          offsets.add(normal * (spread * ring.shift / profile.peak));
        }
        final facing = normal.dx * direction.dx + normal.dy * direction.dy;
        final tone = ring.tone < 0
            ? ring.tone
            : ring.tone * (facing > 0 ? .78 * facing : -.30 * facing);
        lighting.add(
          (tone > 0 ? Colors.white : Colors.black).withValues(
            alpha: tone.abs().clamp(0.0, 1.0),
          ),
        );
        if (j >= count) {
          final next = i == count - 1 ? j - i : j + 1;
          indices.addAll([j - count, j, next, next, next - count, j - count]);
        }
      }
    }
    _surface = ui.Vertices(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: offsets.isEmpty ? samples : null,
      colors: lighting,
      indices: indices,
    );
    if (offsets.isNotEmpty) {
      for (final channel in const [
        Color(0xffff0000),
        Color(0xff00ff00),
        Color(0xff0000ff),
      ]) {
        final scale = 1.0 - _channels.length;
        _channels.add(
          ui.Vertices(
            ui.VertexMode.triangles,
            positions,
            textureCoordinates: [
              for (var i = 0; i < samples.length; i++)
                samples[i] + offsets[i] * scale,
            ],
            colors: List.filled(samples.length, channel),
            indices: indices,
          ),
        );
      }
    }
  }

  void paint(Canvas canvas, ui.ImageShader texture, {double focus = 0}) {
    final bounds = Offset.zero & size;
    final lens = RRect.fromRectAndRadius(
      bounds,
      Radius.circular(size.shortestSide / 2),
    );
    canvas.save();
    canvas.clipRRect(lens);

    _draw(canvas, size, texture, tuning.transmission / 100);
    // Restrict the moving highlight to the outer hairline.
    final peak = .12 + .55 * focus;
    final direction = Offset.fromDirection(
      (tuning.direction - 90) * math.pi / 180,
    );
    final start = Alignment(direction.dx, direction.dy);
    canvas.drawRRect(
      lens,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = Colors.white.withValues(
          alpha: (tuning.highlight * .52).clamp(0, 1),
        )
        ..shader = LinearGradient(
          begin: start,
          end: -start,
          colors: const [
            Color(0x72ffffff),
            Color(0xe0ffffff),
            Color(0x37ffffff),
            Color(0x1affffff),
            Color(0xb0ffffff),
          ],
          stops: [0, peak, peak + .12, .84, 1],
        ).createShader(bounds),
    );
    canvas.restore();
  }

  late final ui.Vertices _surface;
  final _channels = <ui.Vertices>[];

  void _draw(
    Canvas canvas,
    Size size,
    ui.ImageShader texture,
    double transmission,
  ) {
    final opacity = Colors.white.withValues(alpha: transmission);
    if (_channels.isEmpty) {
      canvas.drawVertices(
        _surface,
        BlendMode.dstOver,
        Paint()
          ..color = opacity
          ..shader = texture,
      );
      return;
    }
    // Isolate additive RGB recombination from the page. Colour separation
    // vanishes with the displacement, so the centre stays in register.
    canvas.saveLayer(Offset.zero & size, Paint()..color = opacity);
    final paint = Paint()
      ..shader = texture
      ..blendMode = BlendMode.plus;
    for (final channel in _channels) {
      canvas.drawVertices(channel, BlendMode.modulate, paint);
    }
    canvas.drawVertices(_surface, BlendMode.dst, Paint());
    canvas.restore();
  }

  void dispose() {
    _surface.dispose();
    for (final channel in _channels) {
      channel.dispose();
    }
  }
}
