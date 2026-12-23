import 'package:material_ui/material_ui.dart';

/// Reuse the journal paper's grain, but compress its contrast into a cool
/// range so neither the yellow cast nor the dark stains compete with the deck.
class TarotParchment extends StatelessWidget {
  const TarotParchment({super.key, required this.night});

  static const paper = AssetImage(
    'src/features/divination/assets/paper/tarot.png',
  );

  final bool night;

  static Color baseColor(bool night) =>
      night ? const Color(0xff252b3a) : const Color(0xffe3e8f1);

  // Keep the paper grain faint behind the detailed card backs.
  // dart format off
  static const _day = ColorFilter.matrix([
    .07, .14, .02, 0, 180,
    .07, .13, .02, 0, 187,
    .06, .11, .02, 0, 202,
      0,   0,   0, 1,   0,
  ]);
  static const _night = ColorFilter.matrix([
    .04, .07, .01, 0, 13,
    .04, .07, .01, 0, 19,
    .04, .08, .02, 0, 30,
      0,   0,   0, 1,  0,
  ]);
  // dart format on

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: DecoratedBox(
      key: const ValueKey('tarot-parchment'),
      decoration: BoxDecoration(
        color: baseColor(night),
        image: DecorationImage(
          image: paper,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          colorFilter: night ? _night : _day,
        ),
      ),
    ),
  );
}
