import 'dart:io';
import 'dart:typed_data';

// Immutable resources only, never the photo. A temporary loopback origin
// lets capable WebViews use SIMD threads and stream WASM without base64.
Future<HttpServer> serveDoodle(
  String key,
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
      final bytes = await bundled(file);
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
