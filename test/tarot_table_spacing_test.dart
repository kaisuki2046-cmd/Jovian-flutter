import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/tarot_sequence.dart';

// Record the projected backs in the cut scene and the final positions of
// the wheel cards. This also runs when the card texture hasn't loaded yet.
class _TableFrame extends TestRecordingCanvas {
  int surfaces = 0;
  final centers = <Offset>[];
  final angles = <double>[];

  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) => surfaces++;

  @override
  void translate(double dx, double dy) => centers.add(Offset(dx, dy));

  @override
  void rotate(double radians) => angles.add(radians);
}

void main() {
  testWidgets(
    'shifted packets stay put on contact and spread on one stable circle',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = TarotSequenceState();
      final picked = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TarotSequence(
              state: state,
              seed: 128,
              count: 78,
              selected: const [],
              active: true,
              blocked: false,
              choose: picked.add,
              pause: () {},
              flight: (_) {},
              notices: const [],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Finder key(String name) => find.byKey(ValueKey('tarot-$name'));
      Future<void> tap(String name) async {
        await tester.tap(key(name));
        await tester.pumpAndSettle();
      }

      _TableFrame frame(Finder surface) {
        final record = _TableFrame();
        tester
            .widget<CustomPaint>(surface)
            .painter!
            .paint(record, tester.getSize(surface));
        return record;
      }

      await tap('next');
      await tap('next');
      final layers = frame(key('cut')).surfaces;
      expect(layers, inExclusiveRange(1, 78));
      final hand = await tester.startGesture(tester.getCenter(key('cut-pile')));
      await tester.pump();
      expect(frame(key('cut')).surfaces, layers);
      await hand.up();
      await tester.pumpAndSettle();
      await tap('cut-pile');
      await tap('next');

      final wheel = key('wheel');
      final paint = find
          .descendant(of: wheel, matching: find.byType(CustomPaint))
          .first;
      final opening = frame(paint);
      final area = Offset.zero & tester.getSize(wheel);
      expect(opening.centers.where(area.contains), hasLength(36));
      final gaps = [
        for (int i = 1; i < opening.angles.length; i++)
          opening.angles[i] - opening.angles[i - 1],
      ];
      final mean = math.pi * 2 / 78;
      expect(gaps, everyElement(inInclusiveRange(.65 * mean, 1.35 * mean)));
      expect(
        gaps.reduce(math.max) - gaps.reduce(math.min),
        greaterThan(.2 * mean),
      );
      // All backs are tangent to one circle, despite unequal angular spacing.
      final a = opening.centers.first, b = opening.centers.last;
      final chord = a - b;
      final radius =
          chord.distance /
          (2 * math.sin((opening.angles.last - opening.angles.first) / 2));
      final hub =
          a -
          Offset.fromDirection(opening.angles.first + 1.5 * math.pi, radius);
      for (final center in opening.centers) {
        expect((center - hub).distance, closeTo(radius, .001));
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.equal);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.minus);
      await tester.pumpAndSettle();
      expect(frame(paint).centers, opening.centers);

      final slots = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('tarot-slot-'),
      );
      final visited = <Key>{};
      final focus = tester.getTopLeft(wheel) + hub - Offset(radius, 0);
      for (int i = 0; i < 78; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        final centered = slots.evaluate().singleWhere(
          (e) =>
              (tester.getCenter(find.byKey(e.widget.key!)) - focus).distance <
              4,
        );
        visited.add(centered.widget.key!);
      }
      expect(visited, hasLength(78));
      expect(picked, isEmpty);
    },
  );
}
