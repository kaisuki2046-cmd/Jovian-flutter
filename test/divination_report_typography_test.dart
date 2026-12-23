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
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('手机上分别调整两类文字，切到六爻或重开报告仍生效，恢复默认保留原字体', (tester) async {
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
    expect(styles(preview).last.fontFamily, 'JovianSansSC');
    expect(find.byType(Slider), findsNWidgets(7));
    Future<void> adjust(String label, int n) async {
      tester.widget<Slider>(slider(label)).onChanged!(n.toDouble());
      await tester.pumpAndSettle();
    }

    expect(tester.widget<Slider>(slider('透明度')).value, 0);
    expect(styles(preview).map((s) => s.fontSize), [15, 16]);
    expect(styles(preview).map((s) => s.fontWeight), [
      FontWeight.w300,
      FontWeight.w400,
    ]);
    await setToEnd('字号');
    await setToEnd('颜色');
    await tester.drag(slider('粗细'), const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(styles(preview)[0].fontSize, 24);
    expect(ink(styles(preview)[0]), ReadingInk.teal.color(Brightness.light));
    expect(styles(preview)[0].fontWeight, FontWeight.w600);
    expect(styles(preview)[1].fontSize, 16);
    expect(
      ink(styles(preview)[1]),
      ReadingInk.graphite.color(Brightness.light),
    );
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
      if (!tarot) await tap(find.text('六爻'));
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
    expect(styles(firstPassage()).first.fontSize, 24);
    expect(
      ink(styles(firstPassage()).first),
      ReadingInk.teal.color(Brightness.dark).withAlpha(191),
    );
    expect(
      ink(styles(firstPassage()).last),
      HSLColor.fromAHSL(1, 277, .58, .67).toColor().withAlpha(153),
    );
    await tap(button);
    await tap(find.text('白话解读'));
    expect(tester.widget<Slider>(slider('透明度')).value, 40);
    await tap(find.text('恢复默认'));
    expect(tester.widget<Slider>(slider('透明度')).value, 0);
    expect(
      ink(styles(preview).last),
      ReadingInk.graphite.color(Brightness.dark),
    );
    expect(styles(preview).map((s) => s.fontSize), [15, 16]);
    await tap(find.text('完成'));
    await tap(find.text('六爻'));
    expect(styles(firstPassage()).first.fontSize, 16);
    expect(
      DefaultTextStyle.of(tester.element(firstPassage())).style.fontSize,
      17,
    );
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

  testWidgets('英文小屏能滚动到透明度，拖动后细字的透明度保存在本机', (tester) async {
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
    final saved = ReadingTextController();
    addTearDown(saved.dispose);
    await saved.restore();
    expect(saved.value.basis.transparency, 50);
    expect(tester.takeException(), isNull);
  });

  test('旧版颜色记录保留原色，异常通道单独回退，重选底色仍保留透明度', () {
    const old = {'size': 15, 'weight': 2, 'ink': 'teal'};
    final legacy = ReadingLettering.parse(old)!;
    final invalid = ReadingLettering.parse({
      ...old,
      'hue': 360,
      'saturation': '40',
      'lightness': -1,
      'transparency': 101,
    })!;
    expect(legacy.transparency, 0);
    expect(invalid.toJson(), legacy.toJson());
    final mixed = legacy.copyWith(
      hue: 277,
      saturation: 58,
      lightness: 33,
      transparency: 27,
    );
    expect(ReadingLettering.parse(mixed.toJson())!.toJson(), mixed.toJson());
    final changed = mixed.copyWith(ink: ReadingInk.berry);
    expect(changed.transparency, 27);
    for (final mode in Brightness.values) {
      expect(legacy.tone(mode).toColor(), ReadingInk.teal.color(mode));
      expect(changed.tone(mode).toColor(), ReadingInk.berry.color(mode));
    }
  });

  test('两种纸色上均有足够对比度，异常设置不会传给滑条', () {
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
    expect(
      ReadingLettering.parse({'size': 99, 'weight': 0, 'ink': 'teal'}),
      isNull,
    );
    expect(
      ReadingLettering.parse({'size': 16, 'weight': 8, 'ink': 'grey'}),
      isNull,
    );
    expect(
      ReadingLettering.parse({'size': 14, 'weight': 0, 'ink': 'missing'}),
      isNull,
    );
  });
}
