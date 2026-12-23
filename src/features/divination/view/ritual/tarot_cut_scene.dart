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
    final horizontal = width * focal / (viewport.width * (single ? .44 : .475));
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

  _Camera dolly(double newDistance) =>
      _Camera(viewport, target, height, elevation, newDistance, perspective);

  _Camera toward(_Camera next, double t) => _Camera(
    viewport,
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

class _ProjectedPile {
  _ProjectedPile(
    _Camera camera,
    this.count,
    double depth,
    double lift,
    this.defocus, {
    double squeeze = 1,
    double shake = 0,
  }) : floor = camera.plane(depth, 0, shake),
       base = camera.plane(depth, lift, shake),
       face = camera.plane(depth, lift + count * _paper * squeeze, shake) {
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
    outline = Path()
      ..addPolygon([
        ...bottomEdge,
        for (var i = arc; i <= n; i++) upper[(right + i) % n],
      ], true);
    bounds = outline.getBounds();
  }
  final int count;
  final double defocus;
  final Matrix4 floor, base, face;
  late final Path outline;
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
    final m = face.storage;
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
    final aimed = _Camera.fit(
      viewport,
      -_slot,
      _releaseHeight + (top + bottom) * _paper / 2,
      _focusTilt,
      totalHeight + .9,
      frontSlot: 0,
      perspective: _focusPerspective,
    );
    // Return to the middle packet once, then hold this view for both moves.
    final overview = _Camera.fit(
      viewport,
      0,
      _releaseHeight + middle * _paper / 2,
      _focusTilt,
      totalHeight,
      perspective: _focusPerspective,
    );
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
          _add(below + lifted, source);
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
        if (!first) _add(top, -_slot, blur: follow * (1 - _travel(impact)));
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
          fromHeight: below * _paper + (reduced ? 0 : .105 * split),
          clearance: math.max(middle, below) * _paper,
          bounce: bounce,
          shake: shake,
          reduced: reduced,
        );
      case TarotCutPhase.ready2:
        camera = aimed;
        _add(middle, 0, blur: 1);
        _add(top, -_slot);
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
      _add(bottom, _slot);
      _add(middle, 0);
      _transfer(
        top,
        -_slot,
        0,
        first,
        toHeight: middle * _paper,
        reduced: reduced,
      );
    } else if (second < 1) {
      _add(bottom, _slot);
      _transfer(
        top + middle,
        0,
        _slot,
        second,
        toHeight: bottom * _paper,
        reduced: reduced,
      );
    } else {
      _add(top + middle + bottom, _slot * (1 - _ease.transform(home)));
    }
  }
}

class _CutPainter extends CustomPainter {
  const _CutPainter(this.scene, this.back);
  final _Scene scene;
  final ui.Image? back;

  void _shadow(Canvas c, _ProjectedPile pile) {
    final shadow = RRect.fromRectAndRadius(
      _faceRect,
      const Radius.circular(_cornerRadius),
    );
    final ground = Path()..addRRect(shadow);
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

  void _paperEdges(Canvas canvas, _ProjectedPile pile) {
    final rect = pile.bounds;
    final stock = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xff777892),
          Color(0xffbdc3dd),
          Color(0xffedf2ff),
          Color(0xfffbfbff),
          Color(0xffd5dbee),
          Color(0xffa8acce),
          Color(0xff797a99),
        ],
        stops: [0, .022, .10, .34, .9, .982, 1],
      ).createShader(rect);
    canvas.drawPath(pile.outline, stock);
    final fine = Path(), dark = Path(), glints = Path();
    final high = pile.topEdge, low = pile.bottomEdge;
    for (var i = 0; i < pile.count; i++) {
      final line = i % 7 == 0
          ? dark
          : i % 3 == 0
          ? glints
          : fine;
      final amount = i / pile.count;
      for (var j = 0; j < low.length; j++) {
        final x = _mix(low[j].dx, high[j].dx, amount);
        final y = _mix(low[j].dy, high[j].dy, amount);
        if (j == 0) {
          line.moveTo(x, y);
        } else {
          line.lineTo(x, y);
        }
      }
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (rect.width / 730).clamp(.26, .65);
    canvas.drawPath(fine, stroke..color = const Color(0x5856597d));
    canvas.drawPath(dark, stroke..color = const Color(0x9951537b));
    canvas.drawPath(glints, stroke..color = const Color(0xd0fffffa));
    canvas.drawPath(
      Path()..addPolygon(low, false),
      stroke
        ..color = const Color(0x964f5077)
        ..strokeWidth = .8,
    );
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
    _paperEdges(canvas, pile);
    if (pile == scene.bladeTarget && scene.blade != null) {
      _blade(canvas, pile, scene.blade!);
    }
    canvas.save();
    canvas.transform(pile.face.storage);
    final top = RRect.fromRectAndRadius(
      _faceRect,
      const Radius.circular(_cornerRadius),
    );
    canvas.clipRRect(top);
    // The print is portrait. Turn it on the projected face of the horizontal
    // stack so that its border and engraving keep the same proportions.
    final image = back;
    if (image == null) {
      canvas.drawRRect(top, Paint()..color = const Color(0xffeadabc));
    } else {
      canvas.save();
      canvas.rotate(math.pi / 2);
      canvas.drawImageRect(
        image,
        tarotBackCrop(image),
        Rect.fromCenter(center: Offset.zero, width: _depth, height: _width),
        Paint()..filterQuality = FilterQuality.medium,
      );
      canvas.restore();
    }
    canvas.drawRRect(
      top,
      Paint()
        ..color = const Color(0xff9091b1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .13,
    );
    canvas.drawRRect(
      top,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x21fff4d5), Color(0x00fff4d5), Color(0x140a000d)],
        ).createShader(_faceRect),
    );
    canvas.restore();
    if (blur > .001) canvas.restore();
  }

  void _blade(Canvas c, _ProjectedPile pile, int below) {
    final start = pile.bladePoint(pile.bounds.left, below);
    final end = pile.bladePoint(pile.bounds.right, below);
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
