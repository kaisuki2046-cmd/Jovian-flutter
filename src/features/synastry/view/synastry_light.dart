import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'synastry_connection_paint.dart';

const _gold = Color(0xffefac36);
const _champagne = Color(0xffffed9c);
const _core = Color(0xfffffce3);
const _turn = math.pi * 2;

/// Ordered around the selected hue. Each set has a warm reflection, a cool
/// reflection and a deeper companion ink so it stays readable on white.
List<Color> synastrySpectrum(Color glow) => switch (glow) {
  synastryRomanceGlow => const [
    Color(0xffd95083),
    Color(0xffff9978),
    Color(0xffffc866),
    Color(0xffee87ac),
    Color(0xffb880d1),
    Color(0xffd74d76),
  ],
  synastryFamilyGlow => const [
    Color(0xffbd6634),
    Color(0xffff9950),
    Color(0xffe8b045),
    Color(0xffeb7860),
    Color(0xffce677d),
    Color(0xffffac5a),
  ],
  synastryFriendshipGlow => const [
    Color(0xff258e76),
    Color(0xff78c986),
    Color(0xffccc455),
    Color(0xff68c6a1),
    Color(0xff42bfc1),
    Color(0xff579bc2),
  ],
  synastryCollaborationGlow => const [
    Color(0xff3661bd),
    Color(0xff4daad9),
    Color(0xff37bdb1),
    Color(0xff709ee6),
    Color(0xff998ad8),
    Color(0xff586ec6),
  ],
  _ => [glow],
};

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

// Metal seen away from the light, diffuse tint, lit face and mirror return.
// The tint of the specular band belongs to the foil, just like a coloured
// vacuum-deposited film. Only its very centre approaches paper white.
typedef _Metal = ({Color shade, Color body, Color lit, Color mirror});
_Metal _foil(Color glow, Color ink) => switch (glow) {
  synastryFriendshipGlow => const (
    shade: Color(0xff345630),
    body: Color(0xff6d973c),
    lit: Color(0xffb8df54),
    mirror: Color(0xfff2ffad),
  ),
  synastryFamilyGlow => const (
    shade: Color(0xff8c471e),
    body: Color(0xffde872f),
    lit: Color(0xffffc254),
    mirror: Color(0xfffff4aa),
  ),
  synastryRomanceGlow => const (
    shade: Color(0xff942751),
    body: Color(0xffdf5f89),
    lit: Color(0xffffae9c),
    mirror: Color(0xffffedca),
  ),
  synastryCollaborationGlow => const (
    shade: Color(0xff203e82),
    body: Color(0xff527ed3),
    lit: Color(0xff68cbed),
    mirror: Color(0xffcdfbff),
  ),
  _ => (shade: ink, body: glow, lit: _champagne, mirror: _core),
};

// Keep the needle's contrast while the large decorative frame reflects
// softer pastel colours, including in the grooves of the foil.
_Metal _pastelFoil(Color glow, Color ink) => switch (glow) {
  synastryFriendshipGlow => const (
    shade: Color(0xff82c6b0),
    body: Color(0xffa4e0c8),
    lit: Color(0xffcdf4da),
    mirror: Color(0xfff6fff0),
  ),
  synastryFamilyGlow => const (
    shade: Color(0xffeca88e),
    body: Color(0xffffc4aa),
    lit: Color(0xffffddc4),
    mirror: Color(0xfffff8ee),
  ),
  synastryRomanceGlow => const (
    shade: Color(0xffe593b3),
    body: Color(0xfff9b5cc),
    lit: Color(0xffffd3df),
    mirror: Color(0xfffff6f4),
  ),
  synastryCollaborationGlow => const (
    shade: Color(0xff87abdf),
    body: Color(0xffa9caf6),
    lit: Color(0xffc8e9ff),
    mirror: Color(0xfff3fdff),
  ),
  _ => _foil(glow, ink),
};

// Fixed rolling marks and granular pinholes. Drawing a few batches is much
// cheaper than animating a separate painter for each flake.
final _brush = List.generate(3, (layer) {
  final random = math.Random(417 + layer);
  final dots = <Offset>[];
  for (var i = 0; i < 640; i++) {
    final x = random.nextDouble();
    final y = random.nextDouble() * .32;
    final slope = .18 * math.sin(x * 12 + y * 11) - .12;
    for (var n = 0; n < 5 - layer; n++) {
      final d = (random.nextDouble() - .5) * .056;
      final yy = y + d * slope + (random.nextDouble() - .5) * .008;
      dots.add(Offset(x + d, i.isEven ? yy : 2 - yy));
    }
  }
  return dots;
});

