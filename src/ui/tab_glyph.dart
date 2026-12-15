import 'package:material_ui/material_ui.dart';

import 'jovian_artwork.dart';

enum TabGlyphShape { chart, match, oracle, message, profile }

class TabGlyph extends StatelessWidget {
  const TabGlyph(this.shape, {super.key, this.selected = false, this.color});

  final TabGlyphShape shape;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(24),
    painter: artwork(Theme.of(context).brightness),
  );

  CustomPainter artwork(Brightness brightness, {bool? filled}) {
    final symbol = switch (shape) {
      TabGlyphShape.chart => JovianSymbol.natal,
      TabGlyphShape.match => JovianSymbol.match,
      TabGlyphShape.oracle => JovianSymbol.cards,
      TabGlyphShape.message => JovianSymbol.mail,
      TabGlyphShape.profile => JovianSymbol.profile,
    };
    final idle = brightness == Brightness.dark
        ? const Color(0xffc2c2c2)
        : const Color(0xff737373);
    return JovianArtwork(symbol, filled ?? selected, color ?? idle);
  }
}
