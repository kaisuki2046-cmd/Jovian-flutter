import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/app/main.dart';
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
  testWidgets(
    'sends a question directly into the one ritual and can pause or start a new chat',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final service = DivinationServiceFixture();
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await tester.pumpWidget(
        JovianApp(initialTab: JovianTab.divination, onlineGuide: online),
      );
      await tester.pumpAndSettle();
      final practice = find.byKey(const ValueKey('try-tarot'));
      expect(practice.hitTestable(), findsOneWidget);
      expect(
        tester.getTopLeft(practice).dy,
        greaterThan(tester.getBottomLeft(find.byType(TextFormField)).dy),
      );
      expect(find.byType(TabBar), findsNothing);
      expect(find.text('手动起盘'), findsNothing);
      expect(find.text('自动起盘'), findsNothing);
      final send = find.byTooltip('发送消息');
      expect(send, findsNothing);
      await tester.enterText(find.byType(TextFormField), '   ');
      await tester.pump();
      expect(send, findsNothing);
      await tester.enterText(find.byType(TextFormField), '我这次面试后续会怎样？');
      await tester.pump();
      final button = find.widgetWithText(FilledButton, '发送');
      expect(button.hitTestable(), findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      await tester.tap(button);
      await tester.pumpAndSettle();

      await prepareTarot(tester);
      expect(find.bySemanticsLabel(RegExp('选取第一张牌')), findsOneWidget);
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
      expect(find.text('翻开三张塔罗牌'), findsNothing);
      final toss = find.byKey(const ValueKey('coin-ritual-toss-button'));
      final guide = find.byKey(const ValueKey('coin-ritual-gesture'));
      expect(guide, findsOneWidget);
      await tester.ensureVisible(toss);
      await tester.tap(toss);
      await tester.pumpAndSettle();
      expect(find.text('投掷第 2 次'), findsOneWidget);
      expect(guide, findsNothing);
      expect(service.calls, [
        'POST /reading/understand',
        'POST /reading',
        for (var index = 0; index < 3; index++) 'POST /reading/pick',
        'POST /reading/toss',
      ]);

      await tester.tap(find.byTooltip('暂停仪式'));
      await tester.pumpAndSettle();
      final resume = find.text('继续本次仪式');
      final bubble = find.byKey(const ValueKey('guide-question-bubble'));
      expect(
        tester.getTopLeft(resume).dy,
        greaterThan(tester.getRect(bubble).bottom),
      );
      expect(tester.widget<Text>(resume).style?.fontSize, 13);
      await tester.ensureVisible(resume);
      await tester.tap(resume);
      await tester.pumpAndSettle();
      expect(find.text('投掷第 2 次'), findsOneWidget);
      expect(guide, findsNothing);

      await tester.tap(find.byTooltip('暂停仪式'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('新对话'));
      await tester.pumpAndSettle();
      expect(find.text('输入你想测算的问题…'), findsOneWidget);
      expect(find.text('我这次面试后续会怎样？'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('without a service the landing keeps the draft and cannot cast', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const JovianApp(initialTab: JovianTab.divination));
    await tester.pumpAndSettle();
    expect(find.text('算事服务当前未连接，暂时无法发送问题。'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('try-tarot')).hitTestable(),
      findsOneWidget,
    );
    final field = find.byType(TextFormField);
    await tester.enterText(field, divinationFixtureDetails);
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '发送'))
          .onPressed,
      isNull,
    );
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextFormField>(field).controller!.text,
      divinationFixtureDetails,
    );
    expect(find.byKey(const ValueKey('guide-ritual-dialog')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
