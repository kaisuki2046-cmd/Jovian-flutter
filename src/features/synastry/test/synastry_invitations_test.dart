import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_destiny/jovian_destiny.dart';
import 'package:material_ui/material_ui.dart';

import '../../destiny/destiny.dart' show BirthProfileEditor;
import '../synastry.dart';
import '../view/synastry_pair_header.dart';

const id = '00000000-0000-4000-8000-000000000001';
const target = '00000000-0000-4000-8000-000000000002';
const token = 'abcdefghijklmnopqrstuvwxyz0123456789ABCDEFG';
final inviteUri = Uri.parse('https://example.test/invites/synastry/$token');
const sampleBirth = BirthProfile(
  date: BirthDate(1990, 6, 9),
  time: BirthTime(hour: 9, minute: 20),
  place: BirthPlace(
    id: 'sample',
    name: '杭州市',
    countryCode: 'CN',
    country: '中国',
    region: '浙江省',
    city: '杭州市',
    latitude: 30.27,
    longitude: 120.15,
    timeZone: 'Asia/Shanghai',
  ),
  gender: BirthGender.female,
);

class TestInvites implements SynastryInviteGateway {
  String state = 'pending';
  String role = 'recipient';
  bool external = false;
  bool shareLink = false;
  bool sharedPair = false;
  bool generationFailed = false;
  bool generationBusy = false;
  bool hasArchive = true;
  Map<String, Object?>? created;
  Map<String, Object?>? lastFields;
  SynastryInviteLink? lastLink;
  final actions = <SynastryInviteAction>[];
  final sessions = ValueNotifier<String?>('member');
  final sent = <String>[];
  final shared = <String>[];
  int followingLoads = 0;

  SynastryInvitation get item => SynastryInvitation({
    'id': id,
    'state': state,
    'role': role,
    'channel': external ? 'external' : 'direct',
    'shareLink': shareLink,
    'sharedPair': sharedPair,
    'generationFailed': generationFailed,
    'generationBusy': generationBusy,
    'ownChart': role == 'owner',
    'aiAvailable': true,
    'directRecipient': role == 'owner' && !external ? target : null,
    if (external && role == 'owner' && state == 'pending')
      'link': inviteUri.toString(),
    if (external && role == 'owner' && state == 'pending' && !shareLink)
      'applicants': [
        {'id': id, 'name': '申请人甲'},
        {'id': target, 'name': '申请人乙'},
      ],
    if (state == 'ready') ...{
      'report': <String, Object?>{'family': '仅双方可见的报告'},
      'basis': <String, Object?>{
        'family': [
          {'id': 1, 'interpretation': '仅双方可见的依据'},
        ],
      },
    },
  });

  SynastryInviteBindings get bindings => SynastryInviteBindings(
    gateway: this,
    sessionChanges: sessions,
    currentIdentity: () {
      final identity = sessions.value;
      return identity == null
          ? null
          : (id: identity, guest: identity == 'guest');
    },
    openGuest: (_) async => sessions.value = 'guest',
    loadArchives: () async => [
      if (hasArchive)
        const SynastryInviteArchive(
          archiveId: 'archive',
          snapshotId: 'version',
          label: '我的完整盘',
        ),
    ],
    loadFollowing: (_) async {
      followingLoads++;
      return const SynastryInviteContacts([
        SynastryInviteContact(target, '好友乙'),
      ]);
    },
    sendDirect: (recipient, body, nonce) async =>
        sent.addAll([recipient, body, nonce]),
    externalOrigin: Uri.parse('https://example.test'),
    shareExternal: (text) async => shared.add(text),
  );

  @override
  Future<SynastryInvitation> act(
    SynastryInviteLink link,
    SynastryInviteAction action,
    Map<String, Object?> fields,
    Future<void> cancel,
  ) async {
    actions.add(action);
    lastFields = fields;
    lastLink = link;
    switch (action) {
      case SynastryInviteAction.accept:
      case SynastryInviteAction.approve:
        state = 'active';
      case SynastryInviteAction.decline:
        state = 'declined';
      case SynastryInviteAction.revoke:
        state = 'revoked';
      case SynastryInviteAction.claim:
        if (shareLink) {
          shareLink = false;
          sharedPair = true;
          role = 'recipient';
          state = 'generating';
        } else {
          role = 'applicant';
        }
      case SynastryInviteAction.generate:
        state = 'generating';
        generationFailed = false;
        generationBusy = false;
      default:
        break;
    }
    return item;
  }

