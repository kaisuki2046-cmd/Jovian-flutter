import 'dart:async';

import 'package:flutter/gestures.dart'
    show PointerScrollEvent, PointerScaleEvent;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/features/divination/view/ritual/tarot_deck.dart';
import '../src/features/divination/view/ritual/local_tarot.dart';
import '../src/ui/swipe_back.dart';
import '../src/features/divination/view/ritual/tarot_preparation.dart';
import '../src/ui/interface_language.dart';
import 'support/divination_service_fixture.dart';
import 'support/tarot_gestures.dart';

// Record card centres and angles in paint order, without loading textures.
class _DeckCanvas extends TestRecordingCanvas {
  Offset position = Offset.zero;
  final centers = <Offset>[];
  final angles = <double>[];

  @override
  void translate(double dx, double dy) => position = Offset(dx, dy);

  @override
  void rotate(double radians) {
    // A packet's shadow uses the same transform as its outside card.
    if (centers.isNotEmpty &&
        centers.last == position &&
        angles.last == radians)
      return;
    centers.add(position);
    angles.add(radians);
  }

  Iterable<double> get gaps sync* {
    for (var i = 1; i < angles.length; i++) {
      yield angles[i] - angles[i - 1];
    }
  }
}

_DeckCanvas _frame(WidgetTester tester, Finder table) {
  final surface = find
      .descendant(of: table, matching: find.byType(CustomPaint))
      .first;
  final canvas = _DeckCanvas();
  tester
      .widget<CustomPaint>(surface)
      .painter!
      .paint(canvas, tester.getSize(surface));
  expect(canvas.centers, hasLength(78));
  return canvas;
}

