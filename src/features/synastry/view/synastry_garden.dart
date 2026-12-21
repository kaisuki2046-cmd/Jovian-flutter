part of 'synastry_night_scene.dart';

/// The background stays below the portraits, controls and navigation bar.
class SynastryPlayfulGarden extends StatelessWidget {
  const SynastryPlayfulGarden({
    super.key,
    required this.clock,
    required this.artwork,
  });
  final GlobalKey artwork;

  static const asset = 'src/features/synastry/assets/playful-garden.png';
  static const wideAsset =
      'src/features/synastry/assets/playful-garden-wide.png';

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    final dock = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, bounds) {
        final height = math.max(0.0, bounds.maxHeight - dock);
        final wide = bounds.maxWidth >= height;
        // Crop only the outer stars on square screens.
        final width = wide
            ? math.max(bounds.maxWidth, height * 1.5)
            : bounds.maxWidth;
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xff100e23)),
            Positioned(
              bottom: dock,
              left: 0,
              right: 0,
              height: height,
              child: const RepaintBoundary(
                child: CustomPaint(
                  key: ValueKey('synastry-garden-dusk'),
                  painter: _GardenDusk(),
                  isComplex: true,
                ),
              ),
            ),
            Positioned(
              left: (bounds.maxWidth - width) / 2,
              top: 0,
              width: width,
              height: height,
              child: Image.asset(
                wide ? wideAsset : asset,
                key: ValueKey(wide),
                excludeFromSemantics: true,
                fit: BoxFit.fill,
                frameBuilder: (context, child, frame, _) {
                  if (frame == null) {
                    return const CustomPaint(painter: SynastryNightSky());
                  }
                  if (child is! RawImage || child.image == null) return child;
                  return _GardenArtwork(
                    key: ObjectKey(child.image),
                    artwork: artwork,
                    image: child.image!,
                    wide: wide,
                    clock: clock,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// Only these two moving discs take taps above the pond. Resolve the position
// against the painted canvas so rotation, cropping and the dock stay in sync.
class SynastryMoonTargets extends StatelessWidget {
  const SynastryMoonTargets({super.key, required this.artwork});
  final GlobalKey artwork;

  @override
  Widget build(BuildContext context) {
    _Moon? target(Offset local, {bool dodge = false}) {
      final surface = artwork.currentContext?.findRenderObject();
      if (surface is! RenderCustomPaint) return null;
      final painter = surface.painter;
      if (painter is! _GardenPainter || !painter.clock.isAnimating) return null;
      final area = context.findRenderObject()! as RenderBox;
      final point = surface.globalToLocal(area.localToGlobal(local));
      final size = surface.size;
      final phase = painter.clock.value * _tau;
      for (final moon in painter.rig.interactiveMoons) {
        final center = moon.center(size, phase);
        final r = moon.radius * moon.unit(size);
        if ((point - center).distance > math.max(23.0, r + 3)) continue;
        if (dodge) {
          final bounds =
              surface.globalToLocal(area.localToGlobal(Offset.zero)) &
              area.size;
          moon.dodge(point, center, bounds.intersect(Offset.zero & size), r);
        }
        return moon;
      }
      return null;
    }

    return Listener(
      onPointerDown: (event) => target(event.localPosition, dodge: true),
      child: CustomPaint(painter: _MoonHitTest((p) => target(p) != null)),
    );
  }
}

class _MoonHitTest extends CustomPainter {
  const _MoonHitTest(this.contains);
  final bool Function(Offset) contains;
  @override
  bool hitTest(Offset position) => contains(position);
  @override
  void paint(Canvas canvas, Size size) {}
  @override
  bool shouldRepaint(_MoonHitTest old) => false;
}

// Continue the light from the pond out into the same indigo and speckled
// night sky as the top of the painting. The dock meets the outermost colour.
class _GardenDusk extends CustomPainter {
  const _GardenDusk();
  static const centreY = .47;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width, h = size.height;
    canvas.save();
    canvas.scale(w * .68, h * (1 - centreY));
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 1 / .68, 1 / (1 - centreY)),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(.5 / .68, centreY / (1 - centreY)),
          1,
          const [
            Color(0xffffecd0),
            Color(0xffffc4dc),
            Color(0xffc49bd5),
            Color(0xff9275b9),
            Color(0xff665795),
            Color(0xff403661),
            Color(0xff221f3a),
            Color(0xff141229),
            Color(0xff100e23),
          ],
          const [0, .33, .52, .65, .76, .85, .93, .976, 1],
        ),
    );
    canvas.restore();
    final r = math.Random(817).nextDouble;
    for (var i = 0; i < 2; i++) {
      canvas.drawPoints(
        ui.PointMode.points,
        List.generate(4200, (_) => Offset(w * r(), h * (.56 + .44 * r()))),
        _pen(i == 0 ? const Color(0x2316112e) : const Color(0x1afff8ec), .7),
      );
    }
    for (var i = 0; i < 260; i++) {
      final p = Offset(w * r(), h * (.63 + .36 * r()));
      final color = const [
        _paper,
        Color(0xffff819b),
        Color(0xffb5baff),
        _light,
      ][i % 4];
      if (i % 23 == 0) _wash(canvas, p, 4, 4, color.withValues(alpha: .26));
      canvas.drawCircle(
        p,
        i % 23 == 0 ? 1.2 : .24 + .52 * r(),
        Paint()..color = color.withValues(alpha: .25 + .57 * r()),
      );
    }
  }

  @override
  bool shouldRepaint(_GardenDusk oldDelegate) => false;
}

