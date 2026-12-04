import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:jovian_divination/jovian_divination.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/features/divination/view/ritual/tarot_fan_v2.dart';
import '../src/features/divination/view/ritual/tarot_fan_v2_layout.dart';
import '../src/features/divination/view/ritual/tarot_preparation.dart';
import '../src/ui/interface_language.dart';
import 'support/divination_service_fixture.dart';
import 'support/tarot_gestures.dart';

void main() {
  test('the lower join exposes both end cards during browsing', () {
    final layout = TarotFanV2Layout.fit(
      const Size(320, 520),
      capacity: 78,
      padding: const EdgeInsets.only(top: 80, bottom: 60),
    );
    final idle = layout.units(78, 39, 0);
    final opened = layout.units(78, 39, 1);
    expect(opened.first, idle.first);
    expect(opened[40] - opened[39], greaterThan(idle[40] - idle[39]));
    final seam = layout.units(78, 0, 1);
    expect(seam.last, idle.last);
    expect(seam[1], greaterThan(idle[1]));
    final bottom = layout.pointAt(0);
    expect((bottom - layout.pointAt(1)).distance, lessThan(.001));
    expect(bottom.dx, closeTo(layout.apex.dx, .001));
    expect(layout.width, greaterThan(60));
    final firstPose = layout.pose(0, 78, idle.first, 0, 0);
    final lastPose = layout.pose(77, 78, idle.last, 0, 0);
    expect(firstPose.angle + math.pi, inInclusiveRange(.10, .15));
    expect(lastPose.angle, closeTo(-firstPose.angle, .001));
    final firstAtRest = TarotFanV2Layout.bounds(firstPose);
    final lastAtRest = TarotFanV2Layout.bounds(lastPose);
    expect(lastAtRest.left - firstAtRest.right, inInclusiveRange(0, 2));
    expect(layout.hit(layout.exposedPoint(0, idle), idle), 0);
    expect(layout.hit(layout.exposedPoint(77, idle), idle), 77);
    for (final (positions, focus, amount) in [
      (idle, 0.0, 0.0),
      (seam, 0.0, 1.0),
      (layout.units(78, 77, 1), 77.0, 1.0),
    ]) {
      final first = TarotFanV2Layout.bounds(
        layout.pose(0, 78, positions.first, focus, amount),
      );
      final last = TarotFanV2Layout.bounds(
        layout.pose(77, 78, positions.last, focus, amount),
      );
      expect(first.right, lessThan(last.left));
      expect(
        layout.hit(first.center, positions, focus: focus, amount: amount),
        0,
      );
      expect(
        layout.hit(last.center, positions, focus: focus, amount: amount),
        77,
      );
    }
    for (final (index, unit) in idle.indexed) {
      final p = layout.pose(index, 78, unit, 39, 0);
      expect(p.center, layout.pointAt(unit));
      final point = p.center - layout.center;
      final ellipse = Offset(
        point.dx / layout.radii.dx,
        point.dy / layout.radii.dy,
      );
      expect(ellipse.distanceSquared, closeTo(1, .001));
      if (unit > .12 && unit < .88) {
        expect(math.sin(p.angle), closeTo(layout.outward(unit).dx, .001));
      }
      final preview = layout.pose(index, 78, unit, index.toDouble(), 1);
      final bounds = TarotFanV2Layout.bounds(preview);
      expect(layout.safe.inflate(.01).contains(bounds.topLeft), isTrue);
      expect(layout.safe.inflate(.01).contains(bounds.bottomRight), isTrue);
    }
    expect(layout.hit(layout.center, idle), isNull);
  });

  testWidgets('touch holds and slides to open gaps, then pulls one card', (
    tester,
  ) async {
    const size = Size(360, 480);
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

    final finger = await tester.startGesture(point(18));
    await tester.pumpAndSettle();
    expect(width(18), greaterThan(layout.width));
    await tester.pump(const Duration(milliseconds: 600));
    expect(chosen, isEmpty);
    for (var index = 19; index <= 27; index++) {
      await finger.moveTo(point(index));
      await tester.pumpAndSettle();
    }
    expect(width(26), greaterThan(layout.width));
    expect(width(18), lessThan(layout.width * 1.01));
    await finger.moveTo(point(8));
    await tester.pumpAndSettle();
    expect(width(8), greaterThan(layout.width * 1.03));
    await finger.up();
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);

    final pull = await tester.startGesture(point(26));
    await pull.moveBy(layout.outward(units[26]) * (layout.height * .4));
    await pull.up();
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
        expect(tester.getCenter(flight).dy, lessThan(airborne.dy));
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
          expect(tester.getCenter(flight).dy, greaterThan(landed.dy));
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

  testWidgets('manual ritual picks and reveals Tarot before casting at 360dp', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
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
    expect(bounds, const Rect.fromLTWH(0, 0, 360, 640));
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
    expect(find.text('第 1 步 · 塔罗翻牌'), findsOneWidget);
    final revealBounds = tester.getRect(surface);
    expect(revealBounds.center, bounds.center);
    expect(find.textContaining('六爻卜卦结果'), findsNothing);
    expect(toss, findsNothing);
    expect(service.calls, isNot(contains('POST /reading/toss')));
    expect(service.calls, isNot(contains('POST /reading/report')));
    final present = find.bySemanticsLabel('翻开现状牌');
    expect(present, findsOneWidget);
    tester.widget<Semantics>(present).properties.onTap!();
    await tester.pumpAndSettle();
    expect(present, findsNothing);
    final faces = find.descendant(
      of: find.byKey(const ValueKey('guide-ritual-dialog')),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName.endsWith('.jpg'),
      ),
    );
    expect(faces, findsOneWidget);

    await revealRemainingTarot(tester);
    expect(faces, findsNWidgets(3));
    final revealScroll = find.byKey(const ValueKey('cards'));
    await tester.drag(revealScroll, const Offset(0, -480));
    await tester.pumpAndSettle();
    if (revealScroll.evaluate().isNotEmpty) {
      await tester.drag(revealScroll, const Offset(0, -480));
      await tester.pumpAndSettle();
    }
    expect(tester.getRect(surface), revealBounds);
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
    expect(fanBounds.center.dx, bounds.center.dx);
    expect(geometry.capacity, 78);
    expect(fanBounds.size.height, greaterThan(geometry.height * 2));
    final influence = tester.getRect(find.text('Key influence'));
    expect(fanBounds.left + geometry.apex.dx, closeTo(influence.center.dx, 1));
    final highest = geometry
        .units(78, 0, 0)
        .indexed
        .map((entry) {
          final (index, unit) = entry;
          return TarotFanV2Layout.bounds(
            geometry.pose(index, 78, unit, 0, 0),
          ).top;
        })
        .reduce(math.min);
    expect(fanBounds.top + highest - influence.bottom, inInclusiveRange(6, 24));
    final lowest = geometry
        .units(78, 0, 0)
        .indexed
        .map((entry) {
          final (index, unit) = entry;
          return TarotFanV2Layout.bounds(
            geometry.pose(index, 78, unit, 0, 0),
          ).bottom;
        })
        .reduce(math.max);
    expect(geometry.pointAt(0).dx, closeTo(geometry.apex.dx, .001));
    expect(bounds.bottom - fanBounds.top - lowest, inInclusiveRange(0, 16));
    expect(find.byTooltip('Pause ritual').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
