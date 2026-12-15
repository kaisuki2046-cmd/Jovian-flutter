import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/ui/interface_language.dart';
import 'support/divination_service_fixture.dart';
import 'support/tarot_gestures.dart';

void main() {
  testWidgets('the narrow Tarot ritual localizes labels and reveal actions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 600);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final online = (DivinationServiceFixture()..failReport = false).connect(
      DivinationRecoveryFixture(),
    );
    addTearDown(online.dispose);
    await online.start(divinationFixtureDetails, automatic: false);
    for (var toss = 0; toss < 6; toss++) {
      await online.toss();
    }
    final changes = ValueNotifier(0);
    final subscription = online.changes.listen((_) => changes.value++);
    addTearDown(() async {
      await subscription.cancel();
      changes.dispose();
    });
    final revealed = <Set<int>>[];
    var paused = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [interfaceStringsDelegate],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: const TextScaler.linear(1.4),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: GuideRitualDialog(
              presentation: GuideRitualPresentation(),
              changes: changes,
              snapshot: () => online.reading?.snapshot,
              busy: () => online.busy,
              error: () => online.message,
              retry: () => null,
              toss: () {},
              choose: (slot) => unawaited(online.pick(slot)),
              pause: () => paused++,
              onRevealChanged: revealed.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shuffle'), findsOneWidget);
    await prepareTarot(tester);
    expect(find.bySemanticsLabel(RegExp('Three-card spread')), findsOneWidget);
    expect(find.text('Choose the first card'), findsOneWidget);
    expect(find.byTooltip('Pause ritual').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('78-card deck'), findsOneWidget);
    expect(find.bySemanticsLabel('Selected 0 / 3'), findsOneWidget);

    for (final (index, slot) in [40, 39, 38].indexed) {
      await wheelPoint(tester, slot - 1);
      final card = find.byKey(ValueKey('tarot-slot-${slot - 1}'));
      expect(
        tester.widget<Semantics>(card).properties.label,
        startsWith('Choose card '),
      );
      await tester.ensureVisible(card);
      tester.widget<Semantics>(card).properties.onTap!();
      await confirmTarot(tester);
      if (index == 0) {
        expect(find.text('Choose the second card'), findsOneWidget);
        expect(find.bySemanticsLabel('Selected 1 / 3'), findsOneWidget);
      }
    }
    expect(find.text('Reveal three Tarot cards'), findsOneWidget);
    final quickReading = find.text('Quick card reading');
    expect(quickReading, findsNothing);
    expect(find.text('Tap each card to reveal it'), findsOneWidget);
    final first = find.bySemanticsLabel('Reveal Present situation');
    await tester.ensureVisible(first);
    tester.widget<Semantics>(first).properties.onTap!();
    await tester.pumpAndSettle();
    expect(first, findsNothing);
    expect(revealed.single, {39});
    expect(quickReading, findsNothing);

    await revealRemainingTarot(tester, english: true);
    expect(revealed, [
      {39},
      {39, 38},
      {39, 38, 37},
    ]);
    expect(quickReading, findsNothing);
    expect(
      find.text(online.reading!.snapshot.tarotDraw!.cards.last.face.card.name),
      findsWidgets,
    );
    final reading = find.text('View reading');
    await tester.ensureVisible(reading);
    await continueTarotWithKeyboard(tester);
    expect(paused, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