double _ramp(double start, double end, double x) {
  final u = ((x - start) / (end - start)).clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

// A short, gravity-driven hop with a quiet interval between landings.
double _hop(double phase) {
  final u = (phase / _tau) % 1 / .42;
  return u >= 1 ? 0 : 4 * u * (1 - u);
}

// Share the image shader and the four or five disc meshes across frames.
// A change of illustration replaces this keyed widget and releases them.
class _GardenArtwork extends StatefulWidget {
  const _GardenArtwork({
    super.key,
    required this.image,
    required this.artwork,
    required this.wide,
    required this.clock,
  });

  final ui.Image image;
  final GlobalKey artwork;
  final bool wide;
  final Animation<double> clock;

  @override
  State<_GardenArtwork> createState() => _GardenArtworkState();
}

class _GardenArtworkState extends State<_GardenArtwork>
    with TickerProviderStateMixin {
  late final rig = _GardenRig(widget.image, widget.wide, this);

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: widget.artwork,
    child: CustomPaint(
      key: const ValueKey('synastry-garden-motion'),
      painter: _GardenPainter(rig, widget.clock),
      willChange: true,
    ),
  );

  @override
  void dispose() {
    rig.dispose();
    super.dispose();
  }
}

class _GardenPainter extends CustomPainter {
  _GardenPainter(this.rig, this.clock)
    : super(
        repaint: Listenable.merge([
          clock,
          for (final moon in rig.interactiveMoons) moon.bounce,
        ]),
      );

  final _GardenRig rig;
  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final phase = clock.value * _tau;
    final paint = Paint()..shader = rig.shader;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    rig.draw(canvas, size, phase, paint);
    for (final moon in rig.interactiveMoons) {
      moon.cover(canvas, size, paint);
    }
    for (final moon in rig.moons) {
      moon.draw(canvas, size, phase, paint);
    }
    _pollen(canvas, size, phase);
    _glimmer(canvas, size, phase);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GardenPainter old) =>
      old.rig != rig || old.clock != clock;
}

