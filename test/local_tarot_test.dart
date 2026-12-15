import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/local_tarot.dart';
import '../src/features/divination/view/tarot_cards.dart';
import 'support/tarot_gestures.dart';

void main() {
  for (final size in [const Size(320, 600), const Size(390, 844)]) {
    testWidgets('local draw resumes, reveals and restarts at $size', (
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

      await press(find.text('塔罗 · 试抽三张'));
      await prepareTarot(tester);
      for (final slot in [37, 58, 6]) {
        await tester.tapAt(await wheelPoint(tester, slot));
        await confirmTarot(tester);
        if (slot == 37) {
          await press(find.byTooltip('暂停仪式'));
          await press(find.text('继续抽牌'));
        }
      }
      expect(find.text('翻开三张塔罗牌'), findsOneWidget);
      await revealRemainingTarot(tester);
      if (size.width == 320) {
        await continueTarotWithKeyboard(tester);
      } else {
        await tester.drag(
          find.byKey(const ValueKey('cards')),
          const Offset(0, -170),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
      }
      expect(find.byType(TarotReveal), findsOneWidget);
      expect(
        tester
            .widget<TarotReveal>(find.byType(TarotReveal))
            .draw
            .cards
            .map((card) => card.slot),
        [37, 58, 6],
      );
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      await press(
        find.descendant(of: find.byType(ListView), matching: find.text('重新洗牌')),
      );
      await press(find.byTooltip('暂停仪式'));
      await press(find.text('继续抽牌'));
      expect(find.text('洗牌'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
