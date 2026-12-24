part of 'tarot_cut_stage.dart';

double _mix(double a, double b, double t) => a + (b - a) * t;
double _travel(double t) => t * t * (3 - 2 * t);
double _span(double value, num start, num end) =>
    ((value - start) / (end - start)).clamp(0.0, 1.0);

class _Camera {
  _Camera(
    this.viewport,
    this.target,
    this.height,
    this.elevation,
    this.distance,
    this.perspective,
  );
  final Rect viewport;
  final double target, height, elevation, distance, perspective;

  // World axes are horizontal, depth toward the viewer, and height off the
  // table. Project the actual extruded faces, shadows and floor in one camera.
  static double _focal(Rect viewport) =>
      math.max(viewport.height, viewport.width * 1.1) /
      (2 * math.tan(_fov / 2));
  late final double _scale = _focal(viewport) / distance;
  late final Matrix4 projection =
      Matrix4.translationValues(viewport.center.dx, viewport.center.dy, 0)
        ..scaleByDouble(_scale, _scale, 1, 1)
        ..multiply(Matrix4.identity()..setEntry(3, 2, -perspective / distance))
        ..rotateX((90 - elevation) * math.pi / 180)
        ..translateByDouble(0, -target, -height, 1);

  factory _Camera.fit(
    Rect viewport,
    double target,
    double height,
    double tilt,
    double fullHeight, {
    bool single = false,
    double frontSlot = _slot,
    double perspective = 1,
  }) {
    final focal = _focal(viewport);
    final sin = math.sin(tilt * math.pi / 180);
    final cos = math.cos(tilt * math.pi / 180);
    final edge = _depth / 2 + _width / 2 * math.sin(_yaw) + .15;
    final far = single ? -edge : -_slot - edge;
    final near = single ? edge : frontSlot + edge;
    final width = _width / 2 + _depth / 2 * math.sin(_yaw) + .08;
    // Reserve room for the shifted corners of the other packet when
    // framing the upper stack, especially on narrow portrait screens.
    final horizontal = width * focal / (viewport.width * (single ? .44 : .445));
    final room = viewport.height * .488;
    var distance = 0.0;
    // Solve the perspective divide at the extreme corners, including a near
    // pile as thick as the full deck. Moving the focus must never crop a pile.
    for (final z in [far - target, near - target]) {
      for (final y in [-height, fullHeight - height]) {
        final shift = (z * cos + y * sin) * perspective;
        final projected = z * sin - y * cos;
        distance = math.max(
          distance,
          shift + math.max(horizontal, projected.abs() * focal / room),
        );
      }
    }
    return _Camera(viewport, target, height, tilt, distance, perspective);
  }

  // Frame the visible corners of the packet, which can now extend farther
  // to one side than the other. Move the camera, not the individual stacks.
  _Camera focus(int first, int count) {
    final packet = _ProjectedPile(
      this,
      count,
      target,
      _releaseHeight,
      0,
      first: first,
    );
    final shift = viewport.center - packet.bounds.center;
    return _Camera(
      viewport.shift(shift),
      target,
      height,
      elevation,
      distance,
      perspective,
    );
  }

  _Camera dolly(double newDistance) =>
      _Camera(viewport, target, height, elevation, newDistance, perspective);

  _Camera toward(_Camera next, double t) => _Camera(
    Rect.lerp(viewport, next.viewport, t)!,
    _mix(target, next.target, t),
    _mix(height, next.height, t),
    _mix(elevation, next.elevation, t),
    _mix(distance, next.distance, t),
    _mix(perspective, next.perspective, t),
  );

  Matrix4 plane(double depth, double altitude, double shake) =>
      projection.clone()
        ..translateByDouble(shake, depth, altitude, 1)
        ..rotateZ(_yaw);
}

const _faceRect = Rect.fromLTWH(-_width / 2, -_depth / 2, _width, _depth);
const _cornerRadius = .32;
final _edgePoints = [
  for (var corner = 0; corner < 4; corner++)
    for (var i = 0; i <= 6; i++)
      Offset(
            (corner == 0 || corner == 3 ? 1 : -1) *
                (_width / 2 - _cornerRadius),
            (corner < 2 ? 1 : -1) * (_depth / 2 - _cornerRadius),
          ) +
          Offset.fromDirection((corner + i / 6) * math.pi / 2, _cornerRadius),
];