// Coordinates are relative to the two original paintings. The sky stays
// fixed. The stalks pivot from their roots, and clusters of flowers take
// turns rising out of the meadow. Shared joints leave no cut edges.
class _GardenRig {
  _GardenRig(ui.Image image, this.wide, TickerProvider vsync)
    : shader = ui.ImageShader(
        image,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.medium,
      ),
      moons = wide
          ? [
              _Moon(image, 1411, 90, 65, 2, skySample: const Offset(510, 65)),
              _Moon(
                image,
                1558,
                205,
                77,
                -4,
                skySample: const Offset(145, 295),
              ),
              _Moon(image, 203, 134, 37, -3),
              _Moon(image, 1740, 164, 29, 4),
              _Moon(image, 225, 305, 34, 5),
            ]
          : [
              _Moon(
                image,
                649,
                102,
                66,
                2,
                skySample: const Offset(190, 165),
                sampleScale: .89,
              ),
              _Moon(image, 787, 304, 76, -4, skySample: const Offset(135, 270)),
              _Moon(image, 88, 210, 25, -3),
              _Moon(image, 837, 448, 19, 4),
            ] {
    for (final moon in interactiveMoons) {
      moon.bounce = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 740),
        value: 1,
      );
    }
    var vertex = 0, index = 0;
    for (var j = 0; j <= _rows; j++) {
      for (var i = 0; i <= _cols; i++) {
        final x = i / _cols, y = j / _rows;
        _uv[vertex * 2] = image.width * x;
        _uv[vertex * 2 + 1] = image.height * y;
        final middle = _ramp(.12, .49, math.min(x, 1 - x));
        final lift = wide ? .076 : .081 + .059 * middle;
        final rise = _ramp(wide ? .49 : .51 - .18 * middle, .78, y);
        final gather = math.sin(x * _tau) * (wide ? .016 : .033);
        final u = x + gather * _ramp(.59, .84, y);
        final v = y * .99 - lift * rise;
        _rest[vertex * 2] = u;
        _rest[vertex * 2 + 1] = v;
        // Feather the meadow into the sky along an arc. The central flowers
        // stay lit longer than those at the edges. Never tint the sky above.
        final dx = (u - .5) * (wide ? .51 : .46);
        final dy = math.max(0.0, v - _GardenDusk.centreY);
        final fade =
            _ramp(.235, .376, math.sqrt(dx * dx + dy * dy)) *
            _ramp(.47, .64, v);
        _colors[vertex] = ((255 * (1 - fade)).round() << 24) | 0x00ffffff;
        if (i < _cols && j < _rows) {
          final below = vertex + _cols + 1;
          _indices[index++] = vertex;
          _indices[index++] = below;
          _indices[index++] = vertex + 1;
          _indices[index++] = vertex + 1;
          _indices[index++] = below;
          _indices[index++] = below + 1;
        }
        vertex++;
      }
    }
  }

  final bool wide;
  final ui.ImageShader shader;
  final List<_Moon> moons;
  late final interactiveMoons = moons
      .where((m) => m.sky != null)
      .toList(growable: false);
  static const _cols = 40, _rows = 36;
  static const _count = (_cols + 1) * (_rows + 1) * 2;
  final _xy = Float32List(_count);
  final _rest = Float32List(_count);
  final _colors = Int32List(_count ~/ 2);
  final _uv = Float32List(_count);
  final _indices = Uint16List(_cols * _rows * 6);

  void dispose() {
    for (final moon in moons) {
      moon.bounce?.dispose();
      moon.sky?.dispose();
      moon.disc.dispose();
    }
    shader.dispose();
  }

  void draw(Canvas canvas, Size size, double phase, Paint paint) {
    final w = size.width, h = size.height;
    final left = wide ? .224 : .078;
    final right = wide ? .765 : .915;
    final arm = wide ? .15 : .34;
    final shoulder = wide ? .048 : .085;
    final beat = phase * 6;
    final rose = .019 + .031 * math.sin(beat) + .005 * math.sin(beat * 2);
    final blue = .034 + .059 * math.sin(phase * 7 + 2);
    final roseHop = _hop(beat + .8) * .029;
    final blueHop = _hop(phase * 8 - .5) * .062;
    for (var i = 0; i <= _cols; i++) {
      final x = i / _cols;
      final edge = _ramp(0, .052, math.min(x, 1 - x));
      final pink = (1 - _ramp(shoulder, arm, (x - left).abs())) * edge;
      final lilac = (1 - _ramp(shoulder, arm, (x - right).abs())) * edge;
      final breeze = beat - x * _tau * (wide ? 2 : 1);
      final jump = _hop(phase * 8 - x * _tau * (wide ? 2.4 : 1.1));
      final sway = .055 * math.sin(breeze) + .012 * math.sin(breeze * 2);
      for (var j = 0; j <= _rows; j++) {
        final y = j / _rows;
        final height = math.max(0.0, .75 - y);
        final a = pink * _ramp(wide ? 0 : .188, wide ? .055 : .238, y);
        final b = lilac * _ramp(wide ? .18 : .36, wide ? .27 : .45, y);
        final stem = height * (a * rose - b * blue);
        final bed = _ramp(wide ? .58 : .65, .79, y) * (1 - _ramp(.92, 1, y));
        final dx = stem + bed * edge * sway * (1.02 - y);
        final dy = height * (a * roseHop + b * blueHop);
        final k = 2 * (j * (_cols + 1) + i);
        _xy[k] = _rest[k] * w + dx * math.min(h, w * 2);
        _xy[k + 1] = (_rest[k + 1] - dy - bed * jump * .014) * h;
      }
    }
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      _xy,
      textureCoordinates: _uv,
      colors: _colors,
      indices: _indices,
    );
    canvas.drawVertices(vertices, BlendMode.modulate, paint);
    vertices.dispose();
  }
}

