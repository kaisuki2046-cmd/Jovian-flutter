import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/http/json_client.dart';
import '../account.dart';
import '../settings/model/agreements.dart';

http.Response _json(Object? value, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(value)), status);

AccountController _account(
  Future<http.Response> Function(http.Request) respond, {
  required Map<String, Object?> capabilities,
}) {
  final api = AccountApi(
    JsonHttpClient(
      base: Uri.parse('https://account.example.test'),
      client: MockClient((request) async {
        switch (request.url.path) {
          case '/account/auth/capabilities':
            return _json(capabilities);
          case '/account/agreements/catalog':
            return _json({
              'documents': [
                for (final id in ['terms', 'privacy', 'ai'])
                  {
                    'id': id,
                    'title': id,
                    'hash': 'hash-$id',
                    'state': 'preview',
                    'version': 'v1',
                    'sections': [],
                  },
              ],
            });
          case '/account/agreements':
            return _json({
              'requiredAccepted': true,
              'permissions': {for (final name in aiPurposes.keys) name: false},
            });
        }
        return respond(request);
      }),
    ),
  );
  return AccountController(api, AgreementsApi(api));
}

Future<void> _press(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void _smallScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 640);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  testWidgets('email recovery works with the SMS channel disabled', (
    tester,
  ) async {
    _smallScreen(tester);
    final recoveryCalls = <String>[];
    const email = 'me@example.test';
    final account = _account((request) async {
      final path = request.url.path;
      if (path == '/account/session' || path == '/account/auth/guest') {
        return _json({}, 401);
      }
      final body = jsonDecode(request.body) as Map<String, Object?>;
      expect(body['email'], email);
      expect(body, isNot(contains('phone')));
      recoveryCalls.add(path);
      switch (path) {
        case '/account/auth/password-reset/code':
          return _json({'challengeId': 'email-proof'});
        case '/account/auth/password-reset/verify':
          expect(body['challengeId'], 'email-proof');
          expect(body['code'], '123456');
          return _json({'resetToken': 'r' * 43});
        case '/account/auth/password-reset/complete':
          expect(body['resetToken'], 'r' * 43);
          expect(body['newPassword'], 'new password');
          return http.Response('', 204);
        default:
          fail('Unexpected request: $path');
      }
    }, capabilities: {'emailRecoveryAvailable': true});
    addTearDown(account.dispose);
    await account.initialize();
    await tester.pumpWidget(
      MaterialApp(home: AccountPage(account: account, standalone: true)),
    );
    await tester.pumpAndSettle();

    await _press(tester, '其他登录方式');
    await _press(tester, '邮箱登录');
    await _press(tester, '同意并继续');
    await tester.enterText(
      find.widgetWithText(TextField, '邮箱'),
      ' Me@Example.test ',
    );
    await _press(tester, '找回账号');
    expect(find.text('验证邮箱 $email'), findsOneWidget);
    await _press(tester, '获取验证码');
    await tester.enterText(find.widgetWithText(TextField, '恢复验证码'), '123456');
    await _press(tester, '验证并继续');
    await tester.enterText(
      find.widgetWithText(TextField, '新密码'),
      'new password',
    );
    await tester.enterText(
      find.widgetWithText(TextField, '确认新密码'),
      'new password',
    );
    await _press(tester, '确认重置密码');
    expect(recoveryCalls.map((path) => path.split('/').last), [
      'code',
      'verify',
      'complete',
    ]);
    expect(find.text('密码已重置，请使用新密码登录。'), findsOneWidget);
  });

  testWidgets('report details retain only the checked archive on sign-in', (
    tester,
  ) async {
    _smallScreen(tester);
    const guestId = '00000000-0000-4000-8000-000000000001';
    const reportId =
        'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
    final entry = {
      'id': reportId,
      'title': '已保存的命理解读',
      'calculatedAt': '2026-11-30T00:00:00.000Z',
      'savedAt': 1796000000000,
    };
    Map<String, Object?>? submitted;
    final account = _account(
      (request) async {
        switch (request.url.path) {
          case '/account/session':
            return _json({}, 401);
          case '/account/auth/guest':
            return _json({
              'id': guestId,
              'expiresAt': DateTime.now()
                  .add(const Duration(days: 1))
                  .millisecondsSinceEpoch,
            });
          case '/account/destiny-history':
            return _json({
              'entries': [entry],
            });
          case '/account/destiny-history/$reportId':
            return _json({
              ...entry,
              'report': {'version': 1, 'overview': '测试报告正文'},
            });
          case '/account/reading-history':
            return _json({'entries': []});
          case '/account/auth/retain-reports/login':
            submitted = Map<String, Object?>.from(
              jsonDecode(request.body) as Map,
            );
            return _json({
              'user': {'id': 'new-owner', 'displayName': '会员'},
            });
          default:
            fail('Unexpected request: ${request.url.path}');
        }
      },
      capabilities: {
        'guestReportRetentionAvailable': true,
        'emailRegistrationAvailable': true,
      },
    );
    addTearDown(account.dispose);
    await account.initialize();
    await tester.pumpWidget(MaterialApp(home: ReportsPage(account: account)));
    await tester.pumpAndSettle();
    await _press(tester, '已保存的命理解读');
    await _press(tester, '注册并保留');
    final check = find.byType(CheckboxListTile);
    expect(tester.widget<CheckboxListTile>(check).value, false);
    final next = find.widgetWithText(FilledButton, '继续登录或注册');
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await tester.tap(check);
    await tester.pumpAndSettle();
    await _press(tester, '继续登录或注册');
    await _press(tester, '密码登录');
    await tester.enterText(
      find.widgetWithText(TextField, '手机号或邮箱'),
      'me@example.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, '密码'),
      'test password',
    );
    await _press(tester, '登录');
    await _press(tester, '同意并继续');
    expect(account.memberId, 'new-owner');
    expect(submitted?['retainGuestReports'], {
      'guestId': guestId,
      'reports': [
        {'kind': 'destiny', 'id': reportId},
      ],
    });
  });
}
