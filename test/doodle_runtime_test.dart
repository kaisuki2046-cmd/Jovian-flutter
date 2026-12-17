import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import '../src/features/synastry/control/doodle_runtime.dart';

void main() {
  test('cached runtimes are verified and usable without networking', () async {
    final dir = await Directory.systemTemp.createTemp('doodle-test-');
    addTearDown(() => dir.delete(recursive: true));
    for (final entry in doodleRuntimes.entries) {
      final wasm = await File('web/doodle/${entry.key}').readAsBytes();
      final packed = gzip.encode(wasm);
      await File('${dir.path}/${entry.value.sha}.gz').writeAsBytes(packed);
      await HttpOverrides.runZoned(() async {
        final cached = await readRuntime(dir, entry.key);
        expect(cached.length, packed.length);
      }, createHttpClient: (_) => throw StateError('unexpected download'));
    }
  });

  test('a corrupted download cannot run as cached code', () async {
    final dir = await Directory.systemTemp.createTemp('doodle-test-');
    addTearDown(() => dir.delete(recursive: true));
    final spec = doodleRuntimes.entries.first;
    await File(
      '${dir.path}/${spec.value.sha}.gz',
    ).writeAsBytes(gzip.encode([1, 2, 3]));
    await HttpOverrides.runZoned(() async {
      await expectLater(
        readRuntime(dir, spec.key),
        throwsA(isA<SocketException>()),
      );
    }, createHttpClient: (_) => throw const SocketException('offline'));
  });

  test('local page can read its assets only while the job is active', () async {
    final client = HttpClient()..findProxy = (_) => 'DIRECT';
    final server = await serveDoodle(
      'session',
      {},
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
