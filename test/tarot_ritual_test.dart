import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:jovian_divination/jovian_divination.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/features/divination/view/ritual/tarot_deck.dart';
import '../src/features/divination/view/ritual/tarot_fan_v2.dart';
import '../src/features/divination/view/ritual/tarot_fan_v2_layout.dart';
import '../src/features/divination/view/ritual/tarot_preparation.dart';
import '../src/ui/interface_language.dart';
import 'support/divination_service_fixture.dart';
import 'support/tarot_gestures.dart';

void main() {
  test('the right-side S stays continuous and keeps every card selectable', () {
    for (final size in const [
      Size(248, 400),
      Size(286, 480),
      Size(330, 660),
      Size(542, 680),
    ]) {
      final layout = TarotFanV2Layout.fit(size, capacity: 78);
      final start = layout.pointAt(0),
          middle = layout.pointAt(.5),
          end = layout.pointAt(1);
      expect(start.dx, greaterThan(size.width / 2));
      expect(end.dx, lessThan(middle.dx));
      expect(layout.pointAt(.25).dx, lessThan(middle.dx));
      expect(layout.pointAt(.75).dx, greaterThan(middle.dx));
      expect(start.dy, lessThan(end.dy));
      if (size.width <= 340) {
        for (var step = 1; step <= 100; step++) {
          expect(
            layout.pointAt(step / 100).dy,
            greaterThan(layout.pointAt((step - 1) / 100).dy),
          );
        }
      } else {
        expect(layout.pointAt(.09).dy, lessThan(start.dy));
        expect(layout.pointAt(.91).dy, greaterThan(end.dy));
      }
      var bends = 0;
      var previous = layout.outward(0);
      for (var step = 1; step <= 160; step++) {
        final normal = layout.outward(step / 160);
        // The curve changes direction smoothly through both turns.
        expect(
          previous.dx * normal.dx + previous.dy * normal.dy,
          greaterThan(.90),
        );
        if (previous.dy.isNegative != normal.dy.isNegative) bends++;
        previous = normal;
      }
      expect(bends, 2);
      expect(
        layout.height,
        closeTo(layout.width / tarotAspectRatio * 1.32, .01),
      );
      final alternate = TarotFanV2Layout.fit(size, capacity: 78, seed: 17);
      final reopened = TarotFanV2Layout.fit(size, capacity: 78, seed: 17);
      expect(alternate.pointAt(.28), isNot(layout.pointAt(.28)));
      expect(alternate.pointAt(.28), reopened.pointAt(.28));
      final idle = layout.units(78, 39, 0);
      final opened = layout.units(78, 39, 1);
      expect(opened.first, 0);
      expect(opened.last, 1);
      expect(opened[40] - opened[39], greaterThan(idle[40] - idle[39]));
      final first = layout.pose(0, idle.first, 0, 1);
      final last = layout.pose(77, idle.last, 0, 1);
      expect(first.width, greaterThan(layout.width));
      expect(last.width, layout.pose(77, idle.last, 0, 0).width);
      expect(last.width, lessThan(layout.width));
      for (var count = 78; count >= 75; count--) {
        final positions = layout.units(count, 0, 0);
        for (final (index, unit) in positions.indexed) {
          final point = layout.exposedPoint(index, positions);
          expect(
            layout.hit(point, positions),
            index,
            reason: '${size.width} px, card $index of $count',
          );
          final idle = layout.pose(index, unit, 0, 0);
          final preview = layout.pose(index, unit, index.toDouble(), 1);
          expect(idle.center, layout.pointAt(unit));
          final bounds = TarotFanV2Layout.bounds(preview);
          expect(layout.safe.inflate(.01).contains(bounds.topLeft), isTrue);
          expect(layout.safe.inflate(.01).contains(bounds.bottomRight), isTrue);
        }
      }
    }
  });

  test('different bends keep every card selectable on a narrow screen', () {
    for (var seed = 1; seed <= 12; seed++) {
      final layout = TarotFanV2Layout.fit(
        const Size(248, 400),
        capacity: 78,
        seed: seed,
      );
      final units = layout.units(78, 0, 0);
      for (var index = 0; index < units.length; index++) {
        expect(
          layout.hit(layout.exposedPoint(index, units), units),
          index,
          reason: 'Card $index with curve seed $seed',
        );
      }
    }
  });

  testWidgets('touch holds and slides to open gaps, then pulls one card', (
    tester,
  ) async {
    const size = Size(320, 480);
    final layout = TarotFanV2Layout.fit(size, capacity: 78);
    final units = layout.units(78, 0, 0);
    final chosen = <int>[];
    final fan = find.byType(TarotRitualFanV2);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox.fromSize(
            size: size,
            child: TarotRitualFanV2(
              layout: layout,
              held: const {},
              busy: false,
              reducedMotion: true,
              playEntrance: false,
              choose: (slot, _) => chosen.add(slot),
            ),
          ),
        ),
      ),
    );
    final origin = tester.getTopLeft(fan);
    Offset point(int index) => origin + layout.exposedPoint(index, units);
    double width(int slot) =>
        tester.getSize(find.byKey(ValueKey('tarot-slot-$slot'))).width;

    final finger = await tester.startGesture(point(22));
    await tester.pumpAndSettle();
    expect(width(22), greaterThan(layout.width));
    await tester.pump(const Duration(milliseconds: 600));
    expect(chosen, isEmpty);
    for (var index = 23; index <= 32; index++) {
      await finger.moveTo(point(index));
      await tester.pumpAndSettle();
    }
    expect(width(31), greaterThan(layout.width));
    expect(width(22), lessThan(layout.width * 1.01));
    await finger.moveTo(point(8));
    await tester.pumpAndSettle();
    final nearby = [for (var slot = 6; slot <= 10; slot++) width(slot)];
    expect(nearby.reduce(math.max), greaterThan(layout.width * 1.03));
    await finger.up();
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);

    final flash = find.byKey(const ValueKey('tarot-pull-flash'));
    final halfway = await tester.startGesture(point(26));
    await halfway.moveBy(layout.outward(units[26]) * (layout.height * .22));
    await tester.pump();
    expect(flash, findsNothing);
    await halfway.up();
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);

    final pull = await tester.startGesture(point(26));
    final draw = layout.outward(units[26]) * (layout.width * .60);
    await pull.moveBy(draw);
    await tester.pump();
    final card = find.byKey(const ValueKey('tarot-slot-26'));
    final transform = tester.widget<Transform>(
      find.descendant(of: card, matching: find.byType(Transform)).first,
    );
    expect(transform.transform.entry(0, 0), closeTo(1, .001));
    expect(transform.transform.entry(0, 1), closeTo(0, .001));
    expect(flash, findsOneWidget);
    expect(chosen, isEmpty);
    await pull.moveTo(point(26) + draw * .56);
    await tester.pump();
    expect(flash, findsOneWidget);
    await pull.up();
    await tester.pumpAndSettle();
    expect(chosen, [26]);

    final cancelled = await tester.startGesture(point(36));
    await cancelled.moveBy(layout.outward(units[36]) * (layout.width * .6));
    await tester.pump();
    expect(flash, findsOneWidget);
    await cancelled.cancel();
    await tester.pumpAndSettle();
    expect(chosen, [26]);
  });

  testWidgets('preparation announces each saved animation phase in English', (
    tester,
  ) async {
    for (final (elapsed, label) in [
      (0, 'Shuffling the deck…'),
      (1810, 'Gathering the cards…'),
      (2400, 'Spreading the cards…'),
      (3440, 'Cutting the deck…'),
      (5500, 'The deck is ready'),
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
                initialProgress: elapsed / 5700,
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
      expect(tester.widget<Text>(status).data, label);
      expect(
        find.ancestor(
          of: status,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.liveRegion == true,
          ),
        ),
        findsOneWidget,
      );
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
      await tester.pump(const Duration(milliseconds: 3440));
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

  for (final reject in [false, true]) {
    testWidgets(
      reject
          ? 'the third card returns before a retry is shown'
          : 'keeps the third card in the selected position before opening the reveal',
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
                  presentation: GuideRitualPresentation()..preparation = 1,
                  changes: changes,
                  snapshot: () => online.reading?.snapshot,
                  busy: () => online.busy,
                  error: () => online.message,
                  retry: () => online.canRetry ? online.retry : null,
                  toss: () {},
                  choose: (slot) => unawaited(online.pick(slot)),
                  pause: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final card = find.bySemanticsLabel('选取第 41 张牌');
        final flight = find.byKey(const ValueKey('tarot-card-flight'));
        final reveal = find.text('翻开三张塔罗牌');
        final retry = find.text('重试仪式同步');
        await dragTarotCard(tester, 40);
        expect(flight, findsOneWidget);
        expect(card, findsNothing);
        expect(reveal, findsNothing);
        final airborne = tester.getCenter(flight);
        await tester.pump(const Duration(milliseconds: 650));
        expect(tester.getCenter(flight).dx, lessThan(airborne.dx));
        expect(reveal, findsNothing);

        await tester.pump(const Duration(milliseconds: 1000));
        if (reject) {
          final landed = tester.getCenter(flight);
          await tester.pump(const Duration(milliseconds: 150));
          expect(tester.getCenter(flight), landed);
          expect(retry, findsNothing);
          reply.complete();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 80));
          expect(tester.getCenter(flight).dx, greaterThan(landed.dx));
          expect(retry, findsNothing);
          await tester.pump(const Duration(milliseconds: 250));
          await tester.pumpAndSettle();
          expect(flight, findsNothing);
          expect(card, findsOneWidget);
          expect(find.text('已选 2 / 3 张'), findsOneWidget);
          expect(retry, findsOneWidget);
          expect(reveal, findsNothing);

          await tester.tap(retry);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
          final picks = [
            for (final (index, call) in service.calls.indexed)
              if (call == 'POST /reading/pick') service.transmitted[index],
          ];
          expect(picks, hasLength(4));
          expect(picks[2]['actionId'], picks[3]['actionId']);
          expect(picks[3]['slot'], 40);
        } else {
          await tester.pump(const Duration(milliseconds: 250));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 220));
          expect(find.byKey(const ValueKey('tarot-handoff-0')), findsOneWidget);
          await tester.pump(const Duration(milliseconds: 800));
        }
        expect(flight, findsNothing);
        expect(reveal, findsOneWidget);
        expect(find.bySemanticsLabel('翻开趋势牌'), findsOneWidget);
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
    expect(find.text('选取第一张牌'), findsOneWidget);
    expect(find.byType(TarotDeckPreparation), findsNothing);
    expect(find.bySemanticsLabel('78 张塔罗牌阵'), findsOneWidget);
    final center = find.bySemanticsLabel('选取第 40 张牌');
    expect(center, findsOneWidget);
    final fan = find.byType(TarotRitualFanV2);
    final layout = tester.widget<TarotRitualFanV2>(fan).layout;
    final card = find.byKey(const ValueKey('tarot-slot-39'));
    final width = tester.getSize(card).width;
    final point =
        tester.getTopLeft(fan) +
        layout.exposedPoint(39, layout.units(78, 0, 0));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: point);
    await mouse.moveTo(point);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(tester.getSize(card).width, greaterThan(width));
    expect(service.calls, isNot(contains('POST /reading/pick')));
    await mouse.removePointer();
    await tester.pumpAndSettle();
    await dragTarotCard(tester, 39);
    await tester.pumpAndSettle();
    expect(center, findsNothing);
    expect(find.text('已选 1 / 3 张'), findsOneWidget);
    final nominal = Size(layout.width, layout.height);
    expect(tester.getSize(find.bySemanticsLabel('现状已选牌')), nominal);
    expect(tester.getSize(find.bySemanticsLabel('关键影响空白卡位')), nominal);
    expect(tester.getSize(find.bySemanticsLabel('趋势空白卡位')), nominal);

    await tester.tap(find.byTooltip('暂停仪式'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('继续本次仪式'));
    await tester.pumpAndSettle();
    expect(find.text('已选 1 / 3 张'), findsOneWidget);
    expect(center, findsNothing);
    for (final position in [38, 39]) {
      await dragTarotCard(tester, position - 1);
      await tester.pumpAndSettle();
    }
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

  testWidgets('cut and selection keep their full screen at 320dp', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final changes = ValueNotifier(0);
    addTearDown(changes.dispose);
    final ritual = GuideRitual(
      question: divinationFixtureDetails,
      focus: divinationFixtureFocus,
      automatic: false,
    );
    final presentation = GuideRitualPresentation()..preparation = 0.96;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [interfaceStringsDelegate],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.4)),
          child: child!,
        ),
        home: Scaffold(
          body: GuideRitualDialog(
            presentation: presentation,
            changes: changes,
            snapshot: () => ritual.snapshot,
            preparedTarot: () => const [],
            busy: () => false,
            error: () => null,
            retry: () => null,
            toss: () {},
            choose: (_) {},
            pause: () {},
          ),
        ),
      ),
    );
    final surface = find.byKey(const ValueKey('guide-ritual-surface'));
    final bounds = tester.getRect(surface);
    await tester.pumpAndSettle(const Duration(milliseconds: 240));
    expect(find.byType(TarotDeckPreparation), findsNothing);
    expect(tester.getRect(surface), bounds);
    final fan = find.byType(TarotRitualFanV2);
    final geometry = tester.widget<TarotRitualFanV2>(fan).layout;
    final fanBounds = tester.getRect(fan);
    final docks = find.byKey(const ValueKey('tarot-selection-docks'));
    expect(tester.getRect(docks).right, lessThanOrEqualTo(fanBounds.left));
    expect(geometry.capacity, 78);
    expect(fanBounds.size.height, greaterThan(geometry.height * 2));
    final slots = [
      for (final label in ['Present situation', 'Key influence', 'Direction'])
        tester.getRect(find.bySemanticsLabel('Empty card position · $label')),
    ];
    expect(slots.map((slot) => slot.size).toSet(), {
      Size(geometry.width, geometry.height),
    });
    expect(slots.map((slot) => slot.left).toSet(), hasLength(1));
    expect(slots[0].bottom, lessThan(slots[1].top));
    expect(slots[1].bottom, lessThan(slots[2].top));
    expect(slots[1].top - slots[0].top, lessThan(fanBounds.height / 3));
    final highest = geometry
        .units(78, 0, 0)
        .indexed
        .map((entry) {
          final (index, unit) = entry;
          return TarotFanV2Layout.bounds(geometry.pose(index, unit, 0, 0)).top;
        })
        .reduce(math.min);
    final endMargin = fanBounds.height * .09;
    expect(highest, inInclusiveRange(0, endMargin));
    final lowest = geometry
        .units(78, 0, 0)
        .indexed
        .map((entry) {
          final (index, unit) = entry;
          return TarotFanV2Layout.bounds(
            geometry.pose(index, unit, 0, 0),
          ).bottom;
        })
        .reduce(math.max);
    expect(geometry.pointAt(.5).dx, lessThan(geometry.pointAt(0).dx));
    expect(fanBounds.height - lowest, inInclusiveRange(0, endMargin));
    expect(find.byTooltip('Pause ritual').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
