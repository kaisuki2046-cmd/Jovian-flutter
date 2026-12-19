import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, MethodChannel, SystemChannels;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../src/app/main.dart';
import '../src/features/divination/requests/reading_history_codec.dart';
import '../src/features/divination/requests/reading_recovery.dart';
import '../src/features/divination/view/divination_page.dart';
import '../src/features/divination/view/composer_attachment.dart';
import '../src/features/divination/view/composer_attachment_view.dart';
import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/liuyao_form.dart';
import '../src/features/divination/view/meihua_page.dart';
import '../src/features/divination/view/reading_report.dart';
import '../src/features/divination/view/reading_report_dialog.dart';
import '../src/features/divination/view/tarot_cards.dart';
import '../src/ui/chat_time_label.dart';
import '../src/ui/interface_language.dart';

import 'support/divination_service_fixture.dart';
import 'support/tarot_gestures.dart';

void main() {
  final dispatcher =
      TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
  setUp(() {
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  });
  tearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  test(
    'a stored reading preserves the published chart and its server hash',
    () async {
      final service = DivinationServiceFixture()..failReport = false;
      final recovery = DivinationRecoveryFixture();
      final online = service.connect(recovery);
      addTearDown(online.dispose);
      await online.start(divinationFixtureDetails, automatic: true);

      final wire =
          jsonDecode(jsonEncode(online.reading!.toJson()))
              as Map<String, Object?>;
      final cast = wire['castResult'] as Map<String, Object?>;
      final results = wire['results'] as Map<String, Object?>;
      final meihua = results['meihua'] as Map<String, Object?>;
      (cast['calendar'] as Map<String, Object?>)['day'] = '甲子';
      (cast['primary'] as Map<String, Object?>)['theme'] = '服务端发布的卦意。';
      results['liuyao'] = cast;
      meihua['interpretation'] = '服务端发布的体用解读。';
      meihua['inputs'] = [1, 2, 3];
      final serverHash = 'f' * 64;
      wire['chartHash'] = serverHash;

      final snapshot = OnlineReading.fromJson(wire);
      final chart = snapshot.snapshot.chart!;
      expect(chart.liuyao.calendar.day, '甲子');
      expect(chart.liuyao.base.primary.theme, '服务端发布的卦意。');
      expect(chart.meihua.inputs, [1, 2, 3]);
      expect(chart.meihua.interpretation, '服务端发布的体用解读。');
      expect(chart.chartHash, serverHash);

      final restored = decodeGuideHistory(
        encodeGuideHistory(
          GuideHistoryEntry(
            id: 'published-chart',
            updatedAt: DateTime.utc(2026),
            reading: snapshot,
          ),
        ),
      );
      expect(restored?.reading.toJson(), wire);
      expect(
        () => OnlineReading.fromJson({...wire, 'chartHash': 'invalid'}),
        throwsFormatException,
      );
      expect(
        () => OnlineReading.fromJson({
          ...wire,
          'castResult': {...cast, 'lines': []},
        }),
        throwsFormatException,
      );
    },
  );

  testWidgets(
    'permission recovery retries the same question without duplication',
    (tester) async {
      final service = DivinationServiceFixture()
        ..denyUnderstandingPermission = true;
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      var opened = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: DivinationPage(
            onlineGuide: online,
            openAiPermissions: () {
              opened++;
              service.denyUnderstandingPermission = false;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        divinationFixtureQuestion,
      );
      await _send(tester);
      expect(online.needsAiPermission, isTrue);
      expect(
        online.activeTranscript.single.question,
        divinationFixtureQuestion,
      );
      expect(online.activeTranscript.single.reply, isNull);
      final conversation = online.activeConversationId;
      await _tap(tester, '前往 AI 授权');
      expect(opened, 1);
      expect(service.understood, [divinationFixtureQuestion]);

      await _tap(tester, '重试');
      expect(online.needsAiPermission, isFalse);
      expect(online.activeConversationId, conversation);
      expect(
        online.activeTranscript.single.question,
        divinationFixtureQuestion,
      );
      expect(
        online.activeTranscript.single.reply,
        divinationFixtureClarification,
      );
      expect(service.understood, [
        divinationFixtureQuestion,
        divinationFixtureQuestion,
      ]);
      expect(find.text('前往 AI 授权'), findsNothing);
    },
  );

  testWidgets('composer sends only the caption and restores attachment names', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
    final service = DivinationServiceFixture();
    GuideRecoveryStore store() => createReadingRecovery(
      Uri.https('fixture.invalid'),
      ownerScope: 'member:attachment-owner',
    );
    final online = service.connect(store());
    addTearDown(online.dispose);
    final picked = <ComposerAttachmentKind>[];
    final image = ComposerAttachment(
      file: XFile.fromData(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+j/rkAAAAASUVORK5CYII=',
        ),
        mimeType: 'image/png',
        path: 'local-image.png',
        name: 'local-image.png',
      ),
      kind: ComposerAttachmentKind.image,
    );
    final file = ComposerAttachment(
      file: XFile.fromData(
        Uint8List.fromList(utf8.encode('contents must stay local')),
        mimeType: 'text/plain',
        path: 'local-document.txt',
        name: 'local-document.txt',
      ),
      kind: ComposerAttachmentKind.file,
      size: 24,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: GuideForm(
          online: online,
          attachmentPicker: (kind) async {
            picked.add(kind);
            return kind == ComposerAttachmentKind.image
                ? [image, file]
                : [file];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _openAttachmentMenu(tester, '添加图片');
    expect(picked, [ComposerAttachmentKind.image]);
    expect(find.text('附件留在本机，AI 仅读取文字。'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('预览图片 local-image.png'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await _tap(tester, '关闭');
    await tester.tap(find.byTooltip('移除附件 local-document.txt'));
    await tester.pumpAndSettle();
    expect(find.text('local-document.txt'), findsNothing);
    await _send(tester);
    expect(service.calls, isEmpty);
    expect(find.text('local-image.png'), findsOneWidget);
    expect(find.byTooltip('发送消息'), findsNothing);

    await tester.enterText(
      find.byType(TextFormField),
      divinationFixtureQuestion,
    );
    await _openAttachmentMenu(tester, '快捷提问');
    await _tap(tester, '算一件事');
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller?.text,
      divinationFixtureQuestion,
    );
    await _openAttachmentMenu(tester, '添加文件');
    await _send(tester);
    expect(picked, [ComposerAttachmentKind.image, ComposerAttachmentKind.file]);
    expect(service.calls, ['POST /reading/understand']);
    expect(service.understood, [divinationFixtureQuestion]);
    expect(service.transmitted, [
      {'question': divinationFixtureQuestion, 'requireModel': true},
    ]);
    expect(find.text('local-image.png'), findsOneWidget);
    expect(find.text('local-document.txt'), findsOneWidget);
    expect(find.text(divinationFixtureClarification), findsOneWidget);
    await tester.tap(find.byTooltip('新对话'));
    await tester.pumpAndSettle();
    expect(find.text('local-image.png'), findsNothing);
    expect(find.text('local-document.txt'), findsNothing);

    final stored = (await const FlutterSecureStorage().readAll()).values.join();
    expect(stored, contains('local-image.png'));
    expect(stored, contains('local-document.txt'));
    expect(stored, isNot(contains('contents must stay local')));
    expect(stored, isNot(contains('iVBORw0KGgo')));
    final restored = service.connect(store());
    addTearDown(restored.dispose);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(MaterialApp(home: GuideForm(online: restored)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('会话历史'));
    await tester.pumpAndSettle();
    final search = find.widgetWithText(TextField, '搜索对话');
    await tester.enterText(search, 'local-document');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'local-image.png'));
    await tester.pumpAndSettle();
    await _tap(tester, '继续对话');
    expect(find.text('local-image.png'), findsOneWidget);
    expect(find.text('local-document.txt'), findsOneWidget);
    expect(find.byType(ComposerAttachmentTile), findsNothing);
    expect(service.calls, ['POST /reading/understand']);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'mobile files open through the platform once, then allow a retry',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 560);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      const channel = MethodChannel('jovian/attachment_preview');
      final messenger = tester.binding.defaultBinaryMessenger;
      final requests = <MethodCall>[];
      final firstAttempt = Completer<bool>();
      final lastAttempt = Completer<bool>();
      messenger.setMockMethodCallHandler(channel, (call) async {
        requests.add(call);
        if (requests.length == 1) return firstAttempt.future;
        if (requests.length == 3) return lastAttempt.future;
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final selectedPath = Uri.parse(
        'file:///C:/system-picker/example.pdf',
      ).toFilePath();
      final attachment = ComposerAttachment(
        file: XFile.fromData(
          Uint8List(16),
          path: selectedPath,
          name: 'example.pdf',
          mimeType: 'application/pdf',
        ),
        kind: ComposerAttachmentKind.file,
        size: 16,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ComposerAttachmentTile(attachment: attachment)),
        ),
      );
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();
      expect(find.text('保存到本机'), findsNothing);

      final open = find.widgetWithText(TextButton, '用系统应用打开');
      final opening = find.widgetWithText(TextButton, '正在打开…');
      final error = find.text('此设备暂时无法打开这个文件，请重试。');
      await tester.tap(open);
      await tester.tap(open);
      await tester.pump();
      expect(requests, hasLength(1));
      expect(requests.single.method, 'open');
      expect(requests.single.arguments, {
        'path': selectedPath,
        'name': 'example.pdf',
        'mimeType': 'application/pdf',
      });
      expect(tester.widget<TextButton>(opening).onPressed, isNull);

      firstAttempt.complete(false);
      await tester.pumpAndSettle();
      expect(error, findsOneWidget);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(error, findsNothing);

      await tester.tap(open);
      await tester.pump();
      expect(requests, hasLength(3));
      await tester.tap(find.widgetWithText(TextButton, '关闭'));
      await tester.pumpAndSettle();
      lastAttempt.complete(false);
      await tester.pumpAndSettle();
      expect(find.byType(ComposerAttachmentTile), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('desktop file details do not use the mobile preview channel', (
    tester,
  ) async {
    final attachment = ComposerAttachment(
      file: XFile.fromData(Uint8List(16), name: 'desktop.bin'),
      kind: ComposerAttachmentKind.file,
      size: 16,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ComposerAttachmentTile(attachment: attachment)),
      ),
    );
    await tester.tap(find.byType(InkWell));
    await tester.pumpAndSettle();
    expect(find.text('此附件仅保留在本机。'), findsOneWidget);
    expect(find.text('用系统应用打开'), findsNothing);
    expect(find.text('保存到本机'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: const TargetPlatformVariant({TargetPlatform.windows}));

  testWidgets(
    'follow-ups restore local names without adding them to requests',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
      final service = DivinationServiceFixture()..failReport = false;
      GuideRecoveryStore store() => createReadingRecovery(
        Uri.https('fixture.invalid'),
        ownerScope: 'member:follow-up-owner',
      );
      final initial = service.connect(store());
      await initial.start(divinationFixtureDetails, automatic: true);
      initial.dispose();
      service.calls.clear();
      service.transmitted.clear();
      final online = service.connect(store());
      addTearDown(online.dispose);
      await online.restore();
      await online.addAttachments(['follow-up-only.txt']);
      await online.followUp(
        divinationFixtureFollowUp,
        attachmentNames: ['follow-up-context.txt'],
      );
      expect(service.calls, ['GET /reading', 'POST /reading/follow-up']);
      expect(service.transmitted, [
        {},
        {'step': 0, 'question': divinationFixtureFollowUp},
      ]);

      final cached = (await const FlutterSecureStorage().readAll()).values
          .join();
      expect(cached, isNot(contains('local-only-path')));

      final restored = service.connect(store());
      addTearDown(restored.dispose);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(MaterialApp(home: GuideForm(online: restored)));
      await tester.pumpAndSettle();
      expect(find.byType(ReadingReportDialog), findsOneWidget);
      await _closeReport(tester);
      await tester.tap(find.byTooltip('会话历史'));
      await tester.pumpAndSettle();
      final search = find.widgetWithText(TextField, '搜索对话');
      await tester.enterText(search, 'follow-up-context.txt');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, divinationFixtureDetails));
      await tester.pumpAndSettle();
      await _tap(tester, '历史追问');
      expect(find.text('follow-up-only.txt'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ReadingReportDialog),
          matching: find.text('follow-up-context.txt'),
        ),
        findsOneWidget,
      );
      expect(find.byType(ComposerAttachmentTile), findsNothing);
      expect(find.text('先确认后续时间。'), findsOneWidget);
      await _closeReport(tester);
      expect(
        tester.widget<TextField>(search).controller!.text,
        'follow-up-context.txt',
      );
      expect(
        find.widgetWithText(ListTile, divinationFixtureDetails).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  test('only clears the deleted member’s native reading storage', () async {
    const prefix = 'jovian.divination.flutter.v1.https://fixture.invalid.';
    final token = 't' * 43;
    final secondToken = 's' * 43;
    final member = <String, String>{
      '${prefix}member:alice.active': jsonEncode(GuideRecovery(token).toJson()),
      '${prefix}member:alice.session.thread-one': jsonEncode(
        GuideRecovery(secondToken).toJson(),
      ),
      '${prefix}member:alice.history.thread-one': 'history',
      '${prefix}member:alice.index': '["thread-one"]',
    };
    final other = <String, String>{
      '${prefix}member:alice-other.active': jsonEncode(
        GuideRecovery('u' * 43).toJson(),
      ),
      '${prefix}guest:alice.history.thread-one': 'guest history',
      'jovian.ui.theme.v1': 'dark',
    };
    FlutterSecureStorage.setMockInitialValues({...member, ...other});
    addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
    expect(
      await memberReadingTokens('alice'),
      unorderedEquals([token, secondToken]),
    );
    final recovery = createReadingRecovery(
      Uri.https('fixture.invalid'),
      ownerScope: 'member:alice',
    );
    await Future.wait([
      recovery.write(GuideRecovery(secondToken)),
      clearMemberReadingData('alice'),
    ]);
    expect(await const FlutterSecureStorage().readAll(), other);
    expect(await memberReadingTokens('alice'), isEmpty);
  });

  testWidgets(
    'online conversation uses the existing reading contract at 320 pixels',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final service = DivinationServiceFixture();
      final recovery = DivinationRecoveryFixture();
      final online = service.connect(recovery);
      addTearDown(online.dispose);
      var dockTaps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            extendBody: true,
            body: DivinationPage(onlineGuide: online),
            bottomNavigationBar: SizedBox(
              height: 60,
              child: TextButton(
                onPressed: () => dockTaps++,
                child: const Text('测试导航'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('guide-landing-scroll')),
        findsOneWidget,
      );
      expect(find.byType(TabBar), findsNothing);
      expect(find.byTooltip('发送消息'), findsNothing);
      await tester.enterText(
        find.byType(TextFormField),
        divinationFixtureQuestion,
      );
      await _send(tester);
      expect(find.text(divinationFixtureQuestion), findsOneWidget);
      expect(find.text(divinationFixtureClarification), findsOneWidget);
      expect(service.calls, ['POST /reading/understand']);

      await tester.enterText(
        find.byType(TextFormField),
        divinationFixtureDetails,
      );
      await _send(tester);
      expect(service.automatic, [false]);
      await prepareTarot(tester);
      for (final position in [40, 38, 39]) {
        await wheelPoint(tester, position - 1);
        final card = find.byKey(ValueKey('tarot-slot-${position - 1}'));
        expect(
          tester.widget<Semantics>(card).properties.label,
          startsWith('选取第 '),
        );
        tester.widget<Semantics>(card).properties.onTap!();
        await confirmTarot(tester);
      }
      final toss = find.byKey(const ValueKey('coin-ritual-toss-button'));
      expect(find.text('翻开三张塔罗牌'), findsNothing);
      expect(toss, findsOneWidget);
      for (var index = 0; index < 6; index++) {
        await tester.ensureVisible(toss);
        await tester.tap(toss);
        await tester.pumpAndSettle();
      }
      expect(find.text('确认的关注点'), findsOneWidget);
      expect(find.text(divinationFixtureFocus), findsOneWidget);
      expect(find.text('解读暂不可用，可以稍后重试。'), findsOneWidget);
      expect(find.text('查看三套盘面'), findsOneWidget);
      final generating = Completer<void>();
      service.reportReply = generating.future;
      final retry = find.text('重试');
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final progress = find.byKey(const ValueKey('guide-report-progress'));
      final assistant = find.byKey(const ValueKey('guide-report-assistant'));
      expect(progress, findsOneWidget);
      expect(find.text('正在生成报告'), findsNothing);
      expect(
        tester.getRect(assistant).bottom,
        lessThan(tester.getRect(progress).top),
      );
      expect(find.byType(ReadingReportDialog), findsNothing);
      final waiting = find.byKey(const ValueKey('guide-report-water'));
      expect(tester.getRect(waiting), const Rect.fromLTWH(0, 0, 320, 680));
      expect(find.byKey(const ValueKey('guide-landing-scroll')), findsNothing);
      await tester.tapAt(const Offset(160, 650));
      expect(dockTaps, 0);
      final water = tester.getCenter(waiting);
      final touch = await tester.startGesture(water - const Offset(60, 40));
      await tester.pump(const Duration(milliseconds: 540));
      await touch.moveTo(
        water + const Offset(40, 90),
        timeStamp: const Duration(milliseconds: 540),
      );
      await tester.pump(const Duration(milliseconds: 120));
      await touch.up();
      expect(progress, findsOneWidget);
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      await tester.pump();
      generating.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ReadingReportDialog), findsOneWidget);
      expect(find.text('塔罗对照报告。'), findsOneWidget);
      expect(find.text('查看解读报告', skipOffstage: false), findsNothing);
      final report = find.byKey(const ValueKey('reading-report-dialog'));
      final orb = find.byKey(const ValueKey('guide-report-archive-orb'));
      final history = find.byTooltip('会话历史', skipOffstage: false).first;
      final menu = tester.getCenter(history);
      final historyIcon = find.descendant(
        of: history,
        matching: find.byIcon(Icons.menu_rounded, skipOffstage: false),
        skipOffstage: false,
      );
      expect(menu.dx, lessThan(160));
      final closingDuration = ModalRoute.of(
        tester.element(report),
      )!.reverseTransitionDuration;
      final openTop = tester.getTopLeft(report).dy;
      await tester.tap(find.byTooltip('关闭报告'));
      await tester.pump();
      await tester.pump(closingDuration * .10);
      expect(tester.getTopLeft(report).dy, greaterThan(openTop));
      expect(orb, findsOneWidget);
      final startDiameter = tester.getSize(orb).width;
      await tester.pump(closingDuration * .16);
      expect(report, findsNothing);
      expect(tester.getSize(orb).width, lessThan(startDiameter));
      expect(find.byType(TextFormField, skipOffstage: false), findsOneWidget);
      final launch = tester.getCenter(orb);
      await tester.pump(closingDuration * .18);
      final earlyTravel = (tester.getCenter(orb) - launch).distance;
      await tester.pump(closingDuration * .18);
      final approach = tester.getCenter(orb);
      await tester.pump(closingDuration * .18);
      final lateTravel = (tester.getCenter(orb) - approach).distance;
      expect(earlyTravel, greaterThan(lateTravel * 2));
      final approachDiameter = tester.getSize(orb).width;
      await tester.pump(closingDuration * .07);
      expect((tester.getCenter(orb) - menu).distance, lessThan(12));
      expect(tester.getSize(orb).width, lessThan(approachDiameter));
      await tester.pump(closingDuration * .055);
      expect(orb, findsNothing);
      expect(tester.widget<Icon>(historyIcon).shadows, isNotEmpty);
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pumpAndSettle();
      expect(orb, findsNothing);
      expect(tester.widget<Icon>(historyIcon).shadows, isNull);
      expect(find.text('查看此前解读'), findsNothing);
      expect(find.text('查看解读报告'), findsNothing);
      expect(find.text('对话'), findsNothing);
      expect(
        service.understood.last,
        '$divinationFixtureQuestion；补充：$divinationFixtureDetails',
      );
      expect(service.calls.where((call) => call == 'POST /reading').length, 1);
      expect(
        service.calls.where((call) => call == 'POST /reading/report').length,
        2,
      );

      expect(find.text('查看此前解读'), findsNothing);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(
        find.byKey(const ValueKey('guide-landing-scroll')),
        findsOneWidget,
      );
      expect(find.text(divinationFixtureDetails), findsNothing);

      final beforeHistory = List.of(service.calls);
      await tester.tap(find.byTooltip('会话历史'));
      await tester.pumpAndSettle();
      await _tap(tester, divinationFixtureQuestion);
      expect(find.text('塔罗对照报告。'), findsOneWidget);
      await _closeReport(tester);
      expect(find.byTooltip('关闭会话历史').hitTestable(), findsOneWidget);
      expect(find.text('对话'), findsNothing);
      expect(service.calls, beforeHistory);
      expect(
        service.calls.where((call) => call == 'POST /reading/follow-up').length,
        0,
      );
      final other = DivinationServiceFixture().connect(
        DivinationRecoveryFixture(),
      );
      addTearDown(other.dispose);
      await tester.pumpWidget(_app(other));
      await tester.pumpAndSettle();
      expect(find.text('先确认后续时间。'), findsNothing);
      await tester.tap(find.byTooltip('会话历史'));
      await tester.pumpAndSettle();
      expect(find.text('暂无历史对话'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a restored report opens without asking the model again', (
    tester,
  ) async {
    final service = DivinationServiceFixture()..failReport = false;
    final recovery = DivinationRecoveryFixture();
    final initial = service.connect(recovery);
    await initial.start(divinationFixtureDetails, automatic: true);
    initial.dispose();
    service.calls.clear();
    final restored = service.connect(recovery);
    addTearDown(restored.dispose);

    await tester.pumpWidget(_app(restored));
    await tester.pumpAndSettle();
    expect(find.text('塔罗对照报告。'), findsOneWidget);
    await _closeReport(tester);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('查看解读报告'), findsNothing);
    expect(find.text('接着上一题问'), findsNothing);
    expect(find.text('另问一件事'), findsNothing);
    expect(restored.reading, isNull);
    await tester.tap(find.byTooltip('会话历史'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, divinationFixtureDetails));
    await tester.pumpAndSettle();
    expect(find.text('塔罗对照报告。'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ReadingReportDialog), findsNothing);
    expect(find.byTooltip('关闭会话历史').hitTestable(), findsOneWidget);
    expect(restored.reading, isNull);
    await tester.tap(find.byTooltip('关闭会话历史'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('查看解读报告'), findsNothing);
    expect(service.calls, ['GET /reading']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('retrying a failed reading start reuses the confirmed question', (
    tester,
  ) async {
    final service = DivinationServiceFixture()
      ..startFailures.add((status: 503, code: 'unavailable'));
    final online = service.connect(DivinationRecoveryFixture());
    addTearDown(online.dispose);
    await tester.pumpWidget(_app(online));
    await tester.pumpAndSettle();
    final composer = find.byType(TextFormField);

    await tester.enterText(composer, divinationFixtureQuestion);
    await _send(tester);
    expect(find.text(divinationFixtureClarification), findsOneWidget);
    await tester.enterText(composer, divinationFixtureDetails);
    await _send(tester);
    expect(find.text('AI 辅助确认'), findsOneWidget);
    expect(find.text(divinationFixtureFocus), findsOneWidget);
    expect(find.text('暂时无法开始算事，请稍后重试。'), findsOneWidget);
    expect(find.text('修改问题'), findsOneWidget);
    expect(service.understood, hasLength(2));
    expect(
      service.understood.last,
      '$divinationFixtureQuestion；补充：$divinationFixtureDetails',
    );
    final firstStart = service.transmitted.last;

    await _tap(tester, '重试算事');
    expect(service.calls, [
      'POST /reading/understand',
      'POST /reading/understand',
      'POST /reading',
      'POST /reading',
    ]);
    expect(service.transmitted.last, firstStart);
    expect(online.activeTranscript, hasLength(2));
    expect(online.activeTranscript.last.question, divinationFixtureDetails);
    expect(find.text('洗牌'), findsOneWidget);
  });

  testWidgets(
    'editing a failed reading keeps the draft and local attachments',
    (tester) async {
      final service = DivinationServiceFixture()
        ..startFailures.add((status: 503, code: 'unavailable'));
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: GuideForm(
            online: online,
            attachmentPicker: (_) async => [
              ComposerAttachment(
                file: XFile.fromData(
                  Uint8List(1),
                  path: 'reading-notes.txt',
                  name: 'reading-notes.txt',
                ),
                kind: ComposerAttachmentKind.file,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final composer = find.byType(TextFormField);
      const draft = '  $divinationFixtureDetails  ';
      await tester.enterText(composer, draft);
      await _openAttachmentMenu(tester, '添加文件');
      await _send(tester);
      await _tap(tester, '修改问题');

      final field = find.byType(EditableText);
      expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
      expect(tester.widget<TextFormField>(composer).controller?.text, draft);
      expect(find.byTooltip('移除附件 reading-notes.txt'), findsOneWidget);
      expect(find.text('重试算事'), findsNothing);
      expect(online.canRetry, isFalse);
      expect(service.calls, ['POST /reading/understand', 'POST /reading']);

      const edited = '我想问下周另一场面试的准备。';
      await tester.enterText(composer, edited);
      await _send(tester);
      expect(service.understood, [divinationFixtureDetails, edited]);
      expect(service.transmitted.last['question'], edited);
      expect(
        service.transmitted.last.values,
        isNot(contains('reading-notes.txt')),
      );
      expect(online.activeTranscript.map((turn) => turn.question), [
        divinationFixtureDetails,
        edited,
      ]);
    },
  );

  testWidgets('an expired proof is renewed only after the server rejects it', (
    tester,
  ) async {
    final service = DivinationServiceFixture()
      ..startFailures.addAll([
        (status: 503, code: 'unavailable'),
        (status: 400, code: 'question_needs_model_confirmation'),
      ]);
    final online = service.connect(DivinationRecoveryFixture());
    addTearDown(online.dispose);
    await tester.pumpWidget(_app(online));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      divinationFixtureDetails,
    );
    await _send(tester);

    await _tap(tester, '重试算事');
    expect(service.understood, hasLength(1));
    expect(find.text('问题确认已过期，请重试确认。'), findsOneWidget);
    await _tap(tester, '重试算事');
    expect(service.calls, [
      'POST /reading/understand',
      'POST /reading',
      'POST /reading',
      'POST /reading/understand',
      'POST /reading',
    ]);
    expect(online.activeTranscript, hasLength(1));
    expect(find.text('洗牌'), findsOneWidget);
  });

  testWidgets('stopping question analysis restores the original draft', (
    tester,
  ) async {
    final understand = Completer<void>();
    final service = DivinationServiceFixture()
      ..understanding = understand.future;
    final recovery = DivinationRecoveryFixture();
    final online = service.connect(recovery);
    addTearDown(online.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: GuideForm(
          online: online,
          attachmentPicker: (_) async => [
            ComposerAttachment(
              file: XFile.fromData(
                Uint8List(1),
                path: 'local-draft.txt',
                name: 'local-draft.txt',
              ),
              kind: ComposerAttachmentKind.file,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final composer = find.byType(TextFormField);
    const draft = '  $divinationFixtureDetails  ';
    await tester.enterText(composer, draft);
    await _openAttachmentMenu(tester, '添加文件');
    await tester.tap(find.byTooltip('发送消息'));
    await tester.pump();

    expect(find.text('正在准备塔罗…'), findsNothing);
    expect(find.text(divinationFixtureDetails), findsOneWidget);
    expect(find.text('对话'), findsNothing);
    expect(service.calls, ['POST /reading/understand']);
    await tester.tap(find.byTooltip('停止'));
    await tester.pumpAndSettle();
    expect(find.text('已停止，问题已恢复到输入框。'), findsOneWidget);
    expect(tester.widget<TextFormField>(composer).controller?.text, draft);
    expect(find.byTooltip('移除附件 local-draft.txt'), findsOneWidget);
    expect(find.byTooltip('停止'), findsNothing);

    // An earlier response arrives after the user stopped waiting.
    understand.complete();
    await tester.pumpAndSettle();
    expect(service.calls, ['POST /reading/understand']);
    expect(online.reading, isNull);
    expect(online.canRetry, isFalse);
    final stoppedTurn = online.activeTranscript.single;
    expect(stoppedTurn.question, divinationFixtureDetails);
    expect(stoppedTurn.reply, isNull);
    expect((await recovery.readTranscriptTurns()).single.id, stoppedTurn.id);

    await _send(tester);
    expect(online.activeTranscript.single.id, stoppedTurn.id);
    expect(service.calls, [
      'POST /reading/understand',
      'POST /reading/understand',
      'POST /reading',
    ]);
    expect(service.understood, [
      divinationFixtureDetails,
      divinationFixtureDetails,
    ]);
    await tester.tap(find.byTooltip('暂停仪式'));
    await tester.pumpAndSettle();
    expect(find.text('local-draft.txt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'closing an owner before the transcript write completes cancels model work',
    () async {
      final service = DivinationServiceFixture();
      final releaseWrite = Completer<void>();
      final writing = Completer<void>();
      final recovery = _PausedTranscriptWrite(writing, releaseWrite.future);
      final online = service.connect(recovery);
      final request = online.start(divinationFixtureQuestion, automatic: false);
      await writing.future;
      online.dispose();
      releaseWrite.complete();
      await request;

      expect(service.calls, isEmpty);
      expect(await recovery.readTranscriptPosition(), isNull);
    },
  );

  testWidgets(
    'history places a continued reading under Today and searches each turn field',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 760);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime.now();
      DateTime daysAgo(int days) =>
          DateTime(now.year, now.month, now.day - days, 12);
      final setup = (DivinationServiceFixture()..failReport = false).connect(
        DivinationRecoveryFixture(),
      );
      addTearDown(setup.dispose);
      await setup.start(divinationFixtureDetails, automatic: true);
      final original = setup.reading!;
      final recovery = DivinationRecoveryFixture();
      await recovery.writeHistory(
        GuideHistoryEntry(
          id: 'old-reading',
          updatedAt: daysAgo(0),
          reading: OnlineReading(
            original.snapshot,
            report: original.report,
            followUps: [
              (
                question: '刚补问的内容',
                answer: '新的追问答复',
                explanation: null,
                nextSteps: [],
                evidenceIds: [],
              ),
            ],
          ),
        ),
      );
      for (final (id, question, age) in const [
        ('active-chat', '最早的会话原文', 65),
        ('yesterday', '昨天的提问原文', 1),
        ('last-week', '六天前的提问原文', 6),
        ('last-month', '七天前的提问原文', 7),
        ('older', '更早的提问原文', 33),
      ]) {
        await recovery.writeTranscriptTurn((
          id: '$id-turn',
          conversationId: id,
          sentAt: daysAgo(age),
          question: question,
          reply: id == 'active-chat' ? '前面的助手回复' : null,
          clarificationQuestion: id == 'active-chat' ? '请补充具体事件' : null,
          previousQuestion: null,
          attachmentNames: const [],
          readingId: null,
        ));
      }

      await recovery.writeTranscriptTurn((
        id: 'active-chat-reading',
        conversationId: 'active-chat',
        sentAt: daysAgo(64),
        question: '随后确认的问题',
        reply: null,
        clarificationQuestion: null,
        previousQuestion: null,
        attachmentNames: const [],
        readingId: 'old-reading',
      ));

      final service = DivinationServiceFixture();
      final online = service.connect(recovery);
      addTearDown(online.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [interfaceStringsDelegate],
          home: DivinationPage(onlineGuide: online),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Chat history'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Close chat history'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Last 7 days'), findsOneWidget);
      expect(find.text('Last 30 days'), findsOneWidget);
      final root = tester.element(find.byType(Drawer));
      expect(
        find.text(MaterialLocalizations.of(root).formatMonthYear(daysAgo(33))),
        findsOneWidget,
      );
      final rows = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(ListTile),
      );
      expect(
        tester
            .widgetList<ListTile>(rows)
            .map((row) => (row.title! as Text).data),
        ['最早的会话原文', '昨天的提问原文', '六天前的提问原文', '七天前的提问原文', '更早的提问原文'],
      );

      final search = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(TextField),
      );
      for (final query in ['具体事件', original.snapshot.focus, '追问答复']) {
        await tester.enterText(search, query);
        await tester.pumpAndSettle();
        expect(rows, findsOneWidget);
        expect(find.widgetWithText(ListTile, '最早的会话原文'), findsOneWidget);
      }
      await tester.enterText(search, '找不到的字');
      await tester.pumpAndSettle();
      expect(find.text('No matching chats'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(rows, findsNWidgets(5));

      final current = online.activeConversationId;
      await tester.tap(find.widgetWithText(ListTile, '最早的会话原文'));
      await tester.pumpAndSettle();
      expect(find.byType(ReadingReportDialog), findsOneWidget);
      await tester.tap(find.byTooltip('Close report'));
      await tester.pumpAndSettle();
      expect(
        find.byTooltip('Close chat history').hitTestable(),
        findsOneWidget,
      );
      expect(online.activeConversationId, current);
      expect(service.calls, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a clarification-only conversation survives restart and continues',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
      final base = Uri.https('fixture.invalid');
      GuideRecoveryStore store() =>
          createReadingRecovery(base, ownerScope: 'member:clarification-owner');
      final service = DivinationServiceFixture();
      final initial = service.connect(store());
      await tester.pumpWidget(_app(initial));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        divinationFixtureQuestion,
      );
      await _send(tester);
      expect(find.text(divinationFixtureClarification), findsOneWidget);
      final conversation = initial.activeConversationId;
      expect(conversation, isNotNull);
      expect(initial.history, isEmpty);
      final sentAt = initial.activeTranscript.single.sentAt;
      expect(
        tester.widget<ChatTimeLabel>(find.byType(ChatTimeLabel)).sentAt,
        sentAt,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      initial.dispose();

      service.calls.clear();
      final restored = service.connect(store());
      addTearDown(restored.dispose);
      await tester.pumpWidget(_app(restored));
      await tester.pumpAndSettle();
      expect(restored.activeConversationId, conversation);
      expect(
        tester.widget<ChatTimeLabel>(find.byType(ChatTimeLabel)).sentAt,
        sentAt,
      );
      expect(find.text(divinationFixtureQuestion), findsOneWidget);
      expect(find.text(divinationFixtureClarification), findsOneWidget);
      expect(service.calls, isEmpty);
      await tester.tap(find.byTooltip('新对话'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('会话历史'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, '搜索对话'), '具体事情');
      await tester.pumpAndSettle();
      await _tap(tester, divinationFixtureQuestion);
      expect(find.byType(AlertDialog), findsOneWidget);
      await _tap(tester, '关闭');
      expect(find.byTooltip('关闭会话历史').hitTestable(), findsOneWidget);
      await _tap(tester, divinationFixtureQuestion);
      await _tap(tester, '继续对话');
      expect(restored.activeConversationId, conversation);
      expect(find.text(divinationFixtureClarification), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField),
        divinationFixtureDetails,
      );
      await _send(tester);
      expect(
        service.understood.last,
        '$divinationFixtureQuestion；补充：$divinationFixtureDetails',
      );
      expect(restored.transcripts.single.id, conversation);
      expect(restored.transcripts.single.turns.map((turn) => turn.question), [
        divinationFixtureQuestion,
        divinationFixtureDetails,
      ]);
      await tester.tap(find.byTooltip('暂停仪式'));
      await tester.pumpAndSettle();
      expect(find.text(divinationFixtureClarification), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a restored report opens without displaying the old transcript', (
    tester,
  ) async {
    final service = DivinationServiceFixture()..failReport = false;
    final recovery = DivinationRecoveryFixture();
    final initial = service.connect(recovery);
    const earlier = '原来这个面试还有下一轮吗？';
    const later = '大概要等多久才有消息？';
    await initial.start(earlier, automatic: true);
    final earlierRecovery = (await recovery.read())!;
    await initial.nextQuestion();
    await initial.start(later, automatic: false);
    final started = DateTime(2026, 11, 27, 11, 20);
    for (final (index, turn) in initial.activeTranscript.indexed) {
      await recovery.writeTranscriptTurn((
        id: turn.id,
        conversationId: turn.conversationId,
        sentAt: started.add(Duration(minutes: index * 2)),
        question: turn.question,
        attachmentNames: turn.attachmentNames,
        reply: turn.reply,
        clarificationQuestion: turn.clarificationQuestion,
        previousQuestion: turn.previousQuestion,
        readingId: turn.readingId,
      ));
    }
    await recovery.write(earlierRecovery);
    initial.dispose();
    service.expired = true;
    final restored = service.connect(recovery);
    addTearDown(restored.dispose);
    await tester.pumpWidget(_app(restored));
    await tester.pumpAndSettle();

    expect(restored.reading?.snapshot.question, earlier);
    expect(find.text(earlier), findsOneWidget);
    expect(find.text(later), findsNothing);
    expect(find.text('对话'), findsNothing);
    expect(find.byType(ReadingReportDialog), findsOneWidget);
    await _closeReport(tester);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('查看解读报告'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('continuing the previous question starts a contextual reading', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 570));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = DivinationServiceFixture()..failReport = false;
    final recovery = DivinationRecoveryFixture();
    final initial = service.connect(recovery);
    await initial.start(divinationFixtureDetails, automatic: true);
    final firstReading = initial.activeHistoryId;
    final firstConversation = initial.activeConversationId;
    expect(firstConversation, isNotNull);
    await initial.nextQuestion(carryContext: true);
    initial.dispose();
    final online = service.connect(recovery);
    addTearDown(online.dispose);
    await tester.pumpWidget(_app(online));
    await tester.pumpAndSettle();
    service.calls.clear();
    service.transmitted.clear();
    expect(find.text('围绕这次结果继续问'), findsNothing);
    expect(find.byType(ReadingReportDialog), findsNothing);
    expect(find.text('接着上一题问'), findsOneWidget);
    expect(find.text(divinationFixtureDetails), findsOneWidget);

    const nextQuestion = '后续大概几天会有消息？';
    await tester.enterText(find.byType(TextFormField), nextQuestion);
    await _send(tester);
    expect(service.calls, ['POST /reading/understand', 'POST /reading']);
    for (final request in service.transmitted) {
      expect(request['question'], nextQuestion);
      expect(request['previousQuestion'], divinationFixtureDetails);
    }
    expect(online.activeHistoryId, isNot(firstReading));
    expect(online.history.map((entry) => entry.id), contains(firstReading));
    expect(online.activeConversationId, firstConversation);
    expect(online.transcripts.single.turns.map((turn) => turn.question), [
      divinationFixtureDetails,
      nextQuestion,
    ]);
    await tester.tap(find.byTooltip('暂停仪式'));
    await tester.pumpAndSettle();
    expect(find.text('查看此前解读'), findsNothing);
    await tester.tap(find.byTooltip('会话历史'));
    await tester.pumpAndSettle();
    await _tap(tester, divinationFixtureDetails);
    expect(find.text('塔罗对照报告。'), findsOneWidget);
    await _closeReport(tester);

    await tester.tap(find.byTooltip('关闭会话历史'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('新对话'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('会话历史'));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(2));
    await _tap(tester, nextQuestion);
    await _tap(tester, '继续对话');
    expect(online.activeConversationId, firstConversation);
    expect(find.text(nextQuestion), findsOneWidget);
    expect(find.text('查看此前解读'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'an unrelated question stays in the conversation but starts without prior context',
    (tester) async {
      final service = DivinationServiceFixture()..failReport = false;
      final recovery = DivinationRecoveryFixture();
      final online = service.connect(recovery);
      addTearDown(online.dispose);
      await online.start(divinationFixtureDetails, automatic: true);
      await tester.pumpWidget(_app(online));
      await tester.pumpAndSettle();
      service.calls.clear();
      service.transmitted.clear();

      final originalConversation = online.activeConversationId;
      expect(find.byType(ReadingReportDialog), findsOneWidget);
      await _closeReport(tester);
      expect(online.activeConversationId, originalConversation);
      expect(online.previousQuestion, isNull);
      expect(find.text('查看此前解读'), findsNothing);

      final restored = service.connect(recovery);
      addTearDown(restored.dispose);
      await tester.pumpWidget(_app(restored));
      await tester.pumpAndSettle();
      expect(service.calls, isEmpty);
      expect(restored.activeConversationId, originalConversation);
      expect(restored.previousQuestion, isNull);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('查看此前解读'), findsNothing);

      const unrelatedQuestion = '下个月适合搬家吗？';
      await tester.enterText(find.byType(TextFormField), unrelatedQuestion);
      await _send(tester);
      expect(service.calls, ['POST /reading/understand', 'POST /reading']);
      for (final request in service.transmitted) {
        expect(request['question'], unrelatedQuestion);
        expect(request.containsKey('previousQuestion'), isFalse);
      }
      expect(restored.transcripts.single.id, originalConversation);
      expect(restored.transcripts.single.turns.map((turn) => turn.question), [
        divinationFixtureDetails,
        unrelatedQuestion,
      ]);
      await tester.tap(find.byTooltip('暂停仪式'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('新对话'));
      await tester.pumpAndSettle();
      expect(restored.activeConversationId, isNull);
      expect(find.text(unrelatedQuestion), findsNothing);
      const independentQuestion = '项目啥时候可以启动？';
      await tester.enterText(find.byType(TextFormField), independentQuestion);
      await _send(tester);
      expect(restored.transcripts, hasLength(2));
      expect(restored.activeConversationId, isNot(originalConversation));
      expect(restored.activeTranscript.single.question, independentQuestion);
      await tester.tap(find.byTooltip('暂停仪式'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the report keeps the original text and expands chart terms or face imagery',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const phrase = '可以先核实安排';
      const tarotBasis = '现状 · 星币侍从逆位。';
      const liuyaoBasis = '本卦地火明夷。';
      const meihuaBasis = '变卦 · 地泽临。';
      const tarotExtra = '对方若追问项目细节，就可以为下一次沟通做准备，也可留意后续通知。';
      const tarotReading = '${tarotBasis}${phrase}。$tarotExtra';
      const liuyaoReading =
          '${liuyaoBasis}世爻提示先观察双方在流程中的互动，先确认反馈人，'
          '沟通可以沿已有的顺序继续，但反馈时间仍未明确。';
      const meihuaReading = '${meihuaBasis}本卦说明眼下的条件和原来有所不同，但职位要求仍需核对。';
      const tarotOverview = '综述 · 稳妥推进。';
      const liuyaoOverview = '综述 · 主动确认。';
      const meihuaOverview = '综述 · 留出余地。';
      const tarotAdvice = '行动建议 · 先核对安排。';
      const liuyaoAdvice = '行动建议 · 确认反馈时间。';
      const meihuaAdvice = '行动建议：及时查看消息。';
      const tarotDetail = '这轮沟通需要再核实岗位安排，尤其要确认下一轮面试由谁负责。';
      const liuyaoDetail = '了解对方的安排。';
      const meihuaDetail = '及时查看新消息。';
      final report = {
        'tarot': [
          {
            'text': '${tarotBasis}可以先**核实安排**。$tarotExtra',
            'detail': '这轮沟通需要再**核实岗位安排**，尤其要**确认下一轮面试**由谁负责。',
          },
          {'text': '第二张牌显示还有变动。', 'detail': '把可参加的时间列出来。'},
          {'text': '第三张牌说明可以准备。', 'detail': '整理之前的沟通内容。'},
          {'text': '${tarotOverview}行动建议 · 先**核对安排**。'},
        ],
        'meihua': [
          {'text': meihuaReading, 'detail': meihuaDetail},
          {'text': '变卦提示干扰。', 'detail': '留出时间处理变动。'},
          {'text': '$meihuaOverview\n$meihuaAdvice'},
        ],
        'liuyao': [
          {'text': liuyaoReading, 'detail': liuyaoDetail},
          {'text': '应爻说明仍需沟通。', 'detail': '确认可参加的时间。'},
          {'text': '$liuyaoOverview $liuyaoAdvice'},
        ],
      };
      final service = DivinationServiceFixture()
        ..failReport = false
        ..reportPayload = report;
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await online.start(divinationFixtureDetails, automatic: true);
      await tester.pumpWidget(_app(online));
      await tester.pumpAndSettle();
      final viewer = find.byKey(const ValueKey('reading-report-pager'));
      expect(find.byType(ReadingReportDialog), findsOneWidget);

      final cases = [
        (
          ReadingReportMethod.tarot,
          tarotBasis,
          tarotReading,
          tarotOverview,
          tarotAdvice,
          tarotDetail,
        ),
        (
          ReadingReportMethod.liuyao,
          liuyaoBasis,
          liuyaoReading,
          liuyaoOverview,
          liuyaoAdvice,
          liuyaoDetail,
        ),
        (
          ReadingReportMethod.meihua,
          meihuaBasis,
          meihuaReading,
          meihuaOverview,
          meihuaAdvice,
          meihuaDetail,
        ),
      ];
      for (final (index, (method, basis, reading, overview, advice, detail))
          in cases.indexed) {
        if (index == 1) {
          await tester.drag(viewer, const Offset(-265, 0));
          await tester.pumpAndSettle();
        }
        if (index == 2) {
          Focus.of(tester.element(find.text('梅花易数'))).requestFocus();
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
        }
        final entry = find.byKey(ValueKey(('report-reading-entry', method, 0)));
        if (method == ReadingReportMethod.tarot) {
          expect(find.text('轻触牌面翻开牌'), findsOneWidget);
          expect(
            find.byKey(const ValueKey(('report-tarot-reflection', 0))),
            findsNothing,
          );
          expect(find.text(reading), findsNothing);
          expect(
            tester
                .widgetList<TarotTurningCard>(find.byType(TarotTurningCard))
                .map((card) => card.revealed),
            [false, false, false],
          );
          await tester.ensureVisible(entry);
          await tester.tap(entry);
          await tester.pumpAndSettle();
        } else {
          expect(find.text('轻触牌面翻开牌'), findsNothing);
          expect(find.text(reading), findsOneWidget);
          if (method == ReadingReportMethod.meihua) {
            expect(
              find.byKey(const ValueKey('meihua-report-clock')),
              findsOneWidget,
            );
            expect(
              find.byKey(ValueKey(('report-reading-entry', method, 2))),
              findsNothing,
            );
          } else {
            expect(find.byType(JingfangResult), findsOneWidget);
          }
          expect(
            find.descendant(of: entry, matching: find.byType(InkWell)),
            findsNothing,
          );
        }
        expect(find.text(detail), findsNothing);
        final paragraph = find.text(reading);
        final span = tester.widget<Text>(paragraph).textSpan! as TextSpan;
        final first = span.children!.first as TextSpan;
        expect(first.toPlainText(), basis);
        final context = tester.element(paragraph);
        expect(
          first.style!.color!.computeLuminance(),
          greaterThan(
            Theme.of(context).colorScheme.onSurfaceVariant.computeLuminance(),
          ),
        );
        expect(
          first.style!.fontSize,
          DefaultTextStyle.of(context).style.fontSize! - 2,
        );
        expect(DefaultTextStyle.of(context).style.height, 1.62);
        expect(
          DefaultTextStyle.of(context).style.fontFamily,
          Theme.of(context).textTheme.bodyMedium!.fontFamily,
        );
        for (final run in span.children!.skip(1)) {
          expect(run.style?.color, isNull);
          expect(run.style?.backgroundColor, isNull);
        }
        expect(first.style?.fontWeight, isNull);
        expect(
          DefaultTextStyle.of(context).style.fontSize,
          Theme.of(context).textTheme.bodyMedium!.fontSize! + 1,
        );
        expect(
          tester.getTopLeft(paragraph).dx,
          greaterThan(
            tester
                .getTopRight(
                  method == ReadingReportMethod.meihua
                      ? find.byKey(const ValueKey(('meihua-report-facts', 0)))
                      : entry,
                )
                .dx,
          ),
        );
        if (method == ReadingReportMethod.meihua) {
          final facts = find.byKey(const ValueKey(('meihua-report-facts', 0)));
          expect(
            find.descendant(of: facts, matching: find.text('变卦')),
            findsOneWidget,
          );
          expect(
            find.descendant(of: facts, matching: find.text('体卦')),
            findsNothing,
          );
          await tester.ensureVisible(find.text(advice, skipOffstage: false));
          await tester.pumpAndSettle();
        }
        expect(
          tester.getTopLeft(find.text(advice)).dy,
          greaterThan(tester.getBottomLeft(find.text(overview)).dy),
        );
        expect(
          span.children!
              .cast<TextSpan>()
              .where((part) => part.style?.fontWeight == FontWeight.w700)
              .map((part) => part.text),
          switch (index) {
            0 => ['核实安排', '留意后续通知'],
            1 => [liuyaoReading.substring(liuyaoBasis.length)],
            _ => ['职位要求仍需核对'],
          },
        );
        for (final text in [overview, advice]) {
          final block = tester.widget<Text>(find.text(text));
          final heading = block.textSpan! as TextSpan;
          expect(
            block.style?.fontSize,
            DefaultTextStyle.of(context).style.fontSize! + 2,
          );
          final label = heading.children!.first as TextSpan;
          final body = heading.children!.last as TextSpan;
          expect(label.style?.fontWeight, FontWeight.w700);
          expect(block.style?.fontWeight, FontWeight.w400);
          expect(body.style?.decoration, isNull);
          expect(body.style?.fontWeight, isNull);
        }
        if (method == ReadingReportMethod.meihua) {
          await tester.ensureVisible(
            find.byKey(
              ValueKey(('report-reading-entry', method, 0)),
              skipOffstage: false,
            ),
          );
          await tester.pumpAndSettle();
        }
        if (index == 0) {
          expect(
            tester
                .widgetList<TarotTurningCard>(find.byType(TarotTurningCard))
                .map((card) => card.revealed),
            [true, false, false],
          );
          expect(find.text('查看详细解释'), findsOneWidget);
          expect(
            find.byKey(PageStorageKey(('report-reading-detail', method, 1))),
            findsNothing,
          );
        }
        final chartData = online.reading!.snapshot.chart!;
        {
          final fold = find.byKey(
            PageStorageKey(('report-reading-detail', method, 0)),
          );
          final label = find.descendant(
            of: fold,
            matching: find.text(
              method == ReadingReportMethod.meihua ? '展开' : '查看详细解释',
            ),
          );
          final button = find.ancestor(
            of: label,
            matching: find.byWidgetPredicate((widget) => widget is TextButton),
          );
          expect(
            tester.getTopRight(button).dx,
            closeTo(tester.getTopRight(fold).dx, .1),
          );
          expect(
            tester.getSize(button).width,
            lessThan(tester.getSize(fold).width),
          );
          expect(
            tester
                .widget<TextButton>(button)
                .style
                ?.textStyle
                ?.resolve({})
                ?.fontSize,
            lessThan(DefaultTextStyle.of(context).style.fontSize!),
          );
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.text(detail), findsNothing);
          final technical = find.descendant(
            of: fold,
            matching: find.byType(ReadingReportDetails),
          );
          final facts = tester.widget<ReadingReportDetails>(technical).facts;
          switch (method) {
            case ReadingReportMethod.tarot:
              final face = chartData.tarot.cards.first.face;
              expect(facts.first.$1, '牌面');
              expect(facts.first.$2, isNotEmpty);
              expect(
                facts.last.$1,
                face.orientation == TarotOrientation.reversed ? '逆位' : '正位',
              );
              expect(facts.last.$2, face.traditionalMeaning);
            case ReadingReportMethod.liuyao:
              expect(
                facts.first.$2,
                contains(chartData.liuyao.base.primary.name),
              );
              expect(facts.map((fact) => fact.$1), containsAll(['卦宫', '世应']));
            case ReadingReportMethod.meihua:
              expect(
                facts.map((fact) => fact.$1),
                containsAll(['动爻', '变卦', '变用']),
              );
              expect(facts.last.$2, contains(chartData.meihua.changedRelation));
          }
        }
        final nextReading = switch (method) {
          ReadingReportMethod.tarot => '第二张牌显示还有变动。',
          ReadingReportMethod.liuyao => '应爻说明仍需沟通。',
          ReadingReportMethod.meihua => '变卦提示干扰。',
        };
        if (method == ReadingReportMethod.tarot) {
          final next = find.byKey(
            ValueKey(('report-reading-entry', method, 1)),
          );
          expect(find.text(nextReading), findsNothing);
          await tester.ensureVisible(next);
          await tester.tap(next);
          await tester.pumpAndSettle();
        }
        expect(find.text(reading), findsOneWidget);
        expect(find.text(nextReading), findsOneWidget);
        expect(find.text(detail), findsNothing);
        final chartNote = switch (index) {
          1 => chartData.liuyao.base.interpretation,
          2 => chartData.meihua.interpretation,
          _ => null,
        };
        if (chartNote != null) {
          final chartDetails = find.byKey(
            PageStorageKey(('report-details', method)),
            skipOffstage: false,
          );
          await tester.ensureVisible(chartDetails);
          await tester.pumpAndSettle();
          final label = find.descendant(
            of: chartDetails,
            matching: find.text('查看详细解释'),
          );
          expect(find.text(chartNote), findsNothing);
          await tester.ensureVisible(label);
          await tester.pumpAndSettle();
          await tester.tap(label);
          await tester.pumpAndSettle();
          expect(find.text(chartNote), findsNothing);
          if (method == ReadingReportMethod.meihua) {
            expect(find.byType(MeihuaResult), findsOneWidget);
          } else {
            expect(find.byType(JingfangChart), findsOneWidget);
            expect(
              find.textContaining('月柱 ${chartData.liuyao.calendar.month}'),
              findsOneWidget,
            );
          }
        }
      }
      await _tap(tester, '塔罗');
      expect(find.text(tarotDetail), findsNothing);
      expect(
        tester
            .widgetList<TarotTurningCard>(find.byType(TarotTurningCard))
            .map((card) => card.revealed),
        [true, true, false],
      );
      expect(find.text(tarotReading), findsOneWidget);
      expect(find.text('第二张牌显示还有变动。'), findsOneWidget);
      await _closeReport(tester);
      await tester.tap(find.byTooltip('会话历史'));
      await tester.pumpAndSettle();
      await _tap(tester, divinationFixtureDetails);
      expect(
        tester
            .widgetList<TarotTurningCard>(find.byType(TarotTurningCard))
            .map((card) => card.revealed),
        [true, true, true],
      );
      expect(find.text('轻触牌面翻开牌'), findsNothing);
      expect(find.text(tarotReading), findsOneWidget);
      expect(find.text('第二张牌显示还有变动。'), findsOneWidget);
      expect(find.text('第三张牌说明可以准备。'), findsOneWidget);
      expect(find.text(tarotDetail), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'keeps the opening, closing and three original sections of a legacy report',
    (tester) async {
      final service = DivinationServiceFixture()
        ..failReport = false
        ..reportPayload = {
          'opening': '这是原报告的开头。',
          'tarot': {'text': '塔罗正文。', 'highlight': ''},
          'liuyao': {'text': '六爻正文。', 'highlight': ''},
          'meihua': {'text': '梅花正文。', 'highlight': ''},
          'closing': '这是原报告的结尾。',
        };
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await online.start(divinationFixtureDetails, automatic: true);
      await tester.pumpWidget(_app(online));
      await tester.pumpAndSettle();
      expect(find.text('这是原报告的开头。'), findsOneWidget);
      expect(find.text('塔罗正文。'), findsOneWidget);
      expect(find.text('查看详细解释'), findsNothing);
      await _tap(tester, '六爻');
      expect(find.text('六爻正文。'), findsOneWidget);
      await _tap(tester, '梅花易数');
      expect(find.text('梅花正文。'), findsOneWidget);
      expect(find.text('这是原报告的结尾。'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('history keeps cached reports after the server task expires', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({});
    addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
    String? copied;
    String? opened;
    const referenceChannel = MethodChannel('jovian/reading_reference');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(referenceChannel, (call) async {
      expect(call.method, 'open');
      opened = call.arguments as String;
      return true;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(referenceChannel, null),
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final service = DivinationServiceFixture()
      ..failReport = false
      ..extendedFollowUp = true;
    final base = Uri.https('fixture.invalid');
    GuideHistoryStore store(String owner) =>
        createReadingRecovery(base, ownerScope: 'member:$owner')
            as GuideHistoryStore;
    final recovery = store('owner');
    final initial = service.connect(recovery);
    await initial.start(divinationFixtureDetails, automatic: true);
    await initial.followUp(divinationFixtureFollowUp);
    await initial.nextQuestion(carryContext: false, newConversation: true);
    initial.dispose();
    final afterRestart = store('owner');
    expect(await afterRestart.read(), isNull);
    expect(await store('other').readHistory(), isEmpty);
    final archived = (await afterRestart.readHistory()).single.reading;
    expect(archived.followUps.single.question, divinationFixtureFollowUp);
    expect(archived.followUps.single.evidenceIds, ['tarot:v1:reference']);
    expect(archived.evidence.first.catalogVersion, 1);
    service.expired = true;
    service.calls.clear();
    final restored = service.connect(afterRestart);
    addTearDown(restored.dispose);

    await tester.pumpWidget(_app(restored));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('会话历史'));
    await tester.pumpAndSettle();
    await _tap(tester, divinationFixtureDetails);
    expect(service.calls, isEmpty);
    expect(find.text('塔罗对照报告。'), findsOneWidget);
    await _tap(tester, '历史追问');
    expect(find.text('先确认后续时间。'), findsOneWidget);
    expect(find.text('时间参考'), findsOneWidget);
    expect(find.text('根据本次盘面，先跟进日程。'), findsOneWidget);
    expect(find.text('下一步'), findsOneWidget);
    await _tap(tester, '查看解读依据');
    expect(find.text('本次参考文献'), findsOneWidget);
    expect(find.text('未引用文献'), findsNothing);
    expect(opened, isNull);
    await _tap(tester, '打开参考原文');
    expect(opened, divinationFixtureEvidenceUrl);
    await _tap(tester, '复制参考链接');
    expect(copied, divinationFixtureEvidenceUrl);
    await _tap(tester, '梅花易数');
    expect(find.text('梅花对照报告。'), findsOneWidget);
    await tester.ensureVisible(find.byType(MeihuaResult, skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.byType(MeihuaResult), findsOneWidget);
    await _closeReport(tester);
    expect(find.byTooltip('关闭会话历史').hitTestable(), findsOneWidget);
    expect(service.calls, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a question finishing on a different main tab waits in its chat',
    (tester) async {
      final understanding = Completer<void>();
      final online =
          (DivinationServiceFixture()..understanding = understanding.future)
              .connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await tester.pumpWidget(
        JovianApp(initialTab: JovianTab.divination, onlineGuide: online),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        divinationFixtureDetails,
      );
      await tester.pump();
      await tester.tap(find.byTooltip('发送消息'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey(JovianTab.messages)));
      await tester.pump();

      understanding.complete();
      await tester.pumpAndSettle();
      final tarot = find.text('洗牌');
      expect(tarot, findsNothing);
      await tester.tap(find.byKey(const ValueKey(JovianTab.divination)));
      await tester.pumpAndSettle();
      await _tap(tester, '继续本次仪式');
      expect(tarot, findsOneWidget);
      await tester.tap(find.byTooltip('暂停仪式'));
      await tester.pumpAndSettle();
    },
  );
}

class _PausedTranscriptWrite extends DivinationRecoveryFixture {
  _PausedTranscriptWrite(this.writing, this.release);

  final Completer<void> writing;
  final Future<void> release;

  @override
  Future<void> writeTranscriptTurn(GuideTranscriptTurn turn) async {
    writing.complete();
    await release;
    await super.writeTranscriptTurn(turn);
  }
}

Widget _app(OnlineGuideController online) => MaterialApp(
  theme: ThemeData.dark(),
  home: DivinationPage(onlineGuide: online),
);

Future<void> _tap(WidgetTester tester, String label) async {
  final button = find.text(label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _closeReport(WidgetTester tester) async {
  await tester.tap(find.byTooltip('关闭报告'));
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester, {String label = '发送消息'}) async {
  await tester.pump();
  await tester.tap(find.byTooltip(label));
  await tester.pumpAndSettle();
}

Future<void> _openAttachmentMenu(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('添加附件或快捷提问'));
  await tester.pumpAndSettle();
  await _tap(tester, label);
}
