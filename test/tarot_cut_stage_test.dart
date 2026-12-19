import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/tarot_cut_stage.dart';

final target = find.byKey(const ValueKey('tarot-cut-pile'));
final surface = find.byKey(const ValueKey('tarot-cut'));

// The textured top and the paper edge share one silhouette for each packet.
class _StageRecording extends TestRecordingCanvas {
  final stacks = <Rect>[];
  final blade = <(Offset, Offset)>[];
  final paperClips = <Path>[];
  final bladeWidths = <double>[];

  @override
  void clipPath(Path path, {bool doAntiAlias = true}) {
    paperClips.add(path);
  }

  @override
  void drawPath(Path path, Paint paint) {
    if (paint.shader != null && paint.style == PaintingStyle.fill) {
      stacks.add(path.getBounds());
    }
  }

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) {
    if (paint.strokeCap == StrokeCap.round) {
      blade.add((p1, p2));
      bladeWidths.add(paint.strokeWidth);
    }
  }
}

Offset onPaper(WidgetTester tester, double fraction, {double dx = 0}) {
  final drawing = record(tester);
  final side = drawing.paperClips.single;
  final box = side.getBounds();
  final x = drawing.stacks.last.center.dx + dx;
  final paper = [
    for (double y = box.top; y < box.bottom; y += .1)
      if (side.contains(Offset(x, y))) y,
  ];
  return Offset(x, paper.first + fraction * (paper.last - paper.first));
}

void checkBlade(WidgetTester tester, [Offset? pointer]) {
  final drawing = record(tester);
  final (left, right) = drawing.blade.last;
  final paper = drawing.paperClips.single;
  final deck = drawing.stacks.last;
  expect(
    paper.contains(deck.topCenter + Offset(0, deck.height * .25)),
    isFalse,
  );
  for (final t in [.1, .5, .9]) {
    expect(paper.contains(Offset.lerp(left, right, t)!), isTrue);
  }
  final slope = (right.dy - left.dy) / (right.dx - left.dx);
  expect(slope, inExclusiveRange(.02, .09));
  if (pointer != null) {
    expect(left.dy + (pointer.dx - left.dx) * slope, closeTo(pointer.dy, .75));
  }
}

_StageRecording record(WidgetTester tester) {
  final painter = tester.widget<CustomPaint>(surface).painter!;
  final recorder = _StageRecording();
  painter.paint(recorder, tester.getSize(surface));
  return recorder;
}

