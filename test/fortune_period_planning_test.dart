import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../src/features/fortune/view/fortune_dashboard_card.dart';
import '../src/features/fortune/view/fortune_example_orbit.dart';
import '../src/features/fortune/view/fortune_glass_glyph.dart';
import '../src/features/fortune/view/fortune_lucky_color_swatches.dart';
import '../src/features/fortune/view/fortune_month_calendar.dart';
import '../src/features/fortune/view/fortune_period_overview.dart';
import '../src/features/fortune/view/fortune_period_pager.dart';
import '../src/ui/liquid_glass.dart';
import '../src/features/fortune/view/fortune_period_palette.dart';
import '../src/features/fortune/view/fortune_period_planning.dart';
import '../src/features/fortune/view/fortune_topic_illustration.dart';
import '../src/ui/interface_language.dart';
import '../src/ui/theme.dart';

void main() {
  testWidgets('daily illustrations rotate over the 24-day artwork cycle', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final assets = <String>{};
    final palettes = <String>{};
    for (var offset = 0; offset < 24; offset++) {
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.dark),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: jovianPagePadding,
              child: FortunePeriodOverview(
                period: FortunePeriod.day,
                date: DateTime.utc(2026, 12, 18 + offset),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final images = [
        for (final card in ['outing', 'romance', 'wealth'])
          tester.widget<Image>(
            find.descendant(
              of: find.byKey(ValueKey('fortune-$card-card')),
              matching: find.byType(Image),
            ),
          ),
      ];
      final paths = images.map((w) => (w.image as AssetImage).assetName);
      assets.addAll(paths);
      final swatches = tester.widget<FortuneColorDiamonds>(
        find.byType(FortuneColorDiamonds),
      );
      palettes.add(swatches.colors.map((s) => s.label).join(','));
      if (offset == 0) {
        expect(paths, [
          'src/features/fortune/assets/outing/transit.png',
          'src/features/fortune/assets/peach_blossom/rounded.png',
          'src/features/fortune/assets/wealth-coin.png',
        ]);
        expect(images.first.alignment, const Alignment(0, .75));
        expect(swatches.colors.map((s) => s.color), [
          const Color(0xffdfa9ba),
          const Color(0xffd7c5aa),
        ]);
      }
      expect(tester.takeException(), isNull);
    }
    expect(assets.where((p) => p.contains('/outing/')), hasLength(4));
    expect(assets.where((p) => p.contains('/peach_blossom/')), hasLength(3));
    expect(assets, hasLength(8));
    expect(palettes, hasLength(8));
  });

  testWidgets('daily cards center captions and keep headings left aligned', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final (width, brightness, day, swatchCount) in [
      (320.0, Brightness.light, 12, 2),
      (320.0, Brightness.dark, 13, 3),
      (390.0, Brightness.light, 13, 3),
      (390.0, Brightness.dark, 12, 2),
    ]) {
      tester.view.physicalSize = Size(width, 700);
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: jovianPagePadding,
              child: FortunePeriodOverview(
                period: FortunePeriod.day,
                date: DateTime.utc(2026, 12, day),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expectOverviewAlignment(tester);
      final cards = [
        for (final name in ['outing', 'romance', 'wealth', 'colors'])
          find.byKey(ValueKey('fortune-$name-card')),
      ];
      final bounds = cards.map(tester.getRect).toList();
      expect(bounds.map((rect) => rect.size), everyElement(bounds.first.size));
      expect(bounds.first.height, lessThanOrEqualTo(207));
      expect(bounds.last.bottom - bounds.first.top, lessThanOrEqualTo(426));
      expect(bounds[0].top, bounds[1].top);
      expect(bounds[2].top, bounds[3].top);
      expect(bounds[0].left, bounds[2].left);
      expect(bounds[1].left, bounds[3].left);

      Finder cardText(Finder card, String text) =>
          find.descendant(of: card, matching: find.text(text));
      RenderParagraph paragraph(Finder text) =>
          tester.renderObject<RenderParagraph>(text);
      double baseline(Finder text) {
        final render = paragraph(text);
        final painter = TextPainter(
          text: render.text,
          textDirection: render.textDirection,
          textScaler: render.textScaler,
        )..layout(maxWidth: render.size.width);
        final baseline = painter.computeLineMetrics().first.baseline;
        painter.dispose();
        return tester.getTopLeft(text).dy + baseline;
      }

      final headings = [
        for (final (index, title) in ['出行建议', '桃花运', '财运', '幸运色'].indexed)
          cardText(cards[index], title),
      ];
      expect(baseline(headings[0]), closeTo(baseline(headings[1]), .01));
      expect(baseline(headings[2]), closeTo(baseline(headings[3]), .01));
      for (final heading in [
        ...headings,
        for (final title in ['运势示例', '行动建议', '幸运指南', '时辰提示']) find.text(title),
      ]) {
        expectCardHeading(tester, heading);
        final text = paragraph(heading);
        expect(text.size.height, closeTo(text.preferredLineHeight, .01));
      }
      for (final label in ['感情方向 · 东北', '戌时 · 19:00–21:00']) {
        final text = paragraph(find.text(label));
        expect(text.textAlign, TextAlign.start);
        expect(text.text.style!.fontSize, 12);
      }
      final advice = fortunePeriodSamples[FortunePeriod.day]!.advice;
      expect(paragraph(find.text(advice)).textAlign, TextAlign.start);

      final ink = paragraph(headings.first).text.style!.color!;
      if (brightness == Brightness.light) expect(ink, Colors.black);
      for (final (index, card) in cards.indexed) {
        final panel = tester.widget<FortuneDashboardCard>(
          index == 0
              ? find.descendant(
                  of: card,
                  matching: find.byType(FortuneDashboardCard),
                )
              : card,
        );
        expect(contrast(ink, panel.surfaceColor!), greaterThanOrEqualTo(4.5));
        final heading = headings[index];
        if (index == 1 || index == 2) expectCenteredLines(tester, card);
        final headingWidget = tester.widget<Text>(heading);
        final styles = find.descendant(of: card, matching: find.byType(Text));
        for (final text in tester.widgetList<Text>(styles)) {
          final rendered = paragraph(find.byWidget(text));
          final style = rendered.text.style!;
          final isHeading = identical(text, headingWidget);
          expect(
            rendered.textAlign,
            isHeading || index == 0 ? TextAlign.start : TextAlign.center,
          );
          expect(style.color, ink);
          expect(style.fontSize, isHeading ? 14 : 12);
          expect(
            style.fontWeight,
            isHeading ? FontWeight.w700 : FontWeight.w400,
          );
          expect(style.height, isHeading ? 20 / 14 : 1.5);
          expect(rendered.didExceedMaxLines, isFalse);
        }
      }
      expectOutingAlignment(tester);
      final picture = find.descendant(
        of: cards.first,
        matching: find.byType(Image),
      );
      expect(tester.getSize(picture).height, lessThanOrEqualTo(64));
      expect(find.byType(FortuneWealthCoinArt), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FortunePeachBlossomArt),
          matching: find.byType(ColorFiltered),
        ),
        findsOneWidget,
      );
      final swatches = find.byType(FortuneLuckyColorSwatches);
      final artwork = tester.getRect(swatches);
      final boxes = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: swatches, matching: find.byType(DecoratedBox)),
          )
          .toList();
      final swatchBounds = [
        for (final box in boxes) diamondBounds(tester, find.byWidget(box)),
      ];
      expect(swatchBounds, hasLength(swatchCount));
      expect(swatchBounds.first.left, greaterThanOrEqualTo(artwork.left));
      expect(swatchBounds.last.right, lessThanOrEqualTo(artwork.right));
      expect(
        (swatchBounds.first.left + swatchBounds.last.right) / 2,
        closeTo(artwork.center.dx, .01),
      );
      final labels = <Finder>[];
      for (final (index, shade)
          in tester
              .widget<FortuneLuckyColorSwatches>(swatches)
              .colors
              .indexed) {
        final tile = swatchBounds[index];
        expect(tile.center.dy, closeTo(artwork.top + 32, .01));
        expect(tile.height, inInclusiveRange(44, 64));
        if (index > 0) {
          final previous = swatchBounds[index - 1];
          expect(
            tile.center.dx - previous.center.dx,
            inInclusiveRange(tile.width * .65, tile.width * .8),
          );
        }
        final label = cardText(cards.last, shade.label);
        labels.add(label);
        final labelBounds = tester.getRect(label);
        expect(labelBounds.top, greaterThan(tile.bottom));
        expect(labelBounds.height, closeTo(18, .01));
        expect(labelBounds.center.dx, closeTo(tile.center.dx, 7));
        final decoration = boxes[index].decoration as BoxDecoration;
        expect(decoration.borderRadius, isNotNull);
        expect(decoration.boxShadow!.single.blurRadius, greaterThan(0));
        expect(decoration.color, shade.color);
        expect(decoration.gradient, isNull);
        if (shade.label == '珍珠白') {
          final border = (decoration.border! as Border).top;
          expect(
            contrast(Color.alphaBlend(border.color, shade.color), shade.color),
            greaterThan(1.5),
          );
        }
      }
      expect(baseline(labels.first), closeTo(baseline(labels.last), .01));
      final daySample = fortunePeriodSamples[FortunePeriod.day]!;
      for (final (card, summary) in [
        (cards[1], daySample.romance.summary),
        (cards[2], daySample.finances.summary),
      ]) {
        final clauses = summary.split('，');
        final first = cardText(card, '${clauses.first}，');
        final last = cardText(card, clauses.last);
        expect(
          baseline(last) - baseline(first),
          closeTo(width == 320 ? 18 : 0, .01),
        );
        expect(paragraph(last).size.height, closeTo(18, .01));
        if (card == cards[1]) {
          expect(
            baseline(cardText(cards.first, '宜')),
            closeTo(baseline(first), .01),
          );
        } else {
          expect(baseline(labels.first), closeTo(baseline(first), .01));
        }
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('large text stacks all topics and retains full outing copy', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: jovianPagePadding,
            child: FortunePeriodOverview(
              period: FortunePeriod.day,
              date: DateTime.utc(2026, 12, 12),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expectOverviewAlignment(tester);
    final bounds = <Rect>[];
    for (final name in ['outing', 'romance', 'wealth', 'colors']) {
      final card = find.byKey(ValueKey('fortune-$name-card'));
      bounds.add(tester.getRect(card));
      if (name == 'romance' || name == 'wealth') {
        expectCenteredLines(tester, card);
      }
    }
    expect(bounds.map((rect) => rect.left).toSet(), hasLength(1));
    expect(bounds.map((rect) => rect.width).toSet(), hasLength(1));
    expect(
      bounds.map((rect) => rect.height),
      everyElement(lessThanOrEqualTo(293)),
    );
    for (var index = 1; index < bounds.length; index++) {
      expect(bounds[index].top, greaterThan(bounds[index - 1].bottom));
    }
    expectOutingAlignment(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'note diamonds retain all colors, including an old single-color snapshot',
    (tester) async {
      final pair = fortuneLuckyColorsForDate(DateTime.utc(2026, 12, 12));
      final trio = fortuneLuckyColorsForDate(DateTime.utc(2026, 12, 13));
      for (final shades in [
        [pair.first],
        [pair.last],
        pair,
        trio,
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FortuneLuckyColorSwatches(
                colors: shades,
                artworkHeight: 64,
                labelColor: Colors.deepPurple,
              ),
            ),
          ),
        );
        final swatches = find.byType(FortuneLuckyColorSwatches);
        final squares = find.descendant(
          of: swatches,
          matching: find.byType(DecoratedBox),
        );
        expect(squares, findsNWidgets(shades.length));
        for (final (index, shade) in shades.indexed) {
          final diamond = diamondBounds(tester, squares.at(index));
          final label = find.text(shade.label);
          expect(tester.getRect(label).top, greaterThan(diamond.bottom));
          final paragraph = tester.renderObject<RenderParagraph>(label);
          expect(
            paragraph.size.height,
            closeTo(paragraph.preferredLineHeight, .01),
          );
          expect(paragraph.text.style!.color, Colors.deepPurple);
        }
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('large translated color labels stay readable without clipping', (
    tester,
  ) async {
    final shades = fortuneLuckyColorsForDate(DateTime.utc(2026, 12, 13));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [interfaceStringsDelegate],
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: SizedBox(
              width: 260,
              child: FortuneLuckyColorSwatches(
                colors: shades,
                artworkHeight: 64,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final area = tester.getRect(find.byType(FortuneLuckyColorSwatches));
    for (final shade in shades) {
      final label = find.text(InterfaceLanguage.english.label(shade.label));
      expect(area.contains(tester.getCenter(label)), isTrue);
      expect(
        tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
        isFalse,
      );
    }
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'period cards keep distinct accents and themed surfaces in $brightness',
      (tester) async {
        var selected = FortunePeriod.day;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, update) => FortunePeriodPager(
                  period: selected,
                  onSelect: (next) => update(() => selected = next),
                  content: SingleChildScrollView(
                    child: FortunePeriodOverview(
                      period: selected,
                      date: DateTime.utc(2026, 12, 12),
                    ),
                  ),
                  preview: (_) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );

        final strip = find.byKey(const ValueKey('fortune-period-switcher'));
        final track = tester.widget<DecoratedBox>(
          find.descendant(of: strip, matching: find.byType(DecoratedBox)).first,
        );
        expect(
          (track.decoration as BoxDecoration).color,
          brightness == Brightness.light
              ? const Color(0x99ffffff)
              : Theme.of(tester.element(strip)).colorScheme.surfaceContainerLow,
        );

        final selectedFills = <Color>{};
        for (final (period, supportingCards) in [
          (FortunePeriod.day, ['桃花运']),
          (FortunePeriod.week, ['一周节奏', '工作与安排', '关系与休息']),
          (FortunePeriod.month, ['本月重点']),
          (FortunePeriod.year, ['四季路线图', '年度机会与挑战', '年度主题']),
        ]) {
          if (period != selected) {
            await tester.tap(
              find.byKey(ValueKey(('fortune-period-tab', period))),
            );
            await tester.pumpAndSettle();
          }
          final colors = fortunePeriodColors(period, brightness);
          expectOverviewAlignment(tester);
          final orbit = tester.widget<FortuneExampleOrbit>(
            find.byType(FortuneExampleOrbit),
          );
          expect(orbit.colors, colors.orbit);
          expect(orbit.period, period);
          final heroPainter = tester
              .widgetList<CustomPaint>(
                find.descendant(
                  of: find.byType(FortuneExampleOrbit),
                  matching: find.byType(CustomPaint),
                ),
              )
              .map((p) => p.painter)
              .whereType<FortuneGlyphPainter>()
              .single;
          expect(
            heroPainter.motif,
            const {
              FortunePeriod.day: FortuneMotif.sunrise,
              FortunePeriod.week: FortuneMotif.agenda,
              FortunePeriod.month: FortuneMotif.crescent,
              FortunePeriod.year: FortuneMotif.crown,
            }[period],
          );
          expect(
            contrast(orbit.colors.star, colors.lead),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            contrast(orbit.colors.planet, orbit.colors.core),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            orbit.colors.core.computeLuminance() < .5,
            brightness == Brightness.dark,
          );
          final hero = tester.widget<Material>(
            find
                .descendant(
                  of: find.byKey(
                    const ValueKey('fortune-overview-reading-card'),
                  ),
                  matching: find.byType(Material),
                )
                .first,
          );
          final thumb = find.byKey(const ValueKey('fortune-period-thumb'));
          final decoration =
              tester.widget<DecoratedBox>(thumb).decoration as BoxDecoration;
          if (brightness == Brightness.light) {
            final cards = find.byType(FortuneDashboardCard);
            for (var i = 0; i < cards.evaluate().length; i++) {
              final surface = find
                  .descendant(of: cards.at(i), matching: find.byType(Material))
                  .first;
              expect(
                tester.widget<Material>(surface).color,
                const Color(0x99ffffff),
              );
            }
          } else {
            expect(hero.color, colors.lead);
          }
          expect(decoration.color, colors.lead);
          expect(decoration.border, isNotNull);
          expect(find.byType(LiquidSegments), findsNothing);
          expect(
            tester.getCenter(thumb).dx,
            closeTo(
              tester
                  .getCenter(
                    find.byKey(ValueKey(('fortune-period-tab', period))),
                  )
                  .dx,
              .1,
            ),
          );
          expect(contrast(colors.ink, colors.lead), greaterThanOrEqualTo(4.5));
          selectedFills.add(decoration.color!);

          final supportingAccents = <Color>{};
          for (final title in supportingCards) {
            expectCardHeading(tester, find.text(title));
            final panel = tester.widget<FortuneDashboardCard>(
              find.ancestor(
                of: find.text(title),
                matching: find.byType(FortuneDashboardCard),
              ),
            );
            supportingAccents.add(panel.surfaceColor!);
            expect(
              contrast(panel.iconColor!, panel.surfaceColor!),
              greaterThanOrEqualTo(4.5),
            );
          }
          expect(supportingAccents, hasLength(supportingCards.length));
          if (period == FortunePeriod.week || period == FortunePeriod.year) {
            expect(supportingAccents, isNot(contains(colors.lead)));
            expect(supportingAccents, isNot(contains(colors.secondary)));
          } else {
            expect(supportingAccents.single, colors.secondary);
          }
        }
        expect(selectedFills, hasLength(4));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('month calendar keeps lunar dates readable in narrow dark mode', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        localizationsDelegates: const [interfaceStringsDelegate],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: FortuneMonthCalendar(today: DateTime.utc(2027, 1, 5)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final calendar = find.byType(FortuneMonthCalendar);
    final paper = find.descendant(
      of: calendar,
      matching: find.byType(Material),
    );
    expect(tester.widget<Material>(paper.first).color, Colors.white);
    final image = find.descendant(of: calendar, matching: find.byType(Image));
    expect(
      (tester.widget<Image>(image).image as AssetImage).assetName,
      endsWith('calendar-assistant-months.png'),
    );

    Finder day(int month, int day) =>
        find.byKey(ValueKey(('fortune-calendar-day', 2027, month, day)));
    final first = day(1, 1);
    final today = day(1, 5);
    expect(
      tester.getCenter(first).dx,
      closeTo(tester.getCenter(find.text('FRI')).dx, 1),
    );
    expect(
      tester.getCenter(day(1, 31)).dx,
      closeTo(tester.getCenter(find.text('SUN')).dx, 1),
    );
    final selection = find.descendant(
      of: today,
      matching: find.byType(Semantics),
    );
    expect(tester.widget<Semantics>(selection).properties.selected, isTrue);
    expect(
      find.descendant(of: today, matching: find.text('小寒')),
      findsOneWidget,
    );

    final next = find.byKey(const ValueKey('fortune-calendar-next-month'));
    expect(tester.getSize(next).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(day(2, 1), findsOneWidget);
    expect(today, findsNothing);
    await tester.tap(
      find.byKey(const ValueKey('fortune-calendar-current-month')),
    );
    await tester.pumpAndSettle();
    expect(today, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar artwork follows all months, the new year and Today', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: FortuneMonthCalendar(today: DateTime.utc(2026, 1, 5)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('fortune-calendar-next-month'));
    final prev = find.byKey(const ValueKey('fortune-calendar-previous-month'));
    final today = find.byKey(const ValueKey('fortune-calendar-current-month'));
    const activities = [
      '喝热可可',
      '提灯笼',
      '给新芽浇水',
      '撑伞听雨',
      '抱着郁金香',
      '放风筝',
      '吃西瓜',
      '套着泳圈玩水',
      '读书',
      '接枫叶',
      '捧着烤红薯',
      '堆雪人',
    ];
    final regions = <Offset>{};
    for (var month = 1; month <= 12; month++) {
      expect(
        find.text('2026 / ${month.toString().padLeft(2, '0')}'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('小章鱼${activities[month - 1]}'),
        findsOneWidget,
      );
      final frame = tester.widget<Positioned>(
        find
            .ancestor(of: find.byType(Image), matching: find.byType(Positioned))
            .first,
      );
      regions.add(Offset(frame.left!, frame.top!));
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(regions, hasLength(12));
    expect(find.text('2027 / 01'), findsOneWidget);
    expect(find.bySemanticsLabel('小章鱼喝热可可'), findsOneWidget);
    await tester.tap(prev);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('小章鱼堆雪人'), findsOneWidget);
    await tester.tap(today);
    await tester.pumpAndSettle();
    expect(find.text('2026 / 01'), findsOneWidget);
    expect(find.bySemanticsLabel('小章鱼喝热可可'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'planning previews keep details behind the card on a narrow screen',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.6)),
                child: const SingleChildScrollView(
                  padding: EdgeInsets.all(14),
                  child: FortunePeriodPlanning(
                    period: FortunePeriod.year,
                    showExamples: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      const detail = '盘点时间、预算和已有积累，选出今年最值得投入的一个长期目标。';
      expect(find.text('第一季度'), findsOneWidget);
      expect(find.text('第四季度'), findsOneWidget);
      expect(find.text(detail), findsNothing);
      await tester.tap(find.text('四季路线图'));
      await tester.pumpAndSettle();
      expect(find.text(detail), findsOneWidget);
      expect(
        tester.renderObject<RenderParagraph>(find.text(detail)).textAlign,
        TextAlign.start,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('published-report companion visibly labels prompts as a guide', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: FortunePeriodPlanning(period: FortunePeriod.week)),
      ),
    );
    expect(find.text('本周规划参考'), findsOneWidget);
    expect(find.text('周初'), findsOneWidget);
    expect(find.text('工作与安排'), findsNothing);
    expect(find.text('一周节奏'), findsNothing);
  });
}

// Transform the corners, since the local layout box is an unrotated square.
Rect diamondBounds(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder);
  final size = box.size;
  final top = box.localToGlobal(Offset.zero);
  final right = box.localToGlobal(size.topRight(Offset.zero));
  final bottom = box.localToGlobal(size.bottomRight(Offset.zero));
  final left = box.localToGlobal(size.bottomLeft(Offset.zero));
  expect(top.dx, closeTo(bottom.dx, .01));
  expect(left.dy, closeTo(right.dy, .01));
  expect(right.dx - left.dx, closeTo(bottom.dy - top.dy, .01));
  return Rect.fromLTRB(left.dx, top.dy, right.dx, bottom.dy);
}

void expectCardHeading(WidgetTester tester, Finder heading) {
  final card = find.ancestor(
    of: heading,
    matching: find.byType(FortuneDashboardCard),
  );
  final icon = find.descendant(
    of: card,
    matching: find.byIcon(tester.widget<FortuneDashboardCard>(card).icon),
  );
  expect(
    tester.renderObject<RenderParagraph>(heading).textAlign,
    TextAlign.start,
  );
  // The icon sits in a 26px square followed by a 7px gap.
  expect(
    tester.getTopLeft(heading).dx - tester.getCenter(icon).dx,
    closeTo(13 + 7, .01),
  );
}

// Check every run, including a short final phrase after a line break.
void expectCenteredLines(WidgetTester tester, Finder card) {
  final center = tester.getCenter(card).dx;
  final wraps = find.descendant(of: card, matching: find.byType(Wrap));
  expect(wraps, findsOneWidget);
  final lines = <double, Rect>{};
  for (final child in tester.widget<Wrap>(wraps).children) {
    final rect = tester.getRect(find.byWidget(child));
    lines[rect.top] = lines[rect.top]?.expandToInclude(rect) ?? rect;
  }
  for (final line in lines.values) {
    expect(line.center.dx, closeTo(center, .01));
  }
}

void expectOverviewAlignment(WidgetTester tester) {
  final card = find.byKey(const ValueKey('fortune-overview-reading-card'));
  final overview = tester.widget<FortuneOverviewReadingCard>(card);
  final left = tester.getTopLeft(card).dx + 17;
  for (final copy in [overview.headline, overview.reading]) {
    final text = find.descendant(of: card, matching: find.text(copy));
    expect(tester.getTopLeft(text).dx, closeTo(left, .01));
    expect(
      tester.renderObject<RenderParagraph>(text).textAlign,
      TextAlign.start,
    );
  }
}

void expectOutingAlignment(WidgetTester tester) {
  final card = find.byKey(const ValueKey('fortune-outing-card'));
  final outing = tester.widget<FortuneOutingCard>(card).advice;
  final favorable = expectOutingCopy(tester, '宜', outing.favorable);
  final unfavorable = expectOutingCopy(tester, '忌', outing.unfavorable);
  expect(favorable.left, closeTo(unfavorable.left, .01));
  final group = favorable.expandToInclude(unfavorable);
  expect(group.center.dx, closeTo(tester.getCenter(card).dx, .01));
}

Rect expectOutingCopy(WidgetTester tester, String label, String value) {
  final line = find.byWidgetPredicate(
    (widget) =>
        widget is Semantics && widget.properties.label == '$label $value',
  );
  expect(line, findsOneWidget);
  final segments = tester
      .widgetList<Text>(find.descendant(of: line, matching: find.byType(Text)))
      .toList();
  expect(segments.first.data, label);
  expect(segments.skip(1).map((text) => text.data).join(), value);
  final bounds = tester.getRect(line);
  final prefix = tester.getRect(find.byWidget(segments.first));
  expect(prefix.left, closeTo(bounds.left, .01));
  final checkedLines = <double>{};
  for (final segment in segments) {
    final rect = tester.getRect(find.byWidget(segment));
    if (segment != segments.first && checkedLines.add(rect.top)) {
      expect(rect.left, closeTo(prefix.right + 4, .01));
    }
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byWidget(segment),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(paragraph.size.height, closeTo(paragraph.preferredLineHeight, .01));
  }
  return bounds;
}

double contrast(Color ink, Color paper) {
  final a = ink.computeLuminance() + .05;
  final b = paper.computeLuminance() + .05;
  return a > b ? a / b : b / a;
}
