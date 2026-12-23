import 'dart:typed_data';
import 'playful_rarity.dart';

class LocalDoodle {
  const LocalDoodle({
    required this.color,
    required this.suggestion,
    required this.seed,
    required this.segmented,
    required this.wide,
    this.analysis,
    PlayfulRarity? rarity,
  }) : _savedRarity = rarity;

  final Uint8List color;
  final String? suggestion;
  final int seed;
  final bool segmented;
  final bool wide;
  final DrawingAnalysis? analysis;
  final PlayfulRarity? _savedRarity;
  PlayfulRarity? get rarity => _savedRarity ?? analysis?.rarity;

  Uint8List get png => color;
}
