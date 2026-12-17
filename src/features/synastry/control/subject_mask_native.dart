import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'doodle_runtime.dart';

const _root = 'web/doodle/';
const _assets = [
  'net.js',
  'solo.wasm',
  'cut.bin',
  'ink.bin',
  'subject.js',
  'sketch.js',
  'compose.js',
  'portrait.js',
  'landmarks.js',
  'vision_bundle.js',
  'vision_wasm_internal.js',
  'face_landmarker.task',
];

// Keep the controller, callbacks and image outside the isolate's closure.
Future<Uint8List> _prepare(Directory dir) =>
    Isolate.run(() => readRuntime(dir, 'vision_wasm_internal.wasm'));

Future<Uint8List?> _bundled(String name) async {
  if (!_assets.contains(name) &&
      !const {
        'pool.wasm',
        'lane.js',
        'native.html',
        'doodle.js',
      }.contains(name))
    return null;
  return Uint8List.sublistView(await rootBundle.load('$_root$name'));
}

typedef _Result = (Uint8List, bool, String?);

_Session? _session;
Future<void>? _opening;
Timer? _idle;
bool _drawing = false;

void _expire(_Session session, int seconds) {
  _idle?.cancel();
  _idle = Timer(Duration(seconds: seconds), () {
    _session = null;
    unawaited(session.close());
  });
}

/// Start the protected loopback document while the system picker is open.
/// If selection finishes early the draw shares the same initialization.
Future<void> preparePhoto() async {
  if (_drawing || _opening != null) return;
  _idle?.cancel();
  final session = _session ??= _Session();
  try {
    if (!session.loaded) await (_opening = session.open());
    if (!_drawing && session.server != null) {
      await session.view.runJavaScript('void self.prepareDoodle()');
    }
  } finally {
    _opening = null;
    if (!_drawing) {
      if (session.loaded) {
        _expire(session, 20);
      } else {
        _session = null;
        await session.close();
      }
    }
  }
}

/// Reuse the document and verified static resources during a burst. Heavy
/// workers die as soon as they finish, independently of this short timer.
Future<_Result> renderPhoto(Uint8List photo, {bool keepFrame = false}) async {
  if (_drawing) throw StateError('上一张还在转绘中');
  if (photo.isEmpty) throw const FormatException('照片为空');
  _drawing = true;
  _idle?.cancel();
  try {
    final session = _session ??= _Session();
    if (!session.loaded) await (_opening ?? session.open());
    final result = await session.draw(photo, keepFrame);
    _expire(session, 8);
    return result;
  } catch (_) {
    final session = _session;
    _session = null;
    await session?.close();
    rethrow;
  } finally {
    _drawing = false;
  }
}

class _Session {
  static const channel = 'JovianArt';
  bool loaded = false;
  final runtimes = <String, Uint8List>{};
  HttpServer? server;
  Uri? start;
  final view = WebViewController();
  var ready = Completer<bool>();
  Completer<Map<String, dynamic>>? active;
  final out = BytesBuilder(copy: false);
  Future<void> send(String name, Uint8List bytes) async {
    const step = 192 * 1024;
    for (int offset = 0; offset < bytes.length; offset += step) {
      final end = (offset + step).clamp(0, bytes.length);
      final chunk = base64Encode(Uint8List.sublistView(bytes, offset, end));
      await view.runJavaScript("add('$name','$chunk',${end == bytes.length})");
    }
  }

  Future<void> open() async {
    final dir = await getApplicationSupportDirectory();
    await view.setJavaScriptMode(JavaScriptMode.unrestricted);
    await view.setNavigationDelegate(
      NavigationDelegate(
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && !ready.isCompleted) {
            ready.complete(false);
            start = null;
          }
        },
        onNavigationRequest: (r) {
          final uri = Uri.tryParse(r.url);
          if (start != null && uri == start) return NavigationDecision.navigate;
          return uri != null &&
                  uri.scheme == 'file' &&
                  uri.path.endsWith('/${_root}native.html')
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
      ),
    );
    await view.addJavaScriptChannel(
      channel,
      onMessageReceived: (e) {
        final s = e.message;
        if (!ready.isCompleted) {
          if (s == 'ready' || s == 'threads') ready.complete(s == 'threads');
          return;
        }
        final done = active;
        if (done == null || done.isCompleted) return;
        try {
          if (s.startsWith('png ')) {
            out.add(base64Decode(s.substring(4)));
          } else if (s.startsWith('error ')) {
            done.completeError(StateError(s));
          } else {
            done.complete(jsonDecode(s) as Map<String, dynamic>);
          }
        } catch (error) {
          done.completeError(error);
        }
      },
    );
    try {
      final random = Random.secure();
      final key = base64Url.encode(
        List.generate(18, (_) => random.nextInt(256)),
      );
      server = await serveDoodle(key, runtimes, _bundled);
      start = Uri.parse('http://127.0.0.1:${server!.port}/$key/native.html');
      await view.loadRequest(start!);
      await ready.future.timeout(const Duration(seconds: 4));
    } on Exception {
      start = null;
    }
    // Some embedded browsers disallow loopback. Keep the single-thread
    // file bridge for those devices without changing app transport policy.
    if (start == null) {
      await server?.close(force: true);
      server = null;
      ready = Completer<bool>();
      await view.loadFlutterAsset('${_root}native.html');
      await ready.future.timeout(const Duration(seconds: 12));
    }
    try {
      runtimes['vision_wasm_internal.wasm'] = await _prepare(dir);
    } on Exception {
      throw const FormatException('转绘资源加载失败，请联网重试。');
    }
    if (server == null) {
      final unzip = await view.runJavaScriptReturningResult(
        "typeof DecompressionStream === 'function'",
      );
      for (final e in runtimes.entries) {
        if (unzip == true || unzip == 1) {
          await send('${e.key}.gz', e.value);
        } else {
          await send(e.key, Uint8List.fromList(gzip.decode(e.value)));
        }
      }
      runtimes.clear();
      for (final name in _assets) {
        await send(name, (await _bundled(name))!);
      }
    }
    loaded = true;
  }

  Future<_Result> draw(Uint8List photo, bool keepFrame) async {
    final done = active = Completer<Map<String, dynamic>>();
    try {
      await send(keepFrame ? 'frame' : 'photo', photo);
      final meta = await done.future.timeout(const Duration(seconds: 100));
      return (
        out.takeBytes(),
        meta['full'] as bool,
        meta['suggestion'] as String?,
      );
    } finally {
      active = null;
    }
  }

  Future<void> close() async {
    await server?.close(force: true);
    await view.removeJavaScriptChannel(channel);
    await view.loadHtmlString('<!doctype html>');
  }
}