/// Keep the ornamental leaves matte while the central dial animates.
void paintOrnamentTint(
  Canvas canvas,
  Rect bounds,
  Color ink,
  Color glow, {
  required bool selected,
}) {
  final palette = _pastelFoil(glow, ink);
  canvas.drawRect(
    bounds,
    Paint()
      ..blendMode = BlendMode.srcIn
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: selected
            ? [palette.shade, palette.body, palette.shade]
            : [ink, glow, _mix(ink, glow, .44), ink, glow],
        tileMode: TileMode.mirror,
      ).createShader(bounds),
  );
}

/// Paint onto the existing alpha mask so that the negative space stays clear.
void paintSynastryLight(
  Canvas canvas,
  Rect bounds,
  Color ink,
  Color glow, {
  required double time,
  required bool selected,
  double merge = 0,
  bool needle = false,
}) {
  if (bounds.isEmpty) return;
  final w = bounds.width, h = bounds.height;
  final metal = needle ? _foil(glow, ink) : _pastelFoil(glow, ink);
  final shadow = metal.shade;
  final satin = metal.body;
  final light = metal.lit;
  final flash = metal.mirror;
  final gradient = Paint()..blendMode = BlendMode.srcIn;
  if (!selected) {
    gradient.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [ink, glow, _mix(ink, glow, .44), ink, glow],
      tileMode: TileMode.mirror,
    ).createShader(bounds);
    canvas.drawRect(bounds, gradient);
    return;
  }

  // The stamped folds and grain are fixed in the material. Only the
  // reflection moves. Use the same direction for every part of the frame.
  final normal = Offset.fromDirection(needle ? 1.02 : .36);
  final axis = normal * (needle ? h * .91 : w * .93);
  final centre = bounds.center - axis * .08;
  final dark = _mix(shadow, satin, .37);
  final soft = _mix(satin, light, .45);
  final peak = _mix(flash, _core, .37);
  final crease = _mix(shadow, const Color(0xff935633), .24);
  final leaf = needle ? light : _mix(light, const Color(0xffffd784), .76);
  gradient.shader = ui.Gradient.linear(
    centre - axis * .5,
    centre + axis * .5,
    [
      dark,
      satin,
      _mix(satin, shadow, .41),
      if (!needle) ...[shadow, crease, leaf, _core],
      shadow,
      satin,
      soft,
      light,
      _mix(light, flash, .38),
      _mix(light, flash, .72),
      _mix(light, flash, .38),
      light,
      satin,
      dark,
      shadow,
      if (!needle) ...[crease, _core, leaf],
      _mix(shadow, satin, .75),
      soft,
      satin,
      dark,
    ],
    [
      0,
      .105,
      .18,
      if (!needle) ...[.24, .252, .266, .279],
      .29,
      .36,
      .404,
      .435,
      .474,
      .492,
      .517,
      .543,
      .576,
      .607,
      .64,
      if (!needle) ...[.653, .673, .688],
      .71,
      .745,
      .79,
      1,
    ],
    TileMode.repeated,
  );
  canvas.drawRect(bounds, gradient);

  // During growth, the multi-colour layer is transparent along the brightest
  // facets. The original reflection can still travel through the new colours.
  if (merge > 0) {
    final spectrum = synastrySpectrum(glow);
    final amount = Curves.easeInOut.transform((merge / .43).clamp(0.0, 1.0));
    final start = bounds.topLeft + Offset(-w * .36, h * (merge * .56 - .29));
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = ui.Gradient.linear(
          start,
          start + Offset(w * .62, h * .4),
          [
            for (final c in [...spectrum, spectrum.first])
              c.withValues(alpha: .78 * amount),
          ],
          [for (var i = 0; i <= spectrum.length; i++) i / spectrum.length],
          TileMode.repeated,
        ),
    );
  }

  // Hair-thin glints follow the curvature of the hammered foil.
  canvas.save();
  canvas.translate(bounds.left, bounds.top);
  final local = Offset.zero & bounds.size;
  final veins = Path(), filament = Path();
  final rows = needle ? 4 : 19;
  final step = h / rows;
  for (var i = -1; i <= rows; i++) {
    final y = step * (i + .58 + .17 * math.sin(i * 1.4));
    final bend = step * (.36 + .32 * math.cos(i.toDouble()));
    veins.moveTo(0, y);
    veins.cubicTo(
      .35 * w,
      y + step * .74,
      .63 * w,
      y - step * 1.13,
      w,
      y - bend,
    );
    veins.cubicTo(.61 * w, y - step * 1.24, .35 * w, y + step * .86, 0, y);
    veins.close();
    filament.moveTo(0, y + 1.5);
    filament.cubicTo(
      .35 * w,
      y + step * .69,
      .63 * w,
      y - step * 1.10,
      w,
      y - bend + 1.5,
    );
  }
  final gilt = Paint()
    ..blendMode = BlendMode.srcATop
    ..shader = ui.Gradient.linear(
      centre - bounds.topLeft - axis * .5,
      centre - bounds.topLeft + axis * .5,
      [
        shadow.withValues(alpha: .28),
        _gold.withValues(alpha: needle ? .43 : .56),
        leaf.withValues(alpha: .86),
        flash.withValues(alpha: .95),
        _core.withValues(alpha: .86),
        leaf.withValues(alpha: .77),
        _gold.withValues(alpha: .51),
        shadow.withValues(alpha: .28),
      ],
      const [0, .16, .31, .45, .51, .63, .78, 1],
      TileMode.repeated,
    );
  canvas.drawPath(veins, gilt);
  canvas.drawPath(
    filament,
    gilt
      ..style = PaintingStyle.stroke
      ..strokeWidth = needle ? 1.4 : .88,
  );

  // Project both corners onto the light direction. Both ends of the band
  // are transparent, so the return happens entirely outside the artwork.
  final travel = w * normal.dx + h * normal.dy;
  final width = (needle ? h : w) * .65;
  final start = normal * ((time % 1) * (travel + width) - width);
  final clear = flash.withValues(alpha: 0);
  canvas.drawRect(
    local,
    Paint()
      ..blendMode = BlendMode.srcATop
      ..shader = ui.Gradient.linear(
        start,
        start + normal * width,
        [
          clear,
          light.withValues(alpha: .12),
          leaf.withValues(alpha: .51),
          flash.withValues(alpha: .84),
          peak,
          leaf.withValues(alpha: .86),
          flash.withValues(alpha: .73),
          light.withValues(alpha: .32),
          shadow.withValues(alpha: .12),
          clear,
        ],
        const [0, .19, .36, .442, .475, .489, .52, .6, .75, 1],
        TileMode.clamp,
      ),
  );
  if (!needle) {
    canvas.scale(w, h / 2);
    final grain = [
      const Color(0x99fff9cf),
      crease.withValues(alpha: .46),
      _mix(_champagne, flash, .29).withValues(alpha: .79),
    ];
    for (var i = 0; i < _brush.length; i++) {
      canvas.drawPoints(
        ui.PointMode.points,
        _brush[i],
        Paint()
          ..blendMode = BlendMode.srcATop
          ..color = grain[i]
          ..strokeWidth = (.63 + .24 * i) / w
          ..strokeCap = StrokeCap.round,
      );
    }
  }
  canvas.restore();
}