// A few sheets slip together. Cache the table-space offsets so touching the
// deck or moving the camera never re-rolls the corners.
final _paperFace = RRect.fromRectAndRadius(
  _faceRect,
  const Radius.circular(_cornerRadius),
);
final _profile = Path()..addRRect(_paperFace);
typedef _Slip = ({double x, double y, double turn, int group});
final _slips = <_Slip>[];

_Slip _slip(int i) {
  double noise(int index, int salt) {
    final x = math.sin(index * 42.149 + salt * 131.74 + 3.31) * 7324.115;
    return (x - x.floor()) * 2 - 1;
  }

  while (_slips.length <= i) {
    final j = _slips.length;
    final group = ((j + 2) / 8 + .31 * math.sin(j * 8 * math.pi / 78 + .87))
        .floor();
    _slips.add((
      x: .47 * noise(group, 7) + .044 * noise(j, 1),
      y: .245 * noise(group, 12) + .04 * noise(j, 2),
      turn: (3.95 * noise(group, 17) + .34 * noise(j, 3)) * math.pi / 180,
      group: group,
    ));
  }
  return _slips[i];
}

class _ProjectedPile {
  _ProjectedPile(
    _Camera camera,
    this.count,
    double depth,
    double lift,
    this.defocus, {
    double squeeze = 1,
    double shake = 0,
    int first = 0,
    int? restack,
    double settle = 0,
  }) : thickness = _paper * squeeze {
    final origin = camera.plane(depth, lift, shake);
    final start = _slip(first);
    final landing = restack == null ? start : _slip(restack);
    floor = camera.plane(depth, 0, shake)
      ..translateByDouble(
        _mix(start.x, landing.x, settle),
        _mix(start.y, landing.y, settle),
        0,
        1,
      )
      ..rotateZ(_mix(start.turn, landing.turn, settle));
    // Track the same layers through both cuts. The returned stack settles
    // into its new bottom-up order only after both packets have landed.
    for (var i = 0; i < count; i++) {
      final a = _slip(first + i);
      final b = restack == null ? a : _slip((restack + i) % count);
      final plane = origin.clone()
        ..translateByDouble(
          _mix(a.x, b.x, settle),
          _mix(a.y, b.y, settle),
          i * thickness,
          1,
        )
        ..rotateZ(_mix(a.turn, b.turn, settle));
      final end =
          i == count - 1 ||
          a.group != _slip(first + i + 1).group ||
          (restack != null &&
              b.group != _slip((restack + i + 1) % count).group);
      if (i == 0 || layers.last.exposed) {
        outline.addPath(_profile.transform(plane.storage), Offset.zero);
      }
      layers.add((plane: plane, exposed: end));
      if (end) {
        final surface = plane.clone()..translateByDouble(0, 0, thickness, 1);
        outline.addPath(_profile.transform(surface.storage), Offset.zero);
      }
    }
    base = layers.first.plane;
    face = layers.last.plane.clone()..translateByDouble(0, 0, thickness, 1);
    final lower = [
      for (final p in _edgePoints) MatrixUtils.transformPoint(base, p),
    ];
    final upper = [
      for (final p in _edgePoints) MatrixUtils.transformPoint(face, p),
    ];
    // Follow the visible near rim around both rounded corners.
    var left = 0, right = 0;
    for (var i = 1; i < lower.length; i++) {
      if (lower[i].dx < lower[left].dx) left = i;
      if (lower[i].dx > lower[right].dx) right = i;
    }
    final n = lower.length;
    final arc = (left - right) % n;
    bottomEdge = [for (var i = 0; i <= arc; i++) lower[(right + i) % n]];
    topEdge = [for (var i = 0; i <= arc; i++) upper[(right + i) % n]];

    bounds = outline.getBounds();
  }
  final int count;
  final double defocus;
  final double thickness;
  late final Matrix4 floor, base, face;
  final layers = <({Matrix4 plane, bool exposed})>[];
  final outline = Path();
  late final Rect bounds;
  late final List<Offset> topEdge, bottomEdge;

  late final Path paperSide = Path()
    ..addPolygon([...topEdge, ...bottomEdge.reversed], true);

  // Project only the front paper face. Both the pointer and the ink use its
  // sloping top and bottom boundaries, independent of the card back's depth.
  double _frontY(Matrix4 plane, double x) {
    final point = MatrixUtils.transformPoint(
      plane,
      const Offset(0, _depth / 2),
    );
    final m = plane.storage;
    final slope = (m[1] - point.dy * m[3]) / (m[0] - point.dx * m[3]);
    return point.dy + (x - point.dx) * slope;
  }

  double cutFraction(Offset p) =>
      _span(p.dy, _frontY(face, p.dx), _frontY(base, p.dx));

