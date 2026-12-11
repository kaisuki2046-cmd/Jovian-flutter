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
              ambientMotion: false,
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

  testWidgets('the orbit stays visible while the forehead reacts', (
    tester,
  ) async {
    final hits = <JellyTouchZone>[];
    await mountAssistant(tester, hits);
    final painted = find.descendant(
      of: find.byKey(assistant),
      matching: find.byType(CustomPaint),
    );
    expect(painted, paintsExactlyCountTimes(#drawArc, 4));
    await tester.tapAt(portraitPoint(tester, .50, .33));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(hits, [JellyTouchZone.forehead]);
    expect(painted, paintsExactlyCountTimes(#drawArc, 6));
    await tester.pump(const Duration(milliseconds: 450));
    expect(painted, paintsExactlyCountTimes(#drawArc, 4));
  });

  testWidgets('all four points work and the air above the head has no effect', (
    tester,
  ) async {
    final hits = <JellyTouchZone>[];
    await mountAssistant(tester, hits);
    await tester.tapAt(portraitPoint(tester, .50, .11));
    for (final point in [(.22, .66), (.5, .33), (.50, .85), (.76, .66)]) {
      await tester.tapAt(portraitPoint(tester, point.$1, point.$2));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 970));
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
      await tester.tapAt(portraitPoint(tester, .50, .85));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 350));
      expect(hits, [JellyTouchZone.feet, JellyTouchZone.forehead]);
      expect(tester.takeException(), isNull);
    },
  );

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

  testWidgets(
    'the tap target follows the feet while the portrait is airborne',
    (tester) async {
      final hits = <JellyTouchZone>[];
      await mountAssistant(tester, hits);
      await tester.tapAt(portraitPoint(tester, .50, .85));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 382));
      await tester.tapAt(portraitPoint(tester, .50, .744));
      expect(hits, [JellyTouchZone.feet, JellyTouchZone.feet]);
      expect(tester.takeException(), isNull);
    },
  );
}
