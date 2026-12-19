import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/reading_report_dialog.dart';
import '../src/features/divination/view/tarot_cards.dart';
import '../src/features/divination/view/guide_report_delivery.dart';
import '../src/features/divination/view/ritual/coin_cast_ritual.dart';
import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/ui/swipe_back.dart';
import 'support/tarot_gestures.dart';

void main() {
  for (final size in [const Size(320, 600), const Size(390, 844)]) {
    testWidgets('sample report opens offline and keeps the draft at $size', (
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
          home: const GuideForm(previewOfflineRitual: true),
        ),
      );
      await tester.pumpAndSettle();
      const draft = '下周的安排';
      await tester.enterText(find.byType(TextField), draft);
      await tester.pump();
      final preview = find.byKey(const ValueKey('preview-reading-report'));
      Future<void> press(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await press(preview);
      expect(find.byType(ReadingReportDialog), findsOneWidget);
      expect(find.textContaining('【示例】'), findsOneWidget);
      expect(
        tester
            .widgetList<TarotTurningCard>(find.byType(TarotTurningCard))
            .map((card) => card.revealed),
        [false, false, false],
      );
      final first = find.byType(TarotTurningCard).first;
      await press(first);
      expect(tester.widget<TarotTurningCard>(first).revealed, isTrue);
      Finder method(String label) => find.descendant(
        of: find.byKey(const ValueKey('reading-report-methods')),
        matching: find.text(label),
      );
      for (final name in ['六爻', '梅花易数']) {
        await press(method(name));
        await press(find.text(name == '梅花易数' ? '展开' : '查看详细解释').first);
        expect(tester.takeException(), isNull);
      }
      await press(method('塔罗'));
      expect(tester.widget<TarotTurningCard>(first).revealed, isTrue);
      await press(find.byTooltip('关闭报告'));
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        draft,
      );
      await press(preview);
      expect(find.byType(ReadingReportDialog), findsOneWidget);
      await press(find.byTooltip('关闭报告'));
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'offline question resumes centered and opens the report at $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        int backCount = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: size.width == 320 ? ThemeData.dark() : ThemeData.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(size.width == 320 ? 1.3 : 1),
              ),
              child: SwipeBack(onBack: () => backCount++, child: child!),
            ),
            home: const GuideForm(previewOfflineRitual: true),
          ),
        );
        Future<void> press(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        final question = size.width == 320 ? '下周和朋友去旅行，有什么需要提前准备的？' : '我会顺利吗';
        final original = tester
            .widget<TextField>(find.byType(TextField))
            .style!;
        final title = find.text('想问什么？');
        final titleCenter = tester.getCenter(title);
        expect(find.textContaining('暂时无法发送问题'), findsNothing);
        await tester.enterText(find.byType(TextField), question);
        await tester.pump();
        if (size.width == 320) {
          await tester.testTextInput.receiveAction(TextInputAction.send);
          await tester.pumpAndSettle();
        } else {
          await press(find.byTooltip('发送消息'));
        }
        final panel = find.byType(GuideRitualDialog);
        expect(
          tester.widget<GuideRitualDialog>(panel).snapshot()!.question,
          question,
        );
        Future<void> verifyLocked() async {
          for (final x in [4.0, 80.0]) {
            await tester.dragFrom(
              Offset(x, size.height * .23),
              const Offset(185, 0),
            );
            await tester.pumpAndSettle();
            expect(backCount, 0);
            expect(panel, findsOneWidget);
          }
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(panel, findsOneWidget);
        }

        await verifyLocked();
        await prepareTarot(tester);
        await verifyLocked();
        for (final slot in [37, 58, 6]) {
          await tester.tapAt(await wheelPoint(tester, slot));
          await confirmTarot(tester);
          if (slot == 37) {
            await press(find.byTooltip('暂停仪式'));
            final paused = find.text(question);
            expect(paused, findsOneWidget);
            final text = tester.widget<Text>(paused);
            expect(text.textAlign, TextAlign.center);
            expect(text.style!.fontSize, original.fontSize);
            expect(text.style!.fontFamily, original.fontFamily);
            expect(text.style!.height, original.height);
            expect(tester.getCenter(title), titleCenter);
            expect(tester.getCenter(paused).dx, closeTo(size.width / 2, .1));
            expect(
              tester.getCenter(find.text('继续本次仪式')).dx,
              closeTo(size.width / 2, .1),
            );
            expect(
              tester.getBottomLeft(paused).dy,
              lessThan(tester.getTopLeft(find.text('继续本次仪式')).dy),
            );
            await press(find.text('继续本次仪式'));
            expect(
              tester.widget<GuideRitualDialog>(panel).snapshot()!.selectedSlots,
              [37],
            );
          }
        }
        expect(find.byType(CoinCastRitual), findsOneWidget);
        expect(find.text('暂停'), findsNothing);
        await verifyLocked();
        for (var i = 1; i <= 6; i++) {
          await press(find.byKey(const ValueKey('coin-ritual-toss-button')));
          if (i == 2) {
            await press(find.byTooltip('暂停仪式'));
            await press(find.text('继续本次仪式'));
          }
          if (i < 6) expect(find.text('已完成 $i / 6 次'), findsOneWidget);
        }
        expect(find.byType(CoinCastRitual), findsNothing);
        expect(find.byType(GuideReportDelivery), findsNothing);
        expect(find.byType(ReadingReportDialog), findsOneWidget);
        expect(find.text('翻开三张塔罗牌'), findsNothing);
        expect(find.text('轻触牌面翻开牌'), findsOneWidget);
        expect(
          tester
              .widgetList<TarotTurningCard>(find.byType(TarotTurningCard))
              .map((w) => w.card.slot),
          [37, 58, 6],
        );
        await press(find.byType(TarotTurningCard).first);
        expect(
          tester
              .widget<TarotTurningCard>(find.byType(TarotTurningCard).first)
              .revealed,
          isTrue,
        );
        await press(find.byTooltip('关闭报告'));
        await tester.dragFrom(const Offset(5, 152), const Offset(174, 0));
        await tester.pumpAndSettle();
        expect(backCount, 1);
        expect(panel, findsNothing);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          question,
        );
        await press(find.byTooltip('发送消息'));
        expect(find.text('洗牌'), findsOneWidget);
        expect(
          tester.widget<GuideRitualDialog>(panel).snapshot()!.selectedSlots,
          isEmpty,
        );
        await press(find.byTooltip('暂停仪式'));
        await press(find.byTooltip('新对话'));
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('disconnected non-preview still disables sending', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: GuideForm(previewOfflineRitual: false)),
    );
    expect(find.text('预览报告'), findsNothing);
    await tester.enterText(find.byType(TextField), '下周的旅行会顺利吗？');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(find.byType(GuideRitualDialog), findsNothing);
    expect(find.textContaining('暂时无法发送问题'), findsOneWidget);
  });
}