  Offset bladePoint(double x, int below) =>
      Offset(x, _mix(_frontY(base, x), _frontY(face, x), below / count));

  // Measure the paper thickness at the arrow itself, not at the corners.
  Rect get slideGuide => Rect.fromLTRB(
    bounds.left,
    _frontY(face, bounds.center.dx),
    bounds.right,
    _frontY(base, bounds.center.dx),
  );

  // Aim a little to the right on the sloping paper edge. The fingertip and
  // the first visible cut line share the same seam, even on a thin packet.
  Rect sideGuide(int below) => Rect.fromCenter(
    center: bladePoint(bounds.left + bounds.width * .65, below),
    width: bounds.width * .7,
    height: math.max(96.0, bounds.height),
  );
}

class _Scene {
  _Scene(
    Rect viewport,
    TarotCutPhase phase,
    double t,
    int bottom,
    int middle,
    int top,
    bool reduced,
    this.blade,
  ) {
    final totalHeight = (top + bottom + middle) * _paper + _releaseHeight;
    final initial = _Camera.fit(
      viewport,
      0,
      totalHeight / 2,
      _tilt,
      totalHeight,
      single: true,
    );
    final total = top + middle + bottom;
    final resetting = phase == TarotCutPhase.resetting;
    if (phase == TarotCutPhase.idle ||
        phase == TarotCutPhase.done ||
        (resetting && bottom > 0)) {
      camera = initial;
      final lift = resetting && !reduced ? math.sin(t * math.pi) * .25 : 0.0;
      _add(total, 0, lift: lift);
      if (blade != null) bladeTarget = packets.last;
      return;
    }

    // A longer lens keeps the foreground packet from limiting the close-up.
    // Include the lifted cards until the second cut actually moves them.
    late final aimed = _Camera.fit(
      viewport,
      -_slot,
      _releaseHeight + (top + bottom) * _paper / 2,
      _focusTilt,
      totalHeight + .9,
      frontSlot: 0,
      perspective: _focusPerspective,
    ).focus(middle, top + bottom);
    // Return to the middle packet once, then hold this view for both moves.
    late final overview = _Camera.fit(
      viewport,
      0,
      _releaseHeight + middle * _paper / 2,
      _focusTilt,
      totalHeight,
      perspective: _focusPerspective,
    ).focus(0, middle);
    final motion = _ease.transform(t);
    switch (phase) {
      case TarotCutPhase.cutting1:
      case TarotCutPhase.cutting2:
        final first = phase == TarotCutPhase.cutting1;
        final ms = t * _cutMs;
        final source = first ? 0.0 : -_slot;
        final destination = first ? -_slot : _slot;
        final below = first ? middle : top;
        final lifted = first ? top : bottom;
        // Flash on the intact packet. Remove the blade before the split
        // exposes a second printed back under the lifted packet.
        if (ms < _flashMs && !reduced) {
          camera = first ? initial : aimed;
          if (!first) _add(middle, 0, blur: 1);
          _add(below + lifted, source, first: first ? 0 : middle);
          bladeTarget = packets.last;
          flash = math.sin(math.pi * ms / _flashMs);
          break;
        }
        final split = _span(ms, _flashMs, _liftMs);
        final move = _span(ms, _liftMs, _liftMs + _fallMs);
        final impact = _span(ms, _liftMs + _fallMs, _cutMs);
        // Track the lifted packet with its own travel curve. By touchdown
        // the lens is already on the next target and only the cards settle.
        final follow = _travel(move);
        camera = first
            ? initial.toward(aimed, follow)
            : aimed.toward(overview, follow);
        _add(middle, 0, blur: first ? follow : 1 - follow);
        if (!first)
          _add(
            top,
            -_slot,
            first: middle,
            blur: follow * (1 - _travel(impact)),
          );
        final bounce = reduced
            ? 0.0
            : math.sin(impact * math.pi * 2) * math.pow(1 - impact, 2);
        final shake = reduced
            ? 0.0
            : math.sin(impact * math.pi * 2) * math.pow(1 - impact, 3) * .05;
        _transfer(
          lifted,
          source,
          destination,
          move,
          first: first ? middle : middle + top,
          fromHeight: below * _paper + (reduced ? 0 : .105 * split),
          clearance: math.max(middle, below) * _paper,
          bounce: bounce,
          shake: shake,
          reduced: reduced,
        );
      case TarotCutPhase.ready2:
        camera = aimed;
        _add(middle, 0, blur: 1);
        _add(top, -_slot, first: middle);
        if (blade != null) bladeTarget = packets.last;
      case TarotCutPhase.gathering:
        _gather(t, top, middle, bottom, overview, initial, reduced);
      case TarotCutPhase.resetting:
        // Pan first so the near edge stays in frame on a short landscape screen.
        final pan = _ease.transform(_span(t, .38, 1));
        final zoom = _ease.transform(_span(t, .48, 1));
        camera = aimed
            .toward(initial, pan)
            .dolly(_mix(aimed.distance, initial.distance, zoom));
        _add(middle, 0, blur: 1 - motion);
        _transfer(
          top,
          -_slot,
          0,
          t,
          first: middle,
          toHeight: middle * _paper,
          reduced: reduced,
        );
      case TarotCutPhase.idle:
      case TarotCutPhase.done:
        break;
    }
  }

