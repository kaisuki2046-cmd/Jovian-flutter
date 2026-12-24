import '../src/ui/theme.dart' show jovianTabToolbarActionMetrics;
import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/account.dart';
import '../src/features/account/view/account_entry_card.dart';
import '../src/features/account/auth/model/session.dart';
import '../src/features/account/profile/view/profile_dashboard.dart';
import '../src/features/account/profile/model/profile_details_store.dart';
import '../src/features/account/profile/model/profile_device_scope.dart';
import '../src/ui/interface_language.dart';
import '../src/features/account/settings/model/agreements.dart';
import '../src/features/account/settings/view/account_settings_page.dart';
import '../src/shared/http/json_client.dart';

const _memberId = '00000000-0000-0000-0000-000000000001';
const _guestId = '00000000-0000-0000-0000-000000000002';

class _Storage implements NativeSessionStorage {
  String? token = 'fixture';

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String? token) async => this.token = token;
}

http.Response _json(Object? value, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(value)), status);

AccountController _fixture(
  List<String> paths, {
  bool guest = false,
  bool accepted = true,
  Map<String, Object?>? chart,
}) {
  final api = AccountApi(
    JsonHttpClient(
      base: Uri.parse('https://account.example.test'),
      client: MockClient((request) async {
        final route = '${request.method} ${request.url.path}';
        paths.add(route);
        switch (route) {
          case 'GET /account/session':
            if (guest) return _json({'error': 'unauthorized'}, 401);
            return _json({
              'user': {
                'id': _memberId,
                'uid': '12345678',
                'displayName': '若水',
                'bio': '账户公开简介',
              },
            });
          case 'GET /account/auth/guest':
            return _json({'id': _guestId, 'expiresAt': 1900000000000});
          case 'GET /account/auth/capabilities':
            return _json({});
          case 'GET /account/agreements/catalog':
            return _json({
              'documents': [
                for (final (id, title) in [
                  ('terms', '用户协议'),
                  ('privacy', '隐私政策'),
                  ('ai', 'AI 服务与数据共享告知'),
                ])
                  {
                    'id': id,
                    'version': 'v1',
                    'hash': 'fixture-$id',
                    'title': title,
                    'state': 'published',
                    'sections': [
                      {'title': '告知', 'text': '协议正文'},
                    ],
                  },
              ],
            });
          case 'GET /account/agreements':
            return _json(_permissions(accepted));
          case 'POST /account/agreements/confirmation':
            return _json(_permissions(true));
          case 'GET /account/destiny-history':
            expect(
              request.url.queryParameters['expectedOwnerId'],
              guest ? _guestId : _memberId,
            );
            return _json({'entries': []});
          case 'GET /account/destiny-history/latest':
            expect(
              request.url.queryParameters['expectedOwnerId'],
              guest ? _guestId : _memberId,
            );
            return _json(
              chart == null
                  ? null
                  : {
                      'id': 'a' * 64,
                      'title': '命盘记录',
                      'calculatedAt': '2026-01-01T00:00:00Z',
                      'savedAt': 1767225600000,
                      'report': {
                        'version': 1,
                        'overview': '测试报告',
                        'chartSnapshot': chart,
                      },
                    },
            );
          case 'POST /account/auth/logout':
            return http.Response('', 204);
          default:
            fail('Unexpected route $route');
        }
      }),
    ),
    nativeSession: _Storage(),
  );
  return AccountController(api, AgreementsApi(api));
}

Map<String, Object?> _permissions(bool accepted) => {
  'requiredAccepted': accepted,
  'permissions': {for (final purpose in aiPurposes.keys) purpose: false},
};

Widget _app(
  AccountController account, {
  VoidCallback? onUpgrade,
  ValueChanged<ThemeMode>? onThemeModeChanged,
  bool english = false,
}) => MaterialApp(
  locale: english ? const Locale('en') : null,
  localizationsDelegates: [if (english) interfaceStringsDelegate],
  home: Builder(
    builder: (context) {
      void openSettings() => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => AccountSettingsPage(
            account: account,
            onThemeModeChanged: onThemeModeChanged,
            appVersion: '0.1.0',
          ),
        ),
      );
      return Scaffold(
        appBar: ProfileDashboard.toolbar(context, openSettings),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ProfileDashboard(
              account: account,
              onUpgrade: onUpgrade,
              openSettings: openSettings,
            ),
          ],
        ),
      );
    },
  ),
);

