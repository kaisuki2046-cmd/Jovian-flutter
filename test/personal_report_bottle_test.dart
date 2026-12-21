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

    // At x=88 the wave stays at the nominal level, regardless of phase.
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
          if (!path.contains(at(low + 1)) ||
              !path.contains(at(high - 1)) ||
              path.contains(at(high + 1)) ||
              (low > 0 && path.contains(at(low - 1)))) {
            return false;
          }
          result.add(path);
          return true;
        });
      }
      expect(bottle, paintsExactlyCountTimes(#rotate, 0));
      expect(bottle, pattern);
      return result;
    }

    final initial = layers();
    await tester.pump(const Duration(milliseconds: 1325));
    final moved = layers();
    for (var i = 0; i < 3; i++) {
      expect(moved[i].getBounds().top, isNot(initial[i].getBounds().top));
    }
    await tester.ensureVisible(find.text('十神'));
    await tester.pump();
    await tester.tap(find.text('十神'));
    await tester.pump();
    expect(find.text('40%'), findsOneWidget);
    layers();
  });
}