void main() {
  testWidgets(
    'loose cards cross and the moving cut narrows before packets swap',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: LocalTarotEntry())),
      );
      await tester.tap(find.byKey(const ValueKey('try-tarot')));
      await tester.pumpAndSettle();
      final shuffle = find.byKey(const ValueKey('tarot-shuffle'));
      final cut = find.byKey(const ValueKey('tarot-cut'));
      final next = find.byKey(const ValueKey('tarot-next'));
      final before = _frame(tester, shuffle);
      final hand = await tester.startGesture(const Offset(260, 470));
      await hand.moveTo(const Offset(135, 400));
      await tester.pump(const Duration(milliseconds: 16));
      final after = _frame(tester, shuffle);
      // Rigid rotation preserves the distances between adjacent layers.
      final changing = <int>[
        for (int i = 1; i < 78; i++)
          if (((after.centers[i] - after.centers[i - 1]).distance -
                      (before.centers[i] - before.centers[i - 1]).distance)
                  .abs() >
              12)
            i,
      ];
      expect(changing.length, greaterThan(20));
      expect(tester.widget<InkWell>(next).onTap, isNull);
      await hand.up();
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 270));
      expect(shuffle, findsOneWidget);
      expect(next, findsNothing);
      await tester.pumpAndSettle();
      final arc = _frame(tester, cut);
      expect(arc.gaps.every((g) => g > 0 && g < .014), isTrue);
      expect(arc.angles.first, closeTo(-arc.angles.last, .00001));
      for (var i = 0; i < 39; i++) {
        final left = arc.centers[i], right = arc.centers[77 - i];
        expect(left.dx + right.dx, closeTo(390, .01));
        expect(left.dy, closeTo(right.dy, .01));
      }
      final finger = await tester.startGesture(const Offset(95, 435));
      await finger.moveTo(const Offset(165, 435));
      await tester.pump();
      final sweeping = _frame(tester, cut);
      await tester.pump(const Duration(milliseconds: 330));
      final resting = _frame(tester, cut);
      int openGaps(_DeckCanvas f) => f.gaps.where((g) => g > .022).length;
      expect(openGaps(sweeping), greaterThan(openGaps(resting)));
      expect(openGaps(resting), inInclusiveRange(1, 4));
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 510));
      final crossing = _frame(tester, cut);
      // The rear packet is painted first. Exactly one seam must reverse,
      // and the packets must overlap across a substantial part of this arc.
      final arcSweep = arc.angles.last - arc.angles.first;
      final overlap = crossing.gaps.where((g) => g < 0);
      expect(overlap, hasLength(1));
      expect(-overlap.single, greaterThan(arcSweep * .25));
      await tester.pumpAndSettle();
      expect(_frame(tester, cut).angles, arc.angles);
      expect(tester.widget<InkWell>(next).onTap, isNotNull);
    },
  );

  testWidgets('preparation announces each saved animation phase in English', (
    tester,
  ) async {
    for (final (elapsed, label) in [
      (0.0, 'Shuffling the deck…'),
      (.43, 'Spreading the cards…'),
      (.65, 'Cutting the deck…'),
      (.85, 'Gathering the cards…'),
      (.98, 'The deck is ready'),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [interfaceStringsDelegate],
          home: Center(
            child: SizedBox(
              width: 296,
              child: TarotDeckPreparation(
                key: ValueKey(elapsed),
                slotCount: 78,
                cutIndex: 39,
                seed: 7,
                initialProgress: elapsed,
                active: false,
                reducedMotion: false,
                progress: (_) {},
                finish: () {},
              ),
            ),
          ),
        ),
      );
      final status = find.byKey(const ValueKey('tarot-preparation-status'));
      final info = tester.widget<Semantics>(status).properties;
      expect(info.label, label);
      expect(info.liveRegion, isTrue);
      expect(info.onTap, isNotNull);
      expect(find.text(label), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'pauses at the server cut point and continues the same animation',
    (tester) async {
      var progress = 0.0;
      var finished = 0;
      Widget preparation({required bool active, double initial = 0}) =>
          MaterialApp(
            home: Material(
              child: Center(
                child: SizedBox(
                  width: 296,
                  child: TarotDeckPreparation(
                    slotCount: 78,
                    cutIndex: 39,
                    seed: 7,
                    initialProgress: initial,
                    active: active,
                    reducedMotion: false,
                    progress: (value) => progress = value,
                    finish: () => finished++,
                  ),
                ),
              ),
            ),
          );

      await tester.pumpWidget(preparation(active: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 890));
      expect(find.byKey(const ValueKey('tarot-cut-marker')), findsOneWidget);
      final paused = progress;
      await tester.pumpWidget(preparation(active: false));
      await tester.pump(const Duration(seconds: 2));
      expect(progress, paused);
      expect(finished, 0);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(preparation(active: true, initial: paused));
      expect(find.byKey(const ValueKey('tarot-cut-marker')), findsOneWidget);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(finished, 1);
      expect(progress, 1);
    },
  );

  testWidgets('tapping a shuffle skips the remaining animation only once', (
    tester,
  ) async {
    var finished = 0;
    var progress = 0.0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TarotDeckPreparation(
            slotCount: 78,
            cutIndex: null,
            seed: 33,
            initialProgress: 0,
            active: true,
            reducedMotion: false,
            progress: (value) => progress = value,
            finish: () => finished++,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(progress, inExclusiveRange(0, 1));
    expect(finished, 0);
    final stage = find.byKey(const ValueKey('tarot-preparation-stage'));
    await tester.tap(stage);
    expect(finished, 1);
    expect(progress, 1);
    await tester.tap(stage);
    await tester.pump(const Duration(seconds: 2));
    expect(finished, 1);
    expect(progress, 1);
  });

  for (final reject in [false, true]) {
    testWidgets(
      reject
          ? 'a rejected third draw releases the wheel before retry'
          : 'holds the third card at center before finishing the draw',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 660);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final service = DivinationServiceFixture()..failReport = false;
        final online = service.connect(DivinationRecoveryFixture());
        addTearDown(online.dispose);
        await online.start(divinationFixtureDetails, automatic: false);
        for (var toss = 0; toss < 6; toss++) {
          await online.toss();
        }
        await online.pick(37);
        await online.pick(38);

        var finished = 0;
        final reply = Completer<void>();
        if (reject) {
          service.pickReply = reply.future;
          service.failNextPick = true;
        }
        final changes = ValueNotifier(0);
        final subscription = online.changes.listen((_) => changes.value++);
        addTearDown(() async {
          await subscription.cancel();
          changes.dispose();
        });
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: GuideRitualDialog(
                  presentation: GuideRitualPresentation(),
                  changes: changes,
                  snapshot: () => online.reading?.snapshot,
                  busy: () => online.busy,
                  error: () => online.message,
                  retry: () => online.canRetry ? online.retry : null,
                  toss: () {},
                  choose: (slot) => unawaited(online.pick(slot)),
                  pause: () {},
                  onComplete: () => finished++,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 900));
        await tester.pump();

        final flight = find.byKey(const ValueKey('tarot-selected-back'));
        final reveal = find.text('翻开三张塔罗牌');
        final retry = find.text('重试仪式同步');
        await tester.tapAt(await wheelPoint(tester, 39));
        await tester.pump();
        expect(flight, findsOneWidget);
        expect(reveal, findsNothing);
        await tester.tapAt(const Offset(82, 465));
        await tester.pumpAndSettle();
        expect(
          service.calls.where((call) => call == 'POST /reading/pick'),
          hasLength(2),
        );
        expect(find.text('确定'), findsOneWidget);
        await tester.tap(find.text('确定'));
        await tester.pump();
        expect(
          service.calls.where((call) => call == 'POST /reading/pick'),
          hasLength(3),
        );
        expect(tester.getSize(flight).width, closeTo(320 * .66, 1));
        expect(reveal, findsNothing);
        if (reject) {
          expect(retry, findsNothing);
          reply.complete();
          await tester.pumpAndSettle();
          expect(retry, findsOneWidget);
          expect(reveal, findsNothing);
          expect(find.bySemanticsLabel('已选 2 / 3 张'), findsOneWidget);
          await tester.tap(retry);
          await tester.pumpAndSettle();
          final picks = [
            for (final (i, call) in service.calls.indexed)
              if (call == 'POST /reading/pick') service.transmitted[i],
          ];
          expect(picks, hasLength(4));
          expect(picks[2]['actionId'], picks[3]['actionId']);
          expect(picks[3]['slot'], 39);
        } else {
          await tester.pumpAndSettle();
        }
        expect(flight, findsNothing);
        expect(reveal, findsNothing);
        expect(find.bySemanticsLabel('翻开现状牌'), findsNothing);
        expect(finished, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('manual ritual goes straight from picking to tossing at 320dp', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = DivinationServiceFixture()..failReport = false;
    final online = service.connect(DivinationRecoveryFixture());
    addTearDown(online.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: GuideForm(online: online),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '我这次面试后续会怎样？');
    await tester.pump();
    await tester.tap(find.byTooltip('发送消息'));
    await tester.pumpAndSettle();
    final surface = find.byKey(const ValueKey('guide-ritual-surface'));
    final bounds = tester.getRect(surface);
    expect(bounds, const Rect.fromLTWH(0, 0, 320, 568));
    final toss = find.byKey(const ValueKey('coin-ritual-toss-button'));
    expect(toss, findsNothing);

    await prepareTarot(tester);
    expect(find.bySemanticsLabel(RegExp('选取第一张牌')), findsOneWidget);
    expect(find.bySemanticsLabel('78 张塔罗牌阵'), findsOneWidget);
    final card40 = find.byKey(const ValueKey('tarot-slot-39'));
    final point = await wheelPoint(tester, 39);
    expect(card40, findsOneWidget);
    expect(service.calls, isNot(contains('POST /reading/pick')));
    await tester.tapAt(point);
    await confirmTarot(tester);
    expect(card40, findsNothing);
    expect(find.bySemanticsLabel('已选 1 / 3 张'), findsOneWidget);
    await tester.tap(find.byTooltip('暂停仪式'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('继续本次仪式'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('已选 1 / 3 张'), findsOneWidget);
    expect(card40, findsNothing);
    expect(find.bySemanticsLabel('77 张塔罗牌阵'), findsOneWidget);
    for (final slot in [36, 37]) {
      await tester.tapAt(await wheelPoint(tester, slot));
      await confirmTarot(tester);
    }
    final picks = [
      for (final (index, call) in service.calls.indexed)
        if (call == 'POST /reading/pick') service.transmitted[index]['slot'],
    ];
    expect(picks, [39, 36, 37]);
    expect(find.text('第 1 步 · 塔罗翻牌'), findsNothing);
    expect(find.bySemanticsLabel('翻开现状牌'), findsNothing);
    expect(find.textContaining('六爻卜卦结果'), findsNothing);
    expect(toss.hitTestable(), findsOneWidget);
    expect(service.calls, isNot(contains('POST /reading/toss')));
    expect(service.calls, isNot(contains('POST /reading/report')));
    expect(find.text('第 2 步 · 六爻起卦'), findsNothing);
    final castTitle = find.text('投掷铜钱');
    expect(tester.widget<Text>(castTitle).textAlign, TextAlign.center);
    expect(
      tester.getCenter(castTitle).dx,
      closeTo(
        tester.getCenter(find.byKey(const ValueKey('guide-ritual-dialog'))).dx,
        0.1,
      ),
    );
    for (var index = 0; index < 6; index++) {
      expect(toss.hitTestable(), findsOneWidget);
      await tester.tap(toss);
      await tester.pumpAndSettle();
    }
    expect(find.text('翻开三张塔罗牌'), findsNothing);
    expect(find.byKey(const ValueKey('guide-ritual-dialog')), findsNothing);
    expect(find.byKey(const ValueKey('reading-report-dialog')), findsOneWidget);
    expect(find.text('塔罗对照报告。'), findsOneWidget);
    await tester.tap(find.text('梅花易数'));
    await tester.pumpAndSettle();
    expect(find.text('梅花取数来自三次抽牌的点击时刻。'), findsOneWidget);
    expect(
      service.calls.where((call) => call == 'POST /reading/toss'),
      hasLength(6),
    );
    expect(
      service.calls.where((call) => call == 'POST /reading/pick'),
      hasLength(3),
    );
    expect(service.calls.last, 'POST /reading/report');
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(320, 568), const Size(390, 844)]) {
    testWidgets(
      'manual shuffle and cut survive retry, pause and right swipes at $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        int back = 0;
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) =>
                SwipeBack(onBack: () => back++, child: child!),
            home: const Scaffold(body: LocalTarotEntry()),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('try-tarot')));
        await tester.pumpAndSettle();
        final shuffle = find.byKey(const ValueKey('tarot-shuffle'));
        final cut = find.byKey(const ValueKey('tarot-cut'));
        final repeat = find.byKey(const ValueKey('tarot-repeat'));
        final next = find.byKey(const ValueKey('tarot-next'));
        bool enabled() => tester.widget<InkWell>(next).onTap != null;
        expect(shuffle, findsOneWidget);
        expect(enabled(), isTrue);
        await tester.pump(const Duration(seconds: 4));
        expect(find.text('洗牌'), findsOneWidget);
        final center = tester.getCenter(shuffle);
        final delta = Offset(size.width * .35, 0);
        Future<void> stir(double direction) async {
          final g = await tester.startGesture(center - delta * direction);
          for (int i = 1; i <= 14; i++) {
            await g.moveTo(
              center +
                  Offset.fromDirection(
                    3.141592653589793 + i * .23,
                    delta.dx * direction,
                  ),
            );
            await tester.pump(const Duration(milliseconds: 16));
          }
          await g.up();
        }

        await stir(1);
        await tester.pumpAndSettle();
        expect(back, 0);
        expect(enabled(), isTrue);
        await tester.tap(repeat);
        await tester.pump();
        expect(enabled(), isFalse);
        await tester.pumpAndSettle();
        expect(enabled(), isTrue);
        await stir(-1);
        await tester.pumpAndSettle();
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(cut, findsOneWidget);
        expect(enabled(), isTrue);
        final finger = await tester.startGesture(center - delta);
        await finger.moveTo(center + delta);
        await tester.pump();
        expect(enabled(), isFalse);
        await finger.up();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 405));
        expect(enabled(), isFalse);
        await tester.pumpAndSettle();
        expect(enabled(), isTrue);
        expect(back, 0);
        await tester.tap(repeat);
        await tester.pump();
        expect(enabled(), isFalse);
        await tester.pumpAndSettle();
        expect(enabled(), isTrue);
        final cancelled = await tester.startGesture(center);
        await cancelled.cancel();
        await tester.pumpAndSettle();
        expect(enabled(), isTrue);
        await tester.tap(cut);
        await tester.pumpAndSettle();
        expect(enabled(), isTrue);
        await tester.tap(find.byTooltip('暂停仪式'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('继续抽牌'));
        await tester.pumpAndSettle();
        expect(cut, findsOneWidget);
        expect(enabled(), isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'wheel supports desktop zoom, pinch, rotation, resize and one selection per tap',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final service = DivinationServiceFixture()..failReport = false;
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await tester.pumpWidget(MaterialApp(home: GuideForm(online: online)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '我这次面试后续会怎样？');
      await tester.pump();
      await tester.tap(find.byTooltip('发送消息'));
      await tester.pumpAndSettle();
      await prepareTarot(tester);
      final wheel = find.byKey(const ValueKey('tarot-wheel'));
      final center = tester.getCenter(wheel);
      final zoomIn = find.byKey(const ValueKey('tarot-zoom-in'));
      final zoomOut = find.byKey(const ValueKey('tarot-zoom-out'));
      expect(zoomIn, findsOneWidget);
      expect(tester.widget<IconButton>(zoomOut).onPressed, isNull);
      await tester.tap(zoomIn);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(zoomIn).onPressed, isNull);
      expect(tester.widget<IconButton>(zoomOut).onPressed, isNotNull);
      await tester.tap(zoomOut);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(zoomIn).onPressed, isNotNull);
      expect(tester.widget<IconButton>(zoomOut).onPressed, isNull);
      expect(service.calls, isNot(contains('POST /reading/pick')));
      tester.binding.handlePointerEvent(
        PointerScrollEvent(
          position: center,
          scrollDelta: const Offset(0, -120),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(zoomIn).onPressed, isNull);
      tester.binding.handlePointerEvent(
        PointerScaleEvent(position: center, scale: .7),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(zoomOut).onPressed, isNull);
      final a = await tester.startGesture(center - const Offset(80, 50));
      final b = await tester.startGesture(center - const Offset(80, -50));
      await a.moveBy(const Offset(0, -30));
      await tester.pump();
      await b.moveBy(const Offset(0, 30));
      await tester.pump();
      await a.up();
      await b.up();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AnimatedOpacity>(
              find
                  .ancestor(
                    of: find.text('抽取第一张牌'),
                    matching: find.byType(AnimatedOpacity),
                  )
                  .first,
            )
            .opacity,
        0,
      );
      expect(find.bySemanticsLabel('78 张塔罗牌阵'), findsOneWidget);
      final first = find
          .byWidgetPredicate((w) => w.key.toString().contains('tarot-slot-'))
          .first;
      final key = tester.widget(first).key!;
      final before = tester.getCenter(first);
      await tester.dragFrom(center, const Offset(10, -92));
      await tester.pumpAndSettle();
      final after = find.byKey(key);
      if (after.evaluate().isNotEmpty)
        expect(tester.getCenter(after), isNot(before));
      expect(service.calls, isNot(contains('POST /reading/pick')));
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      expect(find.byTooltip('暂停仪式').hitTestable(), findsOneWidget);
      expect(wheel, findsOneWidget);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      await tester.tapAt(await wheelPoint(tester, 40));
      await tester.pump();
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 340));
      final flight = find.byKey(const ValueKey('tarot-selected-back'));
      expect(tester.getSize(flight).width, lessThan(390 * .36));
      expect(find.text('确定'), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.getSize(flight).width, closeTo(390 * .66, 1));
      expect(find.byType(TarotBackArt), findsOneWidget);
      expect(find.text('确定'), findsOneWidget);
      expect(find.text('换一张'), findsOneWidget);
      expect(service.calls, isNot(contains('POST /reading/pick')));
      await tester.tap(find.text('换一张'));
      await tester.pumpAndSettle();
      expect(flight, findsNothing);
      expect(find.bySemanticsLabel('78 张塔罗牌阵'), findsOneWidget);
      expect(service.calls, isNot(contains('POST /reading/pick')));
      await tester.tapAt(await wheelPoint(tester, 41));
      await confirmTarot(tester);
      expect(find.bySemanticsLabel('77 张塔罗牌阵'), findsOneWidget);
      expect(
        service.calls.where((call) => call == 'POST /reading/pick'),
        hasLength(1),
      );
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}
