import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/app/app_shell.dart';
import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/guide_report_delivery.dart';
import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/ui/frosted_glass.dart';
import '../src/ui/interface_language.dart';
import '../src/ui/theme.dart';
import 'support/divination_service_fixture.dart';

void main() {
  final landing = find.byKey(const ValueKey('guide-landing-scroll'));
  final head = find.byKey(const ValueKey('guide-assistant-head'));
  final glow = find.byKey(const ValueKey('guide-question-glow'));
  final field = find.byType(TextFormField);

  testWidgets(
    'the loading module stays centered while the assistant follows the fill',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: GuideReportDelivery())),
      );
      final track = find.byKey(const ValueKey('guide-report-progress'));
      final fill = find.byKey(const ValueKey('guide-report-progress-fill'));
      final assistant = find.byKey(const ValueKey('guide-report-assistant'));
      final module = find.byKey(const ValueKey('guide-report-loading'));
      expect(tester.getCenter(module), const Offset(160, 340));
      final center = tester.getCenter(track).dx;
      expect(center, closeTo(160, .1));
      var previous = tester.getRect(fill);
      expect(tester.getCenter(assistant).dx, closeTo(previous.right, .1));
      for (final elapsed in [2, 3, 6, 20]) {
        await tester.pump(Duration(seconds: elapsed));
        final current = tester.getRect(fill);
        expect(current.left, tester.getRect(track).left);
        expect(current.right, greaterThan(previous.right));
        expect(current.right, lessThan(tester.getRect(track).right));
        expect(tester.getCenter(module), const Offset(160, 340));
        expect(tester.getCenter(assistant).dx, closeTo(current.right, 4.1));
        expect(
          tester.getBottomLeft(assistant).dy,
          lessThan(tester.getTopLeft(track).dy),
        );
        previous = current;
      }
      await tester.pump(const Duration(milliseconds: 16750));
      expect(tester.getRect(fill), previous);
      final offsets = [tester.getCenter(assistant).dy];
      for (var sample = 0; sample < 16; sample++) {
        await tester.pump(const Duration(milliseconds: 250));
        final position = tester.getCenter(assistant);
        expect(position.dx, closeTo(previous.right, 4.1));
        expect((position.dy - offsets.last).abs(), lessThan(.7));
        offsets.add(position.dy);
      }
      expect(offsets[12], closeTo(offsets.first, .1));
      offsets.sort();
      expect(offsets.last - offsets.first, greaterThan(2.2));
      expect(tester.getRect(fill), previous);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('the simplified landing sends directly from the input', (
    tester,
  ) async {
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
    final icon = tester.widget<Icon>(
      find.descendant(of: history, matching: find.byType(Icon)),
    );
    expect(
      icon.size,
      jovianTabToolbarActionMetrics(tester.element(history)).iconSize,
    );
    expect(
      tester.widget<AppBar>(find.byType(AppBar)).forceMaterialTransparency,
      isTrue,
    );

    final portrait = find.descendant(of: head, matching: find.byType(Image));
    final portraitSize = tester.getSize(portrait);
    expect(portraitSize.width, lessThan(360 * .84));
    expect(portraitSize.aspectRatio, closeTo(1, .001));
    expect(
      tester.getTopLeft(head).dy,
      greaterThan(tester.getRect(field).bottom),
    );

    final add = find.byTooltip('快捷提问');
    final glass = find.byKey(const ValueKey('guide-attachment-glass'));
    final editable = find.byType(EditableText);
    final row = find.byKey(const ValueKey('guide-composer-row'));
    final panel = find.byKey(const ValueKey('guide-composer-glass'));
    expect(
      tester.widget<FrostedGlass>(panel).tintOpacity,
      subtleDarkGlassOpacity,
    );
    expect(tester.getRect(panel).contains(tester.getCenter(editable)), isTrue);
    expect(tester.getRect(row).contains(tester.getCenter(add)), isTrue);
    expect(tester.getCenter(add), tester.getCenter(glass));
    expect(tester.getCenter(add).dy, closeTo(tester.getCenter(editable).dy, 2));
    expect(
      tester.getRect(editable).left,
      closeTo(tester.getRect(add).right, 4),
    );
    final hint = find.text('输入你想测算的问题…');
    expect(
      tester.getRect(glass).expandToInclude(tester.getRect(hint)).center.dx,
      closeTo(180, 2),
    );
    final backing =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: glass,
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;
    expect(backing.color!.a, lessThan(.6));
    await tester.tap(add);
    await tester.pumpAndSettle();
    final glassMenu = find.byKey(const ValueKey('guide-attachment-menu-glass'));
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
  });

  testWidgets('the keyboard overlays the landing without moving its contents', (
    tester,
  ) async {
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
    final sprite = tester.getRect(
      find.descendant(of: head, matching: find.byType(Image)),
    );
    final eyesBottom = sprite.top + sprite.height * .65;
    expect(eyesBottom, lessThan(tester.getTopLeft(dock).dy - 20));

    const question = 'How can I make progress on this project?';
    await tester.enterText(field, question);
    await tester.pumpAndSettle();
    final focus = tester.widget<TextField>(input).focusNode!;
    expect(focus.hasFocus, isTrue);
    expect(tester.widget<TextField>(input).decoration!.hint, isNull);
    final inputFrame = tester.getRect(field);
    final glowFrame = tester.getRect(glow);
    final assistantFrame = tester.getRect(head);

    const keyboardHeight = 390.0;
    tester.view.padding = const FakeViewPadding(top: 40);
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(dock, findsNothing);
    expect(tester.getRect(field), inputFrame);
    expect(tester.getRect(glow), glowFrame);
    expect(tester.getRect(head), assistantFrame);
    expect(inputFrame.bottom, lessThan(screen.height - keyboardHeight));
    expect(focus.hasFocus, isTrue);
    expect(tester.widget<TextFormField>(field).controller!.text, question);

    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(service.understood, [question]);
    expect(tester.takeException(), isNull);
  });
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