  final int? blade;
  late final _Camera camera;
  double flash = 0;
  final packets = <_ProjectedPile>[];
  _ProjectedPile? bladeTarget;

  void _add(
    int count,
    double depth, {
    int first = 0,
    int? restack,
    double settle = 0,
    double lift = 0,
    double blur = 0,
    double squeeze = 1,
    double shake = 0,
  }) {
    packets.add(
      _ProjectedPile(
        camera,
        count,
        depth,
        _releaseHeight + lift,
        blur,
        first: first,
        restack: restack,
        settle: settle,
        squeeze: squeeze,
        shake: shake,
      ),
    );
  }

  // Lift before crossing an occupied slot. Only lower the packet after
  // clearing it, so even a six-card cut passes over a very thick middle stack.
  void _transfer(
    int count,
    double from,
    double to,
    double t, {
    int first = 0,
    double fromHeight = 0,
    double toHeight = 0,
    double clearance = 0,
    double bounce = 0,
    double shake = 0,
    required bool reduced,
  }) {
    final peak =
        math.max(math.max(fromHeight, toHeight), clearance) +
        (reduced ? 0.0 : .72);
    final rise = Curves.easeOutCubic.transform(_span(t, 0, .27));
    final descent = _span(t, .71, 1);
    final altitude = _mix(
      _mix(fromHeight, peak, rise),
      toHeight,
      descent * descent,
    );
    _add(
      count,
      _mix(from, to, _travel(t)) + .11 * bounce,
      first: first,
      lift: altitude,
      shake: shake,
      squeeze: 1 - .064 * bounce,
    );
  }

  void _gather(
    double t,
    int top,
    int middle,
    int bottom,
    _Camera wide,
    _Camera initial,
    bool reduced,
  ) {
    final ms = t * _gatherMs - _holdMs;
    final first = _span(ms, 0, _placeMs);
    const secondStart = _placeMs + _settleMs;
    const homeStart = secondStart + _placeMs;
    final second = _span(ms, secondStart, homeStart);
    final home = _span(ms, homeStart, homeStart + _centerMs);
    camera = wide.toward(initial, _ease.transform(_span(home, .16, 1)));
    if (first < 1) {
      _add(bottom, _slot, first: middle + top);
      _add(middle, 0);
      _transfer(
        top,
        -_slot,
        0,
        first,
        first: middle,
        toHeight: middle * _paper,
        reduced: reduced,
      );
    } else if (second < 1) {
      _add(bottom, _slot, first: middle + top);
      _transfer(
        top + middle,
        0,
        _slot,
        second,
        toHeight: bottom * _paper,
        reduced: reduced,
      );
    } else {
      final z = _ease.transform(home);
      final depth = _slot * (1 - z);
      // Re-index the joined deck without a one-frame jump in its silhouette.
      _add(top + middle + bottom, depth, restack: middle + top, settle: 1 - z);
    }
  }
}

class _CutPainter extends CustomPainter {
  const _CutPainter(this.scene, this.back);
  final _Scene scene;
  final ui.Image? back;

