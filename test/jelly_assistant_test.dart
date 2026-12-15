import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../src/features/divination/view/guide_landing.dart';
import '../src/features/divination/view/jelly_assistant.dart';

void main() {
  const assistant = ValueKey('jelly-assistant');

  Future<void> mountAssistant(
    WidgetTester tester,
    List<JellyTouchZone> hits, {
    bool reduced = false,
    bool ambientMotion = false,
  }) => tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: child!,
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 350,
            child: JellyAssistant(
              key: assistant,
              ambientMotion: ambientMotion,
              onTouch: hits.add,
            ),
          ),
        ),
      ),
    ),
  );

  Offset portraitPoint(WidgetTester tester, double x, double y) {
    final stage = tester.getRect(find.byKey(assistant));
    final side = math.min(stage.width * .84, stage.height * .94);
    return stage.topLeft +
        Offset(
          stage.width / 2 + (x - .5) * side,
          stage.height * .47 + (y - .5) * side,
        );
  }

  testWidgets('the same portrait and orbit stay in place across expressions', (
    tester,
  ) async {
    final hits = <JellyTouchZone>[];
    await mountAssistant(tester, hits);
    Finder expression(String name) =>
        find.byKey(ValueKey(('jelly-expression', name)));
    final art = find.descendant(
      of: find.byKey(assistant),
      matching: find.byType(Image),
    );
    final bounds = tester.getRect(art);
    expect(
      (tester.widget<Image>(art).image as AssetImage).assetName,
      endsWith('roundie-fixed.png'),
    );
    expect(expression('idle'), findsOneWidget);
    await tester.tapAt(portraitPoint(tester, .50, .33));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(hits, [JellyTouchZone.forehead]);
    expect(expression('surprise'), findsOneWidget);
    expect(tester.getRect(art), bounds);
    await tester.pump(const Duration(seconds: 2));
    expect(expression('idle'), findsOneWidget);
    expect(tester.getRect(art), bounds);
  });

  testWidgets('all four points work and the air above the head has no effect', (
    tester,
  ) async {
    final hits = <JellyTouchZone>[];
    await mountAssistant(tester, hits);
    await tester.tapAt(portraitPoint(tester, .50, .11));
    for (final (x, y, expression) in [
      (.22, .66, 'squint'),
      (.5, .33, 'surprise'),
      (.50, .77, 'cry'),
      (.76, .66, 'happy'),
    ]) {
      await tester.tapAt(portraitPoint(tester, x, y));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.byKey(ValueKey(('jelly-expression', expression))),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
    }
    expect(hits, [
      JellyTouchZone.leftCheek,
      JellyTouchZone.forehead,
      JellyTouchZone.feet,
      JellyTouchZone.rightCheek,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reduced motion still responds to a tap and keyboard activation',
    (tester) async {
      final hits = <JellyTouchZone>[];
      await mountAssistant(tester, hits, reduced: true);
      await tester.tapAt(portraitPoint(tester, .50, .77));
      await tester.pump();
      expect(
        find.byKey(const ValueKey(('jelly-expression', 'cry'))),
        findsOneWidget,
      );
      expect(tester.binding.transientCallbackCount, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 350));
      expect(hits, [JellyTouchZone.feet, JellyTouchZone.forehead]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('idle eyes blink in place when ambient motion is enabled', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await mountAssistant(tester, [], ambientMotion: true);
    final face = find.byKey(const ValueKey(('jelly-expression', 'idle')));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 140));
    expect(
      face,
      paints..something(
        (method, arguments) =>
            method == #scale && arguments.first == 1 && arguments.last == .08,
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the host receives a trimmed question at 320 pixels', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final submitted = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GuideLanding(
            controller: controller,
            onSubmit: submitted.add,
            ambientMotion: false,
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '  接下来该怎么做？  ');
    await tester.pump();
    await tester.tap(find.byTooltip('发送消息'));
    expect(submitted, ['接下来该怎么做？']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rapid taps on the feet keep the same hit target', (
    tester,
  ) async {
    final hits = <JellyTouchZone>[];
    await mountAssistant(tester, hits);
    await tester.tapAt(portraitPoint(tester, .50, .77));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 382));
    await tester.tapAt(portraitPoint(tester, .50, .77));
    expect(hits, [JellyTouchZone.feet, JellyTouchZone.feet]);
    expect(tester.takeException(), isNull);
  });
}
