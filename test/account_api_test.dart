import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../src/features/account/auth/model/phone_binding.dart';
import '../src/features/account/auth/model/session.dart';
import '../src/features/account/auth/requests/account_api.dart';
import '../src/features/account/auth/requests/phone_binding_api.dart';
import '../src/features/account/profile/model/profile_preview.dart';
import '../src/features/account/reading-profile/model/account_birth_fields.dart';
import '../src/features/account/reading-profile/model/account_reading_profile.dart';
import '../src/features/account/reading-profile/requests/account_birth_api.dart';
import '../src/features/account/settings/model/agreements.dart';
import '../src/features/account/settings/model/privacy_request.dart';
import '../src/features/account/settings/requests/agreements_api.dart';
import '../src/features/account/settings/requests/privacy_requests_api.dart';
import '../src/shared/http/json_client.dart';

class _TestTokenStore implements NativeSessionStorage {
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String? token) async => this.token = token;
}

http.Response _json(Object value, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(value)), status);

Map<String, Object?> _document(String id) => {
  'id': id,
  'version': 'v1',
  'hash': 'hash-$id',
  'title': id,
  'state': 'preview',
  'sections': [
    {'title': '用途', 'text': '确认时发送版本号和摘要'},
  ],
};

void main() {
  test(
    'password recovery passes a native guest only when completing',
    () async {
      const phone = '+8613900139000';
      final guest = 'g' * 43;
      final storage = _TestTokenStore()..token = guest;
      final api = AccountApi(
        JsonHttpClient(
          base: Uri.parse('https://account.example.test'),
          client: MockClient((request) async {
            final action = request.url.pathSegments.last;
            expect(request.headers['x-app-client'], 'native');
            expect(
              request.headers['authorization'],
              action == 'complete' ? 'Bearer $guest' : null,
            );
            return switch (action) {
              'code' => _json({'challengeId': 'sms'}),
              'verify' => _json({'resetToken': 'r' * 43}),
              'complete' => http.Response('', 204),
              _ => fail('Unexpected request ${request.url.path}'),
            };
          }),
        ),
        nativeSession: storage,
      );
      addTearDown(api.close);
      final cancel = Completer<void>().future;
      final challenge = await api.issuePasswordRecovery(
        AccountIdentifier.parse(phone)!,
        cancel: cancel,
      );
      final token = await api.verifyPasswordRecovery(
        AccountIdentifier.parse(phone)!,
        challenge.id,
        '012345',
        cancel: cancel,
      );
      await api.completePasswordRecovery(
        AccountIdentifier.parse(phone)!,
        token,
        'fixture-next',
        keepGuest: true,
        cancel: cancel,
      );
      expect(storage.token, guest);
      await api.completePasswordRecovery(
        AccountIdentifier.parse(phone)!,
        token,
        'fixture-next',
        keepGuest: false,
        cancel: cancel,
      );
      expect(storage.token, isNull);
    },
  );

  test(
    'phone rebinding separates the two challenges and checks native owner',
    () async {
      const oldPhone = '+8613700137000';
      const newPhone = '+8613600136000';
      final storage = _TestTokenStore()..token = 'a' * 43;
      final writes = <Object?>[];
      var member = 'owner';
      final api = AccountApi(
        JsonHttpClient(
          base: Uri.parse('https://account.example.test'),
          client: MockClient((request) async {
            expect(request.headers['authorization'], 'Bearer ${storage.token}');
            expect(request.headers['x-app-client'], 'native');
            switch (request.url.path) {
              case '/account/session':
                return _json({
                  'user': {'id': member},
                });
              case '/account/auth/phone':
                return _json({'phone': oldPhone});
              case '/account/auth/phone/bind-current/code':
                expect(jsonDecode(request.body), {'phone': oldPhone});
                return _json({'challengeId': 'old-code'});
              case '/account/auth/phone/bind/code':
                expect(jsonDecode(request.body), {'phone': newPhone});
                return _json({
                  'challengeId': 'new-code',
                  'delivery': 'local-inbox',
                });
              case '/account/auth/phone/bind':
                writes.add(jsonDecode(request.body));
                return _json({'phone': newPhone});
              default:
                fail('Unexpected request ${request.url.path}');
            }
          }),
        ),
        nativeSession: storage,
      );
      addTearDown(api.close);
      final binding = PhoneBindingApi(api, 'owner', () => true);
      final cancel = Completer<void>().future;
      expect(await binding.bound(cancel: cancel), oldPhone);
      expect(maskAccountPhone(oldPhone), '137******00');
      final old = await binding.issue(
        BindingCodeTarget.current,
        oldPhone,
        cancel: cancel,
      );
      final next = await binding.issue(
        BindingCodeTarget.next,
        newPhone,
        cancel: cancel,
      );
      expect(next.localInbox, isTrue);
      expect(
        await binding.bind(
          next,
          '123456',
          current: old,
          currentCode: '012345',
          cancel: cancel,
        ),
        newPhone,
      );
      expect(writes, [
        {
          'phone': newPhone,
          'challengeId': 'new-code',
          'code': '123456',
          'currentChallengeId': 'old-code',
          'currentCode': '012345',
        },
      ]);
      member = 'other';
      await expectLater(
        binding.issue(BindingCodeTarget.next, newPhone, cancel: cancel),
        throwsA(isA<JsonRequestError>()),
      );
    },
  );

  test('privacy receipts and writes stay bound to the active member', () async {
    var activeMember = 'owner';
    final sent = <Object?>[];
    const record = {
      'id': 'receipt',
      'kind': 'correction',
      'detail': '出生日期',
      'createdAt': 1700000000000,
      'reviewedAt': null,
      'conclusion': null,
      'ownerId': 'owner',
    };
    final api = AccountApi(
      JsonHttpClient(
        base: Uri.parse('https://account.example.test'),
        client: MockClient((request) async {
          if (request.url.path == '/account/session')
            return _json({
              'user': {'id': activeMember},
            });
          expect(request.url.path, '/account/privacy-requests');
          if (request.method == 'GET') {
            expect(request.url.queryParameters['before'], 'cursor');
            return _json({
              'items': [record],
              'next': 'next',
              'canReview': false,
            });
          }
          sent.add(jsonDecode(request.body));
          return _json(record);
        }),
      ),
    );
    addTearDown(api.close);
    final privacy = PrivacyRequestsApi(api, 'owner', () => true);
    final page = await privacy.list(queue: false, before: 'cursor');
    expect(page.next, 'next');
    expect(page.receipts.single.ownerId, isNull);
    expect(page.receipts.single.kind, PrivacyRequestKind.correction);
    expect(
      (await privacy.submit(PrivacyRequestKind.correction, '出生日期')).id,
      'receipt',
    );
    activeMember = 'other';
    await expectLater(
      privacy.list(queue: false, before: 'cursor'),
      throwsA(isA<JsonRequestError>()),
    );
    await expectLater(
      privacy.submit(PrivacyRequestKind.correction, '越过账号'),
      throwsA(isA<JsonRequestError>()),
    );
    expect(sent, [
      {'kind': 'correction', 'detail': '出生日期'},
    ]);
  });

  test(
    'visitor preview keeps only fields allowed by the public projection',
    () {
      final preview = ProfilePreview.fromResponse({
        'profile': {
          'displayName': '资料主人',
          'bio': '保密简介',
          'email': 'example@example.test',
          'reading': {
            'birthDate': '1990-07-01',
            'birthTime': '12:??',
            'birthPlace': '上海市',
          },
        },
        'visibility': {
          'displayName': true,
          'bio': false,
          'birthDate': false,
          'birthTime': true,
          'birthPlace': true,
          'gender': false,
        },
      });
      expect(preview.profile.displayName, '资料主人');
      expect(preview.profile.bio, isNull);
      expect(preview.profile.reading, {
        ReadingField.birthTime: '12:??',
        ReadingField.birthPlace: '上海市',
      });
      expect(
        ReadingField.birthTime.display(
          preview.profile.reading[ReadingField.birthTime]!,
        ),
        '12:未知',
      );
    },
  );

  test('matches the account service identifier rules', () {
    expect(AccountIdentifier.parse(' Test@Example.test ')?.field, 'email');
    expect(
      AccountIdentifier.parse(' Test@Example.test ')?.value,
      'test@example.test',
    );
    expect(AccountIdentifier.parse('138 0013 8001')?.value, '+8613800138001');
    expect(AccountIdentifier.parse('+1 (415) 555-0123')?.field, 'phone');
    expect(AccountIdentifier.parse('123456'), isNull);
  });

  test(
    'birth settings use owner scope and checked updates for visibility',
    () async {
      const fields = AccountBirthFields(
        birthDate: '1990-07-01',
        birthTime: '12:??',
        birthPlace: '上海市',
        gender: 'female',
      );
      final saved = AccountReadingProfile(fields, {
        for (final field in ReadingField.values) field: false,
      });
      final next = saved.withVisibility(ReadingField.birthPlace, true);
      var user = 'owner';
      final api = AccountApi(
        JsonHttpClient(
          base: Uri.parse('https://account.example.test'),
          client: MockClient((request) async {
            switch ('${request.method} ${request.url.path}') {
              case 'GET /account/session':
                return _json({
                  'user': {'id': user},
                });
              case 'GET /account/reading-profile':
                return _json({'reading': saved.toJson()});
              case 'PATCH /account/reading-profile':
                expect(jsonDecode(request.body), {
                  ...next.toJson(),
                  'expectedOwnerId': 'owner',
                  'expectedReading': saved.toJson(),
                });
                return _json({'reading': next.toJson()});
              default:
                fail(
                  'Unexpected request ${request.method} ${request.url.path}',
                );
            }
          }),
        ),
      );
      addTearDown(api.close);
      final birth = AccountBirthApi(api);
      final existing = await birth.readWithVisibility(
        'owner',
        isCurrent: () => true,
      );
      expect(existing.fields.birthTime, '12:??');
      final result = await birth.saveWithVisibility(
        'owner',
        existing,
        next,
        isCurrent: () => true,
      );
      expect(result.isVisible(ReadingField.birthPlace), isTrue);
      expect(result.isVisible(ReadingField.birthDate), isFalse);
      user = 'other';
      await expectLater(
        birth.readWithVisibility('owner', isCurrent: () => true),
        throwsA(
          isA<JsonRequestError>().having(
            (error) => error.code,
            'code',
            'account_changed',
          ),
        ),
      );
    },
  );

  test(
    'stores and revokes native bearer sessions, with signed agreements',
    () async {
      final storage = _TestTokenStore();
      final token = 'a' * 43;
      const user = {
        'id': 'member-id',
        'uid': '12345678',
        'displayName': '甲',
        'hasPassword': true,
      };
      const birthFields = AccountBirthFields(
        birthDate: '1990-07-01',
        birthTime: '12:??',
        birthPlace: '中国 · 上海市',
        gender: 'female',
      );
      final routes = <String>[];
      final api = AccountApi(
        JsonHttpClient(
          base: Uri.parse('https://account.example.test'),
          client: MockClient((request) async {
            expect(request.headers['x-app-client'], 'native');
            final route = '${request.method} ${request.url.path}';
            routes.add(route);
            switch (route) {
              case 'GET /account/agreements/catalog':
                expect(request.headers['authorization'], isNull);
                return _json({
                  'documents': [
                    _document('terms'),
                    _document('privacy'),
                    _document('ai'),
                  ],
                });
              case 'POST /account/auth/login':
                expect(request.headers['authorization'], isNull);
                expect(jsonDecode(request.body), {
                  'email': 'a@example.test',
                  'password': 'test-password',
                  'acceptance': {
                    'agreed': true,
                    'agreements': [
                      {
                        'id': 'privacy',
                        'version': 'v1',
                        'hash': 'hash-privacy',
                      },
                      {'id': 'terms', 'version': 'v1', 'hash': 'hash-terms'},
                    ],
                  },
                });
                return _json({'user': user, 'token': token});
              case 'GET /account/session':
                expect(request.headers['authorization'], 'Bearer $token');
                return _json({'user': user});
              case 'POST /account/auth/password':
                expect(request.headers['authorization'], 'Bearer $token');
                expect(jsonDecode(request.body), {
                  'currentPassword': 'test-password',
                  'newPassword': 'updated8',
                });
                return http.Response('', 204);
              case 'GET /account/reading-profile/birth-profile':
                expect(request.headers['authorization'], 'Bearer $token');
                expect(request.url.queryParameters, {
                  'expectedOwnerId': 'member-id',
                  'fields': 'birthDate,birthTime,birthPlace,gender',
                });
                return _json(birthFields.toJson());
              case 'PATCH /account/reading-profile/birth-profile':
                expect(request.headers['authorization'], 'Bearer $token');
                expect(jsonDecode(request.body), {
                  'expectedOwnerId': 'member-id',
                  'expected': birthFields.toJson(),
                  'profile': birthFields.toJson(),
                });
                return _json(birthFields.toJson());
              case 'POST /account/agreements/permission':
                expect(request.headers['authorization'], 'Bearer $token');
                final payload = jsonDecode(request.body);
                expect(payload, {
                  'version': 'v1',
                  'hash': 'hash-ai',
                  'purpose': 'divination.cloud_assistance',
                  'agreed': true,
                  'source': 'settings',
                });
                return _json({
                  'requiredAccepted': true,
                  'permissions': {
                    for (final purpose in aiPurposes.keys)
                      purpose: purpose == 'divination.cloud_assistance',
                  },
                });
              case 'POST /account/auth/logout':
                expect(request.headers['authorization'], 'Bearer $token');
                return http.Response('', 204);
              default:
                fail('Unexpected request $route');
            }
          }),
        ),
        nativeSession: storage,
      );
      addTearDown(api.close);
      expect(await api.restore(), isNull);
      expect(routes, isEmpty);

      final agreements = AgreementsApi(api);
      final catalog = await agreements.catalog();
      final session = await api.signIn(AuthMethod.password, {
        'email': 'a@example.test',
        'password': 'test-password',
      }, catalog);
      expect(session.uid, '12345678');
      expect(session.scope, 'member:member-id');
      expect(session.hasPassword, isTrue);
      expect(await api.readNativeSession(), token);
      expect((await api.restore())?.scope, session.scope);
      await expectLater(
        api.changePassword(
          'another-member',
          'test-password',
          'updated8',
          isCurrent: () => true,
        ),
        throwsA(
          isA<JsonRequestError>().having(
            (error) => error.code,
            'code',
            'account_changed',
          ),
        ),
      );
      await api.changePassword(
        session.id,
        'test-password',
        'updated8',
        isCurrent: () => true,
      );
      expect(await api.readNativeSession(), token);
      final birth = AccountBirthApi(api);
      final expected = await birth.read(session.id, isCurrent: () => true);
      expect(expected.birthTime, '12:??');
      await expectLater(
        birth.confirm(
          session.id,
          expected,
          birthFields,
          isCurrent: () => false,
        ),
        throwsA(
          isA<JsonRequestError>().having(
            (error) => error.code,
            'code',
            'account_changed',
          ),
        ),
      );
      expect(
        (await birth.confirm(
          session.id,
          expected,
          birthFields,
          isCurrent: () => true,
        )).toJson(),
        birthFields.toJson(),
      );
      final state = await agreements.choose(
        catalog.ai,
        'divination.cloud_assistance',
        true,
      );
      expect(state.permissions['divination.cloud_assistance'], isTrue);
      expect(state.permissions['destiny.cloud_interpretation'], isFalse);
      await api.signOut();
      expect(await api.readNativeSession(), isNull);
      expect(await api.restore(), isNull);
      expect(routes, [
        'GET /account/agreements/catalog',
        'POST /account/auth/login',
        'GET /account/session',
        'GET /account/session',
        'GET /account/session',
        'POST /account/auth/password',
        'GET /account/reading-profile/birth-profile',
        'PATCH /account/reading-profile/birth-profile',
        'POST /account/agreements/permission',
        'POST /account/auth/logout',
      ]);
    },
  );
}
