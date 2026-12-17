import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/synastry/view/synastry_vines.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final size in [const Size(425, 862), const Size(363, 577)]) {
    test('light follows the vine tips and fades at both ends on $size', () {
      List<Offset> highlights(double progress) {
        final points = <Offset>[];
        paintSynastryVines(
          TestRecordingCanvas(),
          size,
          progress,
          Brightness.dark,
          onTip: (point, strength) {
            expect(strength, inInclusiveRange(0.0, 1.0));
            expect((Offset.zero & size).contains(point), isTrue);
            points.add(point);
          },
        );
        return points;
      }

      expect(highlights(0), isEmpty);
      final first = highlights(.12);
      expect(first.length, 4);
      expect(highlights(.45).first.dy, greaterThan(first.first.dy));
      expect(highlights(.94).first.dy, closeTo(size.height / 2, .01));
      expect(highlights(1), isEmpty);
    });

    test('vines grow from four roots and reset on a $size frame', () {
      TestRecordingCanvas paint(double progress) {
        final canvas = TestRecordingCanvas();
        paintSynastryVines(canvas, size, progress, Brightness.light);
        return canvas;
      }

      Iterable<Path> paths(TestRecordingCanvas canvas) => canvas.invocations
          .where((call) => call.invocation.memberName == #drawPath)
          .map((call) => call.invocation.positionalArguments.first as Path);

      expect(paint(0).invocations, isEmpty);
      final shoots = paths(paint(.11));
      expect(shoots, hasLength(4));
      final halfway = paths(paint(.5));
      expect(halfway.length, greaterThan(shoots.length));
      expect(
        halfway.first.getBounds().height,
        greaterThan(shoots.first.getBounds().height),
      );

      final finished = paint(1);
      expect(paths(finished).length, greaterThan(halfway.length));
      expect(
        finished.invocations.any((c) => c.invocation.memberName == #drawCircle),
        isTrue,
      );
      expect(paint(0).invocations, isEmpty);
    });
  }
}
