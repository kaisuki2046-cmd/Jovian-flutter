import 'dart:ui' show ClipOp;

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
  final arrows = <Rect>[];
  final gaps = <Rect>[];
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
  void clipRect(
    Rect rect, {
    ClipOp clipOp = ClipOp.intersect,
    bool doAntiAlias = true,
  }) {
    if (clipOp == ClipOp.difference) gaps.add(rect);
  }

  @override
  void drawPath(Path path, Paint paint) {
    if (paint.style == PaintingStyle.fill) {
      strokes.add(path.transform(_transforms.last.storage).getBounds());
    } else if (paint.strokeWidth >= 1) {
      arrows.add(path.transform(_transforms.last.storage).getBounds());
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

  testWidgets('六爻在动爻原位画出阴阳变化，静爻不变，图下只保留卦名', (tester) async {
    final report = offlineReportSample().report!.toJson();
    final paragraphs = report['liuyao'] as List;
    for (final (values, basis) in const [
      ([9, 8, 7, 8, 8, 8], '初爻'),
      ([7, 8, 7, 6, 8, 8], '动爻'),
      ([9, 6, 7, 8, 8, 6], '动爻与变卦'),
      ([7, 8, 7, 8, 8, 8], '世应'),
    ]) {
      final coins = [
        for (final value in values)
          for (var i = 0; i < 3; i++) i < value - 6 ? .75 : .25,
      ].iterator;
      final ritual = GuideRitual(
        question: '这周出行顺利吗？',
        focus: '出行安排',
        automatic: true,
        now: () => DateTime.utc(2026, 12, 16),
        random: () => coins.moveNext() ? coins.current : .25,
      );
      paragraphs[1] = {'text': '$basis提示先确认时间。', 'detail': '核对安排。'};
      final reading = OnlineReading(
        ritual.snapshot,
        report: parseSavedProReport(report),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReadingReportDialog(
              key: ObjectKey(reading),
              revealTarotOnOpen: true,
              reading: reading,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('六爻'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(seconds: 1));
      final base = reading.snapshot.chart!.liuyao.base;
      final entries = tester
          .widgetList<JournalEntry>(find.byType(JournalEntry))
          .toList();
      expect(entries, hasLength(3));
      for (final (index, entry) in entries.indexed) {
        final column = find.byWidget(entry.figure);
        final name = index == 2 ? base.changed.name : base.primary.name;
        final captions = find.descendant(
          of: column,
          matching: find.byType(Text),
        );
        expect(tester.widget<Text>(captions).data, name);
        final painting = find.descendant(
          of: column,
          matching: find.byType(CustomPaint),
        );
        _InkRecording frame() {
          final canvas = _InkRecording();
          tester
              .widget<CustomPaint>(painting)
              .painter!
              .paint(canvas, const Size(100, 82));
          expect(canvas.arrows, isEmpty);
          return canvas;
        }

        final start = frame();
        if (index == 1) await tester.pump(const Duration(seconds: 2));
        final middle = frame();
        if (index == 1) await tester.pump(const Duration(milliseconds: 1500));
        final end = frame();
        expect(middle.strokes, start.strokes);
        expect(end.strokes, start.strokes);
        for (var i = 0; i < 6; i++) {
          final y = 41 + (2.5 - i) * 12.7;
          bool onRow(Rect r) => (r.center.dy - y).abs() < 5;
          double gap(_InkRecording ink) {
            final hole = ink.gaps.where(onRow).singleOrNull;
            if (hole == null) return 0;
            expect(hole.center.dx, 50);
            return hole.width;
          }

          final before = base.primary.yangLines[i];
          final after = base.changed.yangLines[i];
          if (index == 1 && before != after) {
            expect(gap(start), before ? 0 : 14);
            expect(gap(middle), closeTo(7, .2));
            expect(gap(end), after ? 0 : 14);
          } else {
            expect([gap(start), gap(middle), gap(end)], everyElement(0));
            final yang = index == 2 ? after : before;
            expect(start.strokes.where(onRow), hasLength(yang ? 1 : 2));
          }
        }
      }
    }
  });

  for (final dark in [false, true]) {
    test('report ink stays legible on a near-neutral surface, dark=$dark', () {
      final mode = dark ? Brightness.dark : Brightness.light;
      final paper = JournalPaper.background(mode);
      expect(paper.a, 1);
      expect(paper.b - paper.r, inInclusiveRange(0, .03));
      final base = paper.computeLuminance() + .05;
      double contrast(Color ink) {
        final text = ink.computeLuminance() + .05;
        return dark ? text / base : base / text;
      }

      expect(contrast(JournalPaper.ink(mode)), greaterThanOrEqualTo(7));
      expect(contrast(JournalPaper.secondary(mode)), greaterThanOrEqualTo(4.5));
    });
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
          final tarot = method == ReadingReportMethod.tarot;
          final family = tarot ? 'GrenzeGotisch' : 'JovianLiuyaoChangHei';
          expect(find.byType(SegmentedButton<JournalTypeface>), findsNothing);
          for (final label in [
            find.text('解读报告'),
            find.byKey(const ValueKey('report-date')),
            find.text(reading.snapshot.question),
            find.text('01'),
            find.text('tips'),
          ]) {
            final style = tester.widget<Text>(label).style!;
            expect(style.fontFamily, family, reason: label.toString());
            if (tarot) {
              expect(style.fontFamilyFallback?.first, 'JovianTarotGothic');
              expect(
                style.fontFeatures,
                contains(const FontFeature.liningFigures()),
              );
            }
          }
          expect(tester.widget<Text>(button).style?.fontFamily, family);
          final entry = find.byKey(
            ValueKey(('report-reading-entry', method, 0)),
          );
          final memo = find.byKey(
            ValueKey(('report-memo', method)),
            skipOffstage: false,
          );
          expect(memo, findsOneWidget);
          void checkWritingPaper() {
            final paper = find.ancestor(
              of: entry,
              matching: find.byType(JournalWriting),
            );
            final background = find
                .descendant(of: paper, matching: find.byType(DecoratedBox))
                .first;
            final decoration =
                tester.widget<DecoratedBox>(background).decoration
                    as BoxDecoration;
            expect(decoration.color, isNull);
            expect(decoration.image, isNull);
            expect(decoration.border, isNotNull);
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
            final paragraph = find.descendant(
              of: entries.first,
              matching: find.byType(ReadingReportSection),
            );
            final writing = tester.getRect(paragraph);
            final summary = find.descendant(
              of: memo,
              matching: find.byType(ReadingReportSection),
              skipOffstage: false,
            );
            for (final section in [paragraph, summary]) {
              final text = find
                  .descendant(
                    of: section,
                    matching: find.byType(Text),
                    skipOffstage: false,
                  )
                  .first;
              final body = DefaultTextStyle.of(tester.element(text)).style;
              if (method == ReadingReportMethod.tarot) {
                expect(body.fontFamily, 'GrenzeGotisch');
                expect(body.fontFamilyFallback?.first, 'JovianTarotGothic');
                expect(
                  body.fontFeatures,
                  contains(const FontFeature.liningFigures()),
                );
                expect(body.fontSize, 15);
                expect(body.letterSpacing, .6);
              } else {
                expect(body.fontFamily, family);
                expect(body.fontSize, 15);
                expect(body.fontFamilyFallback?.first, 'JovianSansSC');
              }
            }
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
            final before = tester
                .widget<Dialog>(
                  find.byKey(const ValueKey('reading-report-dialog')),
                )
                .backgroundColor;
            expect(
              before,
              JournalPaper.background(
                dark ? Brightness.dark : Brightness.light,
              ),
            );
            await tester.tap(entry);
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<Dialog>(
                    find.byKey(const ValueKey('reading-report-dialog')),
                  )
                  .backgroundColor,
              before,
            );
            checkWritingPaper();
            final more = find.text('更多');
            expect(more, findsOneWidget);
            expect(
              DefaultTextStyle.of(tester.element(more)).style.fontFamily,
              'GrenzeGotisch',
            );
            for (final label in [
              '现状',
              chart.tarot.cards.first.face.card.name,
            ]) {
              final style = tester.widget<Text>(find.text(label)).style!;
              expect(style.fontFamilyFallback?.first, 'JovianTarotGothic');
            }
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
          final page = find.byKey(PageStorageKey(('report-page', method)));
          final scroll = tester
              .state<ScrollableState>(
                find
                    .descendant(of: page, matching: find.byType(Scrollable))
                    .first,
              )
              .position;
          expect(scroll.pixels, greaterThan(0));
          expect(
            tester.widget<HexagramGroup>(find.byType(HexagramGroup)).typeface,
            JournalTypeface.liuyao,
          );
          final name = find.text(chart.liuyao.base.primary.name).first;
          expect(tester.widget<Text>(name).style?.fontFamily, family);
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
