import 'dart:typed_data';
import '../model/local_art.dart';
import 'local_doodle.dart';
import 'synastry_object_vision.dart';

typedef LocalCapture = ({String name, String color, LocalDoodle drawing});

Future<LocalCapture> captureObject(
  Uint8List photo, {
  Future<ObjectGuess> Function(Uint8List) identify = identifyObject,
}) async {
  // The mask worker and the existing on-device classifier run concurrently.
  final result = await (
    drawLocalDoodle(photo),
    identify(photo).catchError((Object _) => (name: null, color: '')),
  ).wait;
  final drawing = result.$1;
  final guess = result.$2;
  return (
    drawing: drawing,
    name: drawing.suggestion ?? guess.name ?? '神秘搭子',
    color: guess.color,
  );
}
