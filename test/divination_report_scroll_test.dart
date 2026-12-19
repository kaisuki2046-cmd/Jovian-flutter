import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/legacy_reading_archive_view.dart';
import '../src/features/divination/view/offline_report_sample.dart';
import '../src/features/divination/view/reading_report.dart';
import '../src/features/divination/view/reading_report_dialog.dart';

void main() {
  testWidgets('all report views scroll without desktop scrollbars', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final reading = offlineReportSample();

    Future<void> show(Widget child) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(body: child),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> checkScroll(Finder page) async {
      final scrollable = find
          .descendant(of: page, matching: find.byType(Scrollable))
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      expect(position.maxScrollExtent, greaterThan(0));
      final before = position.pixels;
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(page),
          scrollDelta: const Offset(0, 48),
        ),
      );
      await tester.pump();
      expect(position.pixels, greaterThan(before));
      expect(find.byType(Scrollbar), findsNothing);
      expect(find.byWidgetPredicate((w) => w is RawScrollbar), findsNothing);
      final afterWheel = position.pixels;
      await tester.drag(page, const Offset(0, -80));
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(afterWheel));
    }

    await show(ReadingReportDialog(reading: reading, revealTarotOnOpen: true));
    for (final method in const [
      ReadingReportMethod.tarot,
      ReadingReportMethod.liuyao,
    ]) {
      await tester.tap(find.text(method.label));
      await tester.pumpAndSettle();
      await checkScroll(find.byKey(PageStorageKey(('report-page', method))));
    }

    final entry = GuideHistoryEntry(
      id: 'draw',
      updatedAt: DateTime(2026),
      reading: OnlineReading(reading.snapshot),
      tarotOnly: true,
    );
    await show(
      ReadingReportDialog(
        key: const ValueKey('single'),
        reading: entry.reading,
        history: entry,
        revealTarotOnOpen: true,
      ),
    );
    await checkScroll(
      find.byKey(
        const PageStorageKey(('report-page', ReadingReportMethod.tarot)),
      ),
    );

    await show(
      LegacyReadingArchiveView(
        close: () {},
        openReport: (_) {},
        conversation: (
          id: 'legacy',
          title: '旧版报告',
          updatedAt: entry.updatedAt,
          messages: [
            for (var i = 0; i < 10; i++)
              (
                id: i,
                kind: LegacyGuideMessageKind.reading,
                sentAt: entry.updatedAt,
                text: '记录 $i',
                focus: null,
                error: null,
                attachmentNames: const <String>[],
                reading: entry,
                archive: null,
              ),
          ],
        ),
      ),
    );
    await checkScroll(find.byType(ListView));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
