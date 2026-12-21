import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/view/personal_report_page.dart';

void main() {
  testWidgets('五行水面流动时占比不变，减少动画时水面静止', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: PersonalReportPage(account: null)),
    );
    await tester.pump();
    await tester.tap(find.text('五行'));
    await tester.pump();
    await tester.pump();

    const shares = {'金': 11, '木': 5, '水': 4, '火': 31, '土': 49};
    List<bool> sample(String name) {
      final share = shares[name]!;
      expect(find.text('$share%'), findsOneWidget);
      final bar = find.byKey(ValueKey(('personal-report-element', name)));
      final size = tester.getSize(bar);
      final level = size.height * (1 - share / 100);
      expect(bar, paintsExactlyCountTimes(#drawCircle, 0));
      late Path front;
      expect(
        bar,
        paints..something((method, args) {
          if (method != #drawPath || (args.last as Paint).shader == null) {
            return false;
          }
          front = args.first as Path;
          return true;
        }),
      );
      // The surface should cross the indicated level, even for the 4% column.
      final profile = [
        for (var i = 0; i < 16; i++)
          front.contains(Offset(size.width * (i + .5) / 16, level)),
      ];
      expect(profile.where((wet) => wet).length, closeTo(8, 1), reason: name);
      expect(front.contains(Offset(size.width / 2, level - 2.5)), isFalse);
      expect(front.contains(Offset(size.width / 2, level + 2.5)), isTrue);
      return profile;
    }

    final start = {for (final name in shares.keys) name: sample(name)};
    await tester.pump(const Duration(milliseconds: 650));
    for (final name in shares.keys) {
      expect(sample(name), isNot(equals(start[name])), reason: name);
    }

    final platform = tester.binding.platformDispatcher;
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    await tester.pumpAndSettle();
    final still = sample('水');
    await tester.pump(const Duration(milliseconds: 650));
    expect(sample('水'), still);
    await tester.tap(find.byTooltip('返回上一级报告'));
    await tester.pumpAndSettle();
    expect(find.text('五行'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
