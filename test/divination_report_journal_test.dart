import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/hexagram_card.dart';
import '../src/features/divination/view/offline_report_sample.dart';
import '../src/features/divination/view/reading_journal.dart';
import '../src/features/divination/view/reading_report.dart';
import '../src/features/divination/view/reading_report_dialog.dart';
import '../src/ui/reading_theme.dart';

class _InkRecording extends TestRecordingCanvas {
  final strokes = <Rect>[];
  final _transforms = [Matrix4.identity()];

  @override
  void save() => _transforms.add(_transforms.last.clone());

  @override
  void restore() => _transforms.removeLast();

  @override
  void translate(double dx, double dy) =>
      _transforms.last.translateByDouble(dx, dy, 0, 1);

  @override
  void rotate(double radians) => _transforms.last.rotateZ(radians);

  @override
  void drawPath(Path path, Paint paint) {
    if (paint.style == PaintingStyle.fill) {
      strokes.add(path.transform(_transforms.last.storage).getBounds());
    }
  }
}

void main() {
  testWidgets('新报告和历史报告只显示塔罗、六爻，六爻仍用首次投掷时间', (tester) async {
    final firstToss = DateTime(2026, 12, 16, 10, 20);
    final ritual = GuideRitual(
      question: '这周出行顺利吗？',
      focus: '出行安排',
      tarotFirst: true,
      now: () => firstToss,
    );
    final session = guideEventId();
    for (final (step, slot) in [17, 4, 31].indexed) {
      final picked = DateTime(2026, 12, 16, 9, 5 + step, 59, 999);
      ritual.pick(
        GuideCardEvent(
          actionId: guideEventId(),
          step: step,
          slot: slot,
          epochMs: picked.millisecondsSinceEpoch.toString(),
          monotonicMs: step * 60000,
          clockSessionId: session,
        ),
      );
    }
    for (var step = 0; step < 6; step++) {
      ritual.toss(GuideCoinEvent(actionId: guideEventId(), step: step));
    }
    final live = OnlineReading(
      ritual.snapshot,
      report: offlineReportSample().report,
    );
    for (final reading in [live, OnlineReading.fromJson(live.toJson())]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReadingReportDialog(
              key: ObjectKey(reading),
              reading: reading,
              revealTarotOnOpen: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('梅花易数'), findsNothing);
      await tester.tap(find.text('六爻'));
      await tester.pumpAndSettle();
      final date = tester.widget<JournalDate>(find.byType(JournalDate)).date;
      expect(date.isAtSameMomentAs(firstToss), isTrue);
      expect(
        reading.snapshot.chart!.castStartedAt.isAtSameMomentAs(firstToss),
        isTrue,
      );
    }
  });

  for (final dark in [false, true]) {
    testWidgets(
      'journal keeps the cast date and plain brush diagrams, dark=$dark',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = dark
            ? const Size(320, 680)
            : const Size(390, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final reading = offlineReportSample();
        final chart = reading.snapshot.chart!;
        final date = chart.castStartedAt.toLocal();
        String two(int n) => n.toString().padLeft(2, '0');
        await tester.pumpWidget(
          MaterialApp(
            theme: jovianTheme(dark ? Brightness.dark : Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(dark ? 1.3 : 1),
              ),
              child: child!,
            ),
            home: Scaffold(body: ReadingReportDialog(reading: reading)),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            '${date.year}.${two(date.month)}.${two(date.day)}',
          ),
          findsOneWidget,
        );
        expect(find.text('重新洗牌'), findsNothing);
        (double, double, double, double, double)? tarotColumns;
        for (final method in const [
          ReadingReportMethod.tarot,
          ReadingReportMethod.liuyao,
        ]) {
          final button = find.descendant(
            of: find.byKey(const ValueKey('reading-report-methods')),
            matching: find.text(method.label),
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
          final entry = find.byKey(
            ValueKey(('report-reading-entry', method, 0)),
          );
          final memo = find.byKey(
            ValueKey(('report-memo', method)),
            skipOffstage: false,
          );
          expect(memo, findsOneWidget);
          void checkWritingPaper() {
            final paper = find
                .byWidgetPredicate((w) => w is JournalWriting && w.tinted)
                .first;
            final background = find
                .descendant(of: paper, matching: find.byType(DecoratedBox))
                .first;
            final box = tester.widget<DecoratedBox>(background);
            final tint = (box.decoration as BoxDecoration).color!;
            expect(tint.r, greaterThan(tint.g));
            expect(tint.g, greaterThan(tint.b));
            expect(tint.a, closeTo(dark ? .0225 : .055, .0001));
            expect(
              find.ancestor(of: memo, matching: find.byType(JournalWriting)),
              findsNothing,
            );
            expect(
              find.descendant(
                of: paper,
                matching: find.byType(ReadingReportSection),
              ),
              findsWidgets,
            );
            final area = tester.getRect(background);
            final entries = find.descendant(
              of: paper,
              matching: find.byType(JournalEntry),
            );
            expect(entries, findsNWidgets(3));
            final first = tester.widget<JournalEntry>(entries.first);
            final figure = tester.getRect(find.byWidget(first.figure));
            final writing = tester.getRect(
              find.descendant(
                of: entries.first,
                matching: find.byType(ReadingReportSection),
              ),
            );
            final columns = (
              figure.left,
              figure.width,
              area.left,
              writing.left,
              writing.width,
            );
            if (method == ReadingReportMethod.tarot) tarotColumns = columns;
            expect(columns, tarotColumns);
            expect(area.left, greaterThan(figure.right));
            expect(area.top, tester.getTopLeft(entries.first).dy);
            expect(
              area.bottom,
              greaterThanOrEqualTo(tester.getBottomLeft(entries.last).dy),
            );
          }

          expect(
            find.descendant(
              of: memo,
              matching: find.text('tips', skipOffstage: false),
              skipOffstage: false,
            ),
            findsOneWidget,
          );
          if (method == ReadingReportMethod.tarot) {
            expect(find.text('更多'), findsNothing);
            expect(
              tester
                  .widgetList<JournalWriting>(find.byType(JournalWriting))
                  .any((w) => w.tinted),
              isFalse,
            );
            await tester.tap(entry);
            await tester.pumpAndSettle();
            checkWritingPaper();
            expect(find.text('更多'), findsOneWidget);
            expect(
              find.text(chart.tarot.cards.first.face.card.name),
              findsOneWidget,
            );
            continue;
          }
          checkWritingPaper();
          expect(
            find.byKey(const ValueKey('meihua-report-clock')),
            findsNothing,
          );
          final chartDetails = find.byKey(
            PageStorageKey(('report-details', method)),
          );
          final showChart = find.descendant(
            of: chartDetails,
            matching: find.byType(TextButton),
          );
          expect(
            find.descendant(of: showChart, matching: find.text('卦象')),
            findsOneWidget,
          );
          expect(find.byType(HexagramGroup), findsNothing);
          await tester.ensureVisible(showChart);
          await tester.pumpAndSettle();
          expect(
            tester.getCenter(showChart).dx,
            closeTo(tester.getCenter(memo).dx, .01),
          );
          if (dark) {
            final label = find.descendant(
              of: showChart,
              matching: find.text('卦象'),
            );
            Focus.of(tester.element(label)).requestFocus();
            await tester.pump();
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          } else {
            await tester.tap(showChart);
          }
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: chartDetails,
              matching: find.byType(HexagramGroup),
            ),
            findsOneWidget,
          );
          final images = find.byType(BrushHexagram);
          final expected = [
            chart.liuyao.base.primary,
            if (chart.liuyao.base.moving.isNotEmpty) chart.liuyao.base.changed,
          ];
          final panel = find.descendant(
            of: find.byType(HexagramGroup),
            matching: images,
          );
          expect(
            tester
                .widgetList<BrushHexagram>(panel)
                .map((w) => w.figure.hexagram),
            expected,
          );
          expect(find.descendant(of: entry, matching: images), findsOneWidget);
          expect(
            find.ancestor(of: images, matching: find.byType(Card)),
            findsNothing,
          );
          for (final glyph in tester.widgetList<BrushHexagram>(images)) {
            final art = find.descendant(
              of: find.byWidget(glyph),
              matching: find.byType(CustomPaint),
            );
            final canvas = _InkRecording();
            tester
                .widget<CustomPaint>(art)
                .painter!
                .paint(canvas, const Size(100, 82));
            final lines = glyph.figure.hexagram.yangLines;
            for (var i = 0; i < 6; i++) {
              final y = 41 + (2.5 - i) * 12.7;
              final strokes = canvas.strokes.where(
                (rect) => (rect.center.dy - y).abs() < 5,
              );
              expect(strokes, hasLength(lines[i] ? 1 : 2));
              if (!lines[i]) {
                expect(strokes.first.right, lessThan(strokes.last.left));
              }
            }
          }
          await tester.ensureVisible(showChart);
          await tester.pumpAndSettle();
          await tester.tap(showChart);
          await tester.pumpAndSettle();
          expect(find.byType(HexagramGroup), findsNothing);
          final detail = find.byKey(
            PageStorageKey(('report-reading-detail', method, 0)),
          );
          final toggle = find.descendant(of: detail, matching: find.text('更多'));
          await tester.ensureVisible(toggle);
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          expect(
            find.descendant(
              of: detail,
              matching: find.byType(ReadingReportDetails),
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
      },
    );
  }
}