void main() {
  const legacyProfile = MethodChannel('jovian/legacy_preferences');
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(legacyProfile, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(legacyProfile, null));
  });

  testWidgets(
    'English narrow dashboard preserves accessible UID and opens the report card',
    (tester) async {
      final paths = <String>[];
      final account = _fixture(paths);
      final clipboard = <Object?>[];
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 720);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') clipboard.add(call.arguments);
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });
      await account.initialize();
      await tester.pumpWidget(_app(account, english: true));
      await tester.pumpAndSettle();
      final avatar = tester.getRect(
        find.byKey(const ValueKey('profile-avatar')),
      );
      final settings = find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Settings',
      );
      final gear = tester.getRect(settings);
      expect(
        tester.widget<IconButton>(settings).iconSize,
        jovianTabToolbarActionMetrics(tester.element(settings)).iconSize,
      );
      expect(avatar.width, closeTo(69, .01));
      expect(avatar.height, closeTo(avatar.width, .01));
      expect(gear.bottom, lessThan(avatar.top));
      expect(gear.right, greaterThan(avatar.right));
      expect(find.text('Messages'), findsNothing);
      final assistant = find.image(
        const AssetImage('src/ui/assets/login-assistant-four-feet.png'),
      );
      expect(
        tester.getRect(assistant).left,
        greaterThan(tester.getRect(find.text('My reports')).right),
      );
      expect(find.text('Tap to view details'), findsOneWidget);
      expect(find.text('若水'), findsOneWidget);
      expect(find.textContaining('Followers'), findsNothing);
      expect(find.textContaining('Following'), findsNothing);
      expect(find.bySemanticsLabel('Copy UID 12345678'), findsOneWidget);
      await tester.longPress(find.text('UID 12345678'));
      await tester.pumpAndSettle();
      expect(find.text('UID copied'), findsOneWidget);
      expect(clipboard, [
        {'text': '12345678'},
      ]);
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
      await tester.tap(assistant);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('personal-report-overview')),
        findsOneWidget,
      );
      expect(
        find.text('Sample report · Example chart and readings'),
        findsNothing,
      );
      await tester.tap(find.text('Five elements'));
      await tester.pumpAndSettle();
      expect(find.text('Five-element balance'), findsOneWidget);
      await tester.tap(find.byTooltip('Back to report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zodiac sign'));
      await tester.pumpAndSettle();
      expect(find.text('Sun in Aries'), findsOneWidget);
      final next = find.byTooltip('Next placement');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Ascendant in Leo'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Five elements'), findsOneWidget);
      await tester.ensureVisible(find.text('Ten Gods'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ten Gods'));
      await tester.pumpAndSettle();
      expect(find.text('Peer'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      await tester.tap(find.byTooltip('Back to report'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Shen Sha'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shen Sha'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('shen-pack')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const ValueKey('shen-flip')));
        await tester.pumpAndSettle();
        if (i == 4) break;
        await tester.drag(
          find.byKey(const ValueKey('shen-slide')),
          const Offset(132, 0),
        );
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Collect all'));
      await tester.pumpAndSettle();
      expect(find.text('View my cards'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('personal-report-shensha-list')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back to report'));
      await tester.pumpAndSettle();
      final strip = find.byKey(const ValueKey('personal-report-topic-strip'));
      await tester.scrollUntilVisible(
        strip,
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('personal-report-overview')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pump();
      final thumb = find.byKey(const ValueKey('personal-report-topic-thumb'));
      final start = tester.getCenter(thumb);
      final love = find.descendant(of: strip, matching: find.text('Love'));
      await tester.dragFrom(start, tester.getCenter(love) - start);
      await tester.pumpAndSettle();
      expect(find.text('My relationship profile'), findsOneWidget);
      expect(find.byTooltip('Saved reports'), findsNothing);
      await tester.tap(find.byTooltip('Close report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Birth chart profile'));
      await tester.pumpAndSettle();
      expect(find.text('No saved charts yet.'), findsOneWidget);
      expect(paths.where((route) => route.contains('/social/')), isEmpty);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add a bio'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Bio'), findsOneWidget);
      expect(find.widgetWithText(TextField, '个人简介'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      account.dispose();
    },
  );

  testWidgets('the notebook shows only the current profile’s report headline', (
    tester,
  ) async {
    final member = _fixture(
      [],
      chart: {
        'version': 1,
        'bazi': {
          'rawResult': [
            {'day': '甲子'},
          ],
        },
        'western': {
          'rawResult': [
            {
              'positions': [
                {'planet': 'Sun', 'longitude': 40},
              ],
            },
          ],
        },
      },
    );
    final guest = _fixture([], guest: true);
    addTearDown(member.dispose);
    addTearDown(guest.dispose);
    await member.initialize();
    await guest.initialize();
    await tester.pumpWidget(_app(member));
    await tester.pumpAndSettle();
    expect(find.text('太阳 金牛  ·  日主 甲木'), findsOneWidget);
    expect(find.text('消息'), findsNothing);
    await tester.pumpWidget(_app(guest));
    await tester.pumpAndSettle();
    expect(find.textContaining('金牛'), findsNothing);
    expect(find.text('点击查看详细'), findsOneWidget);
  });

  testWidgets(
    'local signature and tags stay with their identity on a narrow dashboard',
    (tester) async {
      final key = profileDeviceKey('member:$_memberId', 'profile-details');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        legacyProfile,
        (call) async => call.method == 'readProfile' && call.arguments == key
            ? jsonEncode({
                'signature': '旧本机签名',
                'tags': {'zodiac': '双鱼座'},
              })
            : null,
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 720);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final paths = <String>[];
      final member = _fixture(paths);
      final guest = _fixture(<String>[], guest: true);
      addTearDown(member.dispose);
      addTearDown(guest.dispose);
      await member.initialize();
      await tester.pumpWidget(_app(member));
      await tester.pumpAndSettle();
      expect(find.text('旧本机签名'), findsOneWidget);
      expect(find.text('账户公开简介'), findsNothing);
      expect(find.text('双鱼座'), findsOneWidget);
      await tester.tap(find.text('旧本机签名'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, '个性签名'),
        '  新的本机签名  ',
      );
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(find.text('新的本机签名'), findsOneWidget);

      await tester.tap(find.text('双鱼座'));
      await tester.pumpAndSettle();
      for (final (label, value) in [
        ('星座', '双鱼座'),
        ('性格', '慢热'),
        ('兴趣', '书与山'),
      ]) {
        final input = find.widgetWithText(TextField, label);
        await tester.ensureVisible(input);
        await tester.enterText(input, value);
      }
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect(find.text('慢热'), findsOneWidget);
      expect(find.text('书与山'), findsOneWidget);
      expect(paths.where((route) => route.startsWith('PATCH ')), isEmpty);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('基础个人资料'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, '个人简介'))
            .controller!
            .text,
        '账户公开简介',
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('新的本机签名'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, '个性签名'), '未保存草稿');
      await member.signOut();
      await tester.pumpAndSettle();
      expect(find.text('当前会话已变更'), findsOneWidget);
      expect(find.text('新的本机签名'), findsNothing);
      expect(find.text('未保存草稿'), findsNothing);
      await tester.tap(find.text('关闭'));
      await tester.pumpAndSettle();
      await guest.initialize();
      await tester.pumpWidget(_app(guest));
      await tester.pumpAndSettle();
      expect(find.text('添加个性签名'), findsOneWidget);
      expect(find.text('添加标签'), findsOneWidget);
      expect(find.text('书与山'), findsNothing);
      expect(
        (await const LocalProfileDetailsStore().read(
          'member:$_memberId',
        )).signature,
        '新的本机签名',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('account switches hide stale details during native reads', (
    tester,
  ) async {
    final member = _fixture(<String>[]);
    final guest = _fixture(<String>[], guest: true);
    addTearDown(member.dispose);
    addTearDown(guest.dispose);
    await member.initialize();
    await guest.initialize();
    final memberKey = profileDeviceKey(
      member.authorizedSession!.scope,
      'profile-details',
    );
    final guestKey = profileDeviceKey(
      guest.authorizedSession!.scope,
      'profile-details',
    );
    final guestRead = Completer<String?>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      legacyProfile,
      (call) async {
        if (call.method != 'readProfile') return null;
        if (call.arguments == memberKey)
          return jsonEncode({'signature': '会员的旧签名'});
        if (call.arguments == guestKey) return guestRead.future;
        return null;
      },
    );

    await tester.pumpWidget(_app(member));
    await tester.pumpAndSettle();
    expect(find.text('会员的旧签名'), findsOneWidget);
    await tester.pumpWidget(_app(guest));
    await tester.pump();
    expect(find.text('会员的旧签名'), findsNothing);
    guestRead.complete(jsonEncode({'signature': '游客的旧签名'}));
    await tester.pumpAndSettle();
    expect(find.text('游客的旧签名'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'settings opens agreements and privacy, sends presentation choice and signs out',
    (tester) async {
      final paths = <String>[];
      final account = _fixture(paths);
      ThemeMode? choice;
      await account.initialize();
      await tester.pumpWidget(
        _app(account, onThemeModeChanged: (value) => choice = value),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('设置'));
      await tester.pumpAndSettle();
      final groups = find.byType(AccountEntryGroup);
      expect(groups, findsNWidgets(2));
      expect(
        find.descendant(of: groups.first, matching: find.text('隐私设置')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: groups.last, matching: find.text('外观模式')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      await tester.tap(find.text('隐私设置'));
      await tester.pumpAndSettle();
      expect(find.text('命理在线解读'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('协议与政策'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('《用户协议》'));
      await tester.pumpAndSettle();
      expect(find.text('协议正文'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('外观模式'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('深色模式'));
      await tester.pumpAndSettle();
      expect(choice, ThemeMode.dark);
      expect(find.text('选择喜欢的阅读方式'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('深色'), findsOneWidget);
      final about = find.text('关于木星环');
      await tester.ensureVisible(about);
      await tester.pumpAndSettle();
      await tester.tap(about);
      await tester.pumpAndSettle();
      expect(find.text('版本 0.1.0'), findsOneWidget);
      final currentAgreement = find.text('《用户协议》');
      await tester.ensureVisible(currentAgreement);
      await tester.pumpAndSettle();
      await tester.tap(currentAgreement);
      await tester.pumpAndSettle();
      expect(find.text('协议正文'), findsOneWidget);
      expect(find.bySemanticsLabel('协议正文'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final privacySummary = find.text('《隐私政策摘要》');
      await tester.ensureVisible(privacySummary);
      await tester.pumpAndSettle();
      await tester.tap(privacySummary);
      await tester.pumpAndSettle();
      expect(find.text('内测草案，未发布生效。'), findsOneWidget);
      expect(find.text('权限与共享'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final signOut = find.text('退出登录');
      await tester.ensureVisible(signOut);
      await tester.pumpAndSettle();
      await tester.tap(signOut);
      await tester.pumpAndSettle();
      await tester.tap(find.text('确认退出'));
      await tester.pumpAndSettle();
      expect(paths, contains('POST /account/auth/logout'));
      expect(find.text('若水'), findsNothing);
      expect(find.text('登录后可查看个人资料。'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      account.dispose();
    },
  );

  testWidgets(
    'guests can open reports and upgrade without reading member social data',
    (tester) async {
      final paths = <String>[];
      final account = _fixture(paths, guest: true);
      var upgraded = false;
      await account.initialize();
      await tester.pumpWidget(_app(account, onUpgrade: () => upgraded = true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('登录'));
      await tester.pumpAndSettle();
      expect(upgraded, isTrue);
      expect(find.text('我的报告'), findsOneWidget);
      expect(find.text('命理档案'), findsOneWidget);
      expect(find.textContaining('关注'), findsNothing);
      expect(find.textContaining('粉丝'), findsNothing);
      expect(paths.where((route) => route.contains('/social/')), isEmpty);
      await tester.tap(find.byTooltip('设置'));
      await tester.pumpAndSettle();
      expect(find.text('结束游客体验'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      account.dispose();
    },
  );
}
