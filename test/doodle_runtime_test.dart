import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import '../src/features/synastry/control/doodle_runtime.dart';

void main() {
  test('local page can read its assets only while the job is active', () async {
    final client = HttpClient()..findProxy = (_) => 'DIRECT';
    final server = await serveDoodle(
      'session',
      (name) async => name == 'doodle.js' ? Uint8List.fromList([65]) : null,
    );
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });
    Future<int> request(String path, [String method = 'GET']) async {
      final req = await client.openUrl(
        method,
        Uri.parse('http://127.0.0.1:${server.port}/$path'),
      );
      final res = await req.close();
      await res.drain<void>();
      if (res.statusCode == 200) {
        expect(
          res.headers.value('Cross-Origin-Embedder-Policy'),
          'require-corp',
        );
        expect(res.headers.value('Cross-Origin-Opener-Policy'), 'same-origin');
      }
      return res.statusCode;
    }

    expect(await request('session/doodle.js'), 200);
    expect(await request('other/doodle.js'), 403);
    expect(await request('session/photo'), 404);
    expect(await request('session/threads/doodle.js'), 403);
    expect(await request('session/doodle.js', 'POST'), 403);
  });
}
