import 'package:material_ui/material_ui.dart';

import '../../../ui/orbit_dial.dart';
import 'fortune_period_palette.dart';

/// The orbital chart follows the period card's palette.
class FortuneExampleOrbit extends StatelessWidget {
  const FortuneExampleOrbit({super.key, required this.colors});

  final FortuneOrbitColors colors;
  static const _artSize = 82.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    // Keep the headline width and row height. Only the two polar stars
    // extend into the gaps above and below the headline (under 5 dp).
    width: 76,
    height: 66,
    child: OverflowBox(
      minWidth: _artSize,
      maxWidth: _artSize,
      minHeight: _artSize,
      maxHeight: _artSize,
      child: OrbitDial.compass(colors: colors),
    ),
  );
}
