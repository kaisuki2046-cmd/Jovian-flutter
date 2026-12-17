import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/glyph_style.dart';
import '../../../ui/orbit_dial.dart';
import 'fortune_glass_glyph.dart';
import 'fortune_period_palette.dart';

/// The glass motif stays upright as two small highlights orbit around it.
class FortuneExampleOrbit extends StatelessWidget {
  const FortuneExampleOrbit({
    super.key,
    required this.colors,
    this.period = FortunePeriod.day,
  });

  final FortuneOrbitColors colors;
  final FortunePeriod period;
  static const _artSize = 82.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 76,
    height: 66,
    child: OverflowBox(
      minWidth: _artSize,
      maxWidth: _artSize,
      minHeight: _artSize,
      maxHeight: _artSize,
      child: OrbitDial.layers((
        base: _Highlights(_LightLayer.halo, colors),
        outer: _Highlights(_LightLayer.outer, colors),
        inner: _Highlights(_LightLayer.inner, colors),
        foreground: FortuneGlyphPainter(
          switch (period) {
            FortunePeriod.day => FortuneMotif.sunrise,
            FortunePeriod.week => FortuneMotif.agenda,
            FortunePeriod.month => FortuneMotif.crescent,
            FortunePeriod.year => FortuneMotif.crown,
          },
          Theme.of(context).brightness,
          accent: colors.glint,
        ),
      )),
    ),
  );
}

enum _LightLayer { halo, outer, inner }

class _Highlights extends CustomPainter {
  const _Highlights(this.layer, this.colors);

  final _LightLayer layer;
  final FortuneOrbitColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 82, size.height / 82);
    switch (layer) {
      case _LightLayer.halo:
        const area = Rect.fromLTWH(4, 4, 74, 74);
        final wash = RadialGradient(
          colors: [
            colors.core.withValues(alpha: .72),
            colors.disc.withValues(alpha: 0),
          ],
        );
        canvas.drawOval(area, Paint()..shader = wash.createShader(area));
      case _LightLayer.outer:
        canvas.drawPath(
          jovianGlyphSpark(10.5, 21, 4.3),
          Paint()..color = colors.ring,
        );
        canvas.drawPath(
          jovianGlyphSpark(71.5, 61, 3.3),
          Paint()..color = colors.glint,
        );
      case _LightLayer.inner:
        canvas.drawCircle(
          const Offset(17, 65),
          1.7,
          Paint()..color = colors.glint,
        );
        canvas.drawPath(
          jovianGlyphSpark(65, 17, 2.9),
          Paint()..color = colors.planet,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Highlights old) =>
      old.colors != colors || old.layer != layer;
}
