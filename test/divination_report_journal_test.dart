import 'package:flutter_test/flutter_test.dart';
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
        for (final method in ReadingReportMethod.values) {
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
            if (method != ReadingReportMethod.meihua) {
              final area = tester.getRect(background);
              final entries = find.descendant(
                of: paper,
                matching: find.byType(JournalEntry),
              );
              expect(entries, findsNWidgets(3));
              expect(area.left, greaterThan(tester.getTopRight(entry).dx));
              expect(area.top, tester.getTopLeft(entries.first).dy);
              expect(
                area.bottom,
                greaterThanOrEqualTo(tester.getBottomLeft(entries.last).dy),
              );
            }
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
            expect(find.text('查看详细解释'), findsNothing);
            expect(
              tester
                  .widgetList<JournalWriting>(find.byType(JournalWriting))
                  .any((w) => w.tinted),
              isFalse,
            );
            await tester.tap(entry);
            await tester.pumpAndSettle();
            checkWritingPaper();
            expect(find.text('查看详细解释'), findsOneWidget);
            expect(
              find.text(chart.tarot.cards.first.face.card.name),
              findsOneWidget,
            );
            continue;
          }
          checkWritingPaper();
          final meihua = method == ReadingReportMethod.meihua;
          if (meihua) {
            final clock = find.byKey(const ValueKey('meihua-report-clock'));
            final dialInk = tester.widget<BrushHexagram>(
              find.descendant(of: clock, matching: find.byType(BrushHexagram)),
            );
            expect(dialInk.style, HexagramStyle.liuyao);
            expect(dialInk.figure.hexagram, chart.meihua.primary);
            expect(dialInk.figure.moving, [chart.meihua.moving]);
            Finder facts(int index) =>
                find.byKey(ValueKey(('meihua-report-facts', index)));
            expect(
              find.descendant(
                of: clock,
                matching: find.text('${two(date.hour)}:${two(date.minute)} 起卦'),
              ),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: clock,
                matching: find.text(chart.meihua.primary.name),
              ),
              findsOneWidget,
            );
            for (final (index, label) in [
              (0, '体卦'),
              (0, '用卦'),
              (1, chart.meihua.nuclear.name),
              (2, chart.meihua.changed.name),
            ]) {
              expect(
                find.descendant(of: facts(index), matching: find.text(label)),
                findsOneWidget,
              );
            }
            final entries = [
              for (var i = 0; i < 3; i++)
                find.byKey(ValueKey(('report-reading-entry', method, i))),
            ];
            for (final (i, row) in entries.indexed) {
              final left = tester.getRect(facts(i));
              final right = tester.getRect(row);
              if (left.right <= right.left) {
                expect(right.top - left.top, inInclusiveRange(0, 35));
              } else {
                expect(right.top - left.bottom, inInclusiveRange(0, 35));
              }
              expect(
                tester.widget<ReadingReportSection>(row).paragraphIndex,
                i,
              );
              if (i > 0)
                expect(
                  tester.getTopLeft(row).dy,
                  greaterThan(tester.getBottomLeft(entries[i - 1]).dy),
                );
              expect(
                tester.getBottomLeft(row).dy,
                lessThan(tester.getTopLeft(memo).dy),
              );
              final toggle = find.descendant(
                of: find.byKey(
                  PageStorageKey(('report-reading-detail', method, i)),
                ),
                matching: find.text('展开'),
              );
              await tester.ensureVisible(toggle);
              await tester.pumpAndSettle();
              await tester.tap(toggle);
              await tester.pumpAndSettle();
              expect(find.byType(ReadingReportDetails), findsNWidgets(i + 1));
              final terms = tester
                  .widget<ReadingReportDetails>(
                    find.byType(ReadingReportDetails).at(i),
                  )
                  .facts;
              expect(
                terms.map((item) => item.$1),
                contains(['生克', '上互', '变用'][i]),
              );
            }
            expect(find.text('收起'), findsNWidgets(3));
            await tester.ensureVisible(memo);
            await tester.pumpAndSettle();
            expect(find.textContaining('行动建议 · 每天只提前约好'), findsOneWidget);
            final chartDetails = find.byKey(
              PageStorageKey(('report-details', method)),
            );
            final showChart = find.descendant(
              of: chartDetails,
              matching: find.text('查看详细解释'),
            );
            await tester.ensureVisible(showChart);
            await tester.pumpAndSettle();
            await tester.tap(showChart);
            await tester.pumpAndSettle();
            expect(find.text(chart.meihua.interpretation), findsNothing);
            expect(find.text(chart.meihua.nuclear.theme), findsNothing);
            expect(
              find.text(
                '${chart.meihua.relation} → ${chart.meihua.changedRelation}',
              ),
              findsOneWidget,
            );
          } else {
            expect(
              find.byKey(const ValueKey('meihua-report-clock')),
              findsNothing,
            );
            expect(find.byType(JournalEntry), findsNWidgets(3));
          }
          final images = find.byType(BrushHexagram);
          final expected = method == ReadingReportMethod.liuyao
              ? [
                  chart.liuyao.base.primary,
                  if (chart.liuyao.base.moving.isNotEmpty)
                    chart.liuyao.base.changed,
                ]
              : [
                  chart.meihua.primary,
                  chart.meihua.nuclear,
                  chart.meihua.changed,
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
          if (!meihua) {
            expect(
              find.descendant(of: entry, matching: images),
              findsOneWidget,
            );
          }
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
          if (meihua) {
            expect(tester.takeException(), isNull);
            continue;
          }
          final detail = find.byKey(
            PageStorageKey(('report-reading-detail', method, 0)),
          );
          final toggle = find.descendant(
            of: detail,
            matching: find.text('查看详细解释'),
          );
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
