import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import '../src/features/synastry/requests/object_doodle.dart';
import '../src/features/synastry/view/object_doodle_panel.dart';

void main() {
  final url = Uri.parse('http://127.0.0.1:8177/api/doodle');
  final picture = File(
    'src/features/synastry/assets/share-relationship-meme.png',
  ).readAsBytesSync();
  final result = jsonEncode({
    'title': '一口未了',
    'setup': '刚认识时，',
    'punch': '我还是冰的。',
    'art': 'data:image/png;base64,${base64Encode(picture)}',
  });
  test(
    'Only pixels are submitted. Same photo shares a future, replacements start a new one.',
    () async {
      var count = 0;
      final session = DoodleSession(
        clientFactory: () => MockClient((req) async {
          count++;
          expect(req.url, url);
          expect(req.headers['X-Jovian-Photo'], 'photo-to-doodle');
          expect(req.bodyBytes, picture);
          return http.Response.bytes(utf8.encode(result), 200);
        }),
      );
      final one = session.load(picture, endpoint: url);
      expect(identical(one, session.load(picture, endpoint: url)), true);
      expect((await one).title, '一口未了');
      await session.load(Uint8List.fromList(picture), endpoint: url);
      expect(count, 2);
      session.retain(null);
    },
  );
  test(
    'Unavailable service never substitutes a photograph or a sample',
    () async {
      final session = DoodleSession(
        clientFactory: () => MockClient(
          (_) async => http.Response('{"error":"not_configured"}', 503),
        ),
      );
      await expectLater(
        session.load(picture, endpoint: url),
        throwsA(isA<DoodleFailure>()),
      );
      session.retain(null);
    },
  );
  testWidgets('Hand drawn report at narrow width with large type', (
    tester,
  ) async {
    final session = DoodleSession(
      clientFactory: () => MockClient(
        (_) async => http.Response.bytes(utf8.encode(result), 200),
      ),
    );
    await session.load(picture, endpoint: url);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: SingleChildScrollView(
              child: SizedBox(
                width: 270,
                child: ObjectDoodlePanel(photo: picture, session: session),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('一口未了'), findsOneWidget);
    expect(find.byKey(const ValueKey('object-doodle')), findsOneWidget);
    expect(tester.takeException(), isNull);
    session.retain(null);
  });
}
