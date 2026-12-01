import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../src/app/app_navigation.dart';
import '../src/app/main.dart';
import '../src/features/account/account.dart';
import '../src/features/synastry/synastry.dart' show SynastryInviteLink;
import 'support/birth_picker_fixture.dart';

void main() {
  test(
    'a synastry invite round trips and survives repeated links during sign-in',
    () async {
      const id = '00000000-0000-4000-8000-000000000001';
      const direct = SynastryInviteLink.direct(id);
      final origin = Uri.parse('https://invite.example.test');
      final parser = JovianRouteParser(synastryOrigin: origin);
      const messageLocation = JovianLocation(
        JovianTab.messages,
        synastryInvite: direct,
      );
      final saved = parser.restoreRouteInformation(messageLocation);
      expect(await parser.parseRouteInformation(saved), messageLocation);
      expect(
        SynastryInviteLink.fromMessage(SynastryInviteLink.message(id)),
        direct,
      );
      expect(
        SynastryInviteLink.fromMessage('${SynastryInviteLink.message(id)}\n'),
        isNull,
      );

      final externalUri = origin.resolve('/invites/synastry/${'a' * 43}');
      final incoming = await parser.parseRouteInformation(
        RouteInformation(uri: externalUri),
      );
      expect(incoming.synastryInvite?.external, isTrue);
      expect(parser.restoreRouteInformation(incoming).uri, externalUri);
      final invalid = await parser.parseRouteInformation(
        RouteInformation(uri: externalUri.replace(host: 'other.example.test')),
      );
      expect(invalid.synastryInvite, isNull);

      final router = JovianRouter(
        shell: (_) => const SizedBox(),
        fortune: (_, _) => const SizedBox(),
        fortunePermissions: () => const SizedBox(),
        archivedCharts: (_) => const SizedBox(),
        synastryInvitation: (_) => const SizedBox(),
      );
      addTearDown(router.dispose);
      await router.setNewRoutePath(incoming);
      router.openWelcome();
      await router.setNewRoutePath(incoming);
      expect(router.currentConfiguration.welcome, isTrue);
      router.closeWelcome();
      expect(router.currentConfiguration, incoming);
    },
  );

  test(
    'public paths round trip and a fortune archive stays out of the URL',
    () async {
      const parser = JovianRouteParser();
      for (final tab in JovianTab.values) {
        final path = tab.path;
        final result = await parser.parseRouteInformation(
          RouteInformation(uri: Uri.parse(path)),
        );
        expect(result.tab, tab);
        expect(parser.restoreRouteInformation(result).uri.path, path);
      }
      final archiveId = 'a' * 64;
      final fortune = await parser.parseRouteInformation(
        RouteInformation(uri: Uri.parse('/modules/fortune/'), state: archiveId),
      );
      expect(fortune.tab, JovianTab.destiny);
      expect(fortune.archiveId, archiveId);
      final restored = parser.restoreRouteInformation(fortune);
      expect(restored.uri.toString(), '/modules/fortune');
      expect(restored.state, archiveId);
      final monthly = await parser.parseRouteInformation(
        RouteInformation(
          uri: Uri.parse('/fortune?period=month'),
          state: archiveId,
        ),
      );
      expect(monthly.fortunePeriod, FortunePeriod.month);
      final monthlyRoute = parser.restoreRouteInformation(monthly);
      expect(monthlyRoute.uri.toString(), '/fortune?period=month');
      expect(monthlyRoute.state, archiveId);
      expect(await parser.parseRouteInformation(monthlyRoute), monthly);
      final unknown = await parser.parseRouteInformation(
        RouteInformation(uri: Uri.parse('/missing'), state: archiveId),
      );
      expect(unknown.tab, JovianTab.destiny);
      expect(unknown.archiveId, isNull);
    },
  );

  test(
    'chart archive history restores the private selection outside the URL',
    () async {
      const parser = JovianRouteParser();
      final selection = (id: 'a' * 64, scope: 'member:test-user');
      final charts = JovianLocation(
        JovianTab.destiny,
        selectedCharts: selection,
      );
      final route = parser.restoreRouteInformation(charts);
      expect(route.uri.toString(), '/account/reading-profile');
      expect(await parser.parseRouteInformation(route), charts);

      for (final state in [
        null,
        {'chartArchiveId': 'invalid', 'scope': selection.scope},
        {'chartArchiveId': selection.id, 'scope': 'anonymous'},
      ]) {
        final unselected = await parser.parseRouteInformation(
          RouteInformation(uri: route.uri, state: state),
        );
        expect(unselected.tab, JovianTab.account);
        expect(unselected.sections, [
          accountDestination(AccountSection.charts),
        ]);
        expect(unselected.selectedCharts, isNull);
      }
    },
  );

  testWidgets(
    'destiny cards swipe independently and open the chosen forecast',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(const JovianApp());
      await tester.pumpAndSettle();

      expect(find.text('本命命盘'), findsOneWidget);
      expect(find.text('今日'), findsOneWidget);
      await tester.drag(find.text('本命命盘'), const Offset(0, -132));
      await tester.pumpAndSettle();
      expect(find.text('出生资料'), findsOneWidget);
      expect(find.text('今日'), findsOneWidget);

      await tester.tap(find.byTooltip('切换运势卡片'));
      await tester.pumpAndSettle();
      expect(find.text('本周'), findsOneWidget);
      expect(find.text('出生资料'), findsOneWidget);

      await tester.tap(find.text('月运'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final month = find.widgetWithText(ChoiceChip, '本月');
      expect(tester.widget<ChoiceChip>(month).selected, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  test('legacy fortune bookmarks select exactly one account archive', () async {
    const parser = JovianRouteParser();
    Future<JovianLocation> parse(String path, {Object? state}) =>
        parser.parseRouteInformation(
          RouteInformation(uri: Uri.parse(path), state: state),
        );

    final requested = 'a' * 64;
    final previous = 'b' * 64;
    for (final path in ['/fortune', '/modules/fortune']) {
      final oldLink = await parse(
        '$path?snapshotId=$requested',
        state: previous,
      );
      expect(oldLink.archiveId, requested);
      final restored = parser.restoreRouteInformation(oldLink);
      expect(restored.uri.queryParameters['snapshotId'], requested);
      expect(restored.state, requested);
      expect(await parser.parseRouteInformation(restored), oldLink);
    }

    for (final query in ['', 'invalid', '$requested&snapshotId=$previous']) {
      final invalid = await parse(
        '/fortune?snapshotId=$query',
        state: previous,
      );
      expect(invalid.archiveId, '');
      expect(
        await parser.parseRouteInformation(
          parser.restoreRouteInformation(invalid),
        ),
        invalid,
      );
    }

    expect((await parse('/fortune')).archiveId, isNull);
    expect((await parse('/fortune', state: 'invalid')).archiveId, isNull);
  });

  test(
    'forecast permission links preserve the forecast and its archive',
    () async {
      const parser = JovianRouteParser();
      final archiveId = 'a' * 64;
      final fromSelection = await parser.parseRouteInformation(
        RouteInformation(
          uri: Uri.parse('/fortune?aiPermissions=month'),
          state: archiveId,
        ),
      );
      expect(fromSelection.fortunePermissionsPeriod, FortunePeriod.month);
      final selected = parser.restoreRouteInformation(fromSelection);
      expect(selected.uri.toString(), '/fortune?aiPermissions=month');
      expect(selected.state, archiveId);
      expect(await parser.parseRouteInformation(selected), fromSelection);

      final bookmark = Uri.parse(
        '/modules/fortune?snapshotId=$archiveId&aiPermissions=year',
      );
      final legacy = await parser.parseRouteInformation(
        RouteInformation(uri: bookmark),
      );
      expect(legacy.archiveId, archiveId);
      expect(legacy.fortunePermissionsPeriod, FortunePeriod.year);
      expect(parser.restoreRouteInformation(legacy).uri, bookmark);

      for (final query in ['unknown', 'month&aiPermissions=year']) {
        final invalid = await parser.parseRouteInformation(
          RouteInformation(uri: Uri.parse('/fortune?aiPermissions=$query')),
        );
        expect(invalid.fortunePermissionsPeriod, isNull);
        expect(
          parser.restoreRouteInformation(invalid).uri.toString(),
          '/fortune',
        );
      }
    },
  );

  testWidgets('return from forecast permissions restores its active period', (
    tester,
  ) async {
    final platform = tester.binding.platformDispatcher;
    platform.defaultRouteNameTestValue = '/modules/fortune?aiPermissions=year';
    addTearDown(platform.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(const JovianApp());
    await tester.pumpAndSettle();
    expect(find.text('账号服务暂不可用。'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final year = find.widgetWithText(ChoiceChip, '本年');
    expect(tester.widget<ChoiceChip>(year).selected, isTrue);

    await tester.binding.handlePushRoute(
      '/modules/fortune?aiPermissions=month',
    );
    await tester.pumpAndSettle();
    expect(find.text('账号服务暂不可用。'), findsOneWidget);
    await tester.binding.handlePushRoute('/modules/fortune');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final month = find.widgetWithText(ChoiceChip, '本月');
    expect(tester.widget<ChoiceChip>(month).selected, isTrue);
    expect(tester.takeException(), isNull);
  });

  test(
    'legacy account URLs retain their parent stack and known aliases',
    () async {
      const parser = JovianRouteParser();
      Future<JovianLocation> parse(String path, {Object? state}) =>
          parser.parseRouteInformation(
            RouteInformation(uri: Uri.parse(path), state: state),
          );

      final password = await parse('/account/password/');
      expect(password.tab, JovianTab.account);
      expect(password.sections.map((item) => item.section), [
        AccountSection.settings,
        AccountSection.security,
        AccountSection.password,
      ]);
      expect(
        parser.restoreRouteInformation(password).uri.path,
        '/account/password',
      );
      expect(
        await parser.parseRouteInformation(
          parser.restoreRouteInformation(password),
        ),
        password,
      );
      expect((await parse('/welcome')).welcome, isTrue);
      expect((await parse('/modules/social')).tab, JovianTab.messages);
      expect((await parse('/modules/account')).tab, JovianTab.account);
      expect((await parse('/modules/divination')).tab, JovianTab.divination);
      expect((await parse('/account/obsolete')).tab, JovianTab.account);
      final search = await parse('/account/find-user');
      expect(search.tab, JovianTab.messages);
      expect(search.sections.single.section, AccountSection.findUser);
      final public = await parse(
        '/account/social-profile?id=public-123&from=followers&ignored=private',
      );
      expect(public.tab, JovianTab.account);
      expect(public.sections.first.section, AccountSection.followers);
      expect(public.sections.last.profileId, 'public-123');
      expect(parser.restoreRouteInformation(public).uri.queryParameters, {
        'id': 'public-123',
        'from': 'followers',
      });
      final alerts = await parse('/account/new-followers');
      expect(alerts.tab, JovianTab.messages);
      expect(alerts.sections.single.section, AccountSection.newFollowers);
      final fromAlert = await parse(
        '/account/social-profile?id=public-123&from=new-followers',
      );
      expect(fromAlert.tab, JovianTab.messages);
      expect(fromAlert.sections.map((item) => item.section), [
        AccountSection.newFollowers,
        AccountSection.socialProfile,
      ]);
      expect(
        await parser.parseRouteInformation(
          parser.restoreRouteInformation(fromAlert),
        ),
        fromAlert,
      );
      final invalid = await parse(
        '/account/social-profile?id=user%40example.test',
      );
      expect(invalid.sections.single.section, AccountSection.findUser);
      expect(parser.restoreRouteInformation(invalid).uri.hasQuery, isFalse);
    },
  );

  testWidgets(
    'platform history switches tabs without discarding the birth form',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      platform.defaultRouteNameTestValue = '/synastry';
      addTearDown(platform.clearDefaultRouteNameTestValue);
      await tester.pumpWidget(const JovianApp());
      await tester.pumpAndSettle();
      expect(_selection(tester), JovianTab.synastry.index);

      await tester.tap(find.byKey(const ValueKey(JovianTab.destiny)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.widgetWithText(FilledButton, '开始解读'));
      await tester.pump();
      final birthDate = find.widgetWithText(OutlinedButton, '2000 年 1 月 1 日');
      await selectBirthDate(tester, '2000-01-01');
      await tester.binding.handlePushRoute('/messages');
      await tester.pumpAndSettle();
      expect(_selection(tester), JovianTab.messages.index);
      expect(birthDate, findsNothing);

      expect(find.text('暂无会话，找一位用户开始聊天。'), findsOneWidget);
      expect(find.text('岑宁'), findsNothing);

      await tester.binding.handlePushRoute('/');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(_selection(tester), JovianTab.destiny.index);
      expect(birthDate, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

int _selection(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