  void _shadow(Canvas c, _ProjectedPile pile) {
    final ground = _profile;
    final scale = pile.bounds.width / 300;
    c.drawPath(
      ground.transform(pile.floor.storage).shift(Offset(1.8, 6) * scale),
      Paint()
        ..color = const Color(0x55444170)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 * scale),
    );
    c.drawPath(
      ground.transform(pile.base.storage).shift(Offset(0, 1.9) * scale),
      Paint()
        ..color = const Color(0x73323350)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * scale),
    );
  }

  void _layers(Canvas canvas, _ProjectedPile pile) {
    final stock = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xff8d91af),
          Color(0xffd1d5e6),
          Color(0xfff5f5ff),
          Color(0xffe8e9f7),
          Color(0xffc5c9e3),
          Color(0xff8a8ca9),
        ],
        stops: [0, .037, .24, .6, .96, 1],
      ).createShader(pile.bounds);
    canvas.drawPath(pile.outline, stock);
    final paper = Paint()..color = const Color(0xffebecf9);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xff9194b1);
    final shade = Paint()..color = const Color(0x35645e83);
    final image = back;
    final print = Paint()..filterQuality = FilterQuality.medium;
    final tint = Paint()..color = const Color(0x168187b3);
    final rise = Matrix4.translationValues(0, 0, pile.thickness).storage;
    final crop = image == null ? null : tarotBackCrop(image);
    const dst = Rect.fromLTWH(-_depth / 2, -_width / 2, _depth, _width);
    for (final (i, layer) in pile.layers.indexed) {
      final last = i == pile.count - 1;
      canvas.save();
      canvas.transform(layer.plane.storage);
      canvas.drawRRect(_paperFace.shift(const Offset(.01, .06)), shade);
      canvas.drawRRect(_paperFace, paper);
      canvas.drawRRect(_paperFace, edge..strokeWidth = .026);
      // Only the top sheet of each shifted group reveals its engraving.
      if (layer.exposed) {
        canvas.transform(rise);
        canvas.clipRRect(_paperFace);
        if (image != null) {
          canvas.save();
          canvas.rotate(math.pi / 2);
          canvas.drawImageRect(image, crop!, dst, print);
          canvas.restore();
        }
        if (!last) canvas.drawRRect(_paperFace, tint);
        canvas.drawRRect(_paperFace, edge..strokeWidth = last ? .115 : .044);
      }
      canvas.restore();
    }
  }

  void _packet(Canvas canvas, _ProjectedPile pile) {
    final blur = pile.defocus;
    if (blur > .001) {
      final saturation = 1 - _desaturate * blur;
      final darken = 1 - _dim * blur;
      final red = (1 - saturation) * .213 * darken;
      final green = (1 - saturation) * .715 * darken;
      final blue = (1 - saturation) * .072 * darken;
      final gain = saturation * darken;
      final sigma = (pile.bounds.width * .007).clamp(.8, 2.1) * blur;
      canvas.saveLayer(
        pile.bounds.inflate(9),
        Paint()
          ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma)
          ..colorFilter = ColorFilter.matrix([
            red + gain,
            green,
            blue,
            0,
            0,
            red,
            green + gain,
            blue,
            0,
            0,
            red,
            green,
            blue + gain,
            0,
            0,
            0,
            0,
            0,
            1,
            0,
          ]),
      );
    }
    _layers(canvas, pile);
    if (pile == scene.bladeTarget && scene.blade != null) {
      _blade(canvas, pile, scene.blade!);
    }
    if (blur > .001) canvas.restore();
  }

  void _blade(Canvas c, _ProjectedPile pile, int below) {
    // The back corners may overhang the front edge. Keep the blade
    // between the front corners shared by the top and bottom sheets.
    final left = math.max(pile.topEdge.last.dx, pile.bottomEdge.last.dx);
    final right = math.min(pile.topEdge.first.dx, pile.bottomEdge.first.dx);
    final start = pile.bladePoint(left, below);
    final end = pile.bladePoint(right, below);
    c.save();
    c.clipPath(pile.paperSide);
    final pen = Paint()..strokeCap = StrokeCap.round;
    // Keep the glow behind the marker so it never washes out the cut.
    c.drawLine(
      start,
      end,
      pen
        ..color = const Color(0xbb8975fa)
        ..strokeWidth = 8 + scene.flash * 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.6),
    );
    c.drawLine(
      start,
      end,
      pen
        ..maskFilter = null
        ..color = const Color(0xe36155b8)
        ..strokeWidth = 5.2 + scene.flash * 2,
    );
    c.drawLine(
      start,
      end,
      pen
        ..color = const Color(0xff978dff)
        ..strokeWidth = 3.6 + scene.flash * 1.4,
    );
    c.drawLine(
      start,
      end,
      pen
        ..color = const Color(0xffe1deff)
        ..strokeWidth = 1.1 + scene.flash * 1.2,
    );
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final packets = scene.packets;
    for (final pile in packets) {
      _shadow(canvas, pile);
    }
    for (final pile in packets) {
      _packet(canvas, pile);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CutPainter oldDelegate) =>
      scene != oldDelegate.scene || back != oldDelegate.back;
}
