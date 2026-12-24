import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/model/personal_report_data.dart';
import '../src/features/account/history/view/personal_report_page.dart';
import '../src/ui/report_glass_surface.dart';
import '../src/ui/theme.dart';

void main() {
  test('神煞封面按命中柱数取前三，单柱去重，同数沿用首次出现顺序', () {
    List<String> featured(Map<String, List<String>> pillars) {
      final row = {
        'shenSha': {
          for (final entry in pillars.entries)
            entry.key: [
              for (final name in entry.value) {'name': name},
            ],
        },
      };
      return PersonalReportData.fromSnapshot({
        'version': 1,
        'bazi': {
          'rawResult': [row],
        },
      }, origin: PersonalReportOrigin.archive)!.featuredShenSha;
    }

    expect(featured({}), isEmpty);
    expect(
      featured({
        'day': ['华盖', '华盖', '驿马'],
      }),
      ['华盖', '驿马'],
    );
    expect(
      featured({
        'year': ['桃花', '桃花', '文昌贵人', '驿马', '华盖'],
        'month': ['华盖', '驿马'],
        'hour': ['华盖'],
      }),
      ['华盖', '驿马', '桃花'],
    );
  });

  testWidgets('神煞中心留空，外圈缓慢绕行并保持正向，点按中央可进详情', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PersonalReportPage(account: null)),
    );
    await tester.pump();
    final orbit = find.byKey(const ValueKey('personal-report-shensha-orbit'));
    final ring = find.byKey(const ValueKey('personal-report-shensha-charms'));
    final charms = find.descendant(
      of: ring,
      matching: find.byType(RotationTransition),
    );
    await tester.ensureVisible(orbit);
    await tester.pump();
    await tester.pump();
    expect(
      find.descendant(of: orbit, matching: find.byType(Image)),
      findsNothing,
    );
    final center = tester.getCenter(orbit);
    expect(tester.getSize(orbit).width, 140);
    expect(charms, findsNWidgets(5));
    final canopy = find.descendant(
      of: charms.first,
      matching: find.byType(CustomPaint),
    );
    final start = tester.getCenter(canopy) - center;
    final corner = tester.getTopLeft(canopy) - tester.getCenter(canopy);
    expect(start.dy, lessThan(0));
    await tester.pump(const Duration(seconds: 10));
    final end = tester.getCenter(canopy) - center;
    expect(end.distance, closeTo(start.distance, .01));
    expect(end.direction - start.direction, closeTo(math.pi / 6, .001));
    expect(
      ((tester.getTopLeft(canopy) - tester.getCenter(canopy)) - corner)
          .distance,
      lessThan(.01),
    );
    await tester.pump(const Duration(seconds: 110));
    expect(
      ((tester.getCenter(canopy) - center) - start).distance,
      lessThan(.01),
    );
    await tester.tap(orbit);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('personal-report-shensha-list')),
      findsOneWidget,
    );
    expect(find.text('桃花'), findsOneWidget);
    expect(find.text('文昌贵人'), findsOneWidget);
    expect(find.text('华盖'), findsOneWidget);
    expect(find.text('年柱 · 时柱'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final mode in Brightness.values) {
    testWidgets('命理综述的章节使用主界面的背景、标签和卡片宽度 ${mode.name}', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final platform = tester.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      final theme = jovianTheme(mode);
      var editCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: PersonalReportPage(
              account: null,
              embedded: true,
              onPrepareChart: () => editCount++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Rect surface(Finder child) => tester.getRect(
        find
            .ancestor(of: child, matching: find.byType(ReportGlassSurface))
            .first,
      );
      Rect summary(String title) =>
          surface(find.byKey(ValueKey(('personal-report-summary', title))));
      for (final title in ['星座', '五行', '十神', '神煞']) {
        final card = find.byKey(ValueKey(('personal-report-summary', title)));
        final heading = find.descendant(of: card, matching: find.text(title));
        final icon = find
            .descendant(of: card, matching: find.byType(Icon))
            .first;
        expect(tester.widget<Text>(heading).style!.fontSize, 16);
        expect(tester.widget<Icon>(icon).size, 20);
        final arrow = find.descendant(
          of: card,
          matching: find.byIcon(Icons.chevron_right_rounded),
        );
        expect(tester.getSize(arrow), const Size.square(24));
        expect(
          tester.getRect(icon).right,
          lessThan(tester.getRect(heading).left),
        );
        expect(
          tester.getRect(heading).right,
          lessThan(summary(title).right - 15),
        );
      }
      final zodiac = summary('星座');
      final elements = summary('五行');
      final gods = summary('十神');
      final shenSha = summary('神煞');
      final orbit = tester.getRect(
        find.byKey(const ValueKey('personal-report-shensha-orbit')),
      );
      final names = find.byKey(const ValueKey('personal-report-shensha-cover'));
      final list = tester.getRect(names);
      final artwork = tester.getRect(
        find.byKey(const ValueKey('personal-report-sun-symbol')),
      );
      expect(orbit.width, closeTo(artwork.width * .875, .01));
      expect(orbit.center.dx, closeTo(artwork.center.dx, .01));
      expect(orbit.left, greaterThan(list.right));
      expect(orbit.center.dy, closeTo(list.center.dy, .01));
      expect(orbit.right, lessThan(shenSha.right));
      final labels = find.descendant(of: names, matching: find.byType(Text));
      expect(tester.widgetList<Text>(labels).map((label) => label.data), [
        '桃花',
        '天乙贵人',
        '驿马',
      ]);
      final godLabel = find.text('比肩').first;
      final godFont = DefaultTextStyle.of(
        tester.element(godLabel),
      ).style.fontSize;
      final roundDot = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).shape == BoxShape.circle,
      );
      final markers = find.descendant(of: names, matching: roundDot);
      expect(markers, findsNWidgets(3));
      final dotX = tester.getRect(markers.first).left;
      final labelX = tester.getRect(labels.first).left;
      final markerColors = <Color?>{};
      for (final (i, label) in labels.evaluate().indexed) {
        expect(DefaultTextStyle.of(label).style.fontSize, godFont);
        final text = tester.getRect(find.byWidget(label.widget));
        final dot = tester.getRect(markers.at(i));
        expect(dot.size, const Size.square(7));
        expect(dot.left, closeTo(dotX, .01));
        expect(text.left, closeTo(labelX, .01));
        expect(text.left - dot.right, closeTo(6, .01));
        expect(dot.center.dy, closeTo(text.center.dy, .01));
        final box = tester.widget<DecoratedBox>(markers.at(i));
        markerColors.add((box.decoration as BoxDecoration).color);
      }
      expect(markerColors, hasLength(3));
      expect(
        (dotX + tester.getRect(labels.at(1)).right) / 2,
        closeTo(list.center.dx, .01),
      );
      final lines = find.descendant(of: names, matching: find.byType(Divider));
      expect(lines, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        expect(tester.getCenter(lines.at(i)).dx, closeTo(list.center.dx, .01));
      }
      expect(tester.getSize(lines.first).width, lessThanOrEqualTo(96));
      expect(
        find.byKey(const ValueKey('personal-report-shensha-sun')),
        findsNothing,
      );
      final edit = find.widgetWithText(TextButton, '修改信息');
      expect(find.text('我的报告：'), findsNothing);
      expect(find.textContaining('示例'), findsNothing);
      expect(tester.getCenter(edit).dx, closeTo(zodiac.center.dx, .01));
      final nameStyle = tester.widget<Text>(find.text('一束')).style!;
      final headlineStyle = tester
          .widget<Text>(find.text('太阳 白羊  ·  日主 己土'))
          .style!;
      expect(nameStyle.fontWeight, FontWeight.normal);
      expect(headlineStyle.fontWeight, nameStyle.fontWeight);
      expect(headlineStyle.color, nameStyle.color);
      final muted = theme.colorScheme.onSurfaceVariant.computeLuminance();
      final ink = headlineStyle.color!.computeLuminance();
      expect(
        ink,
        mode == Brightness.light ? lessThan(muted) : greaterThan(muted),
      );
      var previousBottom = tester.getRect(edit).bottom;
      for (final text in ['一束', '太阳 白羊  ·  日主 己土']) {
        final line = tester.getRect(find.text(text));
        expect(line.center.dx, closeTo(zodiac.center.dx, .01));
        expect(line.top, greaterThan(previousBottom));
        expect(line.right, lessThanOrEqualTo(zodiac.right));
        previousBottom = line.bottom;
      }
      expect(zodiac.top - previousBottom, closeTo(reportModuleGap, .01));
      await tester.tap(edit);
      expect(editCount, 1);
      expect(zodiac.height, closeTo(238, .01));
      expect(elements.height, lessThan(zodiac.height / 2));
      for (final panel in [elements, gods, shenSha]) {
        expect(panel.left, zodiac.left);
        expect(panel.width, zodiac.width);
        expect(panel.width, greaterThan(panel.height));
      }
      expect(elements.top - zodiac.bottom, closeTo(26, .01));
      expect(gods.top - elements.bottom, closeTo(26, .01));
      expect(shenSha.top - gods.bottom, closeTo(26, .01));
      final sun = find.text('太阳');
      final sign = find.text('白羊座');
      for (final (label, value) in [
        ('太阳', '白羊座'),
        ('上升', '狮子座'),
        ('月亮', '处女座'),
      ]) {
        expect(find.text('$label星座'), findsNothing);
        for (final name in [label, value]) {
          final text = find.text(name);
          final style = tester.widget<Text>(text).style!;
          expect(style.fontSize, 17);
          expect(
            style.color,
            name == label
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurface,
          );
          expect(tester.getSize(text).height, lessThan(23));
        }
      }
      for (final label in ['比肩', '食神', '劫财']) {
        final text = find.text(label);
        expect(DefaultTextStyle.of(tester.element(text)).style.fontSize, 15);
        expect(tester.getSize(text).height, lessThan(23));
      }
      expect(tester.getRect(sign).left - tester.getRect(sun).right, 12);
      expect(artwork.left, greaterThan(tester.getRect(sign).right));
      expect(artwork.width, greaterThan(110));
      final zodiacCard = find.byKey(
        const ValueKey(('personal-report-summary', '星座')),
      );
      for (final symbol in ['♈', '♌', '♍']) {
        expect(
          find.descendant(of: zodiacCard, matching: find.text(symbol)),
          findsNothing,
        );
      }
      final rules = find.descendant(
        of: zodiacCard,
        matching: find.byType(Divider),
      );
      expect(rules, findsNWidgets(2));
      expect(tester.getSize(rules.first).width, 147);
      final middleY = tester.getCenter(find.text('上升')).dy;
      final bottomY = tester.getCenter(find.text('月亮')).dy;
      expect(middleY, closeTo(artwork.center.dy, .01));
      double godY(String label) => tester
          .getCenter(
            find.descendant(
              of: find.byKey(const ValueKey(('personal-report-summary', '十神'))),
              matching: find.text(label),
            ),
          )
          .dy;
      expect(
        middleY - tester.getCenter(sun).dy,
        closeTo(godY('食神') - godY('比肩'), 1),
      );
      expect(bottomY - middleY, closeTo(godY('劫财') - godY('食神'), 1));
      final dots = find.descendant(of: zodiacCard, matching: roundDot);
      expect(dots, findsNWidgets(3));
      final dotColors = <Color?>{};
      for (final (i, label) in ['太阳', '上升', '月亮'].indexed) {
        final dot = dots.at(i);
        final bounds = tester.getRect(dot);
        final text = tester.getRect(find.text(label));
        expect(tester.getSize(dot), const Size.square(7));
        expect(bounds.left - zodiac.left, closeTo(14, .01));
        expect(text.left - bounds.right, closeTo(6, .01));
        expect(bounds.center.dy, closeTo(text.center.dy, .01));
        final box = tester.widget<DecoratedBox>(dot);
        dotColors.add((box.decoration as BoxDecoration).color);
      }
      expect(dotColors, hasLength(3));
      await tester.ensureVisible(
        find.byKey(const ValueKey(('personal-report-summary', '神煞'))),
      );
      await tester.pumpAndSettle();
      final strip = tester.getRect(
        find.byKey(const ValueKey('personal-report-topic-strip')),
      );
      final thumb = find.byKey(const ValueKey('personal-report-topic-thumb'));
      final face =
          tester.widget<DecoratedBox>(thumb).decoration as ShapeDecoration;
      final dark = mode == Brightness.dark;
      expect(
        face.color,
        dark ? theme.colorScheme.primary : const Color(0xffe8e8e8),
      );
      final outline = (face.shape as StadiumBorder).side;
      expect(outline.width, lessThanOrEqualTo(1));
      if (!dark) expect(outline.color.a, lessThan(.08));
      expect(
        tester.widget<Text>(find.text('综述').first).style!.color,
        dark ? theme.colorScheme.onPrimary : const Color(0xff3d3d3d),
      );
      final overview = surface(find.text('我的命盘综述'));
      final character = surface(find.text('我的性格内核'));
      expect(strip.top - summary('神煞').bottom, closeTo(26, .01));
      expect(overview.top - strip.bottom, closeTo(16, .01));
      expect(character.top - overview.bottom, closeTo(10, .01));
      await tester.ensureVisible(thumb);
      await tester.pumpAndSettle();
      final focus = FocusManager.instance;
      final previousStrategy = focus.highlightStrategy;
      addTearDown(() => focus.highlightStrategy = previousStrategy);
      focus.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      await tester.tap(find.text('综述').first, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      final focused =
          tester.widget<DecoratedBox>(thumb).decoration as ShapeDecoration;
      expect(focused.color, face.color);
      final focusSide = (focused.shape as StadiumBorder).side;
      expect(focusSide.style, BorderStyle.solid);
      expect(focusSide.width, lessThanOrEqualTo(1));
      expect(focusSide.color.a, lessThanOrEqualTo(.15));
      final reader = find.byKey(
        const ValueKey('personal-report-chapter-reader'),
      );
      final mainTag = tester.widget<Text>(find.text('比肩 40%').first).style!;
      for (final title in ['我的命盘综述', '我的性格内核', '我的天赋与优势']) {
        final cover = find.text(title);
        await tester.ensureVisible(cover);
        await tester.pumpAndSettle();
        final card = find
            .ancestor(of: cover, matching: find.byType(ReportGlassSurface))
            .first;
        final arrow = find.descendant(
          of: card,
          matching: find.byIcon(Icons.chevron_right_rounded),
        );
        expect(tester.getSize(arrow), const Size.square(24));
        final width = tester.getSize(card).width;
        await tester.tap(cover);
        await tester.pumpAndSettle();
        expect(reader, findsOneWidget);
        final page = tester.widget<Scaffold>(
          find.ancestor(of: reader, matching: find.byType(Scaffold)).first,
        );
        expect(page.backgroundColor, reportBackground(theme.colorScheme));
        final glass = find
            .descendant(of: reader, matching: find.byType(ReportGlassSurface))
            .first;
        expect(tester.widget<ReportGlassSurface>(glass).translucent, isTrue);
        expect(tester.getSize(glass).width, width);
        final tag = tester
            .widget<Text>(
              find.descendant(of: reader, matching: find.text('综述')),
            )
            .style!;
        expect(tag.fontSize, mainTag.fontSize);
        expect(tag.color, mainTag.color);
        await tester.drag(reader, const Offset(0, -200));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(reader, findsNothing);
        expect(cover, findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