  @override
  Future<SynastryInvitation> create(
    Map<String, Object?> body,
    Future<void> cancel,
  ) async {
    created = body;
    shareLink = body['channel'] == 'share';
    external = shareLink;
    role = 'owner';
    return item;
  }

  @override
  Future<SynastryInvitation> detail(
    SynastryInviteLink link,
    Future<void> cancel, {
    bool withReport = true,
  }) async => item;

  @override
  Future<({List<SynastryInvitation> items, String? nextCursor})> list(
    String? cursor,
    Future<void> cancel,
  ) async => (items: [item], nextCursor: null);
}

Future<void> showInvites(
  WidgetTester tester,
  TestInvites api, {
  SynastryInviteChannel? channel,
  SynastryInviteLink? link,
  SynastryChartReader? calculate,
  bool pushFromHome = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 700);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final invitation = SynastryInvitationsPage(
    bindings: api.bindings,
    loadPlaces: () async => [],
    channel: channel,
    link: link,
    calculate: calculate,
  );
  await tester.pumpWidget(
    MaterialApp(
      home: pushFromHome
          ? Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).push<void>(MaterialPageRoute(builder: (_) => invitation)),
                  child: const Text('打开分享测试页'),
                ),
              ),
            )
          : invitation,
    ),
  );
  await tester.pumpAndSettle();
  if (pushFromHome) {
    await tester.tap(find.text('打开分享测试页'));
    await tester.pumpAndSettle();
  }
}

Future<void> pressSystemBack(WidgetTester tester) async {
  const channel = SystemChannels.navigation;
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    channel.name,
    channel.codec.encodeMethodCall(const MethodCall('popRoute')),
    null,
  );
}