// Rotate the painted discs as rigid sprites. A feathered rim blends the
// grain of the original artwork back into the sky around each one.
class _Moon {
  _Moon(
    ui.Image image,
    this.x,
    this.y,
    this.radius,
    this.turns, {
    Offset? skySample,
    double sampleScale = .57,
  }) : scaleX = 1 / image.width,
       scaleY = .99 / image.height {
    const segments = 40;
    final points = <Offset>[], uv = <Offset>[];
    final colors = <Color>[];
    final indices = <int>[];
    for (var i = 0; i <= segments; i++) {
      final angle = i * _tau / segments;
      final direction = Offset(math.cos(angle), math.sin(angle));
      for (final r in [0.0, radius * .82, radius * 1.10]) {
        final point = direction * r;
        points.add(point);
        uv.add(point.translate(x, y));
        colors.add(r > radius ? const Color(0x00ffffff) : Colors.white);
      }
      if (i == segments) continue;
      final n = i * 3;
      indices.addAll([n, n + 1, n + 4]);
      indices.addAll([n + 1, n + 2, n + 4, n + 2, n + 5, n + 4]);
    }
    disc = ui.Vertices(
      ui.VertexMode.triangles,
      points,
      textureCoordinates: uv,
      colors: colors,
      indices: indices,
    );
    // The originals are part of the painting. Feather in a matching bit of
    // empty sky behind each sprite as it leaves its original position.
    if (skySample != null) {
      sky = ui.Vertices(
        ui.VertexMode.triangles,
        [for (final p in points) p * 1.4],
        textureCoordinates: [
          for (final p in points) skySample + Offset(-p.dx, p.dy) * sampleScale,
        ],
        colors: colors,
        indices: indices,
      );
    }
  }

  final double x, y, radius, scaleX, scaleY;
  final int turns;
  late final ui.Vertices disc;

  ui.Vertices? sky;

  void cover(Canvas canvas, Size size, Paint paint) {
    final distance = shift.distance;
    if (distance == 0) return;
    final sx = size.width * scaleX, sy = size.height * scaleY;
    canvas.save();
    canvas.translate(x * sx, y * sy);
    canvas.scale(sx, sy);
    paint.color = Colors.white.withValues(
      alpha: _ramp(0, radius * math.min(sx, sy) * .24, distance),
    );
    canvas.drawVertices(sky!, BlendMode.modulate, paint);
    paint.color = Colors.white;
    canvas.restore();
  }

  // The original floating and rotation continue under the short impulse.
  AnimationController? bounce;
  Offset _from = Offset.zero, _peak = Offset.zero;

  double unit(Size size) => math.max(size.width * scaleX, size.height * scaleY);

  Offset get shift {
    final t = bounce?.value ?? 1.0;
    if (t >= 1) return Offset.zero;
    if (t < .24) {
      return Offset.lerp(_from, _peak, Curves.easeOutCubic.transform(t / .24))!;
    }
    if (t < .74) return _peak * (1 - 1.09 * _ramp(.24, .74, t));
    return _peak * (-.09 * (1 - _ramp(.74, 1, t)));
  }

  Offset center(Size size, double phase) {
    final swing = phase * turns * 2 + y;
    return Offset(
          (x + math.cos(swing) * 1.6) * size.width * scaleX,
          (y + math.sin(swing) * 1.6 - _hop(phase * 6 + x) * 2) *
              size.height *
              scaleY,
        ) +
        shift;
  }

  void dodge(Offset tap, Offset position, Rect bounds, double r) {
    _from = shift;
    final home = position - _from;
    final away = position - tap;
    final fallback = turns > 0
        ? const Offset(-.86, .51)
        : const Offset(-.8, -.6);
    final direction = away.distance < r * .24 ? fallback : away / away.distance;
    final distance = (r * 1.35).clamp(28.0, 46.0);
    final safe = bounds.deflate(math.min(r + 3, bounds.shortestSide / 2));
    Offset limit(Offset p) => Offset(
      p.dx.clamp(safe.left, safe.right),
      p.dy.clamp(safe.top, safe.bottom),
    );
    var target = limit(position + direction * distance);
    // A tap pushing into an edge should send the ball along it instead.
    if ((target - position).distance < distance * .65) {
      final slide = Offset(-direction.dy, direction.dx);
      final inward = bounds.center - position;
      final sign = inward.dx * slide.dx + inward.dy * slide.dy < 0 ? -1.0 : 1.0;
      target = limit(target + slide * distance * sign);
    }
    // Repeated touches can redirect the bounce but cannot drive it across the page.
    if ((target - home).distance > 2.05 * distance) {
      target = limit(position - _from * .55);
    }
    _peak = target - home;
    bounce!.forward(from: 0);
  }

