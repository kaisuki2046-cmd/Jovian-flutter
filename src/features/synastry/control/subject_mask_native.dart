import 'dart:typed_data';

// Native builds use the same on-device, border-seeded cutout as the web fallback.
Future<Uint8List?> subjectMask(Uint8List pixels) async => null;
