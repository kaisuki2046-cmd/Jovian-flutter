part of 'jelly_assistant.dart';

class _JellyStagePainter extends CustomPainter {
  _JellyStagePainter({
    required this.face,
    required this.faceSheet,
    required this.image,
    required this.imageShader,
    required this.frame,
    required this.dark,
    required this.sunlit,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final JellyExpression? face;
  final ui.Image? faceSheet;
  final ui.Image? image;
  final ui.ImageShader? imageShader;
  final _JellyFrame Function() frame;
  final bool dark;
  final bool sunlit;

  late final _textureCoordinates = [
    for (final point in _points)
      Offset(point.dx * image!.width, point.dy * image!.height),
  ];

  static const _grid = 22;
  static final _points = <Offset>[
    for (var y = 0; y <= _grid; y++)
      for (var x = 0; x <= _grid; x++)
        Offset(x / _grid, _portraitSourceBottom * y / _grid),
  ];
  static final _triangles = <int>[
    for (var y = 0; y < _grid; y++)
      for (var x = 0; x < _grid; x++) ..._cell(y * (_grid + 1) + x),
  ];
  static List<int> _cell(int a) => [
    a,
    a + 1,
    a + _grid + 1,
    a + 1,
    a + _grid + 2,
    a + _grid + 1,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final portrait = _portraitBounds(size);
    final state = frame();
    final unit = portrait.width;
    final ground = _project(const Offset(.5, .907), portrait);
    final orbit = Rect.fromCenter(
      center: _project(const Offset(.5, .737), portrait),
      width: size.width * .94,
      height: unit * .31,
    );

    _ground(canvas, ground, unit, state);
    _orbit(canvas, orbit, state, front: false);
    final picture = image;
    if (picture != null) {
      // Isolate the portrait alpha so light follows even the deformed mesh,
      // leaving the holes around the headphones and feet clear.
      if (sunlit) canvas.saveLayer(portrait.inflate(unit * .15), Paint());
      _drawPortrait(canvas, portrait, picture, state);
      if (face case final expression? when state.blink > 0) {
        _drawBlink(canvas, portrait, picture, expression, state);
      }
      if (face == JellyExpression.teary && state.effect < 1) {
        _drawCryingMouth(canvas, portrait, state);
      }
      if (sunlit) {
        _sunbeam(canvas, portrait, state);
        canvas.restore();
      }
    }
    _orbit(canvas, orbit, state, front: true);
    if (face == JellyExpression.teary && state.effect < 1) {
      _drawTears(canvas, portrait, state);
    }
    if (faceSheet case final sheet? when face != null && picture != null) {
      if (face == JellyExpression.love) {
        _drawHearts(canvas, portrait, sheet, state);
      } else {
        _ExpressionEffects(canvas, sheet, state).paint(portrait, face!);
      }
    }
    if (state.feedback < 1) _respond(canvas, portrait, ground, state);
  }

  void _sunbeam(Canvas c, Rect portrait, _JellyFrame state) {
    final u = portrait.width;
    final phase = state.idle * _turn;
    final glow = state.reduced ? 0.0 : math.sin(phase * 2);
    final origin = _project(
      state.project(Offset(.79 + .045 * glow, .17)),
      portrait,
    );
    final paint = Paint()
      ..blendMode = BlendMode.srcATop
      ..shader = ui.Gradient.radial(
        origin,
        u * (.72 + glow * .035),
        const [
          Color(0x94fff2bf),
          Color(0x64ffda98),
          Color(0x28ffbf85),
          Color(0x00ffca9b),
        ],
        const [0, .26, .58, 1],
      );
    c.drawRect(portrait.inflate(u * .15), paint);
  }

  void _ground(Canvas canvas, Offset at, double unit, _JellyFrame state) {
    final lift = state.pose.flight;
    final shadow = Rect.fromCenter(
      center: at,
      width: unit * (.69 - lift * .16),
      height: unit * (.25 + lift * .06),
    );
    final base = dark ? const Color(0xffa772cb) : const Color(0xff8c536e);
    canvas.drawOval(
      shadow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            base.withValues(alpha: (dark ? .28 : .25) * (1 - lift * .57)),
            base.withValues(alpha: 0),
          ],
        ).createShader(shadow),
    );
  }

  void _orbit(
    Canvas canvas,
    Rect orbit,
    _JellyFrame state, {
    required bool front,
  }) {
    final plum = dark ? const Color(0xffd3a3d6) : const Color(0xff875c7d);
    final blue = dark ? const Color(0xffadc6fa) : const Color(0xff7b93bf);
    final ellipse = Rect.fromCenter(
      center: Offset.zero,
      width: orbit.width,
      height: orbit.height,
    );
    canvas.save();
    canvas.translate(orbit.center.dx, orbit.center.dy);
    canvas.rotate(-.25);
    final first = front ? 0.0 : math.pi;
    canvas.drawArc(
      ellipse,
      first,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = front ? 1.12 : .85
        ..shader = LinearGradient(
          colors: [
            plum.withValues(alpha: .61),
            blue.withValues(alpha: .68),
            plum.withValues(alpha: .50),
          ],
        ).createShader(ellipse),
    );
    canvas.drawArc(
      ellipse.inflate(4),
      first + .10,
      math.pi - .20,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .60
        ..color = plum.withValues(alpha: .34),
    );
    final boost = state.reduced ? 0.0 : _pulse(state.feedback, 0, 1) * .1;
    final phase = (state.idle + boost) * _turn - .26;
    for (var i = 0; i < 4; i++) {
      final angle = phase - i * .105;
      if ((math.sin(angle) > 0) != front) continue;
      final point = Offset(
        ellipse.width * math.cos(angle) / 2,
        ellipse.height * math.sin(angle) / 2,
      );
      _bead(canvas, point, 2.8 - i * .52, blue, .86 - i * .13);
    }
    canvas.restore();
  }

