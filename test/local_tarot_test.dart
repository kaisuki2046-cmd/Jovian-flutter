import 'package:flutter/services.dart' show LogicalKeyboardKey;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/ritual/local_tarot.dart';
import '../src/features/divination/view/reading_journal.dart';
import '../src/features/divination/view/reading_report_dialog.dart';
import '../src/features/divination/view/tarot_cards.dart';
import 'support/divination_service_fixture.dart';
import 'support/tarot_gestures.dart';

void main() {
  testWidgets(
    'completed draws are searchable and reopen the saved cards without AI',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final service = DivinationServiceFixture();
      final store = DivinationRecoveryFixture();
      final online = service.connect(store);
      addTearDown(online.dispose);
      await tester.pumpWidget(MaterialApp(home: GuideForm(online: online)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('try-tarot')));
      await tester.pumpAndSettle();
      await prepareTarot(tester);
      expect(find.byKey(const ValueKey('tarot-parchment')), findsOneWidget);
      for (final slot in [37, 58, 6]) {
        expect(online.history, isEmpty);
        await tester.tapAt(await wheelPoint(tester, slot));
        await confirmTarot(tester);
      }
      final original = online.history.single;
      final cards = original.reading.snapshot.chart!.tarot.cards;
      expect(original.tarotOnly, isTrue);
      expect(online.reading, isNull);
      expect(find.text('塔罗解读'), findsOneWidget);
      expect(find.byKey(const ValueKey('tarot-parchment')), findsNothing);
      final report = find.byKey(const ValueKey('reading-report-dialog'));
      expect(
        tester.widget<Dialog>(report).backgroundColor,
        JournalPaper.background(Brightness.light),
      );
      expect(find.text('重新洗牌'), findsNothing);
      expect(find.text('更多'), findsNothing);
      await tester.tap(find.byTooltip('关闭报告'));
      await tester.pumpAndSettle();
      expect(store.state, isNull);
      expect(online.history, hasLength(1));

      final restored = service.connect(store);
      addTearDown(restored.dispose);
      await restored.restore();
      final entry = restored.history.single;
      expect(entry.id, original.id);
      expect(entry.tarotOnly, isTrue);
      expect(
        entry.reading.snapshot.chart!.chartHash,
        original.reading.snapshot.chart!.chartHash,
      );
      await tester.pumpWidget(MaterialApp(home: GuideForm(online: restored)));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('会话历史'));
      await tester.pumpAndSettle();
      final search = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == '搜索对话',
      );
      final castDate = original.reading.snapshot.chart!.castStartedAt.toLocal();
      final prefix = '${castDate.month}.${castDate.day}塔罗';
      expect(
        entry.title,
        '$prefix · ${cards.map((card) => card.face.card.name).join('、')}',
      );
      await tester.enterText(search, prefix);
      await tester.pumpAndSettle();
      expect(find.text(entry.title), findsOneWidget);
      await tester.enterText(search, cards.first.face.card.name);
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry.title));
      await tester.pumpAndSettle();
      expect(find.text('塔罗解读'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('reading-report-methods')),
        findsNothing,
      );
      final shown = tester.widgetList<TarotTurningCard>(
        find.byType(TarotTurningCard),
      );
      expect(shown.every((w) => w.revealed), isTrue);
      expect(find.text('更多'), findsNWidgets(3));
      await tester.tap(find.text('更多').first);
      await tester.pumpAndSettle();
      expect(find.text('牌面'), findsOneWidget);
      TextStyle? styleOf(Finder finder) => tester
          .widget<Text>(
            find
                .descendant(
                  of: find.byType(ReadingReportDialog),
                  matching: finder,
                )
                .first,
          )
          .style;
      final title = styleOf(find.text('塔罗解读'))!;
      final date = styleOf(find.byKey(const ValueKey('report-date')))!;
      expect(title.fontSize, 26);
      expect(date.fontSize, 16);
      expect(date.fontFeatures, contains(const FontFeature.liningFigures()));
      for (final style in [
        title,
        date,
        for (final content in [
          '01',
          '02',
          '03',
          '现状',
          cards.first.face.card.name,
          cards.first.face.traditionalMeaning,
        ])
          styleOf(find.text(content))!,
      ]) {
        expect(style.fontFamily, 'GrenzeGotisch');
        expect(style.fontFamilyFallback?.first, 'JovianTarotGothic');
      }
      expect(find.text(cards.first.face.traditionalMeaning), findsOneWidget);
      expect(find.text(cards.last.face.traditionalMeaning), findsNothing);
      expect(find.text('更多'), findsNWidgets(2));
      await tester.tap(find.text('收起'));
      await tester.pumpAndSettle();
      expect(find.text(cards.first.face.traditionalMeaning), findsNothing);
      expect(find.text('更多'), findsNWidgets(3));
      expect(
        shown.map(
          (w) => (w.card.slot, w.card.face.card.id, w.card.face.orientation),
        ),
        cards.map((c) => (c.slot, c.face.card.id, c.face.orientation)),
      );
      for (final card in cards) {
        expect(find.text(card.face.plainMeaning), findsWidgets);
        final prose = styleOf(find.text(card.face.plainMeaning))!;
        expect(prose.fontFamily, 'JovianReadingSC');
        expect(prose.fontWeight, const FontWeight(550));
        expect(prose.foreground, isNull);
      }
      expect(restored.reading, isNull);
      expect(service.calls, isEmpty);
    },
  );

  for (final size in [const Size(320, 600), const Size(390, 844)]) {
    testWidgets('local draw resumes, reveals and closes at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          theme: size.width == 320 ? ThemeData.dark() : ThemeData.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(size.width == 320 ? 1.3 : 1),
            ),
            child: child!,
          ),
          home: const Scaffold(body: Center(child: LocalTarotEntry())),
        ),
      );
      Future<void> press(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await press(find.text('每日塔罗'));
      await prepareTarot(tester);
      for (final slot in [37, 58, 6]) {
        await tester.tapAt(await wheelPoint(tester, slot));
        await confirmTarot(tester);
        if (slot == 37) {
          await press(find.byTooltip('暂停仪式'));
          await press(find.text('继续抽牌'));
        }
      }
      expect(find.text('翻开三张塔罗牌'), findsNothing);
      expect(find.byType(ReadingReportDialog), findsOneWidget);
      expect(find.text('塔罗解读'), findsOneWidget);
      final cards = find.byType(TarotTurningCard);
      expect(
        tester.widgetList<TarotTurningCard>(cards).map((w) => w.card.slot),
        [37, 58, 6],
      );
      for (var i = 0; i < 3; i++) {
        final card = cards.at(i);
        final before = tester.widget<TarotTurningCard>(card);
        expect(before.revealed, isFalse);
        if (size.width == 320) {
          await tester.ensureVisible(card);
          Focus.of(tester.element(card)).requestFocus();
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
        } else {
          await press(card);
        }
        expect(tester.widget<TarotTurningCard>(card).revealed, isTrue);
        expect(find.text(before.card.face.plainMeaning), findsWidgets);
      }
      expect(find.text('轻触牌面翻开牌'), findsNothing);
      expect(find.text('重新洗牌'), findsNothing);
      await press(find.byTooltip('关闭报告'));
      expect(find.text('每日塔罗'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
