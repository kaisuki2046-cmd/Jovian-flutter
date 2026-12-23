import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/view/personal_report_page.dart';
import '../src/ui/theme.dart';

const _elements = {
  '土': (49, Color(0xfff8b88f)),
  '火': (31, Color(0xfff9a3b9)),
  '金': (11, Color(0xfff8d477)),
  '木': (5, Color(0xff83dbbc)),
  '水': (4, Color(0xff94bdfb)),
};

Finder _bar(String name) =>
    find.byKey(ValueKey(('personal-report-element', name)));

void _expectSummary(WidgetTester tester) {
  final card = find.byKey(const ValueKey(('personal-report-summary', '五行')));
  expect(
    find.descendant(of: card, matching: find.byType(FractionallySizedBox)),
    findsNothing,
  );
  final content = tester.getRect(card);
  final available = content.width - 3 * (_elements.length - 1);
  var left = content.left;
  double? top, legendY;
  for (final entry in _elements.entries) {
    final (share, tone) = entry.value;
    final segment = find.byKey(
      ValueKey(('personal-report-segment', entry.key)),
    );
    final rect = tester.getRect(segment);
    expect(rect.left, closeTo(left, .01));
    expect(rect.width, closeTo(available * share / 100, .01));
    expect(rect.top, closeTo(top ??= rect.top, .01));
    left = rect.right + 3;
    final decoration =
        tester.widget<Container>(segment).decoration as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(rect.height / 2));
    final gradient = decoration.gradient as LinearGradient;
    expect(gradient.colors, contains(tone));
    final legend = _bar(entry.key);
    expect(
      find.descendant(of: legend, matching: find.text(entry.key)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: legend, matching: find.text('$share%')),
      findsOneWidget,
    );
    final dot = find.descendant(
      of: legend,
      matching: find.byType(DecoratedBox),
    );
    expect(
      (tester.widget<DecoratedBox>(dot).decoration as BoxDecoration).color,
      tone,
    );
    final label = tester.getRect(legend);
    expect(label.top, greaterThan(rect.bottom));
    expect(label.center.dy, closeTo(legendY ??= label.center.dy, .01));
  }
  expect(left - 3, closeTo(content.right, .01));
}

void _expectBars(WidgetTester tester) {
  double? previousBottom;
  for (final entry in _elements.entries) {
    final (share, tone) = entry.value;
    final row = _bar(entry.key);
    Finder inside(Finder matcher) =>
        find.descendant(of: row, matching: matcher);
    final label = tester.getRect(inside(find.text(entry.key)));
    final percent = tester.getRect(inside(find.text('$share%')));
    final track = inside(find.byType(FractionallySizedBox));
    final bounds = tester.getRect(track);
    final fill = find.descendant(
      of: track,
      matching: find.byType(DecoratedBox),
    );
    final filled = tester.getRect(fill);

    expect(label.left, closeTo(bounds.left, .01));
    expect(percent.right, closeTo(bounds.right, .01));
    expect(label.center.dy, closeTo(percent.center.dy, .01));
    expect(bounds.top, greaterThan(label.bottom));
    expect(bounds.height, closeTo(5, .01));
    if (previousBottom != null) {
      expect(label.top, greaterThan(previousBottom));
    }
    previousBottom = bounds.bottom;

    expect(filled.left, closeTo(bounds.left, .01));
    expect(filled.height, closeTo(bounds.height, .01));
    expect(filled.width, closeTo(bounds.width * share / 100, .01));
    final decoration =
        tester.widget<DecoratedBox>(fill).decoration as BoxDecoration;
    expect(decoration.borderRadius, isNotNull);
    final gradient = decoration.gradient as LinearGradient;
    expect(gradient.colors.last, tone);
    expect(gradient.colors.first, isNot(tone));
  }
}

void main() {
  for (final embedded in [true, false]) {
    for (final mode in Brightness.values) {
      testWidgets('五行概览按占比画独立圆头色段，点开保留五条明细，嵌入模式 $embedded，${mode.name}', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final platform = tester.binding.platformDispatcher;
        platform.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(platform.clearAccessibilityFeaturesTestValue);

        await tester.pumpWidget(
          MaterialApp(
            theme: jovianTheme(mode),
            home: Scaffold(
              body: PersonalReportPage(account: null, embedded: embedded),
            ),
          ),
        );
        await tester.pumpAndSettle();
        _expectSummary(tester);
        await tester.tap(
          find.byKey(const ValueKey(('personal-report-segment', '土'))),
        );
        await tester.pumpAndSettle();
        expect(find.text('五行比例'), findsOneWidget);
        _expectBars(tester);
        await tester.tap(
          embedded ? find.byType(BackButton) : find.byTooltip('返回上一级报告'),
        );
        await tester.pumpAndSettle();
        expect(find.text('五行比例'), findsNothing);
        _expectSummary(tester);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
