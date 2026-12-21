import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/daily_entry_icon.dart';
import '../src/features/divination/view/reading_journal.dart';
import '../src/features/divination/view/reading_report.dart';
import '../src/features/divination/view/reading_report_dialog.dart';
import '../src/features/divination/view/ritual/tarot_deck.dart';
import '../src/features/divination/view/tarot_cards.dart';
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
      expect(backing, const Color(0x40ffffff));
      final glass = find.descendant(
        of: lens,
        matching: find.byType(TabLensGlass),
      );
      final tint = tester.widget<TabLensGlass>(glass).tint;
      expect(tint, const Color(0x52ba8d65));
      final paper = find.byType(JournalPaper);
      expect(
        tester.getSize(paper),
        tester.getSize(find.image(JournalPaper.tarotPaper)),
      );
      double liuyaoOpacity() => tester
          .widget<Image>(find.image(JournalPaper.liuyaoPaper))
          .opacity!
          .value;
      expect(liuyaoOpacity(), 0);
      final icons = dock().destinations.map((tab) => tab.icon);
      expect(icons, everyElement(isA<DailyEntryIcon>()));
      expect(icons.cast<DailyEntryIcon>().map((icon) => icon.shape), [
        TabGlyphShape.oracle,
        TabGlyphShape.liuyao,
      ]);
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
      expect(liuyaoOpacity(), closeTo(.5, .01));
      expect(tester.getCenter(lens).dx, closeTo(halfway.dx, 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(pages.page, closeTo(.5, .01));
      await cancelled.cancel();
      await tester.pumpAndSettle();
      expect(pages.page, 0);
      expect(liuyaoOpacity(), 0);
      expect(dock().selected, 0);

      final drag = await tester.startGesture(tarot);
      await drag.moveTo(Offset.lerp(tarot, lines, .76)!);
      await tester.pump();
      expect(pages.page, closeTo(.76, .01));
      await drag.up();
      await tester.pumpAndSettle();
      expect(pages.page, 1);
      expect(dock().selected, 1);
      expect(liuyaoOpacity(), 1);
      expect(tester.widget<TabLensGlass>(glass).tint, tint);
      await tester.drag(viewer, const Offset(258, 0));
      await tester.pumpAndSettle();
      expect(dock().selected, 0);
      expect(liuyaoOpacity(), 0);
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
        tarotFaceImage,
        AssetImage('src/features/divination/assets/tarot/$id.jpg'),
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
