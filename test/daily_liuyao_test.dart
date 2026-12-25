import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/hexagram_card.dart';
import '../src/features/divination/view/liuyao_form.dart';
import '../src/features/divination/view/reading_journal.dart';
import '../src/features/divination/view/ritual/coin_cast_ritual.dart';
import '../src/features/divination/view/ritual/coin_toss_motion.dart';
import 'support/divination_service_fixture.dart';

void main() {
  final dispatcher =
      TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
  setUp(() {
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  });
  tearDown(dispatcher.clearAccessibilityFeaturesTestValue);

  testWidgets('算事开场白在进入页面时出现，约八秒后消失', (tester) async {
    const greeting = '我们算事是西式塔罗加东方六爻哟！';
    Future<void> show(bool active) async {
      await tester.pumpWidget(MaterialApp(home: GuideForm(active: active)));
      await tester.pump();
    }

    await show(false);
    expect(find.text(greeting), findsNothing);
    await show(true);
    expect(find.text(greeting), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await show(true);
    await tester.pump(const Duration(milliseconds: 3900));
    expect(find.text(greeting), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text(greeting), findsNothing);
    await show(false);
    await show(true);
    expect(find.text(greeting), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('没有在线服务时也能起卦，最后一次落地后才显示解读', (tester) async {
    dispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pumpWidget(const MaterialApp(home: GuideForm()));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('每日六爻'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    final toss = find.byKey(const ValueKey('coin-ritual-toss-button'));
    for (var i = 0; i < 6; i++) {
      await tester.tap(toss);
      await tester.pump();
      await tester.pump(coinTossDuration * .5);
      expect(find.text('卦象解读'), findsNothing);
      await tester.pump(coinTossDuration * .55);
      await tester.pump();
    }
    // A moving sixth line finishes its brush stroke after the coins land.
    await tester.pumpAndSettle(
      const Duration(milliseconds: 50),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );
    expect(find.text('卦象解读'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('每日六爻只展示六次投掷的本地卦象和解读，不改动草稿或请求服务', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final service = DivinationServiceFixture();
    final online = service.connect(DivinationRecoveryFixture());
    addTearDown(online.dispose);
    await tester.pumpWidget(MaterialApp(home: GuideForm(online: online)));
    await tester.pumpAndSettle();
    final tarot = find.text('每日塔罗');
    final coins = find.byKey(const ValueKey('try-liuyao'));
    final toss = find.byKey(const ValueKey('coin-ritual-toss-button'));
    final result = find.byKey(const ValueKey('daily-liuyao-report'));
    expect(
      tester.getCenter(tarot).dy,
      closeTo(tester.getCenter(find.text('每日六爻')).dy, 1),
    );
    await tester.enterText(find.byType(TextField), '保留这个问题');
    await tester.tap(coins);
    await tester.pumpAndSettle();
    expect(find.text('投掷铜钱'), findsOneWidget);
    final surface = find.byKey(const ValueKey('guide-ritual-surface'));
    final paper = find.byKey(const ValueKey('coin-ritual-background'));
    expect(tester.getRect(paper), tester.getRect(surface));
    expect(
      find.descendant(of: surface, matching: find.byType(Card)),
      findsNothing,
    );
    expect(
      find.descendant(of: surface, matching: find.byType(Divider)),
      findsNothing,
    );
    final guide = find.byKey(const ValueKey('coin-ritual-gesture'));
    final tosses = <List<int>>[];
    for (var count = 0; count < 6; count++) {
      expect(result, findsNothing);
      final stage = tester.widget<CoinCastRitual>(find.byType(CoinCastRitual));
      expect(stage.tosses, hasLength(count));
      expect(guide, count == 0 ? findsOneWidget : findsNothing);
      await tester.tap(toss);
      await tester.pump();
      tosses.add(stage.tosses.last);
      await tester.pumpAndSettle();
    }
    final reading = readLiuYao(tosses);
    expect(result, findsOneWidget);
    expect(
      tester.widget<Dialog>(result).backgroundColor,
      JournalPaper.background(Brightness.light),
    );
    expect(
      find.descendant(of: result, matching: find.byType(Image)),
      findsNothing,
    );
    final body = find.text(reading.interpretation);
    expect(find.byType(SegmentedButton<JournalTypeface>), findsNothing);
    expect(
      tester.widget<HexagramGroup>(find.byType(HexagramGroup)).typeface,
      JournalTypeface.liuyao,
    );
    final heading = tester.widget<Text>(find.text('卦象解读')).style!;
    expect(heading.fontFamily, 'JovianLiuyaoChangHei');
    expect(heading.fontFamilyFallback?.first, 'JovianSansSC');
    expect(tester.widget<Text>(body).style?.fontFamily, 'JovianSansSC');
    expect(
      tester
          .widgetList<BrushHexagram>(find.byType(BrushHexagram))
          .map((w) => w.figure.hexagram.name),
      [
        reading.primary.name,
        if (reading.moving.isNotEmpty) reading.changed.name,
      ],
    );
    expect(find.byType(JingfangChart), findsNothing);
    expect(find.byKey(const ValueKey('reading-report-methods')), findsNothing);
    expect(find.text('梅花易数'), findsNothing);
    expect(find.text('更多'), findsNothing);
    await tester.tap(find.byTooltip('关闭报告'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '保留这个问题',
    );
    await tester.tap(coins);
    await tester.pumpAndSettle();
    expect(
      tester.widget<CoinCastRitual>(find.byType(CoinCastRitual)).tosses,
      isEmpty,
    );
    expect(guide, findsOneWidget);
    expect(service.calls, isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
