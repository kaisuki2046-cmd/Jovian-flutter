import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

const guideGlowPeriod = Duration(seconds: 12);

Size guideGlowSize(Size viewport) {
  final width = math.min(viewport.width * 1.52, 780.0);
  return Size(width, math.min(viewport.height * .83, width * 1.22));
}

class GuideGlow extends CustomPainter {
  GuideGlow({required this.dark, this.drift}) : super(repaint: drift);

  final bool dark;
  final ValueListenable<double>? drift;

  static const _unit = Rect.fromLTRB(-1, -1, 1, 1);
  static const _stops = [
    (center: Offset(.34, .39), tangent: Offset(.080, -.070)),
    (center: Offset(.66, .45), tangent: Offset(.035, .097)),
    (center: Offset(.50, .60), tangent: Offset(-.104, -.008)),
  ];
  static const _clouds = [
    (
      radius: Size(.35, .24),
      tilt: .54,
      washOffset: Offset(-.34, -.19),
      washScale: Size(.85, 1.11),
      light: Color(0xff9fc6d0),
      dark: Color(0xff82b5d3),
      opacity: .31,
    ),
    (
      radius: Size(.255, .342),
      tilt: .29,
      washOffset: Offset(.17, -.36),
      washScale: Size(1.05, .82),
      light: Color(0xffedb39e),
      dark: Color(0xffe8ae99),
      opacity: .35,
    ),
    (
      radius: Size(.314, .262),
      tilt: -.28,
      washOffset: Offset(.08, .34),
      washScale: Size(1.04, .83),
      light: Color(0xffe4a3c4),
      dark: Color(0xffdfa2c9),
      opacity: .40,
    ),
  ];

  late final _paints = [
    for (final cloud in _clouds)
      (
        core: _gradient(dark ? cloud.dark : cloud.light, cloud.opacity),
        wash: _gradient(dark ? cloud.dark : cloud.light, cloud.opacity * .35),
      ),
  ];

  Paint _gradient(Color tint, double opacity) {
    final brightness = opacity * (dark ? 1.35 : 1);
    return Paint()
      ..shader = RadialGradient(
        colors: [
          for (final falloff in const [1, .90, .63, .30, .08, 0])
            tint.withValues(alpha: brightness * falloff),
        ],
        stops: const [0, .19, .39, .60, .81, 1],
      ).createShader(_unit);
  }

  Offset _centerAt(double position) {
    final segment = position.floor();
    final from = _stops[segment % _stops.length];
    final to = _stops[(segment + 1) % _stops.length];
    final t = position - segment;
    final a = 1 - t;
    return from.center * (a * a * a) +
        (from.center + from.tangent) * (3 * a * a * t) +
        (to.center - to.tangent) * (3 * a * t * t) +
        to.center * (t * t * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final time = drift?.value ?? 0;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width, size.height);
    for (var index = 0; index < _clouds.length; index++) {
      final cloud = _clouds[index];
      final center = _centerAt(time * _stops.length + index);
      final phase = (time + index / _clouds.length) * math.pi * 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(cloud.tilt + .12 * math.sin(phase));
      canvas.scale(
        cloud.radius.width + .018 * math.cos(phase),
        cloud.radius.height + .022 * math.sin(phase + .4),
      );
      canvas.drawOval(_unit, _paints[index].core);
      // Each color has its own soft wash with a different direction and extent.
      canvas.translate(cloud.washOffset.dx, cloud.washOffset.dy);
      canvas.scale(cloud.washScale.width, cloud.washScale.height);
      canvas.drawOval(_unit, _paints[index].wash);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GuideGlow old) =>
      dark != old.dark || drift != old.drift;
}
