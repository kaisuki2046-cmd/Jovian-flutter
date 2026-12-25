import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/reading_background.dart';
import '../src/features/divination/view/reading_journal.dart';
import '../src/features/divination/view/reading_report.dart';
import '../src/features/divination/view/reading_report_dialog.dart';
import '../src/features/divination/view/ritual/tarot_deck.dart';
import '../src/features/divination/view/ritual/tarot_parchment.dart';
import '../src/features/divination/view/tarot_cards.dart';
import '../src/ui/glyph_style.dart';
import '../src/ui/tab_dock.dart';
import '../src/ui/tab_glyph.dart';
import '../src/ui/tab_lens_glass.dart';
import '../src/ui/theme.dart';
import 'support/divination_service_fixture.dart';

void main() {
  testWidgets(
    'method dock and report track each other, including cancellation',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final service = DivinationServiceFixture()..failReport = false;
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await online.start(divinationFixtureDetails, automatic: true);
      final theme = jovianTheme(Brightness.dark);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: ReadingReportDialog(
              reading: online.reading!,
              revealTarotOnOpen: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final strip = find.byKey(const ValueKey('reading-report-methods'));
      final lens = find.byKey(const ValueKey('reading-report-method-lens'));
      final viewer = find.byKey(const ValueKey('reading-report-pager'));
      final pages = tester.widget<PageView>(viewer).controller!;
      JovianTabDock dock() => tester.widget<JovianTabDock>(strip);
      final backing = tester
          .widget<ColoredBox>(
            find.descendant(
              of: strip,
              matching: find.byKey(const ValueKey('tab-dock-solid-surface')),
            ),
          )
          .color;
      expect(backing, const Color(0x14ffffff));
      final glass = find.descendant(
        of: lens,
        matching: find.byType(TabLensGlass),
      );
      final tint = tester.widget<TabLensGlass>(glass).tint;
      expect(tint, const Color(0x487f85aa));
      void checkSurface() {
        final dialog = tester.widget<Dialog>(
          find.byKey(const ValueKey('reading-report-dialog')),
        );
        expect(
          dialog.backgroundColor,
          JournalPaper.background(Brightness.dark),
        );
        expect(dialog.surfaceTintColor, Colors.transparent);
        final background = find.byType(ReadingBackground);
        expect(
          tester.widget<ReadingBackground>(background).stage,
          ReadingStage.report,
        );
        expect(
          tester.getRect(background),
          tester.getRect(find.byWidget(dialog.child!)),
        );
        expect(find.byType(TarotParchment), findsNothing);
        expect(
          find.image(
            const AssetImage('src/features/divination/assets/paper/liuyao.png'),
          ),
          findsNothing,
        );
      }

      checkSurface();
      expect(tester.getSize(strip).height, 56);
      expect(dock().destinations.map((tab) => (tab.icon as TabGlyph).shape), [
        TabGlyphShape.oracle,
        TabGlyphShape.liuyao,
      ]);
      for (final tab in dock().destinations) {
        final icon = tab.icon as TabGlyph;
        final selected = tab.selectedIcon as TabGlyph;
        expect(icon.flat, isTrue);
        expect(icon.selected, isFalse);
        final color = icon.shape == TabGlyphShape.oracle
            ? JovianPastels.lilac
            : const Color(0xffedb622);
        expect(icon.color, color);
        expect(icon.selectedColor, color);
        expect(selected.shape, icon.shape);
        expect(selected.flat && selected.selected, isTrue);
        expect(selected.selectedColor, icon.selectedColor);
      }
      Offset center(String label) => tester.getCenter(
        find.descendant(of: strip, matching: find.text(label)),
      );
      final tarot = center('塔罗');
      final lines = center('六爻');
      expect(find.text('梅花易数'), findsNothing);
      final halfway = Offset.lerp(tarot, lines, .5)!;
      final cancelled = await tester.startGesture(tarot);
      await cancelled.moveTo(halfway);
      await tester.pump();
      expect(pages.page, closeTo(.5, .01));
      checkSurface();
      expect(tester.getCenter(lens).dx, closeTo(halfway.dx, 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(pages.page, closeTo(.5, .01));
      await cancelled.cancel();
      await tester.pumpAndSettle();
      expect(pages.page, 0);
      checkSurface();
      expect(dock().selected, 0);

      final drag = await tester.startGesture(tarot);
      await drag.moveTo(Offset.lerp(tarot, lines, .76)!);
      await tester.pump();
      expect(pages.page, closeTo(.76, .01));
      await drag.up();
      await tester.pumpAndSettle();
      expect(pages.page, 1);
      expect(dock().selected, 1);
      checkSurface();
      expect(tester.widget<TabLensGlass>(glass).tint, tint);
      await tester.drag(viewer, const Offset(258, 0));
      await tester.pumpAndSettle();
      expect(dock().selected, 0);
      checkSurface();
      expect(tester.getCenter(lens).dx, closeTo(tarot.dx, 1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('unturned report cards keep swaying until individually flipped', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = DivinationServiceFixture()..failReport = false;
    final online = service.connect(DivinationRecoveryFixture());
    addTearDown(online.dispose);
    await online.start(divinationFixtureDetails, automatic: true);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: false),
          child: child!,
        ),
        home: Scaffold(body: ReadingReportDialog(reading: online.reading!)),
      ),
    );

    final hint = find.text('轻触牌面翻开牌');
    Finder cue(int index) => find.byKey(ValueKey(('report-tarot-cue', index)));
    Finder reflection(int index) =>
        find.byKey(ValueKey(('report-tarot-reflection', index)));
    Finder entry(int index) => find.byKey(
      ValueKey(('report-reading-entry', ReadingReportMethod.tarot, index)),
    );
    double tilt(int index) =>
        tester.widget<Transform>(cue(index)).transform.entry(0, 2);
    expect(hint, findsOneWidget);
    expect(find.byType(TarotParchment), findsNothing);
    expect(
      tester
          .widget<Dialog>(find.byKey(const ValueKey('reading-report-dialog')))
          .backgroundColor,
      JournalPaper.background(Brightness.light),
    );
    expect(find.byType(TarotBackArt), findsNWidgets(3));
    expect(
      tester
          .widgetList<TarotBackArt>(find.byType(TarotBackArt))
          .every((card) => card.cool),
      isTrue,
    );
    expect(
      tester.getBottomLeft(hint).dy,
      lessThan(tester.getTopLeft(entry(0)).dy),
    );
    expect(tilt(0), closeTo(0, .001));
    await tester.pump(const Duration(milliseconds: 430));
    expect(tilt(0), greaterThan(.035));
    expect(reflection(0), findsOneWidget);
    final sheen =
        tester.widget<DecoratedBox>(reflection(0)).decoration as BoxDecoration;
    expect(
      (sheen.gradient as LinearGradient).colors.toSet().length,
      greaterThan(3),
    );
    await tester.pump(const Duration(milliseconds: 685));
    expect(tilt(0), lessThan(-.045));

    await tester.tap(entry(0));
    await tester.pump();
    expect(reflection(0), findsNothing);
    expect(tilt(0), closeTo(0, .001));
    expect(reflection(1), findsOneWidget);
    expect(
      tester
          .widgetList<TarotTurningCard>(find.byType(TarotTurningCard))
          .map((card) => card.revealed),
      [true, false, false],
    );
    // The remaining cards still move after several full cycles.
    await tester.pump(const Duration(milliseconds: 25000));
    final face = tester.widget<TarotFaceArt>(find.byType(TarotFaceArt));
    expect(
      find.descendant(of: entry(0), matching: find.byType(TarotFaceArt)),
      findsOneWidget,
    );
    expect(find.image(TarotFaceArt.imageFor(face.cardId)), findsOneWidget);
    expect(
      find.ancestor(
        of: find.image(TarotFaceArt.imageFor(face.cardId)),
        matching: find.byType(ColorFiltered),
      ),
      findsNothing,
    );
    final currentTilt = tilt(1);
    await tester.pump(const Duration(milliseconds: 450));
    expect(tilt(1), isNot(closeTo(currentTilt, .02)));
    expect(reflection(1), findsOneWidget);
    expect(tilt(0), closeTo(0, .001));

    Finder method(String label) => find.descendant(
      of: find.byType(JovianTabDock),
      matching: find.text(label),
    );
    await tester.tap(method('六爻'));
    await tester.pumpAndSettle();
    await tester.tap(method('塔罗'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 380));
    expect(reflection(0), findsNothing);
    expect(reflection(1), findsOneWidget);
    final returnedTilt = tilt(1);
    await tester.pump(const Duration(milliseconds: 450));
    expect(tilt(1), isNot(closeTo(returnedTilt, .02)));
    for (final index in [1, 2]) {
      await tester.ensureVisible(entry(index));
      await tester.tap(entry(index));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(reflection(index), findsNothing);
      expect(tilt(index), closeTo(0, .001));
    }
    await tester.pumpAndSettle();
    expect(hint, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('archived report starts with all tarot faces showing', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = DivinationServiceFixture()..failReport = false;
    final online = service.connect(DivinationRecoveryFixture());
    addTearDown(online.dispose);
    await online.start(divinationFixtureDetails, automatic: true);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: false),
          child: child!,
        ),
        home: Scaffold(
          body: ReadingReportDialog(
            reading: online.reading!,
            revealTarotOnOpen: true,
          ),
        ),
      ),
    );

    final cards = find.byType(TarotTurningCard);
    expect(cards, findsNWidgets(3));
    for (final widget in tester.widgetList<TarotTurningCard>(cards)) {
      final id = widget.card.face.card.id;
      final art = find.descendant(
        of: find.byWidget(widget),
        matching: find.byType(TarotFaceArt),
      );
      expect(tester.widget<TarotFaceArt>(art).cardId, id);
      final images = tester.widgetList<Image>(
        find.descendant(of: art, matching: find.byType(Image)),
      );
      expect(images.map((image) => image.image), [
        AssetImage('src/features/divination/assets/tarot/blue/$id.webp'),
      ]);
    }
    expect(find.text('轻触牌面翻开牌'), findsNothing);
    await tester.pump(const Duration(milliseconds: 430));
    for (final index in [0, 1, 2]) {
      expect(
        find.byKey(ValueKey(('report-tarot-reflection', index))),
        findsNothing,
      );
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
