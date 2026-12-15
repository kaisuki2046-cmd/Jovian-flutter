import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show LogicalKeyboardKey, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../src/app/main.dart';
import '../src/features/account/account.dart';
import '../src/features/account/history/view/personal_report_page.dart'
    show PersonalReportPage;
import '../src/features/account/settings/model/agreements.dart';
import '../src/features/destiny/view/destiny_page.dart';
import '../src/features/social/view/message_inbox_page.dart';
import '../src/shared/http/json_client.dart';
import '../src/ui/macaron_palette.dart';
import '../src/ui/report_glass_surface.dart';

void main() {
  testWidgets('only the selected synastry tab keeps the collaboration wash', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final dispatcher = tester.binding.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    dispatcher.platformBrightnessTestValue = Brightness.light;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    final account = _account(
      (request) async => switch (request.url.path) {
        '/account/session' => _json({}, 401),
        '/account/auth/guest' => _json({
          'id': 'background-guest',
          'expiresAt': 4102444800000,
        }),
        '/account/agreements/catalog' => _json(_catalog),
        '/account/agreements' => _agreementState(true),
        _ => _json({}, 404),
      },
    );
    final capture = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: capture,
        child: JovianApp(account: account, initialTab: JovianTab.messages),
      ),
    );
    await tester.pumpAndSettle();

    Future<List<int>?> pixels(List<(int, int)> points) =>
        tester.runAsync(() async {
          final boundary =
              capture.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage();
          try {
            final rgba = (await image.toByteData())!;
            return [
              for (final (x, y) in points)
                rgba.getUint32(4 * (y * image.width + x)),
            ];
          } finally {
            image.dispose();
          }
        });

    const edges = [
      (4, 0),
      (385, 0),
      (4, 145),
      (385, 145),
      (4, 360),
      (385, 360),
      (4, 578),
      (385, 578),
      (4, 636),
      (385, 636),
      (4, 719),
      (385, 719),
    ];
    Future<void> verifyTabs(int base, {required bool hasSelection}) async {
      const samples = [(4, 360), (385, 360), (195, 0), (195, 719)];
      Future<void> expectCollaboration() async {
        final colors = (await pixels(samples))!;
        expect(colors, [base, isNot(base), base, base]);
        final right = colors[1];
        final red = (right >> 24) & 255;
        final blue = (right >> 8) & 255;
        expect(blue, greaterThan(red));
      }

      final expected = (await pixels(edges))!;
      expect(expected, everyElement(base));
      for (final tab in JovianTab.values) {
        await tester.tap(find.byKey(ValueKey(tab)));
        await tester.pumpAndSettle();
        if (tab == JovianTab.synastry && hasSelection) {
          await expectCollaboration();
        } else {
          expect(await pixels(edges), expected, reason: tab.name);
        }
      }
      await tester.tap(find.byKey(const ValueKey(JovianTab.synastry)));
      await tester.pumpAndSettle();
      expect(find.text('邀请好友合盘').hitTestable(), findsOneWidget);
      expect(find.byTooltip('合盘记录').hitTestable(), findsOneWidget);
      await tester.tap(find.text('合作'));
      await tester.pumpAndSettle();
      await expectCollaboration();
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      await expectCollaboration();
      await tester.tap(find.byKey(const ValueKey(JovianTab.messages)));
      await tester.pumpAndSettle();
      expect(await pixels(edges), expected);
      await tester.tap(find.byKey(const ValueKey(JovianTab.synastry)));
      await tester.pumpAndSettle();
      await expectCollaboration();
      await tester.tap(find.byKey(const ValueKey(JovianTab.messages)));
      await tester.pumpAndSettle();
      final inboxScroll = find.descendant(
        of: find.byType(MessageInboxPage),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      final position = tester
          .state<ScrollableState>(inboxScroll.first)
          .position;
      expect(position.maxScrollExtent, greaterThan(0));
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      const bottomSamples = [(4, 578), (4, 636), (4, 719)];
      expect(await pixels(bottomSamples), everyElement(base));
      final overscroll = await tester.startGesture(const Offset(180, 410));
      await overscroll.moveBy(const Offset(0, -120));
      await tester.pump();
      expect(await pixels(bottomSamples), everyElement(base));
      await overscroll.up();
      await tester.pumpAndSettle();
      position.jumpTo(position.minScrollExtent);
      await tester.pumpAndSettle();
    }

    await verifyTabs(0xffffffff, hasSelection: false);
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    await verifyTabs(0x000000ff, hasSelection: true);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('${mode.name} tab dock floats above full-height content', (
      tester,
    ) async {
      const screen = Size(390, 720);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = screen;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
      final account = _account(
        (request) async => switch (request.url.path) {
          '/account/session' => _json({}, 401),
          '/account/auth/guest' => _json({
            'id': 'dock-guest',
            'expiresAt': 4102444800000,
          }),
          '/account/agreements/catalog' => _json(_catalog),
          '/account/agreements' => _agreementState(true),
          _ => _json({}, 404),
        },
      );
      final capture = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: capture,
          child: JovianApp(
            account: account,
            initialTab: JovianTab.messages,
            themeMode: mode,
          ),
        ),
      );
      await tester.pumpAndSettle();

      Finder listIn(Type page) => find
          .descendant(of: find.byType(page), matching: find.byType(ListView))
          .first;
      Future<void> select(JovianTab tab) async {
        await tester.tap(find.byKey(ValueKey(tab)));
        await tester.pumpAndSettle();
      }

      final dock = find.byKey(const ValueKey('tab-dock-glass-surface'));
      expect(tester.getRect(listIn(MessageInboxPage)).bottom, screen.height);
      final y = tester.getRect(dock).bottom.ceil() + 2;
      await tester.runAsync(() async {
        final boundary =
            capture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage();
        try {
          final rgba = (await image.toByteData())!;
          int pixelAt(int x) => rgba.getUint32(4 * (y * image.width + x));
          expect(pixelAt(195), pixelAt(4));
        } finally {
          image.dispose();
        }
      });

      await select(JovianTab.account);
      final profileList = listIn(AccountPage);
      expect(tester.getRect(profileList).bottom, screen.height);
      final padding = tester.widget<ListView>(profileList).padding!;
      expect(
        screen.height - padding.resolve(TextDirection.ltr).bottom,
        lessThan(tester.getRect(dock).top),
      );

      await select(JovianTab.destiny);
      final fortune = find.byKey(
        const PageStorageKey('fortune-current-period-scroll'),
      );
      expect(tester.getRect(fortune).bottom, screen.height);
      final switcher = find.byKey(const ValueKey('destiny-shortcut-switcher'));
      await tester.tap(
        find.descendant(of: switcher, matching: find.text('命理')),
      );
      await tester.pumpAndSettle();
      final report = find.byKey(const ValueKey('personal-report-overview'));
      expect(tester.getRect(report).bottom, screen.height);
    });
  }

  testWidgets('history shortcuts return to the profile that opened them', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final account = _account(
      (request) async => switch (request.url.path) {
        '/account/session' => _json({}, 401),
        '/account/auth/guest' => _json({
          'id': 'history-guest',
          'expiresAt': 4102444800000,
        }),
        '/account/agreements/catalog' => _json(_catalog),
        '/account/agreements' => _agreementState(true),
        _ => _json({}, 404),
      },
    );
    await tester.pumpWidget(
      JovianApp(account: account, initialTab: JovianTab.account),
    );
    await tester.pumpAndSettle();

    final toolbar = find.byType(AppBar);
    Finder title(String label) =>
        find.descendant(of: toolbar, matching: find.text(label));
    final profileBar = tester.getRect(toolbar);
    final profileTitle = tester.getCenter(title('个人中心'));
    final profileAction = tester.getCenter(
      find.byIcon(Icons.settings_outlined),
    );
    await tester.tap(find.byKey(const ValueKey(JovianTab.messages)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.getRect(toolbar), profileBar);
    expect(tester.getCenter(title('消息')), profileTitle);
    expect(
      tester.getCenter(find.byIcon(Icons.add_box_outlined)),
      profileAction,
    );
    await tester.tap(find.byKey(const ValueKey(JovianTab.account)));
    await tester.pumpAndSettle();

    for (final name in ['命理档案', '合盘记录', '算事记录']) {
      final tile = find.widgetWithText(ListTile, name);
      expect(tester.getSize(tile).height, inInclusiveRange(54.0, 62.0));
    }
    await _press(tester, '命理档案');
    expect(find.widgetWithText(AppBar, '命理档案'), findsOneWidget);
    await tester.dragFrom(const Offset(75, 340), const Offset(140, 0));
    await tester.pumpAndSettle();
    expect(find.text('账户与资料').hitTestable(), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '设置'), findsOneWidget);
    await tester.dragFrom(const Offset(315, 340), const Offset(-140, 0));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '设置'), findsOneWidget);
    await tester.dragFrom(const Offset(75, 340), const Offset(140, 0));
    await tester.pumpAndSettle();
    expect(find.text('账户与资料').hitTestable(), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await _press(tester, '协议与政策');
    expect(find.widgetWithText(AppBar, '协议与政策'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey(JovianTab.messages)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(title('消息'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey(JovianTab.account)));
    await tester.pumpAndSettle();
    expect(find.text('账户与资料').hitTestable(), findsOneWidget);
    expect(find.widgetWithText(AppBar, '设置'), findsNothing);

    await _press(tester, '算事记录');
    expect(find.text('会话历史').hitTestable(), findsOneWidget);
    expect(find.text('暂无历史对话'), findsOneWidget);
    await tester.tap(find.byTooltip('关闭会话历史'));
    await tester.pumpAndSettle();
    expect(find.text('账户与资料').hitTestable(), findsOneWidget);

    await _press(tester, '算事记录');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('账户与资料').hitTestable(), findsOneWidget);

    await _press(tester, '算事记录');
    await tester.dragFrom(const Offset(86, 340), const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(find.text('账户与资料').hitTestable(), findsOneWidget);

    await _press(tester, '合盘记录');
    final historyTitle = find.text('合盘记录').hitTestable();
    expect(historyTitle, findsOneWidget);
    final historyScaffold = find
        .ancestor(of: historyTitle, matching: find.byType(Scaffold))
        .first;
    expect(
      tester.widget<Scaffold>(historyScaffold).backgroundColor ??
          Theme.of(tester.element(historyScaffold)).scaffoldBackgroundColor,
      Colors.transparent,
    );
    await tester.tap(find.byType(BackButton).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('账户与资料').hitTestable(), findsOneWidget);

    await _press(tester, '合盘记录');
    await tester.dragFrom(const Offset(6, 340), const Offset(140, 0));
    await tester.pumpAndSettle();
    expect(find.text('账户与资料').hitTestable(), findsOneWidget);

    await _press(tester, '算事');
    await tester.tap(find.byTooltip('会话历史').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('关闭会话历史'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('会话历史').hitTestable(), findsOneWidget);
    expect(find.text('账户与资料').hitTestable(), findsNothing);
  });

  testWidgets('returning to destiny refreshes quietly in the background', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final platform = tester.binding.platformDispatcher;
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    final latest = Completer<http.Response>();
    final birth = Completer<http.Response>();
    var holdRefresh = false;
    final pending = <String>{};
    final account = _account((request) async {
      final path = request.url.path;
      switch (path) {
        case '/account/destiny-history/latest':
          if (!holdRefresh) return http.Response('null', 200);
          pending.add(path);
          return latest.future;
        case '/account/reading-profile/birth-profile':
          if (!holdRefresh) return _json({});
          pending.add(path);
          return birth.future;
        default:
          return switch (path) {
            '/account/session' => _json({
              'user': {'id': 'destiny-refresh-member', 'displayName': '命理测试'},
            }),
            '/account/auth/capabilities' => _json({}),
            '/account/agreements/catalog' => _json(_catalog),
            '/account/agreements' => _agreementState(true),
            _ => _json({}, 404),
          };
      }
    });
    await tester.pumpWidget(JovianApp(account: account));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey(JovianTab.synastry)));
    await tester.pumpAndSettle();

    holdRefresh = true;
    await tester.tap(find.byKey(const ValueKey(JovianTab.destiny)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      JovianTab.destiny.index,
    );
    expect(pending, {
      '/account/destiny-history/latest',
      '/account/reading-profile/birth-profile',
    });
    expect(
      find.descendant(
        of: find.byType(DestinyPage),
        matching: find.byType(LinearProgressIndicator),
      ),
      findsNothing,
    );
    latest.complete(http.Response('null', 200));
    birth.complete(_json({}));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'destiny and the profile sheet share the zodiac and ten-god covers',
    (tester) async {
      final account = _account(
        (request) async => switch (request.url.path) {
          '/account/session' => _json({}, 401),
          '/account/auth/guest' => _json({
            'id': 'report-guest',
            'expiresAt': 4102444800000,
          }),
          '/account/agreements/catalog' => _json(_catalog),
          '/account/agreements' => _agreementState(true),
          _ => _json({}, 404),
        },
      );
      await tester.pumpWidget(JovianApp(account: account));
      await tester.pumpAndSettle();
      final destinyShortcut = find.descendant(
        of: find.byKey(const ValueKey('destiny-shortcut-switcher')),
        matching: find.text('命理'),
      );
      await tester.ensureVisible(destinyShortcut);
      await tester.pump();
      await tester.tap(destinyShortcut);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final sheet = find.byType(PersonalReportPage);
      final surface = find.byKey(const ValueKey('personal-report-sheet'));
      final close = find.byTooltip('关闭报告').hitTestable();
      expect(tester.widget<PersonalReportPage>(sheet).account, same(account));
      expect(tester.widget<PersonalReportPage>(sheet).embedded, isTrue);
      final aries = find.byKey(const ValueKey('destiny-aries-orbit'));
      final bottle = find.byKey(const ValueKey('destiny-wish-bottle'));
      void expectCover(Finder art, JovianMacaron tone) {
        final glass = find.ancestor(
          of: art,
          matching: find.byType(ReportGlassSurface),
        );
        final brightness = Theme.of(tester.element(art)).brightness;
        expect(
          tester.widget<ReportGlassSurface>(glass).surfaceColor,
          tone.surface(brightness),
        );
      }

      expectCover(aries, JovianMacaron.sky);
      expectCover(bottle, JovianMacaron.vanilla);
      expect(tester.getSize(aries).width, lessThanOrEqualTo(134));
      expect(tester.getSize(aries).aspectRatio, 1);
      for (final sign in ['白羊座', '狮子座', '处女座']) {
        expect(
          tester.getTopRight(aries).dx,
          lessThan(tester.getTopLeft(find.text(sign)).dx),
        );
      }
      expect(surface, findsNothing);
      expect(close, findsNothing);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        JovianTab.destiny.index,
      );

      final shenSha = find.text('神煞');
      await tester.ensureVisible(shenSha);
      await tester.pump();
      await tester.tap(shenSha);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 420));
      expect(find.widgetWithText(AppBar, '神煞'), findsOneWidget);
      expect(find.widgetWithText(AppBar, '我的报告'), findsNothing);
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 420));

      await tester.tap(find.byKey(const ValueKey(JovianTab.account)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      final profileReport = find.text('我的报告');
      await tester.ensureVisible(profileReport);
      await tester.tap(profileReport);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.widget<PersonalReportPage>(sheet).account, same(account));
      expect(surface, findsOneWidget);
      expect(tester.widget<PersonalReportPage>(sheet).embedded, isFalse);
      expect(find.descendant(of: surface, matching: aries), findsOneWidget);
      expectCover(aries, JovianMacaron.sky);
      expectCover(bottle, JovianMacaron.vanilla);
      expect(ModalRoute.of(tester.element(sheet))!.opaque, isFalse);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(profileReport.hitTestable(), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        JovianTab.account.index,
      );
    },
  );

  for (final (longitude, sign) in [(12, '白羊'), (200, '天秤')]) {
    testWidgets('embedded zodiac follows the archived Sun in $sign', (
      tester,
    ) async {
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      final account = _account(
        (request) async => switch (request.url.path) {
          '/account/session' => _json({
            'user': {'id': 'zodiac-owner', 'displayName': '命盘测试'},
          }),
          '/account/auth/capabilities' => _json({}),
          '/account/agreements/catalog' => _json(_catalog),
          '/account/agreements' => _agreementState(true),
          '/account/destiny-history/latest' => _json({
            'id': 'd' * 64,
            'title': '命理解读',
            'calculatedAt': '2026-11-27T00:00:00Z',
            'savedAt': 1795737600000,
            'report': {
              'version': 1,
              'overview': '已存档的解读。',
              'chartSnapshot': {
                'version': 1,
                'timeKnown': true,
                'bazi': {
                  'rawResult': [
                    {'day': '甲子'},
                  ],
                },
                'western': {
                  'rawResult': [
                    {
                      'positions': [
                        {'planet': 'Sun', 'longitude': longitude},
                      ],
                    },
                  ],
                },
              },
            },
          }),
          _ => _json({}, 404),
        },
      );
      addTearDown(account.dispose);
      await account.initialize();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PersonalReportPage(account: account, embedded: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final aries = find.byKey(const ValueKey('destiny-aries-orbit'));
      expect(aries, sign == '白羊' ? findsOneWidget : findsNothing);
      expect(find.text('${sign}座'), findsOneWidget);
      expect(find.text('基于最近一次保存的命盘'), findsOneWidget);
      final target = sign == '白羊' ? aries : find.text('太阳星座');
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(target));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('personal-report-zodiac-orbit')),
        findsOneWidget,
      );
      expect(find.text('太阳$sign'), findsOneWidget);
      expect(aries, sign == '白羊' ? findsOneWidget : findsNothing);
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pumpAndSettle();
      expect(aries, sign == '白羊' ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('profile login opens the welcome page and can return as guest', (
    tester,
  ) async {
    final requests = <String>[];
    final account = _account((request) async {
      final route = '${request.method} ${request.url.path}';
      requests.add(route);
      return switch (route) {
        'GET /account/session' => _json({}, 401),
        'GET /account/auth/guest' => _json({
          'id': 'profile-guest',
          'expiresAt': 4102444800000,
        }),
        'GET /account/auth/capabilities' => _json({
          'emailRegistrationAvailable': true,
          'localSocialProviders': ['wechat', 'qq'],
        }),
        'GET /account/agreements/catalog' => _json(_catalog),
        'GET /account/agreements' => _agreementState(true),
        _ => _json({}, 404),
      };
    });
    await tester.pumpWidget(
      JovianApp(account: account, initialTab: JovianTab.account),
    );
    await tester.pumpAndSettle();
    expect(find.text('我的报告'), findsOneWidget);
    await _press(tester, '登录');
    expect(find.text('在这里，慢慢认识自己'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('登录或注册成功后会结束当前游客会话并删除游客档案。'), findsOneWidget);
    await _press(tester, '其他登录方式');
    expect(find.widgetWithText(ListTile, '微信登录'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'QQ 登录'), findsOneWidget);
    await _press(tester, '邮箱登录');
    await _press(tester, '同意并继续');
    expect(find.widgetWithText(TextField, '邮箱'), findsOneWidget);

    await tester.dragFrom(const Offset(80, 280), const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(find.text('其他登录方式'), findsOneWidget);
    await tester.dragFrom(const Offset(80, 280), const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(find.text('我的报告'), findsOneWidget);
    expect(account.authorizedSession?.scope, 'guest:profile-guest');

    await _press(tester, '登录');
    await _press(tester, '返回游客资料');
    expect(find.text('我的报告'), findsOneWidget);
    expect(account.authorizedSession?.scope, 'guest:profile-guest');
    expect(requests.where((route) => route.startsWith('POST')), isEmpty);
  });

  testWidgets(
    'direct account security requires current consent and preserves the nested back stack',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      platform.defaultRouteNameTestValue = '/account/phone';
      addTearDown(platform.clearDefaultRouteNameTestValue);
      final account = _account(
        (request) async => switch ('${request.method} ${request.url.path}') {
          'GET /account/session' => _json({
            'user': {
              'id': 'member-fixture',
              'displayName': '测试会员',
              'phone': '13800000000',
            },
          }),
          'GET /account/auth/capabilities' => _json({}),
          'GET /account/agreements/catalog' => _json(_catalog),
          'GET /account/agreements' => _agreementState(false),
          'POST /account/agreements/confirmation' => _agreementState(true),
          _ => _json({}, 404),
        },
      );
      await tester.pumpWidget(JovianApp(account: account));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, '手机号'), findsNothing);
      await _press(tester, '阅读并确认协议');
      await _press(tester, '同意并继续');
      expect(find.widgetWithText(AppBar, '手机号'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      final phoneBar = tester.getRect(find.widgetWithText(AppBar, '手机号'));
      await tester.dragFrom(
        Offset(phoneBar.left + 8, phoneBar.bottom + 90),
        const Offset(140, 0),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, '账户与安全'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, '设置'), findsOneWidget);
      await tester.binding.handlePushRoute('/account/appearance');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, '外观模式'), findsOneWidget);
      final panel = find.ancestor(
        of: find.text('底部导航选中框'),
        matching: find.byType(Card),
      );
      final lens = find.byKey(const ValueKey('tab-glass-lens'));
      final preview = find.descendant(of: panel, matching: lens);
      Color tint(Finder selection) => tester
          .widget<ColoredBox>(
            find.descendant(of: selection, matching: find.byType(ColoredBox)),
          )
          .color;
      expect(tint(preview).a, closeTo(.07, .001));
      final slider = find.descendant(of: panel, matching: find.byType(Slider));
      tester.widget<Slider>(slider).onChanged!(55);
      await tester.pumpAndSettle();
      expect(find.text('55%'), findsOneWidget);
      expect(tint(preview).a, closeTo(.55, .001));
      await tester.tap(find.widgetWithText(ChoiceChip, '雾蓝'));
      await tester.pumpAndSettle();
      expect(tint(preview).toARGB32() & 0xffffff, 0x839cbb);
      await tester.tap(find.widgetWithText(ActionChip, '自定义颜色'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '758572');
      await _press(tester, '应用');
      expect(tint(preview).toARGB32() & 0xffffff, 0x758572);
      await tester.binding.handlePushRoute('/account');
      await tester.pumpAndSettle();
      expect(find.text('测试会员'), findsOneWidget);
      expect(tint(lens).toARGB32() & 0xffffff, 0x758572);
      expect(tint(lens).a, closeTo(.55, .001));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cold start waits for restore and opens tabs after guest consent',
    (tester) async {
      final restoring = Completer<http.Response>();
      final requests = <String>[];
      final account = _account((request) async {
        final route = '${request.method} ${request.url.path}';
        requests.add(route);
        return switch (route) {
          'GET /account/session' => restoring.future,
          'GET /account/auth/guest' => _json({}, 401),
          'GET /account/auth/capabilities' => _json({}),
          'GET /account/agreements/catalog' => _json(_catalog),
          'POST /account/auth/guest' => _json({
            'id': 'guest-fixture',
            'expiresAt': DateTime.now()
                .add(const Duration(days: 7))
                .millisecondsSinceEpoch,
          }, 201),
          'GET /account/agreements' => _agreementState(true),
          _ => _json({}, 404),
        };
      });
      await tester.pumpWidget(JovianApp(account: account));
      await tester.pump();
      expect(find.bySemanticsLabel('正在检查登录状态…'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      restoring.complete(_json({}, 401));
      await tester.pumpAndSettle();

      expect(find.text('在这里，慢慢认识自己'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await _press(tester, '游客体验');
      expect(requests, isNot(contains('POST /account/auth/guest')));
      await _press(tester, '同意并继续');
      expect(
        requests.where((route) => route == 'POST /account/auth/guest'),
        hasLength(1),
      );
      expect(account.authorizedSession?.scope, 'guest:guest-fixture');
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('在这里，慢慢认识自己'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the report fits a narrow phone and keeps its zodiac motion', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);
    final platform = tester.binding.platformDispatcher;
    platform.defaultRouteNameTestValue = '/account/reports';
    addTearDown(platform.clearDefaultRouteNameTestValue);
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    final account = _account(
      (request) async => switch (request.url.path) {
        '/account/session' => _json({
          'user': {'id': 'report-reader', 'displayName': '报告测试'},
        }),
        '/account/auth/capabilities' => _json({}),
        '/account/agreements/catalog' => _json(_catalog),
        '/account/agreements' => _agreementState(true),
        _ => _json({}, 404),
      },
    );
    await tester.pumpWidget(JovianApp(account: account));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final sheet = find.byKey(const ValueKey('personal-report-sheet'));
    final bounds = tester.getRect(sheet);
    expect(bounds, const Rect.fromLTRB(10, 24, 310, 624));
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.hasRunningAnimations, isTrue);
    final archive = find.byTooltip('已保存的报告');
    final back = find.byTooltip('返回上一级报告');
    final close = find.byTooltip('关闭报告');
    expect(archive, findsNothing);
    expect(back, findsNothing);

    await tester.tap(find.text('星座'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final aries = find.byKey(const ValueKey('destiny-aries-orbit'));
    expect(aries, findsOneWidget);
    expect(
      tester.getBottomLeft(aries).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.text('太阳白羊')).dy),
    );
    final previous = find.byTooltip('上一张星座卡');
    expect(previous.hitTestable(), findsOneWidget);
    expect(tester.getCenter(back).dx, lessThan(bounds.center.dx));
    expect(tester.getCenter(back).dy, tester.getCenter(close).dy);
    expect(archive, findsNothing);
    expect(tester.getRect(sheet), bounds);
    await tester.tap(previous);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2200));
    expect(find.text('换个问法试试'), findsOneWidget);
    expect(aries, findsNothing);
    expect(tester.hasRunningAnimations, isTrue);

    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.drag(
      find.byKey(const ValueKey('personal-report-zodiac-deck')),
      const Offset(-148, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('太阳白羊'), findsOneWidget);
    expect(aries, findsOneWidget);
    final next = find.byTooltip('下一张星座卡');
    final sampleCards = [
      ('白羊', '核心性格与自我认同', '从第一步找到自己'),
      ('狮子', '外在气质与第一印象', '用热情打开场面'),
      ('处女', '情绪需求与安全感', '把心安放进日常'),
      ('双鱼', '喜好与表达爱的方式', '温柔地读懂对方'),
      ('双子', '动力与行动方式', '好奇心带动行动'),
      ('巨蟹', '承诺与长期伴侣关系', '共同养出归属感'),
      ('金牛', '事业方向与公众形象', '把成果做得经久耐用'),
      ('天秤', '相处中的分寸与选择', '也给自己留一票'),
      ('天蝎', '信任与亲密关系', '信任藏在小事里'),
      ('射手', '好奇心与行动力', '先去走一小段'),
      ('摩羯', '目标与长期积累', '把目标拆到今天'),
      ('水瓶', '独立思考与创意', '换个问法试试'),
    ];
    final deck = find.byKey(const ValueKey('personal-report-zodiac-deck'));
    for (final (index, (sign, meaning, focus)) in sampleCards.indexed) {
      if (index > 0) await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.byTooltip('${sign}座'), findsOneWidget);
      expect(
        find.descendant(of: deck, matching: find.text('${sign}座')),
        findsOneWidget,
      );
      expect(find.text('（$meaning）').hitTestable(), findsOneWidget);
      expect(find.text(focus).hitTestable(), findsOneWidget);
      if (sign == '白羊' || sign == '双鱼') {
        final (position, title, description) = sign == '白羊'
            ? ('北交', '先为自己作决定', '未来发展方向')
            : ('水星', '先感到整体，再说清细节', '思考与沟通方式');
        await tester.tap(find.text(position).hitTestable());
        await tester.pumpAndSettle();
        expect(find.text('$position$sign'), findsOneWidget);
        expect(find.text(title).hitTestable(), findsOneWidget);
        expect(find.text('（$description）').hitTestable(), findsOneWidget);
      }
    }
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('太阳白羊'), findsOneWidget);
    await tester.tap(find.byTooltip('天蝎座'));
    await tester.pumpAndSettle();
    expect(find.text('信任藏在小事里'), findsOneWidget);
    await tester.dragFrom(
      Offset(bounds.left + 6, bounds.center.dy),
      const Offset(135, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('星座'), findsOneWidget);
    expect(back, findsNothing);
    expect(archive, findsNothing);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'report pages follow drags below the pinned topics and accept taps',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final platform = tester.binding.platformDispatcher;
      platform.defaultRouteNameTestValue = '/account/reports';
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearDefaultRouteNameTestValue);
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      final account = _account(
        (request) async => switch (request.url.path) {
          '/account/session' => _json({
            'user': {'id': 'topic-reader', 'displayName': '报告测试'},
          }),
          '/account/auth/capabilities' => _json({}),
          '/account/agreements/catalog' => _json(_catalog),
          '/account/agreements' => _agreementState(true),
          _ => _json({}, 404),
        },
      );
      await tester.pumpWidget(JovianApp(account: account));
      await tester.pumpAndSettle();
      final sheet = find.byKey(const ValueKey('personal-report-sheet'));
      final strip = find.byKey(const ValueKey('personal-report-topic-strip'));
      final thumb = find.byKey(const ValueKey('personal-report-topic-thumb'));
      final pages = find.byKey(const ValueKey('personal-report-topic-content'));
      Finder topicLabel(String name) =>
          find.descendant(of: strip, matching: find.text(name));
      Offset topicCenter(String name) => tester.getCenter(topicLabel(name));

      void expectReportTag(String label, Color tone) {
        final tag = find.descendant(
          of: pages,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Padding &&
                widget.child is Text &&
                (widget.child as Text).data == label,
          ),
        );
        expect(tag, findsWidgets, reason: label);
        for (final element in tag.evaluate()) {
          final box = element.findAncestorWidgetOfExactType<DecoratedBox>()!;
          final decoration = box.decoration as BoxDecoration;
          expect(decoration.color, tone.withValues(alpha: .09), reason: label);
          expect(
            decoration.border,
            Border.all(color: tone.withValues(alpha: .15)),
            reason: label,
          );
          final padding = element.widget as Padding;
          final style = (padding.child as Text).style!;
          expect(style.fontSize, 14, reason: label);
          expect(style.fontWeight, FontWeight.w600, reason: label);
          expect(style.height, 20 / 14, reason: label);
          expect(
            padding.padding,
            const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            reason: label,
          );
        }
      }

      final initialTop = tester.getTopLeft(strip).dy;
      await tester.dragFrom(const Offset(160, 580), const Offset(0, -880));
      await tester.pumpAndSettle();

      final pinnedTop = tester.getTopLeft(strip).dy;
      expect(pinnedTop, lessThan(initialTop));
      expect(pinnedTop, lessThan(tester.getTopLeft(sheet).dy + 68));
      final overviewTitle = find.text('我的命盘综述');
      for (final label in ['比肩 40%', '自持', '看重平等', '与同伴并肩', '行动有主见']) {
        expectReportTag(label, const Color(0xffa88a59));
      }
      final overviewLeft = tester.getTopLeft(overviewTitle).dx;
      final bodyDrag = await tester.startGesture(const Offset(250, 225));
      await bodyDrag.moveBy(const Offset(-110, 0));
      await tester.pump();
      expect(
        tester.getTopLeft(overviewTitle).dx,
        closeTo(overviewLeft - 110, 1),
      );
      expect(find.text('我的恋爱画像'), findsOneWidget);
      expect(tester.getTopLeft(strip).dy, pinnedTop);
      await bodyDrag.up();
      await tester.pumpAndSettle();
      expect(find.text('我的恋爱画像').hitTestable(), findsOneWidget);
      expectReportTag('并肩型恋人', const Color(0xffbb718e));
      expectReportTag('愿意分担', const Color(0xffbb718e));
      expect(tester.getTopLeft(strip).dy, pinnedTop);
      expect(
        find.descendant(of: sheet, matching: find.byType(Scrollbar)),
        findsNothing,
      );
      expect(
        find.descendant(of: sheet, matching: find.byType(RawScrollbar)),
        findsNothing,
      );
      final radar = find.byKey(
        const ValueKey('personal-report-relationship-radar'),
      );
      expect(radar.hitTestable(), findsOneWidget);
      final dimensions = tester
          .widget<Semantics>(radar)
          .properties
          .label!
          .split(' · ');
      expect(dimensions, hasLength(10));
      expect(dimensions.first, startsWith('冷处理 '));
      expect(dimensions.last, startsWith('专一 '));
      await _press(tester, '十维关系雷达');
      expect(find.text('图上分数用同一个刻度呈现这份命盘中的相对倾向。'), findsOneWidget);
      expect(find.text('通过语气、行动和回应，让对方感到自己被在乎。'), findsOneWidget);
      await _backFromReport(tester);
      await _press(tester, '缘分与长期关系');
      expect(find.text('正缘出现的时机'), findsOneWidget);
      expect(find.text('婚姻次数与关系走向'), findsOneWidget);
      expect(find.text('单身与陪伴'), findsOneWidget);
      await _backFromReport(tester);

      final loveTitle = find.text('我的恋爱画像');
      final loveLeft = tester.getTopLeft(loveTitle).dx;
      final drag = await tester.startGesture(
        topicCenter('情感'),
        kind: PointerDeviceKind.mouse,
      );
      final midway = Offset.lerp(topicCenter('情感'), topicCenter('财富'), .25)!;
      await drag.moveTo(midway);
      await tester.pump();
      expect(tester.getCenter(thumb).dx, closeTo(midway.dx, 1));
      expect(
        tester.getTopLeft(loveTitle).dx,
        closeTo(loveLeft - tester.getSize(pages).width / 2, 1),
      );
      expect(find.text('我的事业画像'), findsOneWidget);
      expectReportTag('协作型推动者', const Color(0xff6a91ad));
      expectReportTag('与同伴并肩', const Color(0xff6a91ad));
      expect(tester.getTopLeft(strip).dy, pinnedTop);
      final release = Offset.lerp(topicCenter('财富'), topicCenter('学业'), .2)!;
      await drag.moveTo(release);
      await tester.pump();
      final wealthTitle = find.text('我的财富画像');
      final previewTop = tester.getTopLeft(wealthTitle).dy;
      await drag.up();
      await tester.pumpAndSettle();
      expect(tester.getCenter(thumb).dx, closeTo(topicCenter('财富').dx, 1));
      expect(tester.getTopLeft(wealthTitle).dy, closeTo(previewTop, 1));
      for (final label in ['靠技能和合作累积', '看重平等', '人情与共同开支']) {
        expectReportTag(label, const Color(0xffa78551));
      }

      final funnel = find.text('漏斗');
      expect(funnel.hitTestable(), findsOneWidget);
      expect(find.text('容易漏财的地方'), findsNothing);
      for (final label in ['可用资源', '漏财环节', '人情与共同开支']) {
        expect(
          tester.getCenter(find.text(label)).dx,
          closeTo(tester.getCenter(sheet).dx, 1),
        );
      }
      await tester.ensureVisible(funnel);
      await tester.pumpAndSettle();
      final funnelTop = tester.getTopLeft(funnel).dy;
      await _press(tester, '漏斗');
      expect(find.text('如何看漏斗'), findsOneWidget);
      expect(find.text('容易漏财的地方'), findsOneWidget);
      await _backFromReport(tester);
      expect(tester.getTopLeft(strip).dy, pinnedTop);
      expect(tester.getTopLeft(funnel).dy, funnelTop);
      await _press(tester, '收入模式与资源来源');
      expect(find.text('工资与稳定收入'), findsOneWidget);
      expect(find.text('家庭资产与共同资源'), findsOneWidget);
      await _backFromReport(tester);

      await tester.tap(topicLabel('事业'));
      await tester.pumpAndSettle();
      await _press(tester, '事业阶段趋势');
      expect(find.text('变化明显的阶段'), findsOneWidget);
      expect(find.text('示例流年'), findsOneWidget);
      final year = find.widgetWithText(ChoiceChip, '2024');
      await tester.ensureVisible(year);
      await tester.pump();
      await tester.tap(year);
      await tester.pumpAndSettle();
      expect(find.text('2024 · 甲辰'), findsOneWidget);
      await _backFromReport(tester);

      await tester.tap(topicLabel('学业'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('适合尝试的学习方向'), findsOneWidget);
      expectReportTag('同伴练习', const Color(0xff729888));
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(find.text('我的命盘综述'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      await _press(tester, '学习方式与卡点');
      expect(find.text('学习态度与动力'), findsOneWidget);
      expect(find.text('求学节奏与持续性'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'report uses chart data for ten gods and opens the original shen sha letters',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final platform = tester.binding.platformDispatcher;
      platform.defaultRouteNameTestValue = '/account/reports';
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearDefaultRouteNameTestValue);
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      final account = _account((request) async {
        return switch (request.url.path) {
          '/account/session' => _json({
            'user': {'id': 'real-chart-owner', 'displayName': '命盘测试'},
          }),
          '/account/auth/capabilities' => _json({}),
          '/account/agreements/catalog' => _json(_catalog),
          '/account/agreements' => _agreementState(true),
          '/account/destiny-history/latest' => _json({
            'id': 'c' * 64,
            'title': '命理解读',
            'calculatedAt': '2026-11-27T00:00:00Z',
            'savedAt': 1795737600000,
            'report': {
              'version': 1,
              'overview': '已存档的解读。',
              'chartSnapshot': {
                'version': 1,
                'timeKnown': true,
                'western': {
                  'rawResult': [
                    {
                      'positions': [
                        {'planet': 'Sun', 'longitude': 200},
                      ],
                    },
                  ],
                },
                'bazi': {
                  'rawResult': [
                    {
                      'day': '甲子',
                      'analysis': {
                        'L2': {
                          'assessments': {
                            'tenGodStrength': {
                              'scores': [
                                {'name': '正印', 'score': 55},
                                {'name': '正财', 'score': 25},
                                {'name': '比肩', 'score': 20},
                              ],
                            },
                          },
                        },
                      },
                      'shenSha': {
                        'year': [
                          {'name': '桃花'},
                          {'name': '华盖'},
                          {'name': '空亡'},
                          {'name': '禄神'},
                        ],
                        'day': [
                          {'name': '桃花'},
                        ],
                      },
                    },
                  ],
                },
              },
            },
          }),
          _ => _json({}, 404),
        };
      });
      await tester.pumpWidget(JovianApp(account: account));
      await tester.pumpAndSettle();
      expect(find.text('基于最近一次保存的命盘'), findsOneWidget);
      expect(find.text('太阳 天秤  ·  日主 甲木'), findsOneWidget);
      await _press(tester, '十神');
      final bottle = find.byKey(
        const ValueKey('personal-report-ten-god-bottle'),
      );
      final labels = find.descendant(of: bottle, matching: find.byType(Text));
      expect(tester.widgetList<Text>(labels).map((text) => text.data), [
        '正印 55%',
        '正财 25%',
        '比肩 20%',
      ]);
      final art = tester.getRect(
        find.byKey(const ValueKey('destiny-wish-bottle')),
      );
      var top = 233.0;
      for (final (index, percent) in [55, 25, 20].indexed) {
        final height = 456 * percent / 100;
        expect(
          tester.getCenter(labels.at(index)).dy,
          closeTo(art.top + (top + height / 2) * art.height / 800, .5),
        );
        top += height;
      }
      expect(find.text('55%'), findsOneWidget);
      expect(find.text('40%'), findsNothing);
      await _backFromReport(tester);
      final cover = find.byKey(const ValueKey('personal-report-shensha-cover'));
      const directory = 'src/features/account/history/assets/assistant-letter';
      final coverImages = find.descendant(
        of: cover,
        matching: find.byType(Image),
      );
      expect(
        tester.widgetList<Image>(coverImages).map((image) {
          final sized = image.image as ResizeImage;
          return (sized.imageProvider as AssetImage).assetName;
        }),
        unorderedEquals([
          for (final letter in ['peach', 'huagai', 'lu'])
            '$directory/assets/card-$letter-framed.png',
        ]),
      );

      await _press(tester, '神煞');
      final viewport = find.byKey(
        const ValueKey('personal-report-shensha-letter'),
      );
      expect(viewport, findsOneWidget);
      expect(find.text('神煞').hitTestable(), findsOneWidget);
      expect(find.text('我的报告').hitTestable(), findsNothing);
      final sheet = tester.getSize(
        find.byKey(const ValueKey('personal-report-sheet')),
      );
      final letter = tester.getSize(viewport);
      expect(letter.width, sheet.width);
      expect(letter.height, greaterThan(sheet.height * .85));
      final original = await tester.runAsync(
        () => rootBundle.loadString('$directory/index.html'),
      );
      expect(original, contains('神煞卡牌'));
      expect(original, contains('月德贵人'));
      expect(original, contains('我的收藏'));
      expect(original, contains('518,400 种干支组合等权估算'));
      expect(original, contains('福星贵人'));
      expect(original, isNot(contains('Aqua Lab 官方动画')));
      await _backFromReport(tester);
      await _press(tester, '星座');
      expect(find.text('太阳天秤'), findsOneWidget);
      expect(find.text('在双方之间找到尺度'), findsOneWidget);
      await tester.tap(find.byTooltip('下一张星座卡'));
      await tester.pumpAndSettle();
      // The archive only has a Sun. Other signs are general guides, not
      // invented ascendant or planetary placements.
      expect(find.text('火象星座').hitTestable(), findsOneWidget);
      expect(find.text('用尝试确认方向'), findsOneWidget);
      expect(find.text('太阳白羊'), findsNothing);
      expect(find.text('上升白羊'), findsNothing);
      expect(find.text('从第一步找到自己'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final resume in [false, true]) {
    testWidgets(
      resume
          ? 'guest archives close at expiry when the app resumes'
          : 'guest archives close at expiry while browsing',
      (tester) async {
        var now = DateTime.utc(2026, 11, 27);
        final expires = now.add(const Duration(minutes: 2));
        final archive = 'a' * 64;
        final record = {
          'id': archive,
          'title': '原游客的报告',
          'calculatedAt': '2026-11-25T12:00:00.000Z',
          'savedAt': now.millisecondsSinceEpoch,
        };
        var entries = 0;
        var signIns = 0;
        final account = _account((request) async {
          final owner = request.url.queryParameters['expectedOwnerId'];
          switch (request.method + ' ' + request.url.path) {
            case 'GET /account/session':
              return _json({}, 401);
            case 'GET /account/auth/guest':
              return _json({
                'id': 'original-guest',
                'expiresAt': expires.millisecondsSinceEpoch,
              });
            case 'GET /account/auth/capabilities':
              return _json({});
            case 'GET /account/agreements/catalog':
              return _json(_catalog);
            case 'GET /account/agreements':
              return _agreementState(true);
            case 'GET /account/destiny-history/latest':
              return _json({}, 404);
            case 'GET /account/destiny-history':
              return _json({
                'entries': owner == 'original-guest' ? [record] : [],
              });
            case final route
                when route == 'GET /account/destiny-history/$archive':
              entries++;
              expect(owner, 'original-guest');
              return _json({
                ...record,
                'report': {'version': 1, 'overview': '旧游客专属的解读。'},
              });
            case 'POST /account/auth/guest':
              signIns++;
              return _json({
                'id': 'next-guest',
                'expiresAt': now
                    .add(const Duration(days: 7))
                    .millisecondsSinceEpoch,
              }, 201);
            default:
              fail('Unexpected request ' + request.url.path);
          }
        }, now: () => now);
        final platform = tester.binding.platformDispatcher;
        platform.defaultRouteNameTestValue = '/account/reports';
        addTearDown(platform.clearDefaultRouteNameTestValue);
        platform.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(platform.clearAccessibilityFeaturesTestValue);
        await tester.pumpWidget(JovianApp(account: account));
        await tester.pumpAndSettle();
        unawaited(
          Navigator.of(
            tester.element(find.byType(PersonalReportPage)),
          ).push<void>(
            MaterialPageRoute(builder: (_) => ReportsPage(account: account)),
          ),
        );
        await tester.pumpAndSettle();
        await _press(tester, '原游客的报告');
        expect(find.text('旧游客专属的解读。'), findsOneWidget);

        if (resume) {
          tester.binding
            ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
            ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
            ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
        }
        now = expires;
        if (resume) {
          tester.binding
            ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
            ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
            ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        }
        await tester.pump(resume ? Duration.zero : const Duration(minutes: 2));
        await tester.pumpAndSettle();
        expect(account.session, isNull);
        expect(account.agreementState, isNull);
        expect(find.text('旧游客专属的解读。'), findsNothing);
        expect(find.text('游客会话已到期，请重新进入游客体验或登录。'), findsOneWidget);

        await _press(tester, '游客体验');
        await _press(tester, '同意并继续');
        expect(account.authorizedSession?.scope, 'guest:next-guest');
        expect(find.text('旧游客专属的解读。'), findsNothing);
        expect(entries, 1);
        expect(signIns, 1);
      },
    );
  }

  testWidgets(
    'a late guest agreement response leaves the expired session closed',
    (tester) async {
      var now = DateTime.utc(2026, 11, 27);
      final expires = now.add(const Duration(seconds: 2));
      final pending = Completer<http.Response>();
      var agreementReads = 0;
      final account = _account((request) async {
        switch (request.url.path) {
          case '/account/session':
            return _json({}, 401);
          case '/account/auth/guest':
            return _json({
              'id': 'short-guest',
              'expiresAt': expires.millisecondsSinceEpoch,
            });
          case '/account/auth/capabilities':
            return _json({});
          case '/account/agreements/catalog':
            return _json(_catalog);
          case '/account/agreements':
            agreementReads++;
            return pending.future;
          default:
            fail('Unexpected request ' + request.url.path);
        }
      }, now: () => now);
      await tester.pumpWidget(JovianApp(account: account));
      await tester.pump();
      expect(agreementReads, 1);
      expect(account.session?.scope, 'guest:short-guest');
      now = expires;
      await tester.pump(const Duration(seconds: 2));
      pending.complete(_agreementState(true));
      await tester.pumpAndSettle();
      expect(account.session, isNull);
      expect(account.agreementState, isNull);
      expect(account.authorizedSession, isNull);
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets('welcome chooses a sign-in route and keeps consent on return', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final attempts = <Map<String, Object?>>[];
    final account = _account((request) async {
      switch (request.method + ' ' + request.url.path) {
        case 'GET /account/session':
        case 'GET /account/auth/guest':
          return _json({}, 401);
        case 'GET /account/auth/capabilities':
          return _json({
            'emailRegistrationAvailable': true,
            'phoneCodesAvailable': true,
            'localSocialProviders': ['qq'],
          });
        case 'GET /account/agreements/catalog':
          return _json(_catalog);
        case 'POST /account/auth/login':
          attempts.add(jsonDecode(request.body) as Map<String, Object?>);
          return _json({
            'user': {'id': 'welcome-member', 'displayName': '邮箱会员'},
          });
        case 'GET /account/agreements':
          return _agreementState(true);
        default:
          return _json({}, 404);
      }
    });
    await tester.pumpWidget(JovianApp(account: account));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    final wechat = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '微信登录'),
    );
    expect(wechat.onPressed, isNull);

    await _press(tester, '手机号登录');
    expect(find.byType(TextField), findsNothing);
    await _press(tester, '取消');
    expect(find.text('其他登录方式'), findsOneWidget);
    expect(attempts, isEmpty);
    await _press(tester, '手机号登录');
    await _press(tester, '同意并继续');
    expect(find.widgetWithText(TextField, '手机号'), findsOneWidget);
    expect(find.widgetWithText(TextField, '验证码'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, '手机号'),
      '13800000000',
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('其他登录方式'), findsOneWidget);

    await _press(tester, '注册');
    final registration = find.widgetWithText(TextField, '手机号或邮箱');
    expect(tester.widget<TextField>(registration).controller?.text, isEmpty);
    expect(find.widgetWithText(TextField, '昵称'), findsOneWidget);
    await _press(tester, '返回');

    await _press(tester, '其他登录方式');
    expect(find.text('选择登录方式'), findsOneWidget);
    final qq = tester.widget<ListTile>(find.widgetWithText(ListTile, 'QQ 登录'));
    expect(qq.onTap, isNotNull);
    await _press(tester, '邮箱登录');
    expect(find.text('同意并继续'), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextField, '邮箱'),
      'User@example.test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, '密码'),
      'FixturePassword',
    );
    await _press(tester, '登录');

    expect(attempts, [
      {
        'email': 'user@example.test',
        'password': 'FixturePassword',
        'acceptance': {
          'agreed': true,
          'agreements': [
            for (final id in ['privacy', 'terms'])
              {'id': id, 'version': 'preview-v2', 'hash': 'digest-' + id},
          ],
        },
      },
    ]);
    expect(account.authorizedSession?.scope, 'member:welcome-member');
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a direct fortune link waits for the current agreement version', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/modules/fortune';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final submitted = <Object?>[];
    final account = _account((request) async {
      switch ('${request.method} ${request.url.path}') {
        case 'GET /account/session':
          return _json({
            'user': {'id': 'member-fixture', 'displayName': '测试会员'},
          });
        case 'GET /account/auth/capabilities':
          return _json({});
        case 'GET /account/agreements/catalog':
          return _json(_catalog);
        case 'GET /account/agreements':
          return _agreementState(false);
        case 'POST /account/agreements/confirmation':
          submitted.add(jsonDecode(request.body));
          return _agreementState(true);
        default:
          return _json({}, 404);
      }
    });
    await tester.pumpWidget(JovianApp(account: account));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '运势'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    await _press(tester, '阅读并确认协议');
    expect(submitted, isEmpty);
    await tester.tap(find.text('同意并继续'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(submitted, [
      {
        'agreements': [
          for (final id in ['privacy', 'terms'])
            {'id': id, 'version': 'preview-v2', 'hash': 'digest-$id'},
        ],
        'source': 'sign-in',
      },
    ]);
    expect(find.widgetWithText(AppBar, '运势'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

AccountController _account(
  Future<http.Response> Function(http.Request) respond, {
  DateTime Function() now = DateTime.now,
}) {
  final api = AccountApi(
    JsonHttpClient(
      base: Uri.https('account.example.test'),
      client: MockClient(respond),
    ),
  );
  return AccountController(api, AgreementsApi(api), now: now);
}

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

http.Response _agreementState(bool accepted) => _json({
  'requiredAccepted': accepted,
  'permissions': {for (final key in aiPurposes.keys) key: false},
});

Future<void> _press(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _backFromReport(WidgetTester tester) async {
  await tester.tap(find.byTooltip('返回上一级报告'));
  await tester.pumpAndSettle();
}

final _catalog = {
  'documents': [
    for (final id in ['terms', 'privacy', 'ai'])
      {
        'id': id,
        'title': id,
        'state': 'preview',
        'version': 'preview-v2',
        'hash': 'digest-$id',
        'sections': [],
      },
  ],
};
