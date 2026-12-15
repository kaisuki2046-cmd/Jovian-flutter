import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/tarot_fan_v2.dart';
import '../src/features/divination/view/ritual/tarot_fan_v2_layout.dart';
import 'support/tarot_gestures.dart';

void main() {
  testWidgets(
    'hover slows both rings and leaving the deck restores their motion',
    (tester) async {
      final picks = <int>[];
      await tester.pumpWidget(_fan(picks));
      await tester.pump();
      final fan = find.byType(TarotRitualFanV2);
      final state = tester.state<TarotRitualFanV2State>(fan);
      final outside = tester.getTopLeft(fan) - const Offset(8, 8);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: outside);

      // Sample equal time windows, with positive travel in each ring's own direction.
      Future<({double outer, double inner})> travel() async {
        final outer = state.outerAngle, inner = state.innerAngle;
        await _orbitFrames(tester, 8);
        return (
          outer: state.outerAngle - outer,
          inner: inner - state.innerAngle,
        );
      }

      final free = await travel();
      expect(free.outer, greaterThan(0));
      expect(free.inner, greaterThan(0));
      await mouse.moveTo(tarotPoint(tester, 0));
      await _orbitFrames(tester, 20);
      final slower = await travel();
      expect(slower.outer, inInclusiveRange(0, free.outer * .9));
      expect(slower.inner, inInclusiveRange(0, free.inner * .9));
      expect(state.focusedSlot, 0);
      expect(_tangentShift(state, 47), lessThan(-.5));
      expect(_tangentShift(state, 1), greaterThan(.5));
      expect(_tangentShift(state, 48), closeTo(0, .5));
      expect(picks, isEmpty);

      await mouse.moveTo(outside);
      await _orbitFrames(tester, 48);
      final resumed = await travel();
      expect(resumed.outer, closeTo(free.outer, free.outer * .15));
      expect(resumed.inner, closeTo(free.inner, free.inner * .15));
      expect(_tangentShift(state, 47), closeTo(0, .5));
      expect(_tangentShift(state, 1), closeTo(0, .5));
      expect(picks, isEmpty);
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'a paused inner seam still opens and clicking the lifted card draws its ID',
    (tester) async {
      final picks = <int>[];
      await tester.pumpWidget(_fan(picks, spinning: false));
      await tester.pump();
      final fan = find.byType(TarotRitualFanV2);
      final state = tester.state<TarotRitualFanV2State>(fan);
      final stopped = (state.outerAngle, state.innerAngle);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tarotCenter(tester));
      await mouse.moveTo(tarotPoint(tester, 48));
      await _orbitFrames(tester, 20);
      expect(state.focusedSlot, 48);
      expect((state.outerAngle, state.innerAngle), stopped);
      expect(_tangentShift(state, 77), lessThan(-.5));
      expect(_tangentShift(state, 49), greaterThan(.5));
      expect(_tangentShift(state, 0), closeTo(0, .5));
      expect(picks, isEmpty);
      final lifted = tarotCardCenter(tester, 48);
      await mouse.moveTo(lifted);
      await mouse.down(lifted);
      await tester.pump();
      expect(picks, isEmpty);
      await mouse.up();
      await tester.pump();
      expect(picks, [48]);
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'a long touch lifts the card under the finger and only commits on release',
    (tester) async {
      final picks = <int>[];
      await tester.pumpWidget(_fan(picks));
      await tester.pump();
      final state = tester.state<TarotRitualFanV2State>(
        find.byType(TarotRitualFanV2),
      );
      final rest = state.poseOf(14);
      final finger = await tester.startGesture(tarotPoint(tester, 14));
      await _orbitFrames(tester, 36);
      final raised = state.poseOf(14);
      expect(state.focusedSlot, 14);
      expect(raised.width, greaterThan(rest.width));
      expect((raised.center - rest.center).distance, greaterThan(.5));
      expect(picks, isEmpty);
      await finger.up();
      await tester.pump();
      expect(picks, [14]);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('tapping before the deal ends cannot pick a hidden destination', (
    tester,
  ) async {
    final picks = <int>[];
    await tester.pumpWidget(_fan(picks, entrance: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(tarotPoint(tester, 26));
    await tester.pump();
    expect(picks, isEmpty);
    await tester.tapAt(tarotPoint(tester, 26));
    await tester.pump();
    expect(picks, [26]);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
    'the rings counter-rotate, stop and resume independently of input',
    (tester) async {
      final picks = <int>[];
      Future<void> mount({
        bool active = true,
        bool reduced = false,
        bool spinning = true,
      }) => tester.pumpWidget(
        _fan(picks, active: active, reduced: reduced, spinning: spinning),
      );
      await mount();
      await tester.pump();
      final state = tester.state<TarotRitualFanV2State>(
        find.byType(TarotRitualFanV2),
      );
      (double, double) angles() => (state.outerAngle, state.innerAngle);
      double turn(double a, double b) =>
          math.atan2(math.sin(b - a), math.cos(b - a));
      final initial = angles();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final rotated = angles();
      expect(turn(initial.$1, rotated.$1), greaterThan(0));
      expect(turn(initial.$2, rotated.$2), lessThan(0));
      for (final (active, reduced, spinning) in [
        (false, false, true),
        (true, false, false),
        (true, true, true),
      ]) {
        await mount(active: active, reduced: reduced, spinning: spinning);
        await tester.pump();
        final stopped = angles();
        await tester.pump(const Duration(seconds: 2));
        expect(angles(), stopped);
        if (!active) {
          await tester.tapAt(tarotPoint(tester, 7));
          expect(picks, isEmpty);
        }
      }
      await mount();
      await tester.pump();
      final before = angles();
      await tester.pump(const Duration(milliseconds: 16));
      expect(angles(), isNot(before));
      expect(turn(before.$1, state.outerAngle).abs(), lessThan(.02));
      expect(state.focusedSlot, 0);
      await tester.tapAt(tarotPoint(tester, 77));
      await tester.pump();
      expect(picks, [77]);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'the lunar disc cannot draw or rotate either ring',
    (tester) async {
      final picks = <int>[];
      await tester.pumpWidget(_fan(picks, spinning: false));
      await tester.pumpAndSettle();
      final state = tester.state<TarotRitualFanV2State>(
        find.byType(TarotRitualFanV2),
      );
      final initial = (state.outerAngle, state.innerAngle, state.focusedSlot);
      final center = tarotCenter(tester);
      expect(find.bySemanticsLabel('抽取中央牌'), findsNothing);
      expect(find.byKey(const ValueKey('tarot-center-card')), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'^选取第 \d+ 张牌$')), findsNWidgets(78));
      for (final id in [0, 47, 48, 77]) {
        final point = tarotPoint(tester, id);
        final inside =
            center + Offset.fromDirection((point - center).direction, 22);
        await tester.tapAt(inside);
        final drag = await tester.startGesture(center);
        await drag.moveTo(inside);
        await drag.moveTo(point);
        await drag.up();
        await tester.pump();
        expect(picks, isEmpty);
        expect((
          state.outerAngle,
          state.innerAngle,
          state.focusedSlot,
        ), initial);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(state.focusedSlot, 77);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(picks, [77]);
    },
  );

  testWidgets('screen taps choose the touched slot in either moving ring', (
    tester,
  ) async {
    final picks = <int>[];
    await tester.pumpWidget(_fan(picks));
    await tester.pump();
    const expected = [0, 47, 48, 77];
    for (final i in expected) {
      await tester.pump(const Duration(milliseconds: 20));
      final pointer = await tester.startGesture(tarotPoint(tester, i));
      await tester.pump(const Duration(milliseconds: 120));
      expect(picks, isNot(contains(i)));
      await pointer.up();
      await tester.pump();
      expect(picks.last, i);
    }
    expect(picks, expected);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'all 78 exposed areas dispatch their own IDs, including the seam',
    (tester) async {
      final picks = <int>[];
      await tester.pumpWidget(_fan(picks, reduced: true));
      await tester.pumpAndSettle();
      for (var slot = 0; slot < 78; slot++) {
        await tester.tapAt(tarotPoint(tester, slot));
        await tester.pump();
        expect(picks.length, slot + 1);
        expect(picks.last, slot);
      }
      expect(picks, List.generate(78, (i) => i));
      final fan = find.byType(TarotRitualFanV2);
      final state = tester.state<TarotRitualFanV2State>(fan);
      final diameter = tester.widget<TarotRitualFanV2>(fan).layout.diameter;
      for (final (base, next) in [(47, 0), (77, 48)]) {
        final tangent = Offset.fromDirection(state.poseOf(base).angle);
        await tester.tapAt(
          tarotCardCenter(tester, base) + tangent * (.027 * diameter),
        );
        await tester.pump();
        expect(picks.last, next);
      }
    },
  );

  testWidgets('a held finger can correct a narrow target on either ring', (
    tester,
  ) async {
    final picks = <int>[];
    await tester.pumpWidget(_fan(picks));
    await tester.pump();
    final state = tester.state<TarotRitualFanV2State>(
      find.byType(TarotRitualFanV2),
    );
    Future<TestGesture> correct(int start, int next) async {
      final before = (state.outerAngle, state.innerAngle);
      final finger = await tester.startGesture(tarotPoint(tester, start));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      await finger.moveTo(
        tarotPoint(tester, next),
        timeStamp: const Duration(milliseconds: 320),
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(state.focusedSlot, next);
      expect((state.outerAngle, state.innerAngle), before);
      return finger;
    }

    for (final (from, to) in [(0, 47), (48, 77)]) {
      final finger = await correct(from, to);
      expect(picks, isNot(contains(to)));
      await finger.up(timeStamp: const Duration(milliseconds: 350));
      await tester.pump();
      expect(picks.last, to);
    }
    final twice = await correct(0, 1);
    await twice.moveTo(
      tarotPoint(tester, 2),
      timeStamp: const Duration(milliseconds: 360),
    );
    await tester.pump();
    expect(state.focusedSlot, 2);
    await twice.up(timeStamp: const Duration(milliseconds: 375));
    await tester.pump();
    expect(picks, [47, 77, 2]);

    for (final leave in [tarotCenter(tester), tarotPoint(tester, 48)]) {
      final finger = await correct(0, 1);
      await finger.moveTo(leave, timeStamp: const Duration(milliseconds: 360));
      await tester.pump();
      await finger.up(timeStamp: const Duration(milliseconds: 380));
      await tester.pump();
    }
    final cancelled = await correct(48, 49);
    await cancelled.cancel();
    await tester.pump();
    expect(picks, [47, 77, 2]);

    // A long hold followed by a radial pull must still draw the original.
    final radial = await tester.startGesture(tarotPoint(tester, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    await radial.moveBy(
      const Offset(0, 44),
      timeStamp: const Duration(milliseconds: 320),
    );
    await tester.pump();
    await radial.up(timeStamp: const Duration(milliseconds: 350));
    await tester.pump();
    expect(picks, [47, 77, 2, 0]);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('rotation tracks elapsed time and moves existing touch targets', (
    tester,
  ) async {
    final samples = <(double, double)>[];
    for (final frame in [16, 8]) {
      await tester.pumpWidget(_fan([]));
      await tester.pump();
      final state = tester.state<TarotRitualFanV2State>(
        find.byType(TarotRitualFanV2),
      );
      final first = find.bySemanticsLabel('选取第 1 张牌');
      final widget = tester.widget(first);
      final initial = tester.getCenter(first);
      for (var i = 0; i < 240; i += frame) {
        await tester.pump(Duration(milliseconds: frame));
      }
      expect(tester.widget(first), same(widget));
      expect((tester.getCenter(first) - initial).distance, greaterThan(1));
      for (final slot in [0, 12, 47, 48, 77]) {
        final target = find.bySemanticsLabel('选取第 ${slot + 1} 张牌');
        expect(
          (tester.getCenter(target) - tarotPoint(tester, slot)).distance,
          lessThan(.1),
        );
      }
      samples.add((state.outerAngle, state.innerAngle));
      await tester.pumpWidget(const SizedBox.shrink());
    }
    expect(samples.first.$1, closeTo(samples.last.$1, .0001));
    expect(samples.first.$2, closeTo(samples.last.$2, .0001));
  });

  testWidgets('a tangential spin keeps moving without picking any cards', (
    tester,
  ) async {
    final picks = <int>[];
    await tester.pumpWidget(_fan(picks));
    final state = tester.state<TarotRitualFanV2State>(
      find.byType(TarotRitualFanV2),
    );
    final center = tarotCenter(tester);
    for (final slot in [11, 60]) {
      double angle() => slot < 48 ? state.outerAngle : state.innerAngle;
      final start = angle();
      final r = tarotPoint(tester, slot) - center;
      final pointer = await tester.startGesture(center + r);
      for (var i = 1; i <= 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await pointer.moveTo(
          center + Offset.fromDirection(r.direction + i * .1, r.distance),
        );
      }
      await pointer.up();
      final released = angle();
      expect((start - released).abs(), greaterThan(.25));
      await tester.pump(const Duration(milliseconds: 32));
      await tester.pump(const Duration(milliseconds: 32));
      expect((angle() - released).abs(), greaterThan(.015));
      expect(picks, isEmpty);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'turning either ring moves the same single card without replacing it',
    (tester) async {
      final picks = <int>[];
      await tester.pumpWidget(_fan(picks, spinning: false));
      await tester.pumpAndSettle();
      final fan = find.byType(TarotRitualFanV2);
      final center = tarotCenter(tester);
      for (final (base, sign) in [(0, 1), (48, -1)]) {
        final r = tarotPoint(tester, base) - center;
        final pointer = await tester.startGesture(center + r);
        for (var i = 1; i <= 12; i++) {
          await pointer.moveTo(
            center +
                Offset.fromDirection(
                  r.direction + sign * i * math.pi / 18,
                  r.distance,
                ),
          );
          await tester.pump(const Duration(milliseconds: 16));
        }
        await pointer.up();
        await tester.pump();
        expect(tester.widget<TarotRitualFanV2>(fan).layout.capacity, 78);
        expect(picks, isNot(contains(base)));
        final moved = tarotPoint(tester, base);
        expect((moved - (center + r)).distance, greaterThan(45));
        await tester.tapAt(moved);
        await tester.pump();
        expect(picks.last, base);
      }
      expect(picks, [0, 48]);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'a short pull returns, cancellation never commits, release commits once',
    (tester) async {
      final picks = <int>[];
      await tester.pumpWidget(_fan(picks, reduced: true));
      await tester.pumpAndSettle();
      final state = tester.state<TarotRitualFanV2State>(
        find.byType(TarotRitualFanV2),
      );
      final center = tarotCenter(tester);
      final halfway = await tester.startGesture(tarotPoint(tester, 0));
      await halfway.moveBy(const Offset(0, 15));
      await tester.pump();
      await halfway.up();
      await tester.pumpAndSettle();
      expect(picks, isEmpty);
      final start = tarotPoint(tester, 59);
      final cancelled = await tester.startGesture(start);
      await cancelled.moveBy(
        Offset.fromDirection((start - center).direction, 48),
      );
      await tester.pump();
      await cancelled.cancel();
      await tester.pumpAndSettle();
      expect(picks, isEmpty);
      expect(state.focusedSlot, isNot(77));
      final exposed = tarotPoint(tester, 77);
      final grip = await tester.startGesture(exposed);
      await grip.moveBy(Offset.fromDirection((exposed - center).direction, 61));
      await tester.pump();
      expect(picks, isEmpty);
      await grip.up();
      await tester.pumpAndSettle();
      expect(picks, [77]);
      await dragTarotCard(tester, 10);
      await tester.pumpAndSettle();
      expect(picks, [77, 10]);
    },
  );

  testWidgets(
    'only the first finger can draw and an interrupted pull cannot submit',
    (tester) async {
      final picks = <int>[];
      await tester.pumpWidget(_fan(picks));
      await tester.pump();
      final first = await tester.startGesture(tarotPoint(tester, 3));
      final second = await tester.startGesture(tarotPoint(tester, 48));
      await second.up();
      await tester.pump();
      expect(picks, isEmpty);
      await first.up();
      await tester.pump();
      expect(picks, [3]);

      final interrupted = await tester.startGesture(tarotPoint(tester, 0));
      await interrupted.moveBy(const Offset(0, 60));
      await tester.pump();
      await tester.pumpWidget(_fan(picks, active: false));
      await interrupted.up();
      await tester.pumpWidget(_fan(picks));
      await tester.pump();
      expect(picks, [3]);
      await tester.tapAt(tarotPoint(tester, 12));
      await tester.pump();
      expect(picks, [3, 12]);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('keyboard and ring taps skip held cards and respect busy state', (
    tester,
  ) async {
    final picks = <int>[];
    const held = {0, 1, 77};
    await tester.pumpWidget(_fan(picks, reduced: true, held: held));
    await tester.pumpAndSettle();
    final state = tester.state<TarotRitualFanV2State>(
      find.byType(TarotRitualFanV2),
    );
    expect(find.bySemanticsLabel('75 张塔罗牌阵'), findsOneWidget);
    expect(find.bySemanticsLabel('选取第 1 张牌'), findsNothing);
    expect(held, isNot(contains(state.focusedSlot)));
    await tester.tapAt(tarotCenter(tester));
    expect(picks, isEmpty);
    expect(find.byKey(const ValueKey('tarot-center-card')), findsNothing);
    final initial = state.focusedSlot;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(state.focusedSlot, isNot(initial));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(state.focusedSlot, initial);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    final other = state.focusedSlot;
    expect(other < 48, isNot(initial < 48));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(picks, [other]);
    await tester.pumpWidget(_fan(picks, reduced: true, held: held, busy: true));
    await tester.tapAt(tarotPoint(tester, 60));
    await tester.tapAt(tarotPoint(tester, 7));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(picks, [other]);
  });
}

Future<void> _orbitFrames(WidgetTester tester, int count) async {
  for (var frame = 0; frame < count; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

// Subtract the underlying rotation so ordinary motion cannot mimic a gap.
double _tangentShift(TarotRitualFanV2State state, int slot) {
  final rest = state.widget.layout.pose(
    slot,
    outerAngle: state.outerAngle,
    innerAngle: state.innerAngle,
    held: state.widget.held,
  );
  final delta = state.poseOf(slot).center - rest.center;
  return delta.dx * math.cos(rest.angle) + delta.dy * math.sin(rest.angle);
}

Widget _fan(
  List<int> chosen, {
  bool active = true,
  bool reduced = false,
  bool spinning = true,
  bool busy = false,
  bool entrance = false,
  Set<int> held = const {},
}) {
  const size = Size(320, 420);
  return MaterialApp(
    home: Center(
      child: SizedBox.fromSize(
        size: size,
        child: TarotRitualFanV2(
          layout: TarotFanV2Layout.fit(size, capacity: 78),
          held: held,
          busy: busy,
          reducedMotion: reduced,
          playEntrance: entrance,
          active: active,
          spinning: spinning,
          choose: (slot, _) => chosen.add(slot),
        ),
      ),
    ),
  );
}