/// A continuous light source. The centre stays alight while the penumbra,
/// reflected colour and length of individual rays change out of phase.
void paintSynastrySun(
  Canvas canvas,
  Offset center,
  double radius,
  Color glow,
  double time, {
  double visibility = 1,
  bool rays = true,
}) {
  if (visibility <= 0 || radius <= 0) return;
  final a = time * _turn;
  final swell = .5 + .5 * math.sin(2 * a);
  final warmth = .5 + .5 * math.cos(3 * a + .6);
  final rim = _mix(glow, _gold, .18 + .49 * warmth);
  final inner = _mix(_champagne, _core, .21 + .69 * swell);
  final reach = radius * (1.05 + .54 * swell);
  final field = Rect.fromCircle(center: center, radius: reach);
  canvas.drawCircle(
    center,
    reach,
    Paint()
      ..shader = RadialGradient(
        colors: [
          inner.withValues(alpha: .99 * visibility),
          _champagne.withValues(alpha: (.78 + .14 * warmth) * visibility),
          rim.withValues(alpha: (.31 + .19 * warmth) * visibility),
          rim.withValues(alpha: 0),
        ],
        stops: [0, .15 + .07 * warmth, .39 + .09 * swell, 1],
      ).createShader(field),
  );
  canvas.save();
  canvas.translate(center.dx, center.dy);
  if (rays) {
    for (var i = 0; i < 16; i++) {
      final ray =
          radius *
          (i.isEven ? .55 : .31) *
          (.95 + .21 * math.sin(3 * a + i * 2.3));
      final width = radius * (i.isEven ? .066 : .025);
      final path = Path()
        ..moveTo(0, -ray)
        ..lineTo(width, 0)
        ..lineTo(-width, 0)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = (i.isEven ? _gold : rim).withValues(alpha: .8 * visibility),
      );
      canvas.drawLine(
        Offset.zero,
        Offset(0, -ray * .86),
        synastryConnectionStroke(
          inner.withValues(alpha: .95 * visibility),
          radius * .028,
        ),
      );
      canvas.rotate(math.pi / 8);
    }
  }
  paintSynastryStar(
    canvas,
    Offset.zero,
    radius * (.43 + .09 * warmth),
    _core.withValues(alpha: visibility),
  );
  canvas.drawCircle(
    Offset.zero,
    radius * .134,
    Paint()..color = Colors.white.withValues(alpha: visibility),
  );
  canvas.restore();
}
