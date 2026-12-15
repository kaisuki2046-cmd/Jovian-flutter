import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../src/app/app_navigation.dart';
import '../src/app/main.dart';
import '../src/features/account/account.dart';
import '../src/features/fortune/model/fortune_daily_note_archive.dart';
import '../src/features/fortune/model/fortune_note_content.dart';
import '../src/features/fortune/view/fortune_lucky_color_swatches.dart';
import '../src/features/fortune/view/fortune_month_calendar.dart';
import '../src/features/fortune/view/fortune_note_history_page.dart';
import '../src/features/fortune/view/fortune_note_sheet.dart';
import '../src/features/fortune/view/fortune_period_overview.dart'
    show FortunePeriodOverview;
import '../src/features/fortune/view/fortune_period_pager.dart';
import '../src/features/social/view/message_components.dart';
import '../src/features/synastry/synastry.dart' show SynastryInviteLink;
import 'support/birth_picker_fixture.dart';

void main() {
  test('invitation routes retain their trusted origin and entry tab', () async {
    final origin = Uri.https('invite.example.test');
    final parser = JovianRouteParser(synastryOrigin: origin);
    const id = '00000000-0000-4000-8000-000000000001';
    final direct = JovianLocation(
      JovianTab.messages,
      synastryInvite: const SynastryInviteLink.direct(id),
    );
    expect(
      await parser.parseRouteInformation(
        parser.restoreRouteInformation(direct),
      ),
      direct,
    );
    final path = '/invites/synastry/${'a' * 43}';
    final external = await parser.parseRouteInformation(
      RouteInformation(uri: origin.resolve(path)),
    );
    expect(external.tab, JovianTab.synastry);
    expect(external.synastryInvite?.external, isTrue);
    expect(parser.restoreRouteInformation(external).uri, origin.resolve(path));
    final unknown = await parser.parseRouteInformation(
      RouteInformation(uri: Uri.https('other.example.test', path)),
    );
    expect(unknown.synastryInvite, isNull);
  });

  test(
    'daily lucky colors repeat by date and rotate through distinct palettes',
    () {
      final paletteSizes = <int>{};
      for (var day = 12; day < 44; day++) {
        final date = DateTime(2026, 12, day);
        final colors = fortuneLuckyColorsForDate(date);
        final later = DateTime.utc(date.year, date.month, date.day, 23, 59);
        expect(fortuneLuckyColorsForDate(later), colors);
        expect(fortuneLuckyColorsForDate(DateTime(2026, 12, day + 8)), colors);
        expect(colors, hasLength(inInclusiveRange(2, 3)));
        expect(
          colors.map((shade) => shade.color).toSet(),
          hasLength(colors.length),
        );
        expect(
          colors.map((shade) => shade.label).toSet(),
          hasLength(colors.length),
        );
        paletteSizes.add(colors.length);
        if (colors.length == 3) {
          expect(
            colors.map((shade) => shade.label.length),
            everyElement(lessThanOrEqualTo(3)),
          );
        }
      }
      expect(paletteSizes, {2, 3});
      expect(fortuneLuckyColorsForDate(DateTime(2026, 12, 12)), const [
        (label: '鼠尾草绿', color: Color(0xffa2b395)),
        (label: '珍珠白', color: Color(0xfff4eee3)),
      ]);
      expect(fortuneLuckyColorsForDate(DateTime(2026, 12, 13)), const [
        (label: '淡紫色', color: Color(0xffc2afd8)),
        (label: '天蓝', color: Color(0xff80b9e5)),
        (label: '奶黄', color: Color(0xfffcd675)),
      ]);
    },
  );

  test(
    'the first saved single-color daily note survives repeat views',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      FlutterSecureStorage.setMockInitialValues({});
      addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
      const archive = FortuneDailyNoteArchive();
      final earlier = FortuneDailyNote.forDate(DateTime(2026, 12, 12));
      final first = FortuneDailyNote(
        date: DateTime(2026, 12, 13),
        sample: fortunePeriodSamples[FortunePeriod.day]!,
        luckyColors: const [(label: '淡紫色', color: Color(0xffc2afd8))],
      );
      final repeated = FortuneDailyNote(
        date: first.date,
        sample: fortunePeriodSamples[FortunePeriod.week]!,
        luckyColors: fortuneLuckyColorsForDate(first.date),
      );
      expect(repeated.luckyColors, hasLength(3));
      await Future.wait([archive.remember(first), archive.remember(earlier)]);
      await archive.remember(repeated);
      final saved = await archive.read();
      expect(saved.map((note) => note.date), [first.date, earlier.date]);
      expect(saved.first.sample, first.sample);
      expect(saved.first.luckyColors, first.luckyColors);
    },
  );

  testWidgets(
    'daily note history has two columns and separates months by year',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      FlutterSecureStorage.setMockInitialValues({});
      addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
      final today = DateTime(2026, 1, 2);
      final past = DateTime(2025, 12, 31);
      final notes = [
        FortuneDailyNote.forDate(today),
        FortuneDailyNote.forDate(past),
        FortuneDailyNote(
          date: DateTime(2025, 12, 30),
          sample: fortunePeriodSamples[FortunePeriod.day]!,
          luckyColors: const [(label: '鼠尾草绿', color: Color(0xffa2b395))],
        ),
      ];
      for (final note in notes) {
        await const FortuneDailyNoteArchive().remember(note);
      }
      await tester.pumpWidget(
        MaterialApp(home: FortuneNoteHistoryPage(today: today)),
      );
      await tester.pumpAndSettle();
      final page = find.byType(FortuneNoteHistoryPage);
      final format = MaterialLocalizations.of(tester.element(page));
      final currentMonth = find.text(format.formatMonthYear(today)).first;
      final previousMonth = find.text(format.formatMonthYear(past)).first;
      final cards = [
        for (final note in notes)
          find.byKey(ValueKey(('fortune-history-note', note.dateKey))),
      ];
      expect(
        tester.getBottomLeft(currentMonth).dy,
        lessThan(tester.getTopLeft(cards[0]).dy),
      );
      expect(
        tester.getBottomLeft(cards[0]).dy,
        lessThan(tester.getTopLeft(previousMonth).dy),
      );
      expect(
        tester.getBottomLeft(previousMonth).dy,
        lessThan(tester.getTopLeft(cards[1]).dy),
      );
      expect(tester.getTopLeft(cards[1]).dy, tester.getTopLeft(cards[2]).dy);
      expect(
        tester.getTopLeft(cards[1]).dx,
        lessThan(tester.getTopLeft(cards[2]).dx),
      );
      await tester.tap(cards.last);
      await tester.pumpAndSettle();
      final savedSwatches = tester.widget<FortuneLuckyColorSwatches>(
        find.descendant(
          of: find.byType(FortunePeriodOverview),
          matching: find.byType(FortuneLuckyColorSwatches),
        ),
      );
      expect(savedSwatches.colors, notes.last.luckyColors);
      await tester.pageBack();
      await tester.pumpAndSettle();

      final scroll = find.descendant(
        of: page,
        matching: find.byType(Scrollable),
      );
      for (final (index, primary) in ['雾霾蓝', '雾紫', '苔绿', '燕麦黄'].indexed) {
        final entry = find.byKey(ValueKey(('fortune-history-sample', index)));
        await tester.scrollUntilVisible(entry, 150, scrollable: scroll);
        final sheet = tester.widget<FortuneNoteSheet>(
          find.descendant(of: entry, matching: find.byType(FortuneNoteSheet)),
        );
        expect(sheet.luckyColors, hasLength(inInclusiveRange(2, 3)));
        expect(sheet.luckyColors.first.label, primary);
        expect(
          sheet.luckyColors.map((shade) => shade.color).toSet(),
          hasLength(sheet.luckyColors.length),
        );
      }
    },
  );

  test(
    'public paths round trip and a fortune archive stays out of the URL',
    () async {
      const parser = JovianRouteParser();
      for (final tab in JovianTab.values) {
        final path = tab.path;
        final result = await parser.parseRouteInformation(
          RouteInformation(uri: Uri.parse(path)),
        );
        expect(result.tab, tab);
        expect(parser.restoreRouteInformation(result).uri.path, path);
      }
      final archiveId = 'a' * 64;
      final fortune = await parser.parseRouteInformation(
        RouteInformation(uri: Uri.parse('/modules/fortune/'), state: archiveId),
      );
      expect(fortune.tab, JovianTab.destiny);
      expect(fortune.archiveId, archiveId);
      final restored = parser.restoreRouteInformation(fortune);
      expect(restored.uri.toString(), '/modules/fortune');
      expect(restored.state, archiveId);
      final monthly = await parser.parseRouteInformation(
        RouteInformation(
          uri: Uri.parse('/fortune?period=month'),
          state: archiveId,
        ),
      );
      expect(monthly.fortunePeriod, FortunePeriod.month);
      final monthlyRoute = parser.restoreRouteInformation(monthly);
      expect(monthlyRoute.uri.toString(), '/fortune?period=month');
      expect(monthlyRoute.state, archiveId);
      expect(await parser.parseRouteInformation(monthlyRoute), monthly);
      final unknown = await parser.parseRouteInformation(
        RouteInformation(uri: Uri.parse('/missing'), state: archiveId),
      );
      expect(unknown.tab, JovianTab.destiny);
      expect(unknown.archiveId, isNull);
    },
  );

  testWidgets(
    'destiny notes track a swipe, wrap, and open the selected forecast',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const JovianApp());
      await tester.pumpAndSettle();

      expect(find.text('今日运势'), findsOneWidget);
      final firstIcon = find.byKey(
        const ValueKey(('fortune-topic-icon', FortuneNoteTopic.daily)),
      );
      final iconTop = tester.getTopLeft(firstIcon).dy;
      final titleRect = tester.getRect(find.text('今日运势'));
      expect(titleRect.center.dx, closeTo(160, .01));
      expect(iconTop - titleRect.bottom, inInclusiveRange(0, 22));
      expect(find.byTooltip('关闭动效'), findsNothing);
      expect(find.text('开始解读'), findsNothing);
      final todayNote = find.byKey(const ValueKey('destiny-note-front'));
      await tester.drag(todayNote, const Offset(0, -255));
      await tester.pumpAndSettle();
      expect(firstIcon.hitTestable(), findsNothing);
      await tester.dragFrom(const Offset(160, 125), const Offset(0, 370));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(firstIcon).dy, closeTo(iconTop, 1));
      final pager = find.byType(FortunePeriodPager).last;
      final periods = find.descendant(
        of: pager,
        matching: find.byKey(const ValueKey('fortune-period-switcher')),
      );
      final sections = find.byKey(const ValueKey('destiny-shortcut-switcher'));
      final sectionRect = tester.getRect(sections);
      final periodRect = tester.getRect(periods);
      expect(sectionRect.left, 16);
      expect(sectionRect.right, 304);
      expect(periodRect.width, closeTo(sectionRect.width, .01));
      expect(periodRect.height, closeTo(sectionRect.height, .01));
      expect(periodRect.left, sectionRect.left);
      expect(periodRect.top - sectionRect.bottom, closeTo(12, .01));
      Finder dot(FortuneNoteTopic topic) =>
          find.byKey(ValueKey(('fortune-topic-dot', topic)));
      Finder icon(FortuneNoteTopic topic) =>
          find.byKey(ValueKey(('fortune-topic-icon', topic)));
      for (final topic in FortuneNoteTopic.values) {
        expect(tester.widget<CustomPaint>(icon(topic)).painter, isNotNull);
        expect(
          tester.getBottomLeft(icon(topic)).dy,
          lessThan(tester.getTopLeft(dot(topic)).dy),
        );
        expect(
          tester.getCenter(icon(topic)).dx,
          closeTo(tester.getCenter(dot(topic)).dx, 1),
        );
      }
      void expectActiveDot(FortuneNoteTopic activeTopic) {
        final activeDot = dot(activeTopic);
        final activeStyle =
            tester.widget<AnimatedContainer>(activeDot).decoration
                as BoxDecoration;
        final activeIconSize = tester.getSize(icon(activeTopic)).width;
        expect(activeStyle.color, activeTopic.tone.notePaper);
        expect(
          (activeStyle.border! as Border).top.color,
          activeTopic.tone.accent,
        );
        final otherColors = <Color?>{};
        for (final topic in FortuneNoteTopic.values.where(
          (item) => item != activeTopic,
        )) {
          final inactiveDot = dot(topic);
          expect(tester.getSize(activeDot).width, 8);
          expect(tester.getSize(inactiveDot).width, 4);
          final style =
              tester.widget<AnimatedContainer>(inactiveDot).decoration
                  as BoxDecoration;
          expect(
            activeIconSize,
            greaterThan(tester.getSize(icon(topic)).width),
          );
          otherColors.add(style.color);
        }
        expect(otherColors, hasLength(1));
        expect(activeStyle.color, isNot(otherColors.single));
      }

      void expectPeriodPage(String label) {
        _expectModuleTitle(tester, '运势');
        final appBar = find.widgetWithText(AppBar, '运势');
        expect(
          tester.getCenter(periods).dx,
          closeTo(tester.getCenter(appBar).dx, 1),
        );
        final selected = tester.widget<FortunePeriodPager>(pager).period;
        expect(
          selected,
          FortunePeriod.values[const ['今日', '本周', '本月', '本年'].indexOf(label)],
        );
      }

      Future<void> finishFortuneTransition() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
      }

      final detailPages = find.descendant(
        of: pager,
        matching: find.byKey(const ValueKey('fortune-period-swipe')),
      );
      final activePeriod = find.descendant(
        of: pager,
        matching: find.byKey(const ValueKey('fortune-period-active')),
      );
      Finder detailText(String text) =>
          find.descendant(of: activePeriod, matching: find.text(text));

      const topics = ['出行建议', '桃花运', '财运'];
      void expectOutingNote(Finder note) {
        for (final label in ['出行建议', '宜', '忌']) {
          expect(
            find.descendant(of: note, matching: find.text(label)),
            findsOneWidget,
          );
        }
        for (final label in ['桃花运', '财运', '幸运色']) {
          expect(
            find.descendant(of: note, matching: find.text(label)),
            findsNothing,
          );
        }
        for (final side in ['left', 'right']) {
          expect(
            find.descendant(
              of: note,
              matching: find.byKey(ValueKey('destiny-note-$side-callouts')),
            ),
            findsNothing,
          );
        }
      }

      void expectTodayNote() {
        expectOutingNote(todayNote);
        final outings = find.byKey(const ValueKey('destiny-note-outings'));
        expect(
          tester.getCenter(outings).dx,
          closeTo(tester.getCenter(todayNote).dx, 1),
        );
        expect(find.text('大吉'), findsNothing);
        expect(tester.takeException(), isNull);
      }

      expectTodayNote();
      final date = find.byKey(const ValueKey('destiny-note-date'));
      final originalSheet = tester.widget<FortuneNoteSheet>(
        find.descendant(of: todayNote, matching: find.byType(FortuneNoteSheet)),
      );
      expect(
        tester.widget<Text>(date).data,
        MaterialLocalizations.of(
          tester.element(date),
        ).formatMediumDate(DateTime.now()),
      );
      expect(find.text('示例'), findsNothing);
      expectActiveDot(FortuneNoteTopic.daily);
      Color? activeDotColor() =>
          (tester
                      .widget<AnimatedContainer>(dot(FortuneNoteTopic.daily))
                      .decoration
                  as BoxDecoration)
              .color;
      final lightPaperDot = activeDotColor();
      final dateInk = tester.widget<Text>(date).style?.color;
      final platform = tester.binding.platformDispatcher;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      platform.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(todayNote)).brightness, Brightness.dark);
      expect(activeDotColor(), lightPaperDot);
      expect(tester.widget<Text>(date).style?.color, dateInk);
      platform.clearPlatformBrightnessTestValue();
      await tester.pumpAndSettle();

      final paper = tester.getSize(todayNote);
      expect(paper.width / 320, inInclusiveRange(.79, .84));
      expect(paper.height / paper.width, closeTo(1.26, .03));
      final sheetBounds = tester.getRect(todayNote);
      final assistant = tester.getRect(
        find.byKey(const ValueKey('destiny-note-assistant')),
      );
      expect(assistant.center.dx, closeTo(sheetBounds.center.dx, 1));
      expect(assistant.height, lessThanOrEqualTo(paper.height / 2));
      final details = find.text('点击查看详细');
      expect(tester.getCenter(details).dx, closeTo(sheetBounds.center.dx, 1));
      await tester.tap(details);
      await finishFortuneTransition();
      expectPeriodPage('今日');
      final calendar = find.byKey(const ValueKey('fortune-month-calendar'));
      expect(calendar, findsNothing);
      expect(detailText('行动建议'), findsOneWidget);
      for (final title in ['幸运色', ...topics]) {
        expect(detailText(title), findsOneWidget);
      }
      final swatchCard = find.descendant(
        of: activePeriod,
        matching: find.byKey(const ValueKey('fortune-colors-card')),
      );
      final swatches = tester.widget<FortuneLuckyColorSwatches>(
        find.descendant(
          of: swatchCard,
          matching: find.byType(FortuneLuckyColorSwatches),
        ),
      );
      expect(swatches.colors, originalSheet.luckyColors);
      for (final color in swatches.colors) {
        expect(detailText(color.label), findsOneWidget);
      }
      final outingCard = find.descendant(
        of: activePeriod,
        matching: find.byKey(const ValueKey('fortune-outing-card')),
      );
      final overviewCard = find.descendant(
        of: activePeriod,
        matching: find.byKey(const ValueKey('fortune-overview-reading-card')),
      );
      final periodSample = fortunePeriodSamples[FortunePeriod.day]!;
      final headline = find.descendant(
        of: overviewCard,
        matching: find.text(periodSample.summary),
      );
      final reading = find.descendant(
        of: overviewCard,
        matching: find.text(periodSample.reading),
      );
      expect(headline, findsOneWidget);
      expect(reading, findsOneWidget);
      expect(
        find.descendant(
          of: overviewCard,
          matching: find.byKey(const ValueKey('fortune-overview-orbit')),
        ),
        findsOneWidget,
      );
      expect(detailText(periodSample.reading), findsOneWidget);
      expect(
        tester.widget<Text>(headline).style!.fontSize!,
        greaterThan(tester.widget<Text>(reading).style!.fontSize!),
      );
      expect(
        tester.getTopLeft(headline).dy,
        lessThan(tester.getTopLeft(reading).dy),
      );
      expect(
        tester.getTopLeft(overviewCard).dy,
        lessThan(tester.getTopLeft(outingCard).dy),
      );
      final wealth = find.descendant(
        of: activePeriod,
        matching: find.byKey(const ValueKey('fortune-wealth-card')),
      );
      final romance = find.descendant(
        of: activePeriod,
        matching: find.byKey(const ValueKey('fortune-romance-card')),
      );
      final outingBounds = tester.getRect(outingCard);
      final romanceBounds = tester.getRect(romance);
      final wealthBounds = tester.getRect(wealth);
      final swatchBounds = tester.getRect(swatchCard);
      final overviewBounds = tester.getRect(overviewCard);
      expect(outingBounds.top, romanceBounds.top);
      expect(outingBounds.bottom, romanceBounds.bottom);
      expect(wealthBounds.top, swatchBounds.top);
      expect(wealthBounds.bottom, swatchBounds.bottom);
      expect(wealthBounds.top - outingBounds.bottom, closeTo(12, .1));
      expect(romanceBounds.left - outingBounds.right, closeTo(12, .1));
      expect(romanceBounds.size, outingBounds.size);
      expect(wealthBounds.size, outingBounds.size);
      expect(swatchBounds.size, outingBounds.size);
      expect(outingBounds.left, wealthBounds.left);
      expect(romanceBounds.right, swatchBounds.right);
      expect(outingBounds.left, overviewBounds.left);
      expect(romanceBounds.right, overviewBounds.right);
      expect(overviewBounds.left, tester.getRect(periods).left);
      expect(overviewBounds.right, tester.getRect(periods).right);
      expect(
        tester.getTopLeft(romance).dy,
        lessThan(tester.getTopLeft(detailText('行动建议')).dy),
      );
      Color? cardFill(Finder card) => tester
          .widget<Material>(
            find.descendant(of: card, matching: find.byType(Material)).first,
          )
          .color;
      final surfaceColors = [
        for (final card in [
          outingCard,
          swatchCard,
          wealth,
          romance,
          overviewCard,
        ])
          cardFill(card),
      ];
      expect(surfaceColors, everyElement(isNot(Colors.white)));
      expect(surfaceColors.toSet(), hasLength(5));
      final iconColors = <Color?>{};
      for (final (card, icon) in [
        (outingCard, Icons.directions_walk_rounded),
        (swatchCard, Icons.palette_rounded),
        (wealth, Icons.account_balance_wallet_rounded),
        (romance, Icons.favorite_rounded),
      ]) {
        iconColors.add(
          tester
              .widget<Icon>(
                find.descendant(of: card, matching: find.byIcon(icon)),
              )
              .color,
        );
      }
      expect(iconColors, hasLength(4));
      final outingDetail = find.text(periodSample.outing.detail);
      expect(outingDetail, findsNothing);
      await tester.ensureVisible(detailText('出行建议'));
      await tester.tap(detailText('出行建议'));
      await finishFortuneTransition();
      expect(outingDetail, findsOneWidget);
      await tester.dragFrom(const Offset(55, 170), const Offset(150, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pump();
      expect(outingDetail, findsNothing);
      expect(find.text('大吉'), findsNothing);
      expect(find.byType(Scrollbar), findsNothing);
      final history = detailText('历史便签');
      await tester.ensureVisible(history);
      expect(
        tester.getTopLeft(history).dy,
        lessThan(tester.getTopLeft(detailText('幸运色')).dy),
      );
      await tester.tap(history);
      await finishFortuneTransition();
      _expectModuleTitle(tester, '历史便签');
      final dateKey = originalSheet.date.toIso8601String().split('T').first;
      final newest = find.byKey(ValueKey(('fortune-history-note', dateKey)));
      final newestSheet = find.descendant(
        of: newest,
        matching: find.byType(FortuneNoteSheet),
      );
      final archived = tester.widget<FortuneNoteSheet>(newestSheet);
      expect(archived.sample, originalSheet.sample);
      expect(archived.luckyColors, originalSheet.luckyColors);
      expect(archived.tone, originalSheet.tone);
      expect(archived.date, originalSheet.date);
      expect(archived.sideOverhang, originalSheet.sideOverhang);
      expect(archived.assistantMaxHeight, originalSheet.assistantMaxHeight);
      expectOutingNote(newestSheet);
      final cell = tester.getRect(newest);
      for (final text in [
        archived.sample.outing.favorable,
        archived.sample.outing.unfavorable,
      ]) {
        final advice = find.descendant(
          of: newestSheet,
          matching: find.text(text),
        );
        expect(cell.contains(tester.getTopLeft(advice)), isTrue);
        expect(cell.contains(tester.getBottomRight(advice)), isTrue);
      }
      final oldest = find.byKey(const ValueKey(('fortune-history-sample', 3)));
      final archive = find.byType(CustomScrollView);
      await tester.dragUntilVisible(
        oldest.hitTestable(),
        archive,
        const Offset(0, -170),
      );
      await tester.tap(oldest);
      await finishFortuneTransition();
      expect(find.text('把一天过得松快些。'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FortunePeriodOverview).last,
          matching: find.text('燕麦黄'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(BackButton).hitTestable());
      await finishFortuneTransition();
      await tester.tap(find.byType(BackButton).hitTestable());
      await finishFortuneTransition();
      final dayTab = find.descendant(of: periods, matching: find.text('今日'));
      final monthTab = find.descendant(of: periods, matching: find.text('本月'));
      final stripBounds = tester.getRect(periods);
      void expectStripFixed() {
        final bounds = tester.getRect(periods);
        expect(bounds.left, closeTo(stripBounds.left, .5));
        expect(bounds.top, closeTo(stripBounds.top, .5));
        expect(bounds.size, stripBounds.size);
      }

      final contentCenter = tester.getCenter(history);
      final dayCenter = tester.getCenter(dayTab);
      final slotWidth = (tester.getCenter(monthTab).dx - dayCenter.dx) / 2;
      final railDrag = await tester.startGesture(
        dayCenter + const Offset(16, 0),
      );
      await railDrag.moveBy(const Offset(24, 0));
      await tester.pump();
      expect(
        tester.getCenter(history).dx,
        closeTo(
          contentCenter.dx - 24 * tester.getSize(detailPages).width / slotWidth,
          1,
        ),
      );
      await railDrag.moveBy(Offset(2 * slotWidth - 24, 0));
      await tester.pump();
      expect(tester.getCenter(history).dx, lessThan(contentCenter.dx - 150));
      expectStripFixed();
      expect(
        tester.widget<FortunePeriodPager>(pager).period,
        FortunePeriod.day,
      );
      await railDrag.up();
      await finishFortuneTransition();
      expectPeriodPage('本月');
      expect(detailText('历史便签'), findsNothing);
      expect(detailText('给这个月定一个看得见的成果。'), findsOneWidget);
      expect(detailText('本月关键节点'), findsOneWidget);
      expect(detailText('本月重点'), findsOneWidget);
      expect(detailText('出行建议'), findsNothing);
      final today = tester.widget<FortuneMonthCalendar>(calendar).today;
      Finder calendarDay(DateTime date) => find.byKey(
        ValueKey(('fortune-calendar-day', date.year, date.month, date.day)),
      );
      expect(calendarDay(today), findsOneWidget);
      expect(
        tester.getTopLeft(calendar).dy,
        greaterThan(tester.getBottomLeft(detailText('给这个月定一个看得见的成果。')).dy),
      );
      final nextMonth = find.byKey(
        const ValueKey('fortune-calendar-next-month'),
      );
      await tester.ensureVisible(nextMonth);
      await tester.tap(nextMonth);
      await tester.pump();
      expect(
        calendarDay(DateTime.utc(today.year, today.month + 1)),
        findsOneWidget,
      );
      expect(calendarDay(today), findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('fortune-calendar-previous-month')),
      );
      await tester.pump();
      expect(calendarDay(today), findsOneWidget);
      await tester.tap(dayTab);
      await finishFortuneTransition();
      expectPeriodPage('今日');
      expect(calendar, findsNothing);
      final contentDrag = await tester.startGesture(
        tester.getCenter(detailPages),
      );
      await contentDrag.moveBy(const Offset(-110, 0));
      await tester.pump();
      expect(tester.getCenter(history).dx, closeTo(contentCenter.dx - 110, 1));
      expectStripFixed();
      await contentDrag.up();
      await finishFortuneTransition();
      expectPeriodPage('本周');
      expect(calendar, findsNothing);
      expect(find.text('一周节奏'), findsOneWidget);
      expect(find.text('工作与安排'), findsOneWidget);
      expect(find.text('关系与休息'), findsOneWidget);
      expect(detailText('出行建议'), findsNothing);
      await tester.tap(find.byType(BackButton).hitTestable());
      await tester.pumpAndSettle();

      final chart = find.descendant(
        of: find.byKey(const ValueKey('destiny-shortcut-switcher')),
        matching: find.text('命理'),
      );
      await tester.ensureVisible(chart);
      await tester.pumpAndSettle();
      await tester.tap(chart);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('personal-report-overview')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('personal-report-sheet')), findsNothing);
      expect(find.widgetWithText(ListTile, '每日一签'), findsNothing);
      await tester.tap(find.byTooltip('运势'));
      await tester.pumpAndSettle();
      for (final title in ['每日运势', '每周运势', '每月运势', '每年运势']) {
        expect(find.widgetWithText(ListTile, title), findsNothing);
      }
      expect(find.widgetWithText(ListTile, '运势'), findsNothing);
      expect(find.text('修改个人信息'), findsNothing);
      expect(find.byType(FortunePeriodPager), findsOneWidget);

      void expectTheme(FortuneNoteTopic topic, List<String> content) {
        expectActiveDot(topic);
        expect(tester.getSize(todayNote), paper);
        for (final label in content) {
          expect(
            find.descendant(of: todayNote, matching: find.text(label)),
            findsOneWidget,
          );
        }
      }

      Future<void> openNote() async {
        await tester.tap(todayNote);
        await finishFortuneTransition();
        expectPeriodPage('今日');
        expect(detailText('幸运色'), findsOneWidget);
        await tester.dragFrom(const Offset(8, 340), const Offset(145, 0));
        await tester.pumpAndSettle();
        expectActiveDot(FortuneNoteTopic.daily);
      }

      final romanceDot = dot(FortuneNoteTopic.romance);
      await tester.ensureVisible(romanceDot);
      await tester.pumpAndSettle();
      await tester.tap(romanceDot);
      await tester.pumpAndSettle();
      expectTheme(FortuneNoteTopic.romance, [
        '桃花运',
        '打个招呼，约个见面呀！',
        '先说声嗨，聊两句吧。',
        '要不要一起喝杯咖啡？',
      ]);
      await openNote();
      expectTodayNote();

      final start = tester.getCenter(todayNote);
      final swipe = await tester.startGesture(start);
      await swipe.moveBy(const Offset(-78, 0));
      await tester.pump();
      expect(tester.getCenter(todayNote).dx, lessThan(start.dx - 35));
      await swipe.up();
      await tester.pumpAndSettle();
      expectTheme(FortuneNoteTopic.outfit, [
        '幸运色',
        for (final color in originalSheet.luckyColors) color.label,
        '今天的上衣就选它啦！',
        '用浅色内搭或小配饰提亮。',
      ]);
      await openNote();

      await tester.tap(dot(FortuneNoteTopic.wealth));
      await tester.pumpAndSettle();
      expectTheme(FortuneNoteTopic.wealth, [
        '财运',
        '先核对账单，晚点再买哦。',
        '看看有没有重复扣费。',
        '想买的先放进心愿单吧。',
      ]);
      await openNote();

      final nested = tester.state<NestedScrollViewState>(
        find.ancestor(of: pager, matching: find.byType(NestedScrollView)),
      );
      final outer = nested.outerController.position;
      outer.jumpTo(outer.maxScrollExtent - 90);
      await tester.pump();
      final stripTop = tester.getTopLeft(periods).dy;
      expect(
        tester.widget<FortunePeriodPager>(pager).period,
        FortunePeriod.day,
      );
      await tester.tap(find.descendant(of: periods, matching: find.text('本周')));
      await finishFortuneTransition();
      expect(
        tester.widget<FortunePeriodPager>(pager).period,
        FortunePeriod.week,
      );
      expect(find.text('一周节奏'), findsOneWidget);
      expect(tester.getTopLeft(periods).dy, closeTo(stripTop, 1));
      final inner = nested.innerController.position;
      inner.jumpTo(96);
      await tester.pump();
      expect(inner.pixels, closeTo(96, 1));
      await tester.drag(
        detailPages,
        const Offset(-233, 0),
        kind: PointerDeviceKind.mouse,
      );
      expect(inner.pixels, closeTo(96, 1));
      await finishFortuneTransition();
      expect(
        tester.widget<FortunePeriodPager>(pager).period,
        FortunePeriod.month,
      );
      for (final title in topics) {
        expect(detailText(title), findsNothing);
      }
      expect(detailText('幸运色'), findsNothing);
      expect(find.text('给这个月定一个看得见的成果。'), findsOneWidget);
      expect(find.text('本月关键节点'), findsOneWidget);
      await tester.tap(find.descendant(of: periods, matching: find.text('本年')));
      await finishFortuneTransition();
      expect(
        tester.widget<FortunePeriodPager>(pager).period,
        FortunePeriod.year,
      );
      expect(detailText('四季路线图'), findsOneWidget);
      expect(detailText('年度机会与挑战'), findsOneWidget);
      expect(detailText('年度主题'), findsOneWidget);
      expect(detailText('本月关键节点'), findsNothing);
      expect(inner.pixels, closeTo(96, 1));
      expect(tester.takeException(), isNull);
    },
  );

  test('personal report paths restore their source tabs', () async {
    const parser = JovianRouteParser();
    for (final (path, tab) in [
      ('/destiny/reports', JovianTab.destiny),
      ('/account/reports', JovianTab.account),
    ]) {
      final location = await parser.parseRouteInformation(
        RouteInformation(uri: Uri.parse(path)),
      );
      expect(location.tab, tab);
      expect(location.sections, [accountDestination(AccountSection.reports)]);
      expect(parser.restoreRouteInformation(location).uri.path, path);
    }
  });

  test('legacy fortune bookmarks select exactly one account archive', () async {
    const parser = JovianRouteParser();
    Future<JovianLocation> parse(String path, {Object? state}) =>
        parser.parseRouteInformation(
          RouteInformation(uri: Uri.parse(path), state: state),
        );

    final requested = 'a' * 64;
    final previous = 'b' * 64;
    for (final path in ['/fortune', '/modules/fortune']) {
      final oldLink = await parse(
        '$path?snapshotId=$requested',
        state: previous,
      );
      expect(oldLink.archiveId, requested);
      final restored = parser.restoreRouteInformation(oldLink);
      expect(restored.uri.queryParameters['snapshotId'], requested);
      expect(restored.state, requested);
      expect(await parser.parseRouteInformation(restored), oldLink);
    }

    for (final query in ['', 'invalid', '$requested&snapshotId=$previous']) {
      final invalid = await parse(
        '/fortune?snapshotId=$query',
        state: previous,
      );
      expect(invalid.archiveId, '');
      expect(
        await parser.parseRouteInformation(
          parser.restoreRouteInformation(invalid),
        ),
        invalid,
      );
    }

    expect((await parse('/fortune')).archiveId, isNull);
    expect((await parse('/fortune', state: 'invalid')).archiveId, isNull);
  });

  test(
    'forecast permission links preserve the forecast and its archive',
    () async {
      const parser = JovianRouteParser();
      final archiveId = 'a' * 64;
      final fromSelection = await parser.parseRouteInformation(
        RouteInformation(
          uri: Uri.parse('/fortune?aiPermissions=month'),
          state: archiveId,
        ),
      );
      expect(fromSelection.fortunePermissionsPeriod, FortunePeriod.month);
      final selected = parser.restoreRouteInformation(fromSelection);
      expect(selected.uri.toString(), '/fortune?aiPermissions=month');
      expect(selected.state, archiveId);
      expect(await parser.parseRouteInformation(selected), fromSelection);

      final bookmark = Uri.parse(
        '/modules/fortune?snapshotId=$archiveId&aiPermissions=year',
      );
      final legacy = await parser.parseRouteInformation(
        RouteInformation(uri: bookmark),
      );
      expect(legacy.archiveId, archiveId);
      expect(legacy.fortunePermissionsPeriod, FortunePeriod.year);
      expect(parser.restoreRouteInformation(legacy).uri, bookmark);

      for (final query in ['unknown', 'month&aiPermissions=year']) {
        final invalid = await parser.parseRouteInformation(
          RouteInformation(uri: Uri.parse('/fortune?aiPermissions=$query')),
        );
        expect(invalid.fortunePermissionsPeriod, isNull);
        expect(
          parser.restoreRouteInformation(invalid).uri.toString(),
          '/fortune',
        );
      }
    },
  );

  testWidgets('return from forecast permissions restores its active period', (
    tester,
  ) async {
    final platform = tester.binding.platformDispatcher;
    platform.defaultRouteNameTestValue = '/modules/fortune?aiPermissions=year';
    addTearDown(platform.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(const JovianApp());
    await tester.pumpAndSettle();
    expect(find.text('账号服务暂不可用。'), findsOneWidget);

    await tester.dragFrom(const Offset(80, 250), const Offset(150, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final pager = find.byType(FortunePeriodPager);
    expect(tester.widget<FortunePeriodPager>(pager).period, FortunePeriod.year);

    await tester.binding.handlePushRoute(
      '/modules/fortune?aiPermissions=month',
    );
    await tester.pumpAndSettle();
    expect(find.text('账号服务暂不可用。'), findsOneWidget);
    await tester.binding.handlePushRoute('/modules/fortune');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.widget<FortunePeriodPager>(pager).period,
      FortunePeriod.month,
    );
    expect(tester.takeException(), isNull);
  });

  test(
    'legacy account URLs retain their parent stack and known aliases',
    () async {
      const parser = JovianRouteParser();
      Future<JovianLocation> parse(String path, {Object? state}) =>
          parser.parseRouteInformation(
            RouteInformation(uri: Uri.parse(path), state: state),
          );

      final password = await parse('/account/password/');
      expect(password.tab, JovianTab.account);
      expect(password.sections.map((item) => item.section), [
        AccountSection.settings,
        AccountSection.security,
        AccountSection.password,
      ]);
      expect(
        parser.restoreRouteInformation(password).uri.path,
        '/account/password',
      );
      expect(
        await parser.parseRouteInformation(
          parser.restoreRouteInformation(password),
        ),
        password,
      );
      expect((await parse('/welcome')).welcome, isTrue);
      expect((await parse('/modules/social')).tab, JovianTab.messages);
      expect((await parse('/modules/account')).tab, JovianTab.account);
      expect((await parse('/modules/divination')).tab, JovianTab.divination);
      expect((await parse('/account/obsolete')).tab, JovianTab.account);
      final search = await parse('/account/find-user');
      expect(search.tab, JovianTab.messages);
      expect(search.sections.single.section, AccountSection.findUser);
      final public = await parse(
        '/account/social-profile?id=public-123&from=followers&ignored=private',
      );
      expect(public.tab, JovianTab.account);
      expect(public.sections.first.section, AccountSection.followers);
      expect(public.sections.last.profileId, 'public-123');
      expect(parser.restoreRouteInformation(public).uri.queryParameters, {
        'id': 'public-123',
        'from': 'followers',
      });
      final alerts = await parse('/account/new-followers');
      expect(alerts.tab, JovianTab.messages);
      expect(alerts.sections.single.section, AccountSection.newFollowers);
      final fromAlert = await parse(
        '/account/social-profile?id=public-123&from=new-followers',
      );
      expect(fromAlert.tab, JovianTab.messages);
      expect(fromAlert.sections.map((item) => item.section), [
        AccountSection.newFollowers,
        AccountSection.socialProfile,
      ]);
      expect(
        await parser.parseRouteInformation(
          parser.restoreRouteInformation(fromAlert),
        ),
        fromAlert,
      );
      final invalid = await parse(
        '/account/social-profile?id=user%40example.test',
      );
      expect(invalid.sections.single.section, AccountSection.findUser);
      expect(parser.restoreRouteInformation(invalid).uri.hasQuery, isFalse);
    },
  );

  testWidgets(
    'platform history switches tabs without discarding the birth form',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      platform.defaultRouteNameTestValue = '/synastry';
      addTearDown(platform.clearDefaultRouteNameTestValue);
      await tester.pumpWidget(const JovianApp());
      await tester.pumpAndSettle();
      expect(_selection(tester), JovianTab.synastry.index);
      expect(find.widgetWithText(AppBar, '合盘'), findsNothing);
      expect(find.text('邀请好友合盘').hitTestable(), findsOneWidget);
      expect(find.byTooltip('合盘记录').hitTestable(), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey(JovianTab.destiny)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final chart = find.descendant(
        of: find.byKey(const ValueKey('destiny-shortcut-switcher')),
        matching: find.text('命理'),
      );
      await tester.ensureVisible(chart);
      await tester.pump();
      await tester.tap(chart);
      await tester.pump();
      final edit = find.widgetWithText(TextButton, '填写出生资料');
      await tester.ensureVisible(edit);
      await tester.pump();
      await tester.tap(edit);
      await tester.pump();
      final birthDate = find.widgetWithText(OutlinedButton, '2000 年 1 月 1 日');
      await selectBirthDate(tester, '2000-01-01');
      await tester.binding.handlePushRoute('/messages');
      await tester.pumpAndSettle();
      expect(_selection(tester), JovianTab.messages.index);
      _expectModuleTitle(tester, '消息');
      expect(birthDate, findsNothing);

      await tester.tap(find.widgetWithText(MessageConversationRow, '岑宁'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_selection(tester), JovianTab.messages.index);

      await tester.binding.handlePushRoute('/');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(_selection(tester), JovianTab.destiny.index);
      expect(birthDate, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void _expectModuleTitle(WidgetTester tester, String label) {
  final bar = find.widgetWithText(AppBar, label);
  expect(bar, findsOneWidget);
  final title = find.descendant(of: bar, matching: find.text(label));
  final center = tester.getCenter(bar);
  expect(tester.getCenter(title).dx, closeTo(center.dx, 1));
  expect(tester.getCenter(title).dy, closeTo(center.dy, 1));
  expect(tester.widget<AppBar>(bar).toolbarHeight, 48);
  expect(tester.widget<Text>(title).style?.fontSize, 18);
}

int _selection(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
