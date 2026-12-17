import 'dart:typed_data';
import '../model/local_art.dart';
import '../model/playful_rarity.dart';
import 'subject_mask_native.dart'
    if (dart.library.js_interop) 'subject_mask_web.dart';

/// Optional, never delays the system picker. The draw path also works cold.
Future<void> prepareLocalDoodle() async {
  try {
    await preparePhoto();
  } catch (_) {
    // Retry on the selected photo and report any error in the editor.
  }
}

/// Only the color PNG crosses the worker bridge.
Future<LocalDoodle> drawLocalDoodle(
  Uint8List photo, {
  bool keepFrame = false,
}) async {
  // Reject an empty or truncated selection before booting or fetching WASM.
  if (photo.length < 12) throw const FormatException('照片不完整');
  final (color, full, suggestion) = await renderPhoto(
    photo,
    keepFrame: keepFrame,
  );
  final png = ByteData.sublistView(color);
  if (png.lengthInBytes < 24 || png.getUint32(0) != 0x89504e47) {
    throw const FormatException('转绘图片不完整');
  }
  var seed = 31;
  for (var i = 0; i < photo.length; i += 109) {
    seed = (seed * 31 + photo[i]) % 999983;
  }
  return LocalDoodle(
    color: color,
    seed: seed,
    segmented: !full,
    rarity: await readDrawingRarity(color),
    suggestion: suggestion,
    wide: png.getUint32(16) > png.getUint32(20) * .71,
  );
}
