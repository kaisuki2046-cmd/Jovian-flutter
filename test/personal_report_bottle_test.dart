import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/view/personal_report_page.dart';

void main() {
  testWidgets('the bottle fills the 12%, 24% and 40% bands as the waves move', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PersonalReportPage(account: null)),
    );
    await tester.pump();
    final bottle = find.byKey(const ValueKey('personal-report-ten-god-bottle'));
    await tester.ensureVisible(bottle);
    await tester.pump();
    // Visibility is measured after layout. Give the resumed wave its first tick.
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);

    // A ripple can cross the centre. Check the interiors here and the
    // percentage across the full moving surface below.
    Offset at(int percent) => Offset(88, 184 - 1.54 * percent);
    List<Path> layers() {
      final result = <Path>[];
      final pattern = paints;
      for (final (low, high) in [(0, 12), (12, 36), (36, 76)]) {
        pattern.something((method, args) {
          if (method != #drawPath ||
              (args.last as Paint).style != PaintingStyle.fill) {
            return false;
          }
          final path = args.first as Path;
          if (!path.contains(at(low + 4)) ||
              !path.contains(at(high - 4)) ||
              path.contains(at(high + 4)) ||
              (low > 0 && path.contains(at(low - 4)))) {
            return false;
          }
          result.add(path);
          return true;
        });
      }
      final inks = <Color>{};
      for (var i = 0; i < 3; i++) {
        pattern.something((method, args) {
          if (method != #drawPath) return false;
          final paint = args.last as Paint;
          final edge = args.first as Path;
          if (paint.style != PaintingStyle.stroke ||
              paint.strokeWidth < 1.8 ||
              edge.getBounds().width != 158) {
            return false;
          }
          final line = edge.computeMetrics().single;
          expect(line.isClosed, isFalse);
          expect(inks.add(paint.color), isTrue);
          var previous = line.getTangentForOffset(0)!.position;
          var area = 0.0;
          for (var j = 1; j <= 40; j++) {
            final point = line
                .getTangentForOffset(line.length * (j / 40))!
                .position;
            area += (point.dx - previous.dx) * (point.dy + previous.dy) / 2;
            previous = point;
          }
          expect(
            area / edge.getBounds().width,
            closeTo(at([12, 36, 76][i]).dy, .25),
          );
          for (final fraction in [.24, .5, .76]) {
            final pt = line
                .getTangentForOffset(fraction * line.length)!
                .position;
            expect(result[i].contains(pt + const Offset(0, 1)), isTrue);
            expect(result[i].contains(pt - const Offset(0, 1)), isFalse);
          }
          return true;
        });
      }
      expect(bottle, paintsExactlyCountTimes(#rotate, 0));
      expect(bottle, pattern);
      return result;
    }

    // Track the left end of every ink line through a slow cycle. Even the
    // tallest band moves less than 1.1 drawing units in any 200 ms step.
    var previous = layers();
    final heights = List.generate(3, (_) => <double>[]);
    double edge(Path layer) =>
        layer.computeMetrics().first.getTangentForOffset(0)!.position.dy;
    for (var step = 0; step < 60; step++) {
      await tester.pump(const Duration(milliseconds: 200));
      final current = layers();
      for (var i = 0; i < current.length; i++) {
        final y = edge(current[i]);
        expect(y, closeTo(edge(previous[i]), 1.1));
        heights[i].add(y);
      }
      previous = current;
    }
    for (final values in heights) {
      values.sort();
      expect(values.last - values.first, greaterThan(1));
    }
    await tester.ensureVisible(find.text('十神'));
    await tester.pump();
    await tester.tap(find.text('十神'));
    await tester.pump();
    expect(find.text('40%'), findsOneWidget);
    layers();
  });
}