Future<void> mount(
  WidgetTester tester,
  TarotCutStage stage, {
  bool reduce = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 646);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
            child: stage,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void checkLayout(WidgetTester tester, int count) {
  final size = tester.getSize(surface);
  final stacks = record(tester).stacks;
  expect(stacks, hasLength(count));
  for (final stack in stacks) {
    expect(
      (Offset.zero & size).contains(stack.topLeft),
      isTrue,
      reason: '$size, $stack',
    );
    expect(
      (Offset.zero & size).contains(stack.bottomRight),
      isTrue,
      reason: '$size, $stack',
    );
  }
  for (int i = 1; i < stacks.length; i++) {
    expect(
      stacks[i].bottom,
      lessThan(stacks[i - 1].top),
      reason: '$size, $stacks',
    );
  }
}

void main() {
  test(
    'the upper stack goes onto the middle, then both go onto the bottom',
    () {
      final deck = List.generate(78, (i) => i);
      final order = tarotCutOrder(deck, [18, 33, 27]);
      expect(order, [
        ...deck.sublist(33, 60).reversed,
        ...deck.sublist(0, 33).reversed,
        ...deck.sublist(60).reversed,
      ]);
      expect(order.toSet(), hasLength(78));
    },
  );

  testWidgets(
    'mouse blade follows the pointer and leaves with it; only the far pile takes the second cut',
    (tester) async {
      final key = GlobalKey<TarotCutStageState>();
      await mount(tester, TarotCutStage(key: key));
      final rect = tester.getRect(target);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(4, 4));
      addTearDown(mouse.removePointer);
      expect(record(tester).blade, isEmpty);
      await mouse.moveTo(rect.center - const Offset(0, 32));
      await tester.pumpAndSettle();
      checkBlade(tester, onPaper(tester, .5));
      for (final dx in [-85.0, 95.0]) {
        final here = onPaper(tester, dx < 0 ? .27 : .72, dx: dx);
        await mouse.moveTo(here);
        await tester.pumpAndSettle();
        final region = find
            .ancestor(of: target, matching: find.byType(MouseRegion))
            .first;
        expect(
          tester.widget<MouseRegion>(region).cursor,
          SystemMouseCursors.click,
        );
        checkBlade(tester, here);
        final (l, r) = record(tester).blade.last;
        await mouse.moveTo(Offset.lerp(l, r, .19)!);
        await tester.pumpAndSettle();
        final (sameLeft, sameRight) = record(tester).blade.last;
        expect(sameLeft.dy, closeTo(l.dy, .01));
        expect(sameRight.dy, closeTo(r.dy, .01));
      }
      await mouse.moveTo(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(record(tester).blade, isEmpty);
      await mouse.down(rect.center);
      await tester.pump();
      final release = onPaper(tester, 58 / 78);
      await mouse.moveTo(release);
      await mouse.up();
      await tester.pumpAndSettle();
      final state = key.currentState!;
      expect(state.piles, [20, 58]);
      checkLayout(tester, 2);
      await mouse.moveTo(tester.getCenter(target) - const Offset(0, 10));
      await tester.pumpAndSettle();
      checkBlade(tester);
      final upper = onPaper(tester, .43, dx: -40);
      await mouse.moveTo(upper);
      await tester.pumpAndSettle();
      checkBlade(tester, upper);
      await tester.tapAt(record(tester).stacks.first.center);
      await tester.pumpAndSettle();
      expect(state.phase, TarotCutPhase.ready2);
      expect(state.piles, [20, 58]);
    },
  );

  testWidgets(
    'moving the second stack under a parked mouse keeps the hint visible',
    (tester) async {
      const guide = ValueKey('test-cut-guide');
      await mount(
        tester,
        const TarotCutStage(guide: SizedBox.expand(key: guide)),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(4, 4));
      addTearDown(mouse.removePointer);
      final center = tester.getCenter(target);
      await mouse.down(center);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(record(tester).stacks, hasLength(2));
      expect(find.byKey(guide), findsOneWidget);
      expect(record(tester).blade, isEmpty);
      await mouse.moveTo(center + const Offset(1, 0));
      await tester.pump();
      expect(find.byKey(guide), findsNothing);
      checkBlade(tester);
    },
  );

  testWidgets(
    'first cut arrow spans the visible paper at its horizontal position',
    (tester) async {
      const guide = ValueKey('test-slide-guide');
      for (final count in [24, 78]) {
        await mount(
          tester,
          TarotCutStage(
            key: UniqueKey(),
            cardCount: count,
            guide: const SizedBox.expand(key: guide),
          ),
        );
        for (final size in const [
          Size(320, 372),
          Size(390, 646),
          Size(560, 197),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          final arrow = tester.getRect(find.byKey(guide));
          final touch = await tester.startGesture(arrow.center);
          await tester.pump();
          final paper = record(tester).paperClips.single;
          const delta = Offset(0, .5);
          expect(paper.contains(arrow.topCenter - delta), isFalse);
          expect(paper.contains(arrow.topCenter + delta), isTrue);
          expect(paper.contains(arrow.bottomCenter - delta), isTrue);
          expect(paper.contains(arrow.bottomCenter + delta), isFalse);
          await touch.cancel();
          await tester.pumpAndSettle();
        }
      }
    },
  );

  testWidgets(
    'second cut hint lands on the actual paper seam at each stack thickness',
    (tester) async {
      const guide = ValueKey('test-cut-guide');
      for (final count in [12, 39, 72]) {
        final key = GlobalKey<TarotCutStageState>();
        await mount(
          tester,
          TarotCutStage(
            key: key,
            initialPiles: [78 - count, count],
            guide: const SizedBox.expand(key: guide),
          ),
        );
        final tip = tester.getCenter(find.byKey(guide));
        final finger = await tester.startGesture(tip);
        await tester.pump();
        expect(record(tester).paperClips.single.contains(tip), isTrue);
        checkBlade(tester, tip);
        await finger.up();
        await tester.pumpAndSettle();
        expect(key.currentState!.piles, [
          count ~/ 2,
          78 - count,
          (count / 2).round(),
        ]);
      }
    },
  );

  testWidgets(
    'touch aims from the middle, slides by card, cancels sideways and flashes only on paper',
    (tester) async {
      final key = GlobalKey<TarotCutStageState>();
      await mount(tester, TarotCutStage(key: key));
      final state = key.currentState!;
      for (final second in [false, true]) {
        final rect = tester.getRect(target);
        final back = rect.topCenter + Offset(0, rect.height * .23);
        final original = state.piles;
        final cancel = await tester.startGesture(
          rect.bottomCenter - Offset(0, rect.height * .14),
        );
        await tester.pump();
        checkBlade(tester, onPaper(tester, .5));
        final middle = record(tester).blade.last;
        await cancel.moveTo(
          Offset(second ? rect.left - 8 : rect.right + 8, rect.center.dy),
        );
        await tester.pump();
        expect(record(tester).blade, isEmpty);
        await cancel.up();
        await tester.pumpAndSettle();
        expect(state.piles, original);
        expect(state.phase, second ? TarotCutPhase.ready2 : TarotCutPhase.idle);

        final finger = await tester.startGesture(back);
        await tester.pump();
        expect(record(tester).blade.last, middle);
        await finger.moveBy(const Offset(0, -12));
        await tester.pump();
        expect(record(tester).blade.last.$1.dy, lessThan(middle.$1.dy));
        await finger.moveTo(back + const Offset(0, 12.5));
        await tester.pump();
        final selected = record(tester);
        expect(selected.blade.last.$1.dy, greaterThan(middle.$1.dy));
        checkBlade(tester);
        state.autoCut();
        expect(state.piles, original);
        await finger.up();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        final flash = record(tester);
        expect(flash.blade.last, selected.blade.last);
        expect(flash.bladeWidths.last, greaterThan(selected.bladeWidths.last));
        checkBlade(tester);
        await tester.pump(const Duration(milliseconds: 70));
        expect(record(tester).blade, isEmpty);
        await tester.pumpAndSettle();
        expect(state.piles, second ? [27, 34, 17] : [34, 44]);
      }
      expect(state.phase, TarotCutPhase.done);
    },
  );

  testWidgets(
    'auto cut chooses two legal positions, shows each blade and blocks extra taps',
    (tester) async {
      final key = GlobalKey<TarotCutStageState>();
      final calls = <List<int>>[];
      await mount(tester, TarotCutStage(key: key, onCutComplete: calls.add));
      final state = key.currentState!;
      final point = tester.getCenter(target);
      state.autoCut();
      await tester.pump();
      for (final phase in [TarotCutPhase.cutting1, TarotCutPhase.cutting2]) {
        expect(state.phase, phase);
        expect(target, findsNothing);
        final split = state.piles;
        state.autoCut();
        await tester.tapAt(point);
        await tester.pump(const Duration(milliseconds: 190));
        expect(state.piles, split);
        expect(split.every((n) => n >= 6), isTrue);
        expect(split.reduce((a, b) => a + b), 78);
        final (l, r) = record(tester).blade.last;
        expect(l.dy, lessThan(r.dy));
        checkBlade(tester);
        await tester.pump(const Duration(milliseconds: 591));
      }
      expect(calls, isEmpty);
      await tester.pumpAndSettle();
      expect(calls, [state.piles]);
      expect(state.phase, TarotCutPhase.done);
      expect(target, findsOneWidget);
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(state.phase, TarotCutPhase.ready2);
      expect(state.piles, [39, 39]);
      state.autoCut();
      expect(state.phase, TarotCutPhase.resetting);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 601));
      expect(state.phase, TarotCutPhase.cutting1);
      await tester.pumpAndSettle();
      expect(calls, hasLength(2));
      final [bottom, middle, top] = calls.last;
      expect(middle, isNot(39));
      expect(middle + top, isNot(39));
      expect(bottom + middle + top, 78);
      expect(calls.last.every((count) => count >= 6), isTrue);
      expect(state.phase, TarotCutPhase.done);
    },
  );

  testWidgets(
    'consecutive auto cuts move the first seam even after reset or a new deal',
    (tester) async {
      final completed = <List<int>>[];
      Future<TarotCutStageState> deal() async {
        final key = GlobalKey<TarotCutStageState>();
        await mount(
          tester,
          TarotCutStage(key: key, onCutComplete: completed.add),
          reduce: true,
        );
        return key.currentState!;
      }

      var state = await deal();
      for (var round = 0; round < 100; round++) {
        if (round == 30) {
          state.reset();
          await tester.pumpAndSettle();
        }
        if (round == 60) state = await deal();
        state.autoCut();
        expect(state.phase, TarotCutPhase.cutting1);
        final first = state.piles.first;
        if (completed.isNotEmpty) {
          expect((first - completed.last[1]).abs(), greaterThanOrEqualTo(6));
        }
        await tester.pumpAndSettle();
        expect(completed, hasLength(round + 1));
        expect(completed.last[1], first);
        expect(completed.last.reduce((a, b) => a + b), 78);
        expect(completed.last, everyElement(greaterThanOrEqualTo(6)));
      }
    },
  );

  testWidgets(
    'short decks always change the first cut when another seam is legal',
    (tester) async {
      final key = GlobalKey<TarotCutStageState>();
      await mount(
        tester,
        TarotCutStage(key: key, cardCount: 19, initialPiles: const [6, 6, 7]),
        reduce: true,
      );
      final state = key.currentState!;
      for (final expected in [7, 6, 7, 6]) {
        state.autoCut();
        await tester.pumpAndSettle();
        expect(state.piles[1], expected);
      }
    },
  );

  testWidgets(
    'the minimum size deck can auto cut repeatedly with reduced motion',
    (tester) async {
      final key = GlobalKey<TarotCutStageState>();
      final calls = <List<int>>[];
      await mount(
        tester,
        TarotCutStage(key: key, cardCount: 18, onCutComplete: calls.add),
        reduce: true,
      );
      for (var round = 1; round <= 3; round++) {
        key.currentState!.autoCut();
        await tester.pumpAndSettle();
        expect(calls, hasLength(round));
        expect(calls.last, [6, 6, 6]);
        expect(key.currentState!.phase, TarotCutPhase.done);
      }
    },
  );

  testWidgets(
    'the second cut fills the centre, then the camera holds on the middle stack during assembly',
    (tester) async {
      final key = GlobalKey<TarotCutStageState>();
      final calls = <List<int>>[];
      await mount(tester, TarotCutStage(key: key, onCutComplete: calls.add));
      final initial = record(tester).stacks.single;
      await tester.tap(target);
      final size = tester.getSize(surface);
      final center = size.center(Offset.zero);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 265));
      final moving = record(tester).stacks;
      expect(moving, hasLength(2));
      expect(moving.first.center.dy, greaterThan(center.dy + 60));
      expect((moving.last.center.dy - center.dy).abs(), lessThan(70));
      await tester.pump(const Duration(milliseconds: 155));
      final atTouchdown = record(tester).stacks;
      expect((atTouchdown.last.center - center).distance, lessThan(3));
      // The controller completes on the first frame past the 560 ms cut.
      await tester.pump(const Duration(milliseconds: 141));
      expect(key.currentState!.phase, TarotCutPhase.ready2);
      final first = record(tester).stacks;
      expect(first, atTouchdown);
      expect(first.last.bottom, lessThan(first.first.top));
      expect((first.last.center - center).distance, lessThan(3));
      expect(first.last.width, greaterThan(size.width * .8));
      expect(tester.getRect(target), first.last);
      await tester.tap(target);
      await tester.pump();
      expect(record(tester).stacks.last, first.last);
      await tester.pump(const Duration(milliseconds: 420));
      // The moving packet is painted last. Compare by table position when
      // the top packet takes over for the first gathering movement.
      final landed = record(tester).stacks
        ..sort((a, b) => b.center.dy.compareTo(a.center.dy));
      expect((landed[1].center - center).distance, lessThan(3));
      await tester.pump(const Duration(milliseconds: 141));
      expect(key.currentState!.phase, TarotCutPhase.gathering);
      checkLayout(tester, 3);
      final three = record(tester).stacks;
      expect(three, landed);
      await tester.tapAt(three.last.center);
      await tester.pump(const Duration(milliseconds: 280));
      final two = record(tester).stacks;
      expect(two, hasLength(2));
      expect(two.first, three.first);
      expect(two.last.bottom, closeTo(three[1].bottom, 1));
      // Sample just past the second placement, before the return gains speed.
      await tester.pump(const Duration(milliseconds: 221));
      final combined = record(tester).stacks.single;
      expect(combined.bottom, closeTo(three.first.bottom, 1));
      // Both placements and the return to centre take 680 ms in total.
      await tester.pump(const Duration(milliseconds: 178));
      expect(calls, isEmpty);
      await tester.pump(const Duration(milliseconds: 2));
      expect(key.currentState!.phase, TarotCutPhase.done);
      await tester.pumpAndSettle();
      expect(record(tester).stacks.single, initial);
      expect(calls, hasLength(1));
    },
  );

  testWidgets(
    'two touch cuts conserve cards, lock the camera moves and reset once',
    (tester) async {
      final key = GlobalKey<TarotCutStageState>();
      final phases = <TarotCutPhase>[];
      final completed = <List<int>>[];
      int impacts = 0;
      await mount(
        tester,
        TarotCutStage(
          key: key,
          onPhaseChange: phases.add,
          onLand: () => impacts++,
          onCutComplete: completed.add,
        ),
      );
      final state = key.currentState!;
      for (final dy in [-125.0, 125.0]) {
        final rect = tester.getRect(target);
        final hit = rect.center;
        final finger = await tester.startGesture(hit);
        await finger.moveBy(Offset(0, dy));
        await tester.pump();
        checkBlade(tester);
        await finger.up();
        await tester.pump();
        expect(state.piles.fold<int>(0, (n, v) => n + v), 78);
        expect(state.piles.every((n) => n >= 6), isTrue);
        await tester.tapAt(hit);
        await tester.pump(const Duration(milliseconds: 330));
        await tester.tapAt(hit);
        expect(target, findsNothing);
        await tester.pumpAndSettle();
        checkLayout(tester, state.phase == TarotCutPhase.done ? 1 : 2);
      }
      expect(impacts, 2);
      expect(completed, [
        [6, 66, 6],
      ]);
      expect(phases, [
        TarotCutPhase.cutting1,
        TarotCutPhase.ready2,
        TarotCutPhase.cutting2,
        TarotCutPhase.gathering,
        TarotCutPhase.done,
      ]);
      state.reset();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 599));
      expect(state.phase, TarotCutPhase.resetting);
      // The controller reports completion on the first frame after 600ms.
      await tester.pump(const Duration(milliseconds: 16));
      expect(state.phase, TarotCutPhase.idle);
      expect(state.piles, [78]);
      expect(completed, hasLength(1));
      checkLayout(tester, 1);
      await tester.drag(target, const Offset(0, 125));
      await tester.pumpAndSettle();
      expect(state.piles, [6, 72]);
      await tester.drag(target, const Offset(0, -125));
      await tester.pumpAndSettle();
      expect(completed.last, [6, 6, 66]);
      checkLayout(tester, 1);
    },
  );

  testWidgets('very unequal packets stay visible in portrait and landscape', (
    tester,
  ) async {
    for (final piles in const <List<int>>[
      [],
      [6, 72],
      [66, 12],
      [6, 6, 66],
      [6, 66, 6],
      [66, 6, 6],
    ]) {
      await mount(tester, TarotCutStage(key: UniqueKey(), initialPiles: piles));
      for (final size in const [
        Size(320, 372),
        Size(390, 646),
        Size(430, 750),
        Size(560, 197),
        Size(280, 650),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        checkLayout(tester, piles.length == 2 ? 2 : 1);
        if (piles.length == 2) {
          final delta = tester.getCenter(target) - size.center(Offset.zero);
          expect(delta.distance, lessThan(3), reason: '$size, $piles');
        }
      }
    }
  });

  testWidgets(
    'on a short screen the camera waits for the near stack during reset',
    (tester) async {
      for (final piles in const [
        [6, 72],
        [66, 6, 6],
      ]) {
        final key = GlobalKey<TarotCutStageState>();
        await mount(tester, TarotCutStage(key: key, initialPiles: piles));
        tester.view.physicalSize = const Size(320, 372);
        await tester.pumpAndSettle();
        key.currentState!.reset();
        await tester.pump();
        for (int i = 0; i < 25; i++) {
          await tester.pump(const Duration(milliseconds: 25));
          final viewport = Offset.zero & tester.getSize(surface);
          for (final stack in record(tester).stacks) {
            expect(viewport.contains(stack.topLeft), isTrue);
            expect(viewport.contains(stack.bottomRight), isTrue);
          }
        }
        expect(key.currentState!.phase, TarotCutPhase.idle);
      }
    },
  );

  testWidgets(
    'reduced motion and keyboard complete both cuts with a smaller deck',
    (tester) async {
      final key = GlobalKey<TarotCutStageState>();
      await mount(tester, TarotCutStage(key: key, cardCount: 24), reduce: true);
      for (int i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();
        expect(
          key.currentState!.phase,
          i == 0 ? TarotCutPhase.ready2 : TarotCutPhase.done,
        );
      }
      expect(key.currentState!.piles, [7, 11, 6]);
    },
  );
}
