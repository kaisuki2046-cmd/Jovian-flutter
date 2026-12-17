import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

// Only these versioned, public binaries can be fetched. This module
// receives a cache directory and a filename, never a photograph or user data.
const doodleRuntimes = {
  'vision_wasm_internal.wasm': (
    package: '@mediapipe/tasks-vision@0.10.14/wasm',
    bytes: 9423986,
    sha: 'f82a8e6c05e08a44cc9f9e7ec5f845935bcbb1b1500ebe8c2f4812fb4e2917dc',
  ),
};

/// Keep a compressed copy. Check the uncompressed binary on *every* read,
/// including cache hits. Call from an isolate so hashing never blocks input.
Future<Uint8List> readRuntime(Directory dir, String name) async {
  final spec = doodleRuntimes[name]!;
  final file = File('${dir.path}/${spec.sha}.gz');
  Future<bool> valid(Uint8List packed) async {
    var size = 0;
    final stream = gzip.decoder.bind(Stream.value(packed)).map((chunk) {
      size += chunk.length;
      if (size > spec.bytes) throw const FormatException('invalid length');
      return chunk;
    });
    final digest = await sha256.bind(stream).single;
    return size == spec.bytes && digest.toString() == spec.sha;
  }

  if (await file.exists()) {
    try {
      if (await file.length() <= spec.bytes) {
        final packed = await file.readAsBytes();
        if (await valid(packed)) return packed;
      }
    } on Exception {
      // A truncated or corrupt cache is repaired below.
    }
  }
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final url = Uri.https('cdn.jsdelivr.net', '/npm/${spec.package}/$name');
    final req = await client.getUrl(url);
    req.followRedirects = false;
    final res = await req.close().timeout(const Duration(seconds: 18));
    if (res.statusCode != HttpStatus.ok)
      throw HttpException('HTTP ${res.statusCode}');
    final data = BytesBuilder(copy: false);
    var size = 0;
    final body = res.timeout(const Duration(seconds: 15)).map((chunk) {
      size += chunk.length;
      if (size > spec.bytes) throw const FormatException('invalid length');
      return chunk;
    });
    await gzip.encoder.bind(body).forEach(data.add);
    final packed = data.takeBytes();
    if (!await valid(packed)) throw const FormatException('invalid runtime');
    await dir.create(recursive: true);
    final temp = File(
      '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    try {
      await temp.writeAsBytes(packed, flush: true);
      await temp.rename(file.path);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
    return packed;
  } finally {
    client.close(force: true);
  }
}

// Immutable resources only, never the photo. A temporary loopback origin
// lets capable WebViews use SIMD threads and stream WASM without base64.
Future<HttpServer> serveDoodle(
  String key,
  Map<String, Uint8List> runtimes,
  Future<Uint8List?> Function(String) bundled,
) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((r) async {
    final res = r.response;
    try {
      final path = r.uri.pathSegments;
      if (r.method != 'GET' ||
          r.headers.host != '127.0.0.1' ||
          r.headers.port != server.port ||
          path.length != 2 ||
          path.first != key) {
        res.statusCode = 403;
        return;
      }
      final file = path.last;
      final compressed = runtimes[file];
      final bytes = compressed ?? await bundled(file);
      if (bytes == null) {
        res.statusCode = 404;
        return;
      }
      res.headers
        ..set('Cross-Origin-Opener-Policy', 'same-origin')
        ..set('Cross-Origin-Embedder-Policy', 'require-corp')
        ..set('Cross-Origin-Resource-Policy', 'same-origin')
        ..set('Cache-Control', 'no-store')
        ..set(
          'Content-Security-Policy',
          "default-src 'none'; script-src 'self' 'unsafe-inline' 'wasm-unsafe-eval' blob:; worker-src 'self' blob:; connect-src 'self' blob:; frame-ancestors 'none'",
        )
        ..set('Content-Type', switch (file.split('.').last) {
          'html' => 'text/html; charset=utf-8',
          'js' => 'text/javascript',
          'wasm' => 'application/wasm',
          _ => 'application/octet-stream',
        });
      if (compressed != null) res.headers.set('Content-Encoding', 'gzip');
      res.contentLength = bytes.length;
      res.add(bytes);
    } catch (_) {
      // A dismissed picker may have already disconnected its WebView.
    } finally {
      try {
        await res.close();
      } catch (_) {}
    }
  });
  return server;
}