  void draw(Canvas canvas, Size size, double phase, Paint paint) {
    final spin = phase * turns;
    final swing = spin * 2 + y;
    final position = center(size, phase);
    final scale = unit(size);
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.scale(scale, scale);
    canvas.save();
    canvas.rotate(spin);
    canvas.drawVertices(disc, BlendMode.modulate, paint);
    canvas.restore();
    final angle = spin * 2 + x;
    final p = Offset(math.cos(angle), math.sin(angle)) * (radius + 9);
    _wash(canvas, p, 10, 10, const Color(0x66fff1ae));
    _spark(canvas, p, 3.5 + math.sin(swing), _paper);
    canvas.restore();
  }
}

// Stable positions keep the glints from flickering when the page rebuilds.
final _glints = (() {
  final random = math.Random(198).nextDouble;
  return List.generate(152, (_) => Offset(random(), random()))
      .where((p) {
        final x = (p.dx - .5).abs();
        if (p.dy < .07 || p.dy > .93 || (p.dy > .79 && x < .31)) return false;
        final y = (p.dy - .47) / .15;
        return x * x / (.31 * .31) + y * y > 1;
      })
      .toList(growable: false);
})();

void _glimmer(Canvas canvas, Size size, double phase) {
  final scale = size.shortestSide.clamp(280.0, 500.0) / 390;
  final dust = Paint();
  for (var i = 0; i < _glints.length; i++) {
    final anchor = _glints[i];
    final seed = i * 2.39996;
    final wave = .5 + .5 * math.cos(phase * (5 + i % 6) + seed);
    final power = wave * wave * wave * wave;
    final p = Offset(
      anchor.dx * size.width + 2 * scale * math.sin(phase + seed),
      anchor.dy * size.height + 3 * scale * math.cos(phase * 2 + seed),
    );
    final r = scale * (.7 + .15 * (i % 5));
    if (i % 3 == 0 && power > .02) {
      final radius = r * (1 + 3.6 * power);
      _wash(
        canvas,
        p,
        radius * 2.8,
        radius * 2.8,
        const Color(0xffffc239).withValues(alpha: power * .48),
      );
      _spark(
        canvas,
        p,
        radius,
        const Color(0xfffffde0).withValues(alpha: power),
      );
    }
    canvas.drawCircle(
      p,
      r * (.45 + .7 * power),
      dust..color = const Color(0xffffed9d).withValues(alpha: .2 + .8 * power),
    );
  }
}

// Spores drift up in shallow helixes. The near side catches more light.
void _pollen(Canvas canvas, Size size, double phase) {
  const palette = [Color(0xffffef97), Color(0xffffa7bf), Color(0xfff6edff)];
  final scale = size.shortestSide.clamp(280.0, 500.0) / 390;
  for (var i = 0; i < 24; i++) {
    final t = (phase * (4 + i % 3) / _tau + i * .618) % 1;
    final angle = t * _tau + i * 2.4;
    final depth = .74 + .26 * math.sin(angle);
    final u = (i * .38197 + .13) % 1;
    final v = .768 - (.11 + .075 * (u * 2 - 1).abs()) * t;
    final p = Offset(
      size.width * u + scale * 11 * math.cos(angle),
      size.height * v + scale * 3 * math.sin(angle * 2),
    );
    final power = math.sin(t * math.pi) * depth;
    final color = palette[i % 3];
    final r = scale * (i % 4 == 0 ? 3.8 : 1.7) * power;
    _wash(canvas, p, r * 3, r * 3, color.withValues(alpha: .33 * power));
    if (i % 4 == 0) {
      _spark(canvas, p, r, color.withValues(alpha: power));
    } else {
      canvas.drawCircle(p, r, Paint()..color = color.withValues(alpha: power));
    }
  }
}
