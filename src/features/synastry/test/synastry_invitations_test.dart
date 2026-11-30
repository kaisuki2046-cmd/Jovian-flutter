import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../synastry.dart';

const id = '00000000-0000-4000-8000-000000000001';
const target = '00000000-0000-4000-8000-000000000002';
const token = 'abcdefghijklmnopqrstuvwxyz0123456789ABCDEFG';

class TestInvites implements SynastryInviteGateway {
  String state = 'pending';
  String role = 'recipient';
  bool external = false;
  bool hasArchive = true;
  Map<String, Object?>? created;
  Map<String, Object?>? lastFields;
  final actions = <SynastryInviteAction>[];
  final sessions = ValueNotifier<String?>('member');
  final sent = <String>[];

  SynastryInvitation get item => SynastryInvitation({
    'id': id,
    'state': state,
    'role': role,
    'channel': external ? 'external' : 'direct',
    'ownChart': role == 'owner',
    'directRecipient': role == 'owner' ? target : null,
    if (external && role == 'owner' && state == 'pending')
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
    memberId: () => sessions.value,
    loadArchives: () async => [
      if (hasArchive)
        const SynastryInviteArchive(
          archiveId: 'archive',
          snapshotId: 'version',
          label: '我的完整盘',
        ),
    ],
    loadFollowing: (_) async =>
        const SynastryInviteContacts([SynastryInviteContact(target, '好友乙')]),
    sendDirect: (recipient, body, nonce) async =>
        sent.addAll([recipient, body, nonce]),
    externalOrigin: Uri.parse('https://example.test'),
    shareExternal: (_) async {},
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
    switch (action) {
      case SynastryInviteAction.accept:
      case SynastryInviteAction.approve:
        state = 'active';
      case SynastryInviteAction.decline:
        state = 'declined';
      case SynastryInviteAction.revoke:
        state = 'revoked';
      case SynastryInviteAction.claim:
        role = 'applicant';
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
  bool compose = false,
  SynastryInviteLink? link,
  SynastryChartReader? calculate,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 700);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      home: SynastryInvitationsPage(
        bindings: api.bindings,
        loadPlaces: () async => [],
        compose: compose,
        link: link,
        calculate: calculate,
      ),
    ),
  );
  await tester.pumpAndSettle();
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
      await showInvites(tester, api, compose: true);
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

  testWidgets('external links show the platform-specific claim path', (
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
    if (kIsWeb) {
      expect(find.textContaining('请在 Android 版木星环'), findsOneWidget);
      expect(find.text('提交接受申请'), findsNothing);
    } else {
      await tester.tap(find.text('提交接受申请'));
      await tester.pumpAndSettle();
      expect(find.text('已提交申请，等待发起方确认'), findsOneWidget);
      expect(api.actions, [SynastryInviteAction.claim]);
    }
  });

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
      compose: true,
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
  });
}
