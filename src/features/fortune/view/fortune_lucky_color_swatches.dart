import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_glyph.dart';
import '../../../ui/interface_language.dart';
import '../model/fortune_note_content.dart';

class FortuneLuckyColorSwatches extends StatelessWidget {
  const FortuneLuckyColorSwatches({
    super.key,
    required this.colors,
    required this.artworkHeight,
    this.labelColor,
    this.glossy = true,
  });

  final List<FortuneLuckyColor> colors;
  final double artworkHeight;
  final Color? labelColor;
  final bool glossy;

  @override
  Widget build(BuildContext context) {
    if (colors.isEmpty) return const SizedBox.shrink();
    final labelStyle = labelColor == null
        ? null
        : Theme.of(context).textTheme.labelSmall?.copyWith(
            color: labelColor,
            fontSize: 11,
            height: 1.2,
          );
    final labels = [
      for (final shade in colors)
        UiText(shade.label, style: labelStyle, textAlign: TextAlign.center),
    ];
    // Keep each name under its own diamond. Allow longer translations and
    // enlarged text to wrap as whole names without scaling down the text.
    final wrap =
        context.uiLanguage == InterfaceLanguage.english ||
        MediaQuery.textScalerOf(context).scale(12) > 12;
    final labelWidth =
        colors.length < 3 && colors.any((s) => s.label.length > 3)
        ? 52.0
        : artworkHeight * .66;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        FortuneColorDiamonds(
          colors: colors,
          height: artworkHeight,
          glossy: glossy,
        ),
        if (wrap)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: labels,
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, label) in labels.indexed)
                Flexible(
                  child: SizedBox(
                    width: glossy
                        ? labelWidth
                        : colors[index].label.length > 3
                        ? 50
                        : 38,
                    child: label,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class FortuneColorDiamonds extends StatelessWidget {
  const FortuneColorDiamonds({
    super.key,
    required this.colors,
    required this.height,
    this.glossy = true,
  });

  final List<FortuneLuckyColor> colors;
  final double height;
  final bool glossy;

  @override
  Widget build(BuildContext context) {
    // The two flat diamonds share the visual weight of one daily icon.
    final side = glossy
        ? height * .66
        : colors.any((shade) => shade.label.length > 3)
        ? height * .57
        : height * .50;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Each painted square is wider than its layout slot after rotation.
    // Painting left to right lets the next tile cover a quarter of this one.
    return SizedBox(
      height: height,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: glossy ? (height - side) / 2 : side * .22,
            vertical: (height - side) / 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final shade in colors)
                Transform.rotate(
                  angle: math.pi / 4,
                  child: Container(
                    width: side,
                    height: side,
                    decoration: BoxDecoration(
                      color: shade.color,
                      // The two side corners overlap after the 45° rotation.
                      // Keep the sampled colour intact across the centre.
                      gradient: !glossy
                          ? null
                          : LinearGradient(
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                              colors: [
                                shade.color.withValues(alpha: .55),
                                shade.color,
                                shade.color,
                                shade.color.withValues(alpha: .55),
                              ],
                              stops: const [0, .32, .68, 1],
                            ),
                      borderRadius: BorderRadius.circular(side * .13),
                      border: shade.color.computeLuminance() > .80
                          ? Border.all(
                              color: Colors.black.withValues(alpha: .22),
                              width: .65,
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: glossy
                              ? Color.lerp(
                                  shade.color,
                                  Colors.black,
                                  dark ? .36 : .23,
                                )!.withValues(alpha: dark ? .32 : .22)
                              : Colors.black.withValues(
                                  alpha: dark ? .22 : .12,
                                ),
                          offset: Offset(0, height / 32),
                          blurRadius: height * .08,
                        ),
                      ],
                    ),
                    child: glossy
                        ? const CustomPaint(painter: _SwatchReflection())
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// The base of each swatch is the actual lucky colour. Keep the middle clear
// and confine the specular reflection to the top and the bevel.
class _SwatchReflection extends CustomPainter {
  const _SwatchReflection();

  static final _pane = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 24, 24),
        const Radius.circular(3.12),
      ),
    );
  static final _rim = Path.combine(
    PathOperation.difference,
    _pane,
    _pane.shift(const Offset(.82, .82)),
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    canvas.glassWash(_pane, const [
      Color(0xd4ffffff),
      Color(0x00ffffff),
      Color(0x35ffffff),
    ]);
    canvas.glassFill(_rim, const Color(0x99ffffff), blur: .72);
    canvas.glassWash(_rim, const [Color(0xfaffffff), Color(0x55ffffff)]);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SwatchReflection oldDelegate) => false;
}
