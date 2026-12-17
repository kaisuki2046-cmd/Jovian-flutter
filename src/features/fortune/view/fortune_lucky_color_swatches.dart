import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/fortune_note_content.dart';

class FortuneLuckyColorSwatches extends StatelessWidget {
  const FortuneLuckyColorSwatches({
    super.key,
    required this.colors,
    required this.artworkHeight,
    this.labelColor,
  });

  final List<FortuneLuckyColor> colors;
  final double artworkHeight;
  final Color? labelColor;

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
    final labelWidth = colors.length < 3 && colors.any((s) => s.label.length > 3)
        ? 52.0
        : artworkHeight * .66;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        FortuneColorDiamonds(colors: colors, height: artworkHeight),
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
              for (final label in labels)
                Flexible(child: SizedBox(width: labelWidth, child: label)),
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
  });

  final List<FortuneLuckyColor> colors;
  final double height;

  @override
  Widget build(BuildContext context) {
    final side = height * .66;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Each painted square is wider than its layout slot after rotation.
    // Painting left to right lets the next tile cover a quarter of this one.
    return SizedBox(
      height: height,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.all((height - side) / 2),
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
                      borderRadius: BorderRadius.circular(side * .13),
                      border: shade.color.computeLuminance() > .80
                          ? Border.all(
                              color: Colors.black.withValues(alpha: .22),
                              width: .65,
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: dark ? .22 : .12,
                          ),
                          offset: Offset(0, height / 32),
                          blurRadius: height * .08,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
