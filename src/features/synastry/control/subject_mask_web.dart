import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<Uint8List?> subjectMask(Uint8List pixels) async {
  final worker = web.Worker(
    Uri.base.resolve('doodle/subject.js').toString().toJS,
  );
  try {
    final result = Completer<Uint8List?>();
    worker.onmessage = ((web.MessageEvent event) {
      final bytes = event.data;
      if (!result.isCompleted)
        result.complete(bytes == null ? null : (bytes as JSUint8Array).toDart);
    }).toJS;
    worker.onerror = ((web.Event _) {
      if (!result.isCompleted) result.complete(null);
    }).toJS;
    worker.postMessage(pixels.toJS);
    return await result.future.timeout(
      const Duration(seconds: 18),
      onTimeout: () => null,
    );
  } finally {
    worker.terminate();
  }
}
