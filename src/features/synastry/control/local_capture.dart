import 'dart:typed_data';
import '../model/local_art.dart';
import 'local_doodle.dart';
import 'synastry_object_vision.dart';

typedef LocalCapture = ({String name, String color, LocalDoodle drawing});

Future<LocalCapture> captureObject(
  Uint8List photo, {
  Future<ObjectGuess> Function(Uint8List) identify = identifyObject,
}) async {
  // Draw the colored illustration while the on-device classifier guesses the item name.
  final result = await (
    drawLocalDoodle(photo),
    identify(photo).catchError((Object _) => (name: null, color: '')),
  ).wait;
  final drawing = result.$1;
  final guess = result.$2;
  return (
    drawing: drawing,
    name: resolveObjectName(drawing, guess.name),
    color: guess.color,
  );
}

/// Combine the actual rendered silhouette with both classifier views. This
/// is the suggested name only. A user's own category always has priority.
String resolveObjectName(LocalDoodle drawing, String? guess) {
  final hint = drawing.suggestion;
  if (hint != null && hint.trim().isNotEmpty) return hint;
  final shape = drawing.segmented ? drawing.analysis : null;
  if (guess == '漫画书' && !drawing.segmented) return '表情包';
  if (guess == '玩偶' && shape?.longEars == true) return '长耳兔玩偶';
  if (shape?.roundOutline == true) {
    if (guess == '头盔') return '运动球';
    if (guess == null || guess == '卡通摆件') return '圆形印花';
  }
  if (guess == '乒乓球' && shape != null && !shape.roundOutline) {
    return shape.expression != null ? '卡通形象' : '神秘搭子';
  }
  if (guess == null && shape?.expression != null) return '卡通形象';
  return guess ?? '神秘搭子';
}
