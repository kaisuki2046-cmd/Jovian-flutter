import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/offline_report_sample.dart';
import '../src/features/divination/view/reading_journal.dart';
import '../src/features/divination/view/reading_report.dart';
import '../src/features/divination/view/reading_report_dialog.dart';
import '../src/features/divination/view/reading_text_panel.dart';
import '../src/features/divination/view/reading_typography.dart';
import '../src/ui/interface_language.dart';
import '../src/ui/reading_theme.dart';

void main() {
  testWidgets('解读各档字重直接绘制文字并保留透明度', (tester) async {
    for (final mode in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(mode),
          home: const Scaffold(body: SizedBox()),
        ),
      );
      final context = tester.element(find.byType(Scaffold));
      for (final part in ReadingTextPart.values) {
        final lettering = defaultReadingText.forPart(part);
        for (
          var weight = 0;
          weight < ReadingLettering.weights.length;
          weight++
        ) {
          final style = lettering
              .copyWith(weight: weight, transparency: 33)
              .style(context);
          expect(style.foreground, isNull);
          expect(style.color!.a, closeTo(.67, .001));
          expect(
            style.fontWeight,
            FontWeight([200, 300, 400, 500, 550, 600][weight]),
          );
        }
      }
    }
  });

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('正文独立调节，切页保留当次设置，重开报告恢复默认', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final reading = offlineReportSample();
    Future<void> open({
      bool revealed = false,
      Brightness mode = Brightness.light,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(mode),
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 680),
                disableAnimations: true,
              ),
              child: ReadingReportDialog(
                reading: reading,
                revealTarotOnOpen: revealed,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    final button = find.byTooltip('文字调节');
    final preview = find.byKey(const ValueKey('reading-type-preview'));
    Finder slider(String name) => find.byKey(ValueKey('reading-slider-$name'));
    Future<void> setToEnd(String label, {bool right = true}) async {
      final area = tester.getRect(slider(label));
      final dx = right ? area.right - 2 : area.left + 2;
      await tester.tapAt(Offset(dx, area.center.dy));
      await tester.pumpAndSettle();
    }

    List<TextStyle> styles(Finder f) {
      final span = tester.widget<Text>(f).textSpan! as TextSpan;
      return [for (final child in span.children!) child.style!];
    }

    Color ink(TextStyle s) =>
        Color((s.foreground?.color ?? s.color!).toARGB32());
    void checkFixedLabels(bool tarot, Brightness mode) {
      void check(Text text, double size) {
        final style = text.style!;
        expect(style.fontSize, size, reason: text.data);
        expect(style.fontWeight, FontWeight.w400, reason: text.data);
        expect(ink(style), ReadingInk.black.color(mode), reason: text.data);
      }

      final entry = tester.widget<JournalEntry>(
        find.byType(JournalEntry).first,
      );
      expect(entry.title, tarot ? '现状' : '本卦');
      check(tester.widget<Text>(find.text(entry.title).first), 19);
      final captions = tester.widgetList<Text>(
        find.descendant(
          of: find.byWidget(entry.figure),
          matching: find.byType(Text),
        ),
      );
      expect(captions, hasLength(tarot ? 2 : 1));
      check(captions.first, 17);
      if (tarot) {
        expect(captions.last.data, isIn(['正位', '逆位']));
        check(captions.last, 14);
      }
      final facts = find.descendant(
        of: find.byType(ReadingReportDetails),
        matching: find.byType(Text),
      );
      for (final text in tester.widgetList<Text>(facts)) {
        check(text, tarot ? 15 : 16);
      }
    }

    Finder firstPassage() => find
        .descendant(
          of: find.byType(ReadingReportSection).first,
          matching: find.byType(Text),
        )
        .first;
    await open();
    await tap(
      find.byKey(
        const ValueKey(('report-reading-entry', ReadingReportMethod.tarot, 0)),
      ),
    );
    await tap(find.text('更多'));
    await tap(button);
    expect(find.text('牌面依据'), findsOneWidget);
    expect(find.text('标题与标注'), findsOneWidget);
    expect(styles(preview).last.fontFamily, 'JovianReadingSC');
    expect(styles(preview).last.fontFamilyFallback, ['JovianSansSC']);
    expect(styles(preview).last.shadows, isNull);
    expect(find.byType(Slider), findsNWidgets(7));
    Future<void> adjust(String label, int n) async {
      tester.widget<Slider>(slider(label)).onChanged!(n.toDouble());
      await tester.pumpAndSettle();
    }

    List<double> channels() => [
      for (final label in ['字号', '粗细', '颜色', '色相', '饱和度', '明度', '透明度'])
        tester.widget<Slider>(slider(label)).value,
    ];

    expect(channels(), [13, 1, 0, 223, 15, 9, 33]);
    expect(styles(preview).map((s) => s.fontSize), [13, 15]);
    expect(styles(preview).map((s) => s.fontWeight), [
      FontWeight.w300,
      const FontWeight(550),
    ]);
    expect(ink(styles(preview).first), const Color(0xab14161b));
    expect(ink(styles(preview).last), const Color(0xff000000));
    await setToEnd('字号');
    await setToEnd('颜色');
    await tester.drag(slider('粗细'), const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(styles(preview)[0].fontSize, 24);
    expect(
      ink(styles(preview)[0]),
      ReadingInk.teal.color(Brightness.light).withAlpha(171),
    );
    expect(styles(preview)[0].fontWeight, FontWeight.w600);
    expect(styles(preview)[1].fontSize, 15);
    expect(ink(styles(preview)[1]), const Color(0xff000000));
    await setToEnd('透明度');
    expect(ink(styles(preview).first).a, 0);
    expect(styles(preview).first.shadows!.every((s) => s.color.a == 0), isTrue);
    await adjust('透明度', 25);
    final teal = ReadingInk.teal.color(Brightness.light).withAlpha(191);
    expect(ink(styles(preview).first), teal);
    await tap(find.text('白话解读'));
    expect(tester.widget<Slider>(slider('透明度')).value, 0);
    await setToEnd('字号', right: false);
    await setToEnd('粗细', right: false);
    await setToEnd('颜色', right: false);
    expect(styles(preview)[1].fontSize, 12);
    expect(styles(preview)[1].fontWeight, FontWeight.w200);
    expect(ink(styles(preview)[1]), ReadingInk.black.color(Brightness.light));
    await adjust('色相', 277);
    expect(find.text('自定义'), findsOneWidget);
    await setToEnd('颜色', right: false);
    expect(ink(styles(preview)[1]), ReadingInk.black.color(Brightness.light));
    await adjust('色相', 277);
    await adjust('饱和度', 58);
    await adjust('明度', 33);
    await adjust('透明度', 40);
    final custom = HSLColor.fromAHSL(1, 277, .58, .33).toColor().withAlpha(153);
    expect(ink(styles(preview).first), teal);
    expect(ink(styles(preview).last), custom);
    await tap(find.text('完成'));
    expect(find.text('收起'), findsOneWidget);
    expect(find.byType(ReadingReportDetails), findsOneWidget);
    expect(find.text('更多'), findsNothing);
    for (final method in [
      ReadingReportMethod.tarot,
      ReadingReportMethod.liuyao,
    ]) {
      final tarot = method == ReadingReportMethod.tarot;
      if (!tarot) {
        await tap(find.text('六爻'));
        await tap(find.text('更多').first);
      }
      expect(find.byType(ReadingReportDetails), findsOneWidget);
      checkFixedLabels(tarot, Brightness.light);
      final first = firstPassage();
      final parts = styles(first);
      expect(parts.first.fontSize, 24);
      expect(parts.first.fontWeight, FontWeight.w600);
      expect(ink(parts.first), teal);
      expect(parts.last.fontWeight, FontWeight.w200);
      expect(ink(parts.last), custom);
      final body = DefaultTextStyle.of(tester.element(first)).style;
      expect(body.fontSize, 12);
      final basis = body.merge(parts.first);
      final prose = body.merge(parts.last);
      expect(
        basis.fontFamily,
        tarot ? 'GrenzeGotisch' : 'JovianLiuyaoChangHei',
      );
      if (tarot) expect(basis.fontFamilyFallback?.first, 'JovianTarotGothic');
      expect(prose.fontFamily, 'JovianSansSC');
      expect(prose.fontFamilyFallback, isEmpty);
      expect(prose.fontFeatures, isEmpty);
    }
    await tap(button);
    expect(find.text('卦象依据'), findsOneWidget);
    expect(styles(preview).last.fontFamily, 'JovianSansSC');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await open(revealed: true, mode: Brightness.dark);
    checkFixedLabels(true, Brightness.dark);
    expect(styles(firstPassage()).first.fontSize, 13);
    expect(ink(styles(firstPassage()).first), const Color(0xabfafafa));
    expect(ink(styles(firstPassage()).last), const Color(0xffffffff));
    expect(styles(firstPassage()).last.fontFamily, 'JovianReadingSC');
    expect(styles(firstPassage()).last.shadows, isNull);
    await tap(button);
    await adjust('字号', 24);
    await tap(find.text('白话解读'));
    expect(channels(), [15, 4, 1, 223, 0, 100, 0]);
    expect(find.text('自定义'), findsOneWidget);
    expect(find.text('中粗'), findsOneWidget);
    final middle = styles(preview).last;
    expect(middle.fontWeight, const FontWeight(550));
    expect(middle.fontFamily, 'JovianReadingSC');
    expect(middle.shadows, isNull);
    expect(middle.foreground, isNull);
    await adjust('粗细', 3);
    expect(find.text('稍粗'), findsOneWidget);
    expect(styles(preview).last.fontWeight, FontWeight.w500);
    expect(styles(preview).last.fontFamily, 'JovianSansSC');
    expect(styles(preview).last.shadows, isNull);
    await adjust('粗细', 5);
    expect(find.text('加粗'), findsOneWidget);
    final bold = styles(preview).last;
    expect(bold.fontWeight, FontWeight.w600);
    expect(bold.fontFamily, 'JovianSansSC');
    expect(bold.shadows, hasLength(2));
    await adjust('粗细', 4);
    await adjust('透明度', 100);
    expect(ink(styles(preview).last).a, 0);
    expect(styles(preview).last.shadows, isNull);
    await adjust('透明度', 40);
    await adjust('明度', 67);
    await adjust('粗细', 0);
    await tap(find.text('恢复默认'));
    expect(channels(), [15, 4, 1, 223, 0, 100, 0]);
    expect(ink(styles(preview).last), const Color(0xffffffff));
    expect(styles(preview).map((s) => s.fontSize), [24, 15]);
    await tap(find.text('牌面依据'));
    await tap(find.text('恢复默认'));
    expect(styles(preview).map((s) => s.fontSize), [13, 15]);
    await tap(find.text('标题与标注'));
    expect(channels(), [17, 2, 0, 0, 0, 98, 0]);
    await tap(find.text('完成'));
    await tap(find.text('六爻'));
    expect(styles(firstPassage()).first.fontSize, 13);
    expect(
      DefaultTextStyle.of(tester.element(firstPassage())).style.fontSize,
      15,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('旧版偏好不覆盖默认值，标题与标注在当次阅读中独立调节', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'jovian.ui.reading-text.v1':
          '{"basis":{"size":24,"weight":4,"ink":"teal"},'
          '"prose":{"size":13,"weight":2,"ink":"umber"}}',
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final reading = offlineReportSample();
    Future<void> open() async {
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.dark),
          home: Scaffold(
            body: ReadingReportDialog(
              reading: reading,
              revealTarotOnOpen: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> adjust(String name, double value) async {
      final slider = find.byKey(ValueKey('reading-slider-$name'));
      tester.widget<Slider>(slider).onChanged!(value);
      await tester.pumpAndSettle();
    }

    final button = find.byTooltip('文字调节');
    final labels = find.text('标题与标注');
    final done = find.text('完成');
    final passage = find
        .descendant(
          of: find.byType(ReadingReportSection).first,
          matching: find.byType(Text),
        )
        .first;
    List<Size> labelSizes({required bool changed}) {
      final sizes = <Size>[];
      for (final entry in tester.widgetList<JournalEntry>(
        find.byType(JournalEntry),
      )) {
        final title = find
            .descendant(
              of: find.byWidget(entry),
              matching: find.text(entry.title),
            )
            .first;
        final captions = find.descendant(
          of: find.byWidget(entry.figure),
          matching: find.byType(Text),
        );
        final fields = [
          title,
          captions.first,
          if (entry.typeface == JournalTypeface.tarot) captions.last,
        ];
        for (final (i, label) in fields.indexed) {
          final style = tester.widget<Text>(label).style!;
          expect(style.fontSize, [19, 17, 14][i] + (changed ? 3 : 0));
          expect(style.fontWeight, changed ? FontWeight.w500 : FontWeight.w400);
          final ink = changed ? ReadingInk.berry : ReadingInk.black;
          expect(
            (style.foreground?.color ?? style.color!).toARGB32(),
            ink.color(Brightness.dark).toARGB32(),
          );
          sizes.add(tester.getSize(label));
        }
      }
      expect(sizes.length, anyOf(9, 6));
      return sizes;
    }

    await open();
    labelSizes(changed: false);
    await tap(button);
    await tap(labels);
    await adjust('字号', 20);
    await adjust('粗细', 3);
    await adjust('颜色', ReadingInk.berry.index.toDouble());
    await tap(done);
    final original = labelSizes(changed: true);
    final spans = tester.widget<Text>(passage).textSpan! as TextSpan;
    expect(spans.children!.first.style!.fontSize, 13);
    expect(spans.children!.first.style!.fontWeight, FontWeight.w300);
    expect(DefaultTextStyle.of(tester.element(passage)).style.fontSize, 15);
    await tap(button);
    await adjust('字号', 12);
    await adjust('粗细', 0);
    await adjust('透明度', 100);
    await tap(find.text('白话解读'));
    await adjust('字号', 22);
    await tap(done);
    expect(labelSizes(changed: true), original);
    await tap(find.text('六爻'));
    final hexagrams = labelSizes(changed: true);
    await tap(button);
    await tap(find.text('恢复默认'));
    await tap(done);
    expect(labelSizes(changed: true), hexagrams);
    await tap(button);
    await tap(labels);
    await tap(find.text('恢复默认'));
    await tap(done);
    labelSizes(changed: false);
    expect(DefaultTextStyle.of(tester.element(passage)).style.fontSize, 22);
    await tap(button);
    await tap(labels);
    await adjust('字号', 20);
    await tap(done);
    await tester.pumpWidget(const SizedBox.shrink());
    await open();
    labelSizes(changed: false);
    expect(DefaultTextStyle.of(tester.element(passage)).style.fontSize, 15);
    expect(tester.takeException(), isNull);
  });

  testWidgets('滑条支持键盘，设置可在小屏上滚动，不影响字体', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 330));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReadingReportDialog(
            reading: offlineReportSample(),
            revealTarotOnOpen: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('文字调节'));
    await tester.pumpAndSettle();
    final slider = find.byKey(const ValueKey('reading-slider-字号'));
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    for (var i = 0; i < 8; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      if (FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<Slider>() ==
          tester.widget<Slider>(slider))
        break;
    }
    final previous = tester.widget<Slider>(slider).value;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(slider).value, previous + 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('英文小屏能滚动到透明度，关闭调节面板保留当次调整', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 530));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = ReadingTextController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [interfaceStringsDelegate],
        home: Scaffold(
          body: ReadingTextButton(
            controller: controller,
            typeface: JournalTypeface.liuyao,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Text settings'));
    await tester.pumpAndSettle();
    expect(find.text('Transparency'), findsOneWidget);
    final slider = find.byKey(const ValueKey('reading-slider-透明度'));
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(slider));
    await tester.pumpAndSettle();
    expect(controller.value.basis.transparency, 50);
    expect(controller.value.prose.transparency, 0);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(controller.value.basis.transparency, 50);
    expect(tester.takeException(), isNull);
  });

  test('自选色随深浅模式切换，重选底色仍保留透明度', () {
    final mixed = defaultReadingText.prose.copyWith(
      hue: 277,
      saturation: 58,
      lightness: 33,
      transparency: 27,
    );
    expect(mixed.tone(Brightness.light).lightness, .33);
    expect(mixed.tone(Brightness.dark).lightness, .67);
    final changed = mixed.copyWith(ink: ReadingInk.berry);
    expect(changed.transparency, 27);
    expect(changed.hasCustomTone, isFalse);
    for (final mode in Brightness.values) {
      expect(changed.tone(mode).toColor(), ReadingInk.berry.color(mode));
    }
  });

  test('两种纸色上均有足够对比度', () {
    for (final mode in Brightness.values) {
      final paper = JournalPaper.background(mode).computeLuminance();
      for (final ink in ReadingInk.values) {
        final text = ink.color(mode).computeLuminance();
        final ratio = (paper + .05) / (text + .05);
        expect(
          ratio > 1 ? ratio : 1 / ratio,
          greaterThanOrEqualTo(4.5),
          reason: ink.name,
        );
      }
    }
  });
}
