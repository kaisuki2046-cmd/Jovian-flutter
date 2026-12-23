import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart'
    show RenderParagraph, RenderRepaintBoundary;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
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
import '../src/ui/jovian_icon.dart' show JovianIcon;
import '../src/ui/report_glass_surface.dart' show reportBackground;
import '../src/ui/theme.dart' show jovianTheme;

void main() {
  for (final (mode, themeColor) in const [
    (ThemeMode.light, 0xfdfcf8ff),
    (ThemeMode.dark, 0x191919ff),
  ]) {
    testWidgets('${mode.name} tabs share the theme behind the matching orbs', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 720);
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
          child: JovianApp(
            account: account,
            initialTab: JovianTab.messages,
            themeMode: mode,
          ),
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

      final margins = [
        for (final y in [8, 290, 520, 595])
          for (final x in [4, 385]) (x, y),
      ];
      final inbox = await pixels(margins);
      expect(inbox, everyElement(themeColor));
      final rightButton = tester.getCenter(find.byTooltip('新建会话'));
      final leftButton = tester.getCenter(find.byTooltip('消息菜单'));
      await tester.tap(find.byKey(const ValueKey(JovianTab.divination)));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.byTooltip('新对话')),
        within(distance: .1, from: rightButton),
      );
      expect(
        tester.getCenter(find.byTooltip('会话历史')),
        within(distance: .1, from: leftButton),
      );
      for (final tab in [JovianTab.synastry, JovianTab.account]) {
        await tester.tap(find.byKey(ValueKey(tab)));
        await tester.pumpAndSettle();
        final tooltip = tab == JovianTab.synastry ? '合盘记录' : '设置';
        expect(
          tester.getCenter(find.byTooltip(tooltip)),
          within(distance: .1, from: rightButton),
          reason: tooltip,
        );
        final title = find.descendant(
          of: find.byType(AppBar),
          matching: find.text(tab.label),
        );
        if (tab == JovianTab.synastry) {
          expect(title, findsNothing);
          expect(
            find.byKey(const ValueKey('synastry-compass-start')),
            findsOneWidget,
          );
          final matchBackground = mode == ThemeMode.light
              ? 0xffffffff
              : 0x000000ff;
          const edges = [(195, 0), (4, 360), (385, 360), (60, 560)];
          expect(await pixels(edges), everyElement(matchBackground));
          await tester.tap(find.text('合作'));
          await tester.pumpAndSettle();
          final selected = (await pixels(edges))!;
          expect(selected.take(2), everyElement(matchBackground));
          final right = selected[2];
          expect((right >> 8) & 255, greaterThan((right >> 24) & 255));
        } else {
          expect(title.hitTestable(), findsOneWidget);
          expect(await pixels(margins), inbox);
        }
      }

      await tester.tap(find.byKey(const ValueKey(JovianTab.destiny)));
      await tester.pumpAndSettle();
    });
  }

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
      final switcher = find.byKey(const ValueKey('destiny-shortcut-switcher'));
      await tester.ensureVisible(switcher);
      await tester.pumpAndSettle();
      final report = find.byKey(const ValueKey('personal-report-overview'));
      expect(tester.getRect(report).bottom, screen.height);
      final stripBottom = tester.getRect(switcher).bottom;
      expect(tester.getRect(report).top - stripBottom, closeTo(26, .01));
      // Sample the clear left margin above and below the start of the fade.
      final start = tester.getRect(report).top.round();
      Future<List<int>> backdrop() async {
        final samples = await tester.runAsync(() async {
          final boundary =
              capture.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage();
          try {
            final rgba = (await image.toByteData())!;
            return [
              for (final dy in [-32, -8, 24, 80, 150, 220])
                rgba.getUint32(4 * ((start + dy) * image.width + 2)),
            ];
          } finally {
            image.dispose();
          }
        });
        return samples!;
      }

      final chartColors = await backdrop();
      expect(chartColors.first, chartColors[1]);
      if (mode == ThemeMode.light) {
        expect(chartColors[2], isNot(chartColors.first));
        expect(chartColors[3], isNot(chartColors.last));
      }
      final fortuneTab = find.descendant(
        of: switcher,
        matching: find.text('运势'),
      );
      await tester.tap(fortuneTab);
      await tester.pumpAndSettle();
      final fortune = find.byKey(
        const PageStorageKey('fortune-current-period-scroll'),
      );
      expect(tester.getRect(fortune).bottom, screen.height);
      final periods = find.byKey(const ValueKey('fortune-period-switcher'));
      expect(tester.getRect(periods).top - stripBottom, closeTo(26, .01));
      expect(await backdrop(), chartColors);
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
    final pageBackground = tester.widget<AppBar>(toolbar).backgroundColor;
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
      pageBackground,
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
    'destiny embeds the personal report and profile keeps its sheet',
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
    expect(
      tester.hasRunningAnimations,
      isTrue,
      reason: 'The visible zodiac cover animates its seasonal ornaments.',
    );
    final archive = find.byTooltip('已保存的报告');
    final back = find.byTooltip('返回上一级报告');
    final close = find.byTooltip('关闭报告');
    expect(archive, findsNothing);
    expect(back, findsNothing);
    expect(_orbitImage(tester), isNull);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('personal-report-sun-symbol')),
        matching: find.image(
          ResizeImage(
            const AssetImage(
              'src/features/account/history/assets/zodiac/01_aries.png',
            ),
            width: 256,
          ),
        ),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('星座'));
    await tester.pump();

    await tester.tap(find.text('星座'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final previous = find.byTooltip('上一张星座卡');
    expect(_orbitImage(tester), endsWith('/01_aries.png'));
    expect(previous.hitTestable(), findsOneWidget);
    expect(tester.getCenter(back).dx, lessThan(bounds.center.dx));
    expect(tester.getCenter(back).dy, tester.getCenter(close).dy);
    expect(archive, findsNothing);
    expect(tester.getRect(sheet), bounds);
    final ring = tester.getRect(
      find.byKey(const ValueKey('personal-report-zodiac-orbit')),
    );
    expect(find.text('轻点圆环或左右滑动切换卡片'), findsOneWidget);
    await tester.tapAt(
      ring.center + Offset(-ring.width * .32, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(find.text('北交白羊'), findsOneWidget);
    await tester.tapAt(
      ring.center + Offset(ring.width * .12, -ring.height * .3),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('太阳白羊'), findsOneWidget);
    await tester.tap(previous);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2200));
    expect(find.text('天顶金牛'), findsOneWidget);
    expect(_orbitImage(tester), endsWith('/02_taurus.png'));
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
    expect(_orbitImage(tester), endsWith('/01_aries.png'));
    Future<void> pickSector(double degrees) async {
      await tester.tapAt(
        ring.center +
            Offset.fromDirection(
              (degrees - 90) * math.pi / 180,
              ring.width * .32,
            ),
      );
      await tester.pumpAndSettle();
    }

    await pickSector(306);
    expect(find.text('婚神巨蟹'), findsOneWidget);
    expect(find.text('共同养出归属感').hitTestable(), findsOneWidget);
    await tester.tapAt(ring.center);
    await tester.tapAt(ring.topLeft + const Offset(3, 3));
    await tester.pumpAndSettle();
    expect(find.text('婚神巨蟹'), findsOneWidget);
    await pickSector(24);
    final next = find.byTooltip('下一张星座卡');
    final sampleCards = [
      ('核心性格与自我认同', '从第一步找到自己'),
      ('外在气质与第一印象', '用热情打开场面'),
      ('情绪需求与安全感', '把心安放进日常'),
      ('喜好与表达爱的方式', '温柔地读懂对方'),
      ('动力与行动方式', '好奇心带动行动'),
      ('思考与沟通方式', '先感到整体，再说清细节'),
      ('未来发展方向', '先为自己作决定'),
      ('承诺与长期伴侣关系', '共同养出归属感'),
      ('事业方向与公众形象', '把成果做得经久耐用'),
    ];
    for (final (index, (meaning, focus)) in sampleCards.indexed) {
      if (index > 0) await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('（$meaning）').hitTestable(), findsOneWidget);
      expect(find.text(focus).hitTestable(), findsOneWidget);
    }
    const centers = <double>[24, 72, 120, 162, 198, 234, 270, 306, 342];
    for (final i in [4, 0, 5, 1, 6, 2, 7, 3, 8]) {
      await pickSector(centers[i]);
      expect(find.text(sampleCards[i].$2).hitTestable(), findsOneWidget);
    }
    expect(find.text('天顶金牛'), findsOneWidget);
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
    'the open report keeps its opaque glass tray in sync with the theme',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      final strip = find.byKey(const ValueKey('personal-report-topic-strip'));
      final tray = find
          .ancestor(of: strip, matching: find.byType(ColoredBox))
          .first;
      final glass = find
          .descendant(of: strip, matching: find.byType(DecoratedBox))
          .first;
      for (final (index, brightness) in [
        Brightness.light,
        Brightness.dark,
        Brightness.light,
      ].indexed) {
        final theme = jovianTheme(brightness);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(body: PersonalReportPage(account: null)),
          ),
        );
        await tester.pumpAndSettle();
        if (index == 0) {
          await tester.dragFrom(const Offset(190, 640), const Offset(0, -900));
          await tester.pumpAndSettle();
        }

        expect(Theme.of(tester.element(strip)).brightness, brightness);
        final backing = tester.widget<ColoredBox>(tray).color;
        expect(backing, reportBackground(theme.colorScheme));
        expect(backing.a, 1);
        final finish =
            tester.widget<DecoratedBox>(glass).decoration as BoxDecoration;
        expect(finish.border, isNotNull);
        expect(finish.color!.a, inExclusiveRange(0, 1));
        final label = find.descendant(of: strip, matching: find.text('情感'));
        final ink = tester
            .renderObject<RenderParagraph>(label)
            .text
            .style!
            .color!;
        expect(ThemeData.estimateBrightnessForColor(ink), isNot(brightness));
      }
    },
  );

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
      // Start with the topics in view but not yet pinned, regardless of chart height.
      await tester.ensureVisible(
        find.byKey(const ValueKey(('personal-report-summary', '十神'))),
      );
      await tester.pumpAndSettle();
      final icons = find.descendant(
        of: strip,
        matching: find.byType(JovianIcon),
      );
      expect(tester.widgetList<JovianIcon>(icons).map((icon) => icon.icon), [
        Icons.auto_awesome_outlined,
        Icons.favorite_border_rounded,
        Icons.work_outline_rounded,
        Icons.currency_yen_rounded,
        Icons.menu_book_outlined,
      ]);
      expect(
        find.descendant(of: strip, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      Finder topicLabel(String name) =>
          find.descendant(of: strip, matching: find.text(name));
      Offset topicCenter(String name) => tester.getCenter(topicLabel(name));

      final initialTop = tester.getTopLeft(strip).dy;
      await tester.dragFrom(const Offset(160, 580), const Offset(0, -880));
      await tester.pumpAndSettle();

      final pinnedTop = tester.getTopLeft(strip).dy;
      expect(pinnedTop, lessThan(initialTop));
      expect(pinnedTop, lessThan(tester.getTopLeft(sheet).dy + 68));
      final backdrop = find
          .ancestor(of: strip, matching: find.byType(ColoredBox))
          .first;
      final band = tester.getRect(backdrop);
      expect(tester.widget<ColoredBox>(backdrop).color.a, 1);
      expect(band.width, tester.getSize(sheet).width);
      expect(band.top, lessThan(pinnedTop));
      expect(band.bottom, greaterThan(tester.getBottomLeft(strip).dy));
      final overviewTitle = find.text('我的命盘综述');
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
      expect(tester.getTopLeft(strip).dy, pinnedTop);
      expect(tester.getRect(backdrop), band);
      final release = Offset.lerp(topicCenter('财富'), topicCenter('学业'), .2)!;
      await drag.moveTo(release);
      await tester.pump();
      final wealthTitle = find.text('我的财富画像');
      final previewTop = tester.getTopLeft(wealthTitle).dy;
      await drag.up();
      await tester.pumpAndSettle();
      expect(tester.getCenter(thumb).dx, closeTo(topicCenter('财富').dx, 1));
      expect(tester.getTopLeft(wealthTitle).dy, closeTo(previewTop, 1));

      final funnel = find.text('漏斗');
      expect(funnel.hitTestable(), findsOneWidget);
      expect(find.text('容易漏财的地方'), findsNothing);
      expect(tester.getTopLeft(funnel).dx, tester.getTopLeft(wealthTitle).dx);
      void checkFunnel() {
        expect(find.text('什么地方容易漏财'), findsOneWidget);
        expect(find.text('按占比排序 · 宽度 = 各项占收入的比例'), findsOneWidget);
        expect(find.text('可用资源'), findsNothing);
        expect(find.text('漏财环节'), findsNothing);
        double? fullWidth;
        var lastBottom = double.negativeInfinity;
        for (final (label, percent) in const [
          ('人情往来', 32),
          ('冲动消费', 25),
          ('高风险投机', 17),
          ('情绪性支出', 12),
        ]) {
          final name = find.text(label);
          final band = find
              .ancestor(of: name, matching: find.byType(CustomPaint))
              .first;
          final value = find.descendant(
            of: band,
            matching: find.text('$percent%'),
          );
          final rect = tester.getRect(band);
          fullWidth ??= rect.width;
          expect(rect.width, closeTo(fullWidth * percent / 32, .01));
          expect(rect.top, greaterThan(lastBottom));
          expect(rect.center.dx, closeTo(tester.getCenter(sheet).dx, 1));
          expect(tester.getCenter(name).dx, closeTo(rect.center.dx, 1));
          expect(tester.getCenter(value).dx, closeTo(rect.center.dx, 1));
          expect(
            tester.getTopLeft(value).dy,
            greaterThan(tester.getCenter(name).dy),
          );
          lastBottom = rect.bottom;
        }
      }

      checkFunnel();
      await tester.ensureVisible(funnel);
      await tester.pumpAndSettle();
      final funnelTop = tester.getTopLeft(funnel).dy;
      await _press(tester, '漏斗');
      expect(find.text('如何看漏斗'), findsOneWidget);
      checkFunnel();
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
    'report uses saved chart data for the symbol, ten gods and plain shen sha readings',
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
      final libra = ResizeImage(
        const AssetImage(
          'src/features/account/history/assets/zodiac/07_libra.png',
        ),
        width: 256,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('personal-report-sun-symbol')),
          matching: find.image(libra),
        ),
        findsOneWidget,
      );
      await _press(tester, '十神');
      expect(find.text('55%'), findsOneWidget);
      expect(find.text('40%'), findsNothing);
      await _backFromReport(tester);
      final cover = find.byKey(const ValueKey('personal-report-shensha-cover'));
      final names = find.descendant(of: cover, matching: find.byType(Text));
      expect(tester.widgetList<Text>(names).map((label) => label.data), [
        '桃花',
        '华盖',
        '空亡',
        '禄神',
      ]);
      expect(
        find.descendant(of: cover, matching: find.byType(Image)),
        findsNothing,
      );
      await _press(tester, '神煞');
      final list = find.byKey(const ValueKey('personal-report-shensha-list'));
      expect(list, findsOneWidget);
      expect(find.textContaining('在人群里比较容易被留意'), findsOneWidget);
      expect(find.text('年柱 · 日柱'), findsWidgets);
      expect(
        find.descendant(of: list, matching: find.byType(PageView)),
        findsNothing,
      );
      expect(
        find.descendant(of: list, matching: find.byType(Image)),
        findsNothing,
      );
      await _backFromReport(tester);
      await _press(tester, '星座');
      expect(find.text('太阳天秤'), findsOneWidget);
      expect(_orbitImage(tester), endsWith('/07_libra.png'));
      expect(find.text('在双方之间找到尺度'), findsOneWidget);
      await tester.tap(find.byTooltip('下一张星座卡'));
      await tester.pumpAndSettle();
      expect(find.text('这份命盘还缺少这个位置的星座资料。'), findsOneWidget);
      expect(_orbitImage(tester), isNull);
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
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );
        }
        now = expires;
        if (resume) {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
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

String? _orbitImage(WidgetTester tester) {
  final art = find.byKey(const ValueKey('personal-report-zodiac-art'));
  if (art.evaluate().isEmpty) return null;
  final image = tester.widget<Image>(art).image as ResizeImage;
  return (image.imageProvider as AssetImage).assetName;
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
