import 'dart:async';

import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/app/app_shell.dart';
import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/guide_glow.dart';
import '../src/features/divination/view/guide_report_delivery.dart';
import '../src/features/divination/view/jelly_assistant.dart';
import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/ui/frosted_glass.dart' as assistantGlass;
import '../src/ui/jovian_artwork.dart';
import '../src/ui/reading_glass.dart';
import '../src/ui/reading_theme.dart' show ReadingTheme;
import '../src/ui/interface_language.dart';
import 'support/divination_service_fixture.dart';

void main() {
  final landing = find.byKey(const ValueKey('guide-landing-scroll'));
  final head = find.byKey(const ValueKey('guide-assistant-head'));
  final glow = find.byKey(const ValueKey('guide-question-glow'));
  final field = find.byType(TextFormField);

  for (final brightness in Brightness.values) {
    testWidgets(
      'landing icons share the chat ink and daily pills use clear glass ($brightness)',
      (tester) async {
        _screen(tester, const Size(320, 568));
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: const ReadingTheme(child: GuideForm()),
          ),
        );
        await tester.pumpAndSettle();

        Color ink(JovianSymbol symbol) => tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((p) => p.painter)
            .whereType<JovianArtwork>()
            .singleWhere((art) => art.symbol == symbol)
            .edge;
        expect(ink(JovianSymbol.hanger), ink(JovianSymbol.write));
        expect(ink(JovianSymbol.menu), ink(JovianSymbol.write));
        for (final key in ['try-tarot', 'try-liuyao']) {
          final entry = find.byKey(ValueKey(key));
          final face = find.descendant(
            of: entry,
            matching: find.byType(FrostedGlass),
          );
          final glass = tester.widget<FrostedGlass>(face);
          expect(glass.control, isFalse);
          expect(glass.hasShadow, isFalse);
          expect(glass.borderRadius, BorderRadius.circular(999));
          expect(tester.getSize(face).height, 34);
          expect(tester.getSize(entry).height, greaterThanOrEqualTo(48));
          expect(tester.getCenter(face), tester.getCenter(entry));
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final (size, platform, inset, scale) in const [
    (Size(390, 844), TargetPlatform.iOS, 47.0, 1.0),
    (Size(430, 932), TargetPlatform.iOS, 59.0, 1.0),
    (Size(360, 800), TargetPlatform.android, 28.0, 1.0),
    (Size(320, 568), TargetPlatform.android, 24.0, 1.3),
  ]) {
    testWidgets('the resting question page stays fixed at $size', (
      tester,
    ) async {
      _screen(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: EdgeInsets.only(top: inset),
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: JovianShell(
            initialTab: JovianTab.divination,
            buildPage: (context, tab, active, select) =>
                tab == JovianTab.divination
                ? const GuideForm(previewOfflineRitual: true)
                : const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final title = find.text('想问什么？');
      final report = find.byKey(const ValueKey('preview-reading-report'));
      final dock = find.byType(NavigationBar);
      final scroll = find
          .descendant(of: landing, matching: find.byType(Scrollable))
          .first;
      final position = tester.state<ScrollableState>(scroll).position;
      expect(position.maxScrollExtent, 0);
      expect(report.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(head).top,
        greaterThan(tester.getRect(report).bottom),
      );
      expect(tester.getRect(head).bottom, lessThan(tester.getRect(dock).top));
      expect(tester.getSize(head).aspectRatio, closeTo(1.13, .001));
      if (size.width == 390) {
        expect(tester.getCenter(title).dy, closeTo(193, 4));
        expect(tester.getCenter(field).dy, closeTo(254, 4));
      }

      final anchors = [title, field, report, head, dock];
      final initial = anchors.map(tester.getRect).toList();
      void expectFixed() {
        expect(position.pixels, 0);
        expect(anchors.map(tester.getRect), orderedEquals(initial));
      }

      for (final dy in [-120.0, 120.0]) {
        final at = tester.getCenter(title);
        final gesture = await tester.startGesture(at);
        await gesture.moveBy(Offset(0, dy / 2));
        await gesture.moveBy(Offset(0, dy / 2));
        await tester.pump();
        expectFixed();
        await gesture.up();
        await tester.sendEventToBinding(
          PointerScrollEvent(position: at, scrollDelta: Offset(0, dy)),
        );
        await tester.pumpAndSettle();
        expectFixed();
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'loading ring and percentage advance together around the original assistant',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: GuideReportDelivery())),
      );
      final ring = find.byKey(const ValueKey('guide-report-progress'));
      final assistant = find.byKey(const ValueKey('guide-report-assistant'));
      var previous = 0;
      for (final elapsed in [0, 2, 3, 6, 20]) {
        await tester.pump(Duration(seconds: elapsed));
        final current =
            (tester.widget<CircularProgressIndicator>(ring).value! * 100)
                .round();
        expect(current, greaterThan(previous));
        expect(find.text('$current%'), findsOneWidget);
        expect(
          tester.getCenter(assistant).dx,
          closeTo(tester.getCenter(ring).dx, .1),
        );
        expect(
          tester.getCenter(assistant).dy,
          closeTo(
            tester.getCenter(ring).dy,
            tester.getSize(ring).height * .035,
          ),
        );
        expect(
          tester.getRect(find.text('$current%')).top,
          greaterThan(tester.getRect(ring).bottom),
        );
        previous = current;
      }
      expect(previous, 94);
      await tester.pump(const Duration(milliseconds: 200));
      final resting = tester.getCenter(assistant);
      await tester.pump(const Duration(milliseconds: 450));
      final peak = tester.getCenter(assistant);
      expect(peak.dx, closeTo(resting.dx, .01));
      expect(
        resting.dy - peak.dy,
        closeTo(tester.getSize(ring).height * .045, .01),
      );
      expect(
        tester.getTopRight(assistant).dy,
        closeTo(tester.getTopLeft(assistant).dy, .01),
      );
      await tester.pump(const Duration(milliseconds: 450));
      expect(tester.getCenter(assistant).dy, closeTo(resting.dy, .01));
      final normal = tester.getRect(assistant);
      await tester.pump(const Duration(milliseconds: 75));
      final compressed = tester.getRect(assistant);
      expect(compressed.center.dx, closeTo(normal.center.dx, .01));
      expect(compressed.width, greaterThan(normal.width));
      expect(compressed.height / normal.height, closeTo(.95875, .001));
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.getRect(assistant).height, greaterThan(normal.height));
      await tester.pump(const Duration(milliseconds: 75));
      expect(tester.getRect(assistant).height, closeTo(normal.height, .01));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('report tips cycle above the ring on phone layouts', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final bar = find.byKey(const ValueKey('guide-report-progress'));
    final assistant = find.byKey(const ValueKey('guide-report-assistant'));
    Finder tip(int index) => find.byKey(ValueKey('guide-report-tip-$index'));
    for (final size in const [
      Size(320, 568),
      Size(360, 800),
      Size(430, 932),
      Size(667, 375),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(size),
          theme: size.width == 360 ? ThemeData.dark() : ThemeData.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 47, bottom: 34),
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child!,
          ),
          home: const Scaffold(body: GuideReportDelivery()),
        ),
      );
      expect(tester.getCenter(bar).dx, closeTo(size.width / 2, .01));
      expect(
        tester.getRect(assistant).bottom,
        lessThan(tester.getRect(bar).bottom),
      );
      for (var cycle = 0; cycle < 4; cycle++) {
        final index = cycle % 3;
        expect(tip(index), findsOneWidget);
        final hint = tester.getRect(tip(index));
        expect(hint.center.dx, closeTo(size.width / 2, .01));
        expect(hint.bottom, lessThan(tester.getRect(bar).top));
        expect(hint.bottom, lessThan(size.height - 34));
        if (cycle == 3) break;
        await tester.pump(Duration(milliseconds: cycle == 0 ? 9900 : 9600));
        expect(tip(index), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tip(index), findsNothing);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets(
    'the imported landing uses the live shortcuts and sends directly',
    (tester) async {
      _screen(tester, const Size(360, 720));
      final ready = Completer<void>();
      final service = DivinationServiceFixture()..understanding = ready.future;
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: GuideForm(online: online),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('guide-prompt-lanes')), findsNothing);
      expect(
        find.byKey(const ValueKey('guide-question-drop-target')),
        findsNothing,
      );
      expect(find.text('拖给小助手'), findsNothing);
      final history = find.byTooltip('会话历史');
      final newQuestion = find.byTooltip('新对话');
      expect(tester.getCenter(history).dx, lessThan(180));
      expect(tester.getCenter(newQuestion).dx, greaterThan(180));
      final title = find.text('想问什么？');
      expect(title, findsOneWidget);
      expect(tester.widget<Text>(title).style?.fontFamily, 'JovianSerif');
      expect(tester.getCenter(title).dx, closeTo(180, 1));
      expect(find.byType(JellyAssistant), findsOneWidget);
      expect(tester.getSize(head).aspectRatio, closeTo(1.13, .001));
      expect(
        tester.getTopLeft(head).dy,
        greaterThan(tester.getRect(field).bottom),
      );

      final add = find.byTooltip('快捷提问');
      final editable = find.byType(EditableText);
      final row = find.byKey(const ValueKey('guide-composer-row'));
      final panel = find.byKey(const ValueKey('guide-composer-glass'));
      final hint = find.text('输入你想测算的问题…');
      expect(tester.getCenter(hint).dx, closeTo(180, .01));
      expect(tester.getRect(panel).left, 16);
      expect(tester.getRect(panel).right, 344);
      expect(tester.getCenter(history).dy, tester.getCenter(newQuestion).dy);
      expect(
        tester.getCenter(history).dx + tester.getCenter(newQuestion).dx,
        360,
      );
      expect(tester.widget<FrostedGlass>(panel).control, isTrue);
      final composer = tester.widget<BackdropFilter>(
        find.descendant(of: panel, matching: find.byType(BackdropFilter)),
      );
      expect(
        (composer.child! as DecoratedBox).decoration,
        frostedGlassDecoration(
          dark: true,
          softBackdrop: true,
          control: true,
          borderRadius: BorderRadius.circular(999),
        ),
      );
      expect(
        tester
            .widget<BackdropFilter>(
              find.descendant(of: panel, matching: find.byType(BackdropFilter)),
            )
            .filter,
        frostedGlassBlur,
      );
      for (final icon in [history, newQuestion, add]) {
        expect(
          find.descendant(of: icon, matching: find.byType(BackdropFilter)),
          findsNothing,
        );
      }
      expect(
        tester.getRect(panel).contains(tester.getCenter(editable)),
        isTrue,
      );
      expect(tester.getRect(row).contains(tester.getCenter(add)), isTrue);
      expect(
        tester.getCenter(add).dy,
        closeTo(tester.getCenter(editable).dy, 2),
      );
      expect(
        tester.getRect(editable).left,
        inInclusiveRange(
          tester.getRect(add).right,
          tester.getRect(add).right + 12,
        ),
      );
      expect(tester.getCenter(panel).dx, closeTo(180, 1));
      await tester.tap(add);
      await tester.pumpAndSettle();
      final glassMenu = find.byKey(
        const ValueKey('guide-attachment-menu-glass'),
      );
      expect(tester.widget(glassMenu), isA<FrostedGlass>());
      final menuSurface = tester
          .element(glassMenu)
          .findAncestorWidgetOfExactType<Material>();
      expect(menuSurface?.elevation, 0);
      expect(find.text('添加图片'), findsNothing);
      expect(find.text('添加文件'), findsNothing);
      final menuLabel = tester.widget<Text>(find.text('快捷提问'));
      expect(menuLabel.style?.fontSize, 14);
      expect(menuLabel.style?.fontWeight, FontWeight.w500);
      await tester.tap(find.text('快捷提问'));
      await tester.pumpAndSettle();
      expect(glassMenu, findsOneWidget);
      expect(find.text('算一件事'), findsOneWidget);
      await tester.tapAt(const Offset(180, 100));
      await tester.pumpAndSettle();
      expect(glassMenu, findsNothing);

      const question = '这次合作我该怎么推进？';
      await tester.enterText(field, question);
      await tester.pumpAndSettle();
      expect(tester.getCenter(editable).dx, closeTo(180, .01));
      expect(tester.widget<EditableText>(editable).textAlign, TextAlign.center);
      await tester.tap(find.byTooltip('发送消息'));
      await tester.pumpAndSettle();
      expect(service.calls, contains('POST /reading/understand'));
      expect(landing, findsOneWidget);
      expect(find.text('正在准备塔罗…'), findsNothing);
      ready.complete();
      await tester.pumpAndSettle();
      expect(service.understood, [question]);
      expect(find.byType(GuideRitualDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the composer glow stays within the page margins', (
    tester,
  ) async {
    _screen(tester, const Size(752, 1002));
    const padding = FakeViewPadding(top: 24);
    tester.view.padding = padding;
    tester.view.viewPadding = padding;
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    final online = DivinationServiceFixture().connect(
      DivinationRecoveryFixture(),
    );
    addTearDown(online.dispose);
    await tester.pumpWidget(MaterialApp(home: GuideForm(online: online)));
    await tester.pumpAndSettle();

    final history = find.byTooltip('会话历史');
    final newQuestion = find.byTooltip('新对话');
    expect(history.hitTestable(), findsOneWidget);
    expect(newQuestion.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(history).dy, greaterThanOrEqualTo(24));
    expect(tester.getTopLeft(glow).dy, greaterThanOrEqualTo(24));
    expect(tester.getTopLeft(glow).dx, greaterThan(12));
    final stack = tester.element(glow).findAncestorWidgetOfExactType<Stack>()!;
    expect(
      find.descendant(of: find.byWidget(stack), matching: history),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byWidget(stack), matching: newQuestion),
      findsOneWidget,
    );
  });

  testWidgets(
    'the centered assistant stays above the dock and reacts to taps',
    (tester) async {
      _screen(tester, const Size(320, 568));
      const padding = FakeViewPadding(top: 24, bottom: 24);
      tester.view.padding = padding;
      tester.view.viewPadding = padding;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      final online = DivinationServiceFixture().connect(
        DivinationRecoveryFixture(),
      );
      addTearDown(online.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: JovianShell(
            initialTab: JovianTab.divination,
            buildPage: (context, tab, active, select) =>
                tab == JovianTab.divination
                ? GuideForm(online: online, active: active)
                : const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final dock = find.byType(NavigationBar);
      final hint = find.text('输入你想测算的问题…');
      final title = find.text('想问什么？');
      final editable = find.byType(EditableText);
      expect(tester.getCenter(title).dx, closeTo(160, .01));
      expect(tester.getCenter(hint).dx, closeTo(160, .01));
      expect(tester.widget<Text>(hint).softWrap, isFalse);
      expect(tester.getRect(editable).contains(tester.getCenter(hint)), isTrue);
      final assistant = tester.getRect(head);
      expect(assistant.center.dx, closeTo(160, .01));
      expect(assistant.top, greaterThan(tester.getRect(field).bottom));
      expect(assistant.bottom, lessThan(tester.getTopLeft(dock).dy));
      expect(
        tester.widget<JellyAssistant>(find.byType(JellyAssistant)).sunlit,
        isTrue,
      );
      final painted = find.descendant(
        of: head,
        matching: find.byType(CustomPaint),
      );
      expect(painted, paintsExactlyCountTimes(#drawArc, 4));

      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      for (final zone in ['左脸颊', '右脸颊', '脑门', '小脚']) {
        final target = find.bySemanticsLabel('点助手的$zone');
        await tester.tapAt(tester.getCenter(target));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(
          painted,
          paintsExactlyCountTimes(#drawVertices, 1),
          reason: zone,
        );
        // Sunny daytime isolates the portrait once to clip the sunbeam.
        expect(painted, paintsExactlyCountTimes(#saveLayer, 1), reason: zone);
        if (zone == '脑门') {
          expect(painted, paintsExactlyCountTimes(#drawArc, 6));
        }
        await tester.pump(const Duration(milliseconds: 600));
        expect(
          painted,
          paintsExactlyCountTimes(#drawVertices, 0),
          reason: zone,
        );
      }
      final wash = tester.widget<CustomPaint>(glow).painter! as GuideGlow;
      final start = wash.drift!.value;
      await tester.pump(const Duration(seconds: 2));
      expect(
        (wash.drift!.value - start) % 1,
        closeTo(2000 / guideGlowPeriod.inMilliseconds, .01),
      );
      expect(tester.getRect(head), assistant);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'assistant speech follows the touched side and stays clear of the composer',
    (tester) async {
      _screen(tester, const Size(320, 568));
      final online = DivinationServiceFixture().connect(
        DivinationRecoveryFixture(),
      );
      addTearDown(online.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: JovianShell(
            initialTab: JovianTab.divination,
            buildPage: (context, tab, active, select) =>
                tab == JovianTab.divination
                ? GuideForm(online: online, active: active)
                : const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bubble = find.byKey(
        const ValueKey('guide-assistant-speech-bubble'),
      );
      final dock = find.byType(NavigationBar);
      final input = tester.getRect(field);
      final assistant = tester.getRect(head);
      Future<void> touch(String label) async {
        await tester.tapAt(
          tester.getCenter(find.bySemanticsLabel('点助手的$label')),
        );
        await tester.pump();
      }

      expect(find.text('我们算事是西式塔罗加东方六爻哟！'), findsOneWidget);
      await touch('左脸颊');
      expect(find.text('眨个眼，给你一点好运！'), findsOneWidget);
      expect(find.byKey(const ValueKey('jelly-face-wink')), findsOneWidget);
      final glass = find.descendant(
        of: bubble,
        matching: find.byType(BackdropFilter),
      );
      expect(
        tester.widget<BackdropFilter>(glass).filter,
        assistantGlass.frostedGlassBlur,
      );
      final clip = tester.widget<ClipPath>(bubble).clipper!;
      final shape = clip.getClip(tester.getSize(bubble));
      expect(
        shape.contains(tester.getSize(bubble).center(Offset.zero)),
        isTrue,
      );
      expect(shape.contains(const Offset(1, 1)), isFalse);
      final left = tester.getRect(bubble);
      expect(left.left, greaterThanOrEqualTo(12));
      expect(left.top, greaterThan(input.bottom));
      expect(left.center.dx, lessThan(160));
      expect(left.bottom, lessThan(tester.getTopLeft(dock).dy));

      await touch('右脸颊');
      expect(find.text('咦，你发现我的痒痒肉了！'), findsOneWidget);
      expect(bubble, findsOneWidget);
      final right = tester.getRect(bubble);
      expect(right.center.dx, greaterThan(160));
      expect(right.right, lessThanOrEqualTo(308));
      expect(tester.getRect(head), assistant);
      expect(tester.getRect(field), input);

      await touch('右脸颊');
      expect(find.text('咦？怎么一直戳我呀？'), findsOneWidget);
      await touch('左脸颊');
      expect(find.text('呜呜，轻一点嘛……'), findsOneWidget);
      expect(find.byKey(const ValueKey('jelly-face-teary')), findsOneWidget);
      await touch('小脚');
      expect(find.text('别戳我啦！'), findsOneWidget);
      expect(find.byKey(const ValueKey('jelly-face-angry')), findsOneWidget);
      expect(bubble, findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      expect(bubble, findsNothing);
      await touch('脑门');
      expect(find.text('嘿嘿，又见到你啦！'), findsOneWidget);
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 250);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(bubble, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('history paints over an active assistant reply', (tester) async {
    _screen(tester, const Size(320, 568));
    final capture = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: capture,
        child: const MaterialApp(home: GuideForm()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.bySemanticsLabel('点助手的左脸颊')));
    await tester.pumpAndSettle();
    final bubble = find.byKey(const ValueKey('guide-assistant-speech-bubble'));
    final center = tester.getCenter(bubble);
    await tester.tap(find.byTooltip('会话历史'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(Drawer)).contains(center), isTrue);
    expect(bubble, findsOneWidget);

    // The reply ignores pointer events, so a hit test cannot catch it painting
    // through the drawer. Compare the same strip before and after it expires.
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(capture),
    );
    Future<List<int>?> strip() => tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final pixels = (await image.toByteData())!;
        return [
          for (var x = center.dx.round() - 24; x <= center.dx.round() + 24; x++)
            pixels.getUint32(4 * (center.dy.round() * image.width + x)),
        ];
      } finally {
        image.dispose();
      }
    });

    final speaking = await strip();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(bubble, findsNothing);
    expect(await strip(), speaking);
    await tester.tap(find.byTooltip('关闭会话历史'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('会话历史').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'the keyboard keeps the draft visible and moves it only if needed',
    (tester) async {
      const screen = Size(360, 804);
      const systemPadding = FakeViewPadding(top: 40, bottom: 44);
      _screen(tester, screen);
      tester.view.padding = systemPadding;
      tester.view.viewPadding = systemPadding;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      final service = DivinationServiceFixture();
      final online = service.connect(DivinationRecoveryFixture());
      addTearDown(online.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [interfaceStringsDelegate],
          home: JovianShell(
            initialTab: JovianTab.divination,
            buildPage: (context, tab, active, select) =>
                tab == JovianTab.divination
                ? GuideForm(online: online, active: active)
                : const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final input = find.byType(TextField);
      final decoration = tester.widget<TextField>(input).decoration!;
      expect(decoration.hintMaxLines, 1);
      expect(decoration.hint, isA<FittedBox>());
      final dock = find.byType(NavigationBar);
      expect(dock, findsOneWidget);
      final forehead = find.bySemanticsLabel('Tap the assistant’s forehead');
      expect(forehead, findsOneWidget);
      expect(
        tester.getCenter(forehead).dy,
        lessThan(tester.getTopLeft(dock).dy),
      );

      const question = 'How can I make progress on this project?';
      await tester.enterText(field, question);
      await tester.pumpAndSettle();
      final focus = tester.widget<TextField>(input).focusNode!;
      expect(focus.hasFocus, isTrue);
      expect(tester.widget<TextField>(input).decoration!.hint, isNull);
      final inputFrame = tester.getRect(field);
      final glowFrame = tester.getRect(glow);
      final assistantFrame = tester.getRect(head);

      tester.view.padding = const FakeViewPadding(top: 40);
      addTearDown(tester.view.resetViewInsets);
      tester.view.viewInsets = const FakeViewPadding(bottom: 270);
      await tester.pumpAndSettle();

      expect(dock, findsNothing);
      expect(tester.getRect(field), inputFrame);
      expect(tester.getRect(glow), glowFrame);
      expect(tester.getRect(head), assistantFrame);
      expect(inputFrame.bottom, lessThan(screen.height - 270));
      const keyboardHeight = 390.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(field).bottom,
        lessThanOrEqualTo(screen.height - keyboardHeight),
      );
      expect(focus.hasFocus, isTrue);
      expect(tester.widget<TextFormField>(field).controller!.text, question);

      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(service.understood, [question]);
      expect(tester.takeException(), isNull);
    },
  );
}

void _screen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  final dispatcher = tester.binding.platformDispatcher;
  dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
    disableAnimations: true,
  );
  addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
