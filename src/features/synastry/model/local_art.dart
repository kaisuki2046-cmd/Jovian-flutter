import 'dart:typed_data';
import 'playful_rarity.dart';

class LocalDoodle {
  const LocalDoodle({
    required this.color,
    required this.suggestion,
    required this.seed,
    required this.segmented,
    required this.wide,
    this.rarity,
  });

  final Uint8List color;
  final String? suggestion;
  final int seed;
  final bool segmented;
  final bool wide;
  final PlayfulRarity? rarity;

  Uint8List get png => color;
}