void main() {
  testWidgets(
    'narrow list opens a direct invite, accepts, and supports refusal',
    (tester) async {
      final api = TestInvites();
      await showInvites(tester, api);
      expect(find.text('邀请记录'), findsOneWidget);
      await tester.tap(find.text('我收到的邀请'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('同意邀请'));
      await tester.pumpAndSettle();
      expect(find.text('准备合盘'), findsOneWidget);
      expect(api.actions, [SynastryInviteAction.accept]);
      api.state = 'pending';
      await tester.tap(find.byTooltip('刷新'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('拒绝邀请'));
      await tester.pumpAndSettle();
      expect(find.text('已拒绝'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'preview sends only a direct invite reference after chart consent',
    (tester) async {
      final api = TestInvites();
      await showInvites(tester, api, channel: SynastryInviteChannel.direct);
      await tester.tap(find.text('好友乙'));
      await tester.tap(find.text('选择命盘或填写出生资料'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('我的完整盘'));
      await tester.pumpAndSettle();
      final preview = find.widgetWithText(FilledButton, '预览邀请');
      expect(tester.widget<FilledButton>(preview).onPressed, isNull);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(preview);
      await tester.pumpAndSettle();
      await tester.tap(find.text('创建并发送'));
      await tester.pumpAndSettle();
      expect(api.created?['recipient'], target);
      expect((api.created?['chart'] as Map)['consent'], true);
      expect(api.sent, [target, SynastryInviteLink.message(id), id]);
    },
  );

  testWidgets(
    'shows revoked and expired states and clears the report on account change',
    (tester) async {
      final api = TestInvites()..state = 'ready';
      await showInvites(tester, api, link: const SynastryInviteLink.direct(id));
      expect(find.text('仅双方可见的报告'), findsOneWidget);
      api.sessions.value = null;
      await tester.pumpAndSettle();
      expect(find.text('仅双方可见的报告'), findsNothing);
      api.sessions.value = 'second-account';
      api.state = 'revoked';
      await tester.pumpAndSettle();
      expect(find.text('授权已撤回'), findsOneWidget);
      api.state = 'expired';
      await tester.tap(find.byTooltip('刷新'));
      await tester.pumpAndSettle();
      expect(find.text('邀请已过期'), findsOneWidget);
      expect(find.text('同意邀请'), findsNothing);
    },
  );

  testWidgets('an Android member can apply from the external link', (
    tester,
  ) async {
    final api = TestInvites()
      ..external = true
      ..role = 'visitor';
    await showInvites(
      tester,
      api,
      link: const SynastryInviteLink.external(token),
    );
    await tester.tap(find.text('提交接受申请'));
    await tester.pumpAndSettle();
    expect(find.text('已提交申请，等待发起方确认'), findsOneWidget);
    expect(api.actions, [SynastryInviteAction.claim]);
  });

  testWidgets(
    'guest stays on the link and confirms a nickname, chart and AI retention separately',
    (tester) async {
      final api = TestInvites()
        ..external = true
        ..role = 'visitor'
        ..sessions.value = null;
      await showInvites(
        tester,
        api,
        link: const SynastryInviteLink.external(token),
        calculate: (_, _) async => {
          'birthContext': {'unshared': true},
          'bazi': {'status': 'complete', 'luckContext': 'unshared'},
          'ziwei': {'status': 'complete'},
          'western': {'status': 'complete'},
        },
      );
      await tester.tap(find.text('以游客身份参与'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('填写昵称和出生资料'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, ' 受邀游客 ');
      tester
          .widget<BirthProfileEditor>(find.byType(BirthProfileEditor))
          .onSubmit(sampleBirth);
      await tester.pumpAndSettle();
      expect(api.actions, isEmpty);
      expect(find.text('确认本次命盘用途'), findsOneWidget);
      await tester.tap(find.text('确认并提交申请'));
      await tester.pumpAndSettle();
      expect(api.lastFields, {
        'nickname': '受邀游客',
        'chart': {
          'type': 'manual',
          'chart': {
            'bazi': {'status': 'complete'},
            'ziwei': {'status': 'complete'},
            'western': {'status': 'complete'},
          },
          'consent': true,
        },
      });
      expect(find.text('已提交申请，等待发起方确认'), findsOneWidget);
      api.role = 'recipient';
      api.state = 'active';
      await tester.tap(find.byTooltip('刷新'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('确认本次合盘 AI 授权'));
      await tester.pumpAndSettle();
      expect(find.textContaining('会话结束后，发起方仍可查看'), findsOneWidget);
      await tester.tap(find.text('同意本次 AI 处理'));
      await tester.pumpAndSettle();
      expect(api.lastFields, {'consent': true, 'retainForOwner': true});
    },
  );

  testWidgets(
    'external invitation sends its text and HTTPS link directly to system sharing',
    (tester) async {
      final api = TestInvites();
      await showInvites(tester, api, channel: SynastryInviteChannel.external);
      expect(api.followingLoads, 0);
      await tester.tap(find.text('选择命盘或填写出生资料'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('我的完整盘'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('预览邀请'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('创建并分享'));
      await tester.pumpAndSettle();
      expect(api.created?['channel'], 'share');
      expect(api.created?['aiConsent'], true);
      expect(find.text('更换本次命盘'), findsNothing);
      expect(find.text('暂无接受申请。'), findsNothing);
      final message = '我邀请你一起合盘，点这里查看邀请。\n$inviteUri';
      expect(api.shared, [message]);
      await tester.tap(find.text('分享邀请'));
      await tester.pumpAndSettle();
      expect(api.shared, [message, message]);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'new guest stays on the invitation and retries a busy result',
    (tester) async {
      final api = TestInvites()
        ..external = true
        ..shareLink = true
        ..role = 'visitor'
        ..sessions.value = null;
      await showInvites(
        tester,
        api,
        link: const SynastryInviteLink.external(token),
        pushFromHome: true,
        calculate: (_, _) async => {
          'bazi': {'status': 'complete'},
          'ziwei': {'status': 'complete'},
          'western': {'status': 'complete'},
        },
      );
      expect(find.byType(BackButton), findsNothing);
      await pressSystemBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('以游客身份参与'), findsOneWidget);
      await tester.tap(find.text('以游客身份参与'));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsNothing);
      await pressSystemBack(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('填写昵称和出生资料'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '测试来宾');
      tester
          .widget<BirthProfileEditor>(find.byType(BirthProfileEditor))
          .onSubmit(sampleBirth);
      await tester.pumpAndSettle();
      expect(find.textContaining('发起人仍可查看已完成的结果'), findsOneWidget);
      expect(api.actions, isEmpty);
      await tester.tap(find.text('确认并生成报告'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      expect(find.text('正在生成报告'), findsOneWidget);
      expect(api.lastLink, const SynastryInviteLink.external(token));
      expect(api.lastFields?['nickname'], '测试来宾');
      expect(api.lastFields?['aiConsent'], true);
      expect(api.lastFields?['retainForOwner'], true);
      expect((api.lastFields?['chart'] as Map)['consent'], true);

      api
        ..state = 'active'
        ..generationFailed = true
        ..generationBusy = true;
      await tester.tap(find.byTooltip('刷新'));
      await tester.pumpAndSettle();
      expect(find.text('生成繁忙，资料已保存。请稍后刷新并重试。'), findsOneWidget);
      expect(find.text('填写昵称和出生资料'), findsNothing);
      expect(api.actions, [SynastryInviteAction.claim]);
      await tester.tap(find.text('刷新并重试'));
      await tester.pump();
      expect(api.actions, [
        SynastryInviteAction.claim,
        SynastryInviteAction.generate,
      ]);
      expect(api.lastLink, const SynastryInviteLink.direct(id));

      api.state = 'ready';
      await tester.tap(find.byTooltip('刷新'));
      await tester.pumpAndSettle();
      expect(find.text('仅双方可见的报告'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      await pressSystemBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('打开分享测试页'), findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('guest can reopen a completed share from invitation records', (
    tester,
  ) async {
    final api = TestInvites()
      ..external = true
      ..sharedPair = true
      ..state = 'ready'
      ..sessions.value = 'guest';
    await showInvites(tester, api);
    await tester.tap(find.text('我的分享合盘报告'));
    await tester.pumpAndSettle();
    expect(find.text('仅双方可见的报告'), findsOneWidget);
  });

  testWidgets('public preview offers the Android download and open actions', (
    tester,
  ) async {
    final install = Uri.parse('https://example.test/download');
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryInviteLanding(
          invite: inviteUri,
          install: install,
          openApp: (uri) async => opened.add(uri),
          openInstall: (uri) async => opened.add(uri),
        ),
      ),
    );
    await tester.tap(find.text('打开木星环'));
    await tester.tap(find.text('下载木星环'));
    expect(opened, [inviteUri, install]);
    expect(find.text('填写昵称和出生资料'), findsNothing);
  });

  testWidgets('iOS preview offers the iOS install link and copy fallback', (
    tester,
  ) async {
    final androidInstall = Uri.parse('https://example.test/download.apk');
    final iosInstall = Uri.parse('https://example.test/ios-test');
    final opened = <Uri>[];

    Future<void> showPreview({Uri? distributeIos}) => tester.pumpWidget(
      MaterialApp(
        home: SynastryInviteLanding(
          invite: inviteUri,
          install: androidInstall,
          iosInstall: distributeIos,
          openApp: (uri) async => opened.add(uri),
          openInstall: (uri) async => opened.add(uri),
        ),
      ),
    );

    await showPreview();
    expect(find.text('iOS 安装入口暂未开放。'), findsOneWidget);
    expect(find.text('复制邀请链接'), findsOneWidget);
    expect(find.text('下载木星环'), findsNothing);

    await showPreview(distributeIos: iosInstall);
    expect(find.text('iOS 安装入口暂未开放。'), findsNothing);
    expect(find.text('打开木星环'), findsNothing);
    await tester.tap(find.text('安装 iOS 版'));
    expect(opened, [iosInstall]);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('owner previews the selected applicant before confirming', (
    tester,
  ) async {
    final api = TestInvites()
      ..external = true
      ..role = 'owner';
    await showInvites(tester, api, link: const SynastryInviteLink.direct(id));
    final person = find.widgetWithText(ListTile, '申请人乙');
    await tester.tap(find.descendant(of: person, matching: find.text('确认')));
    await tester.pumpAndSettle();
    expect(api.actions, isEmpty);
    expect(find.textContaining('与 申请人乙 进行本次合盘'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '确认参与者'));
    await tester.pumpAndSettle();
    expect(api.actions, [SynastryInviteAction.approve]);
    expect(api.lastFields, {'candidate': target});
    expect(find.text('准备合盘'), findsOneWidget);
  });

  testWidgets('an account with no archived chart can open the birth form', (
    tester,
  ) async {
    final api = TestInvites()..hasArchive = false;
    await showInvites(
      tester,
      api,
      channel: SynastryInviteChannel.direct,
      calculate: (_, _) async => {},
    );
    await tester.tap(find.text('选择命盘或填写出生资料'));
    await tester.pumpAndSettle();
    expect(find.text('没有可用的完整命盘归档。'), findsOneWidget);
    await tester.tap(find.text('直接填写出生资料'));
    await tester.pumpAndSettle();
    expect(find.text('填写我的出生资料'), findsOneWidget);
    expect(find.text('计算本次命盘'), findsOneWidget);
  });

  testWidgets('B side offers manual, following and third-party sources', (
    tester,
  ) async {
    final api = TestInvites();
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          inviteBindings: api.bindings,
          loadPlaces: () async => [],
          calculate: (_, _) async => {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('邀请合盘'), findsNothing);
    expect(find.text('邀请记录'), findsOneWidget);

    Future<void> openPartner() async {
      await tester.tap(
        find
            .descendant(
              of: find.byType(SynastryPairHeader),
              matching: find.byType(InkWell),
            )
            .last,
      );
      await tester.pumpAndSettle();
      expect(find.text('手动填写'), findsOneWidget);
      expect(find.text('邀请关注的人'), findsOneWidget);
      expect(find.text('发送到第三方平台邀请'), findsOneWidget);
    }

    await openPartner();
    await tester.tap(find.text('邀请关注的人'));
    await tester.pumpAndSettle();
    expect(find.text('好友乙'), findsOneWidget);
    expect(api.followingLoads, 1);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openPartner();
    await tester.tap(find.text('发送到第三方平台邀请'));
    await tester.pumpAndSettle();
    expect(find.text('发送到第三方平台邀请'), findsOneWidget);
    expect(find.text('选择命盘或填写出生资料'), findsOneWidget);
    expect(api.followingLoads, 1);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openPartner();
    await tester.tap(find.text('手动填写'));
    await tester.pumpAndSettle();
    expect(find.text('我已获准使用 B 方资料进行本次合盘'), findsOneWidget);
    expect(find.text('添加对象'), findsOneWidget);
  });

  testWidgets(
    'shu home creates a real multi-recipient share and opens invitation records',
    (tester) async {
      final api = TestInvites();
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SynastryPage(
            inviteBindings: api.bindings,
            loadPlaces: () async => [],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('邀请好友合盘'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('发送到第三方平台邀请'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('选择命盘或填写出生资料'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('我的完整盘'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('预览邀请'));
      await tester.pumpAndSettle();
      expect(api.created, isNull);
      await tester.tap(find.text('创建并分享'));
      await tester.pumpAndSettle();
      expect(api.created?['channel'], 'share');
      expect(api.created?['aiConsent'], true);
      expect(api.shared, [SynastryInviteLink.externalMessage(inviteUri)]);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('合盘记录'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('邀请记录'));
      await tester.pumpAndSettle();
      expect(find.text('我分享的链接'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  test('invite parser restricts messages and public HTTPS origin', () {
    final origin = Uri.parse('https://example.test');
    expect(
      SynastryInviteLink.fromMessage(SynastryInviteLink.message(id))?.value,
      id,
    );
    expect(
      SynastryInviteLink.fromMessage('转发\njovian://synastry/invite/$id'),
      isNull,
    );
    expect(
      SynastryInviteLink.parse(
        'https://other.test/invites/synastry/$token',
        externalOrigin: origin,
      ),
      isNull,
    );
    expect(
      SynastryInviteLink.parse(
        'https://example.test/invites/synastry/$token',
        externalOrigin: origin,
      )?.external,
      isTrue,
    );
    expect(
      SynastryInviteLink.fromPastedText(
        '我邀请你一起合盘，点这里查看邀请。\r\n$inviteUri',
        externalOrigin: origin,
      )?.value,
      token,
    );
    expect(
      SynastryInviteLink.fromPastedText(
        '我邀请你一起合盘，点这里查看邀请。\nhttps://other.test/invites/synastry/$token',
        externalOrigin: origin,
      ),
      isNull,
    );
  });
}
