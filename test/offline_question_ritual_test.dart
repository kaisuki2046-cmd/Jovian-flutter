import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/guide_report_delivery.dart';
import '../src/features/divination/view/ritual/coin_cast_ritual.dart';
import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/ui/swipe_back.dart';
import 'support/tarot_gestures.dart';

void main() {
  for (final size in [const Size(320, 600), const Size(390, 844)]) {
    testWidgets('offline question draws three, casts six and stops at $size', (
      tester,
    ) async {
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

      const question = '下周和朋友去旅行，有什么需要提前准备的？';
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
          expect(find.text(question), findsOneWidget);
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
        expect(find.text('已完成 $i / 6 次'), findsOneWidget);
      }
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(CoinCastRitual), findsOneWidget);
      expect(find.byType(GuideReportDelivery), findsNothing);
      expect(find.text('查看解读'), findsNothing);
      expect(find.text('本地牌义'), findsNothing);
      expect(find.text('完成'), findsNothing);
      await press(find.byTooltip('关闭'));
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
    });
  }

  testWidgets('disconnected non-preview still disables sending', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: GuideForm(previewOfflineRitual: false)),
    );
    await tester.enterText(find.byType(TextField), '下周的旅行会顺利吗？');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(find.byType(GuideRitualDialog), findsNothing);
    expect(find.textContaining('暂时无法发送问题'), findsOneWidget);
  });
}