  void _drawPortrait(
    Canvas canvas,
    Rect portrait,
    ui.Image source,
    _JellyFrame state,
  ) {
    final shader = imageShader;
    if (state.isDeforming && shader != null) {
      final mesh = ui.Vertices(
        ui.VertexMode.triangles,
        [for (final point in _points) _project(state.project(point), portrait)],
        indices: _triangles,
        textureCoordinates: _textureCoordinates,
      );
      canvas.drawVertices(mesh, BlendMode.srcOver, Paint()..shader = shader);
      mesh.dispose();
    } else {
      canvas.drawImageRect(
        source,
        Rect.fromLTWH(
          0,
          0,
          source.width.toDouble(),
          source.height * _portraitSourceBottom,
        ),
        Rect.fromLTWH(
          portrait.left,
          portrait.top + state.breath * portrait.height,
          portrait.width,
          portrait.height * _portraitSourceBottom,
        ),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
  }

  void _respond(
    Canvas canvas,
    Rect portrait,
    Offset ground,
    _JellyFrame state,
  ) {
    final pose = state.pose;
    final extent = portrait.width;
    final center = _project(state.project(pose.contact), portrait);
    final color = dark ? const Color(0xffe8e8e8) : const Color(0xff777777);
    final t = state.feedback;
    if (state.reduced) {
      final ring = Paint()
        ..color = color.withValues(alpha: _pulse(t, 0, 1) * .67)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.drawCircle(center, extent * .061, ring);
      return;
    }

    switch (pose.zone) {
      case JellyTouchZone.leftCheek:
      case JellyTouchZone.rightCheek:
        final side = pose.zone == JellyTouchZone.leftCheek ? -1 : 1;
        for (var i = 0; i < 4; i++) {
          final life = ((t - i * .041) / .73).clamp(0.0, 1.0);
          final travel = Curves.easeOutCubic.transform(life);
          final point =
              center +
              Offset(
                side * extent * (.07 + travel * (.25 + .025 * i)),
                extent *
                    (-.037 - .048 * i - travel * .16 + travel * travel * .09),
              );
          _bead(
            canvas,
            point,
            extent * (.013 - i * .002),
            color,
            _pulse(life, 0, 1) * .94,
          );
        }
      case JellyTouchZone.forehead:
        for (var i = 0; i < 2; i++) {
          final life = ((t - i * .18) / .68).clamp(0.0, 1.0);
          final radius = extent * (.055 + life * .29);
          final oval = Rect.fromCenter(
            center: center,
            width: radius * 2.03,
            height: radius * 1.25,
          );
          canvas.drawArc(
            oval,
            math.pi * .97,
            math.pi * 1.17,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 1.65 - life * .94
              ..color = color.withValues(alpha: _pulse(life, 0, 1) * .86),
          );
        }
        _bead(
          canvas,
          center + Offset(extent * .12, -extent * (.18 + .08 * t)),
          3.4,
          color,
          _pulse(t, .11, .77) * .92,
        );
      case JellyTouchZone.feet:
        for (final (delay, range) in [(.06, .34), (.66, .34)]) {
          final life = ((t - delay) / range).clamp(0.0, 1.0);
          final spread = Curves.easeOut.transform(life);
          final wave = Rect.fromCenter(
            center: ground,
            width: extent * (.31 + spread * .49),
            height: extent * (.04 + spread * .15),
          );
          canvas.drawOval(
            wave,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.1 - spread * 1.3
              ..color = color.withValues(alpha: _pulse(life, 0, 1) * .78),
          );
        }
        for (final side in [-1, 1]) {
          for (var i = 0; i < 3; i++) {
            final life = ((t - .13 - i * .048) / .49).clamp(0.0, 1.0);
            final point =
                ground +
                Offset(
                  side * extent * (.13 + i * .038 + life * .13),
                  -extent * (.05 + math.sin(life * math.pi) * (.15 - i * .036)),
                );
            _bead(
              canvas,
              point,
              3.1 - i * .61,
              color,
              _pulse(life, 0, 1) * .84,
            );
          }
        }
    }
  }

  void _bead(
    Canvas canvas,
    Offset point,
    double radius,
    Color color,
    double alpha,
  ) {
    if (alpha <= .008 || radius <= 0) return;
    final bounds = Rect.fromCircle(center: point, radius: radius);
    canvas.drawOval(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.38, -.55),
          colors: [
            Colors.white.withValues(alpha: alpha),
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * .56),
          ],
          stops: const [0, .41, 1],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_JellyStagePainter oldDelegate) =>
      face != oldDelegate.face ||
      faceSheet != oldDelegate.faceSheet ||
      sunlit != oldDelegate.sunlit ||
      image != oldDelegate.image ||
      imageShader != oldDelegate.imageShader ||
      dark != oldDelegate.dark;
}
