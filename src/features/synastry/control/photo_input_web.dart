import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:web/web.dart' as web;

/// Read the File itself. No blob URL fetch, even in the locked-down local preview.
Future<Uint8List?> pickPhoto(ImageSource source) async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*'
    ..setAttribute('hidden', '');
  if (source == ImageSource.camera)
    input.setAttribute('capture', 'environment');
  final result = Completer<web.File?>();
  input.addEventListener(
    'cancel',
    ((web.Event e) {
      if (!result.isCompleted) result.complete(null);
    }).toJS,
  );
  input.addEventListener(
    'change',
    ((web.Event e) {
      if (!result.isCompleted) result.complete(input.files?.item(0));
    }).toJS,
  );
  web.document.body!.appendChild(input);
  try {
    input.click();
    final file = await result.future;
    if (file == null) return null;
    if (file.size > 12 * 1024 * 1024)
      throw const FormatException('Photo too large');
    return (await file.arrayBuffer().toDart).toDart.asUint8List();
  } finally {
    input.remove();
  }
}
