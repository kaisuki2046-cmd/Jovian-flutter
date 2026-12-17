import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

@JS('drawDoodle')
external JSPromise<_Result> _draw(web.Blob file, JSObject options);

@JS('prepareDoodle')
external void _prepare();

Future<void> preparePhoto() async {
  await (_ready ??= _load());
  _prepare();
}

extension type _Result(JSObject _) implements JSObject {
  external JSUint8Array get png;
  external bool get full;
  external String? get suggestion;
}

// Loaded on the first item photo only. Both the embedded simulator and the
// normal web entry resolve the same assets without changing their HTML.
Future<void>? _ready;
Future<void> _load() async {
  final script = web.HTMLScriptElement()
    ..src = Uri.base.resolve('doodle/doodle.js').toString();
  final loaded = Future.any([
    script.onLoad.first.then((_) {}),
    script.onError.first.then<void>((_) => throw StateError('转绘组件加载失败')),
  ]);
  web.document.head!.appendChild(script);
  try {
    await loaded.timeout(const Duration(seconds: 15));
  } catch (_) {
    script.remove();
    _ready = null;
    rethrow;
  }
}

Future<(Uint8List, bool, String?)> renderPhoto(
  Uint8List photo, {
  bool keepFrame = false,
}) async {
  try {
    await (_ready ??= _load());
    final file = web.Blob(<web.BlobPart>[photo.toJS].toJS);
    final art = await _draw(
      file,
      {'full': keepFrame, 'pen': .76, 'portrait': true}.jsify() as JSObject,
    ).toDart;
    return (art.png.toDart, art.full, art.suggestion);
  } catch (_) {
    throw const FormatException('转绘资源加载或运行失败，请刷新页面后重试。');
  }
}
