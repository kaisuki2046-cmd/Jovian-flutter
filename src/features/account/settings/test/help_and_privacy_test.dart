import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/http/json_client.dart';
import '../../auth/control/account_controller.dart';
import '../../auth/requests/account_api.dart';
import '../model/agreements.dart';
import '../requests/agreements_api.dart';
import '../view/account_settings_page.dart';

void main() {
  testWidgets(
    'settings opens the inventory pages and sends feedback on a narrow layout',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final feedback = <Object?>[];
      final api = AccountApi(
        JsonHttpClient(
          base: Uri.https('account.example.test'),
          client: MockClient((request) async {
            switch (request.url.path) {
              case '/account/session':
                return _json({
                  'user': {'id': 'member-1', 'displayName': '测试'},
                });
              case '/account/auth/capabilities':
                return _json({});
              case '/account/agreements/catalog':
                return _json({
                  'documents': [
                    for (final id in ['terms', 'privacy', 'ai'])
                      {
                        'id': id,
                        'title': id,
                        'hash': 'fixture-$id',
                        'state': 'preview',
                        'version': 'v1',
                        'sections': [
                          {'title': id, 'text': '协议测试内容。'},
                        ],
                      },
                  ],
                });
              case '/account/agreements':
                return _json({
                  'requiredAccepted': true,
                  'permissions': {
                    for (final purpose in aiPurposes.keys) purpose: false,
                  },
                });
              case '/account/feedback':
                expect(request.method, 'POST');
                feedback.add(jsonDecode(request.body));
                if (feedback.length == 1) return _json({}, 503);
                return _json({'id': 'test-receipt'}, 201);
              default:
                throw StateError(request.url.path);
            }
          }),
        ),
      );
      final account = AccountController(api, AgreementsApi(api));
      addTearDown(account.dispose);
      await account.initialize();
      await tester.pumpWidget(
        MaterialApp(home: AccountSettingsPage(account: account)),
      );
      await tester.pumpAndSettle();

      final collection = find.text('个人信息收集清单');
      await tester.scrollUntilVisible(collection.hitTestable(), 150);
      await tester.pumpAndSettle();
      await tester.tap(collection);
      await tester.pumpAndSettle();
      expect(find.text('注册、登录与账户安全'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      final sharing = find.text('第三方信息共享清单');
      await tester.ensureVisible(sharing);
      await tester.pumpAndSettle();
      await tester.tap(sharing);
      await tester.pumpAndSettle();
      expect(find.text('DeepSeek 开放平台'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      final help = find.text('帮助与反馈');
      await tester.ensureVisible(help);
      await tester.pumpAndSettle();
      await tester.tap(help);
      await tester.pumpAndSettle();
      await tester.tap(find.text('在哪里看以前的报告？'));
      await tester.pumpAndSettle();
      expect(find.textContaining('注册并保留'), findsOneWidget);

      final field = find.byType(TextFormField);
      final submit = find.widgetWithText(FilledButton, '提交反馈');
      await tester.scrollUntilVisible(
        field.hitTestable(),
        140,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(field, '有一个可复现的问题');
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('暂时无法提交反馈，请重试。'), findsOneWidget);
      expect(tester.widget<TextFormField>(field).controller?.text, '有一个可复现的问题');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('反馈已提交，回执编号如下。'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is SelectableText && widget.data == 'test-receipt',
        ),
        findsOneWidget,
      );
      expect(
        feedback,
        List.filled(2, {
          'expectedScope': 'member:member-1',
          'kind': 'problem',
          'detail': '有一个可复现的问题',
        }),
      );
      expect(tester.takeException(), isNull);
    },
  );
}

http.Response _json(Object data, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(data)), status);
