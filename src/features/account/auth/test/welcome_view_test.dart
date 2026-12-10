import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/http/json_client.dart';
import '../../settings/requests/agreements_api.dart';
import '../control/account_controller.dart';
import '../requests/account_api.dart';
import '../view/account_page.dart';
import '../view/welcome_art.dart';

void main() {
  testWidgets('registration stays visible when every channel is closed', (
    tester,
  ) async {
    await _openWelcome(tester, {});
    final registration = find.widgetWithText(TextButton, '注册');
    final brand = find.text('木星环');
    expect(
      tester.getCenter(registration).dx,
      greaterThan(tester.getCenter(brand).dx),
    );
    expect(
      tester.getTopLeft(registration).dy,
      lessThan(tester.getTopLeft(brand).dy),
    );

    await tester.tap(registration);
    await tester.pumpAndSettle();
    expect(find.text('注册暂未开放。'), findsOneWidget);
    expect(find.text('已有邮箱账户'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // Returning to the landing page leaves existing login choices available.
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.text('手机号登录'), findsOneWidget);
  });

  testWidgets('sheet and phone page show the provider marks and state', (
    tester,
  ) async {
    await _openWelcome(tester, {
      'localSocialProviders': ['wechat'],
      'phoneCodesAvailable': true,
    });
    final wechat = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '微信登录'),
    );
    expect(wechat.style?.backgroundColor?.resolve({}), wechatSignInGreen);

    await tester.tap(find.text('其他登录方式'));
    await tester.pumpAndSettle();
    _expectMethod(tester, '手机号登录', SignInMark.phone, enabled: true);
    _expectMethod(tester, 'QQ 登录', SignInMark.qq, enabled: false);
    _expectMethod(tester, '微信登录', SignInMark.wechat, enabled: true);
    expect(find.widgetWithText(TextButton, '邮箱登录'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, '手机号登录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('同意并继续'));
    await tester.pumpAndSettle();

    _expectMethod(tester, 'QQ 登录', SignInMark.qq, enabled: false);
    _expectMethod(tester, '微信登录', SignInMark.wechat, enabled: true);
    await tester.tap(find.widgetWithText(TextButton, '注册'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '手机号或邮箱'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _expectMethod(
  WidgetTester tester,
  String label,
  SignInMark mark, {
  required bool enabled,
}) {
  final button = find.widgetWithText(ListTile, label);
  final icon = find.descendant(
    of: button,
    matching: find.byWidgetPredicate(
      (widget) => widget is SignInMarkIcon && widget.mark == mark,
    ),
  );
  expect(icon, findsOneWidget);
  expect(tester.widget<ListTile>(button).enabled, enabled);
}

Future<void> _openWelcome(
  WidgetTester tester,
  Map<String, Object?> capabilities,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 640);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final api = AccountApi(
    JsonHttpClient(
      base: Uri.https('account.example.test'),
      client: MockClient((request) async {
        // Only read capabilities and agreements. UI navigation cannot sign in.
        expect(request.method, 'GET');
        return switch (request.url.path) {
          '/account/session' || '/account/auth/guest' => http.Response('', 401),
          '/account/auth/capabilities' => _json(capabilities),
          '/account/agreements/catalog' => _json({
            'documents': [
              for (final id in ['privacy', 'terms', 'ai'])
                {
                  'id': id,
                  'version': 'v1',
                  'hash': 'fixture-$id',
                  'title': id,
                  'state': 'preview',
                  'sections': [
                    {'title': id, 'text': '协议测试内容。'},
                  ],
                },
            ],
          }),
          _ => throw StateError('Unexpected request: ${request.url.path}'),
        };
      }),
    ),
  );
  final account = AccountController(api, AgreementsApi(api));
  addTearDown(account.dispose);
  await account.initialize();
  await tester.pumpWidget(
    MaterialApp(home: AccountPage(account: account, standalone: true)),
  );
  await tester.pumpAndSettle();
}

http.Response _json(Object body) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
