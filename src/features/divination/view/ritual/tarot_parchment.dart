import 'package:material_ui/material_ui.dart';

import '../reading_background.dart';

/// Only the light table uses the paper texture and wash.
class TarotParchment extends StatelessWidget {
  const TarotParchment({super.key, required this.night, required this.drawing});

  static const paper = AssetImage(
    'src/features/divination/assets/paper/tarot.png',
  );

  final bool night, drawing;

  static Color baseColor(BuildContext context, bool night) => night
      ? Theme.of(context).scaffoldBackgroundColor
      : ReadingBackground.baseColor(false);

  // Keep the paper grain faint behind the detailed card backs.
  // dart format off
  static const _day = ColorFilter.matrix([
    .07, .14, .02, 0, 180,
    .07, .13, .02, 0, 187,
    .06, .11, .02, 0, 202,
      0,   0,   0, 1,   0,
  ]);
  // dart format on

  @override
  Widget build(BuildContext context) {
    const key = ValueKey('tarot-parchment');
    if (night) {
      return ColoredBox(key: key, color: baseColor(context, night));
    }
    return ReadingBackground(
      stage: drawing ? ReadingStage.draw : ReadingStage.preparation,
      child: const DecoratedBox(
        key: key,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: paper,
            fit: BoxFit.cover,
            opacity: .05,
            filterQuality: FilterQuality.medium,
            colorFilter: _day,
          ),
        ),
      ),
    );
  }
}
