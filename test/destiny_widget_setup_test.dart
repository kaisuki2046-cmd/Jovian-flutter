import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/destiny/view/destiny_widget_setup.dart';
import '../src/features/fortune/model/fortune_daily_note_archive.dart';
import '../src/features/fortune/model/fortune_note_content.dart';
import '../src/features/fortune/view/fortune_note_sheet.dart';
import '../src/features/fortune/view/fortune_widget_deck.dart';
import '../src/ui/theme.dart';

const channel = MethodChannel('jovian/note_widget');
final entry = find.byKey(const ValueKey('destiny-widget-setup'));
final face = find.byKey(const ValueKey('desktop-note-preview'));
final primary = find.byKey(const ValueKey('note-widget-primary'));

Future<void> openPreview(
  WidgetTester tester, {
  TargetPlatform platform = TargetPlatform.android,
  Brightness brightness = Brightness.light,
  double scale = 1,
  Size viewport = const Size(320, 600),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = viewport;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      theme: jovianTheme(brightness).copyWith(platform: platform),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DestinyWidgetButton(
            note: FortuneDailyNote.forDate(DateTime(2026, 5, 2)),
          ),
        ),
      ),
    ),
  );
  final status = tester.getRect(
    find.byKey(const ValueKey('destiny-set-status')),
  );
  final setup = tester.getRect(entry);
  expect(status.size, setup.size);
  expect(status.top, setup.top);
  expect(status.right, lessThan(setup.left));
  expect(setup.height, greaterThanOrEqualTo(48));
  expect(
    tester.getCenter(find.text('设为状态')).dx,
    closeTo(status.center.dx, .01),
  );
  expect(
    tester.getCenter(find.text('添加桌面小组件')).dx,
    closeTo(setup.center.dx, .01),
  );
  if (scale == 1) {
    expect(
      tester.getSize(find.text('添加桌面小组件')).height,
      tester.getSize(find.text('设为状态')).height,
    );
  }
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  for (final size in const [Size(320, 600), Size(390, 844), Size(430, 932)]) {
    testWidgets('desktop note uses one third of the phone height on $size', (
      tester,
    ) async {
      await openPreview(tester, viewport: size);
      final screen = tester.getRect(
        find.byKey(const ValueKey('note-preview-screen')),
      );
      final widget = tester.getRect(face);
      expect(widget.height / screen.height, closeTo(1 / 3, .001));
      expect(widget.center.dx, closeTo(screen.center.dx, .1));
      expect(
        widget.width / widget.height,
        closeTo(FortuneWidgetDeck.size.aspectRatio, .02),
      );
      expect(primary.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'preview contains just the four original notes and cycles by tap and swipe',
    (tester) async {
      await openPreview(tester);
      expect(find.text('今日运势'), findsNothing);
      expect(find.text('点击查看详细'), findsNothing);
      expect(find.text('5月2日  星期六'), findsOneWidget);
      expect(primary.hitTestable(), findsOneWidget);
      for (final topic in FortuneNoteTopic.values) {
        final sheet = tester.widget<FortuneNoteSheet>(
          find.byType(FortuneNoteSheet),
        );
        expect(sheet.topic, topic);
        expect(find.text(topic.label), findsOneWidget);
        for (final other in FortuneNoteTopic.values.where((t) => t != topic)) {
          expect(
            find.byKey(ValueKey(('fortune-topic-icon', other))),
            findsNothing,
          );
        }
        await tester.tap(face);
        await tester.pumpAndSettle();
      }
      expect(
        tester.widget<FortuneWidgetDeck>(find.byType(FortuneWidgetDeck)).topic,
        FortuneNoteTopic.daily,
      );
      await tester.drag(face, const Offset(104, 0));
      await tester.pumpAndSettle();
      expect(find.text('桃花运'), findsOneWidget);
      await tester.drag(face, const Offset(-104, 0));
      await tester.pumpAndSettle();
      expect(find.text('出行建议'), findsOneWidget);
      await tester.tap(find.byTooltip('关闭'));
      await tester.pumpAndSettle();
      expect(face, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final supported in [true, false]) {
    testWidgets('Android pin support $supported, with manual fallback', (
      tester,
    ) async {
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'status') return 'ready';
        expect(call.method, 'requestPin');
        calls++;
        return supported;
      });
      await openPreview(tester, brightness: Brightness.dark);
      expect(calls, 0);
      await tester.tap(primary);
      await tester.pumpAndSettle();
      expect(calls, 1);
      if (supported) {
        expect(find.text('请在系统弹窗中确认添加'), findsOneWidget);
        final manual = find.text('没有弹窗？查看手动添加步骤');
        await tester.ensureVisible(manual);
        await tester.tap(manual);
        await tester.pumpAndSettle();
      }
      expect(find.text('添加步骤'), findsOneWidget);
      expect(find.textContaining('桌面插件'), findsOneWidget);
      await tester.ensureVisible(primary);
      await tester.tap(primary);
      await tester.pumpAndSettle();
      expect(face, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('missing provider can be checked again from the manual guide', (
    tester,
  ) async {
    var status = 'missing';
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'status');
      return status;
    });
    await openPreview(tester, scale: 1.2);
    expect(find.textContaining('系统暂未列出'), findsOneWidget);
    final manual = find.text('找不到小组件？查看添加步骤');
    await tester.ensureVisible(manual);
    await tester.tap(manual);
    await tester.pumpAndSettle();
    expect(find.textContaining('2×2'), findsOneWidget);
    status = 'added';
    final check = find.text('重新检查');
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.textContaining('已检测到桌面便签'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('manual-only launcher does not attempt pinning', (tester) async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'status');
      return 'manual';
    });
    await openPreview(tester);
    await tester.ensureVisible(primary);
    await tester.tap(primary);
    await tester.pumpAndSettle();
    expect(find.textContaining('安卓小部件'), findsNWidgets(2));
    expect(find.textContaining('请从桌面'), findsOneWidget);
  });

  testWidgets('iPhone setup uses the widget gallery even with large text', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await openPreview(tester, platform: TargetPlatform.iOS, scale: 1.5);
      await tester.ensureVisible(primary);
      await tester.tap(primary);
      await tester.pumpAndSettle();
      expect(find.textContaining('iPhone 主屏幕'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
