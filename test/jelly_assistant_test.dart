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
    JellyExpression? greeting,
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
              greeting: greeting,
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

  void expectFace(String name) =>
      expect(find.byKey(ValueKey('jelly-face-$name')), findsOneWidget);

  Future<void> preloadFaces(
    WidgetTester tester,
    List<JellyExpression> faces,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final context = tester.element(find.byType(Scaffold));
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage(
          'src/features/divination/assets/assistant/jelly_assistant.png',
        ),
        context,
      );
      for (final face in faces) {
        await precacheImage(face.asset, context);
      }
    });
  }

  testWidgets(
    'sleepy Zs rise in sequence, loop, then settle with reduced motion',
    (tester) async {
      const sleepy = JellyExpression.sleepy;
      await preloadFaces(tester, [sleepy]);
      await mountAssistant(tester, [], greeting: sleepy, ambientMotion: true);
      await tester.pump();
      final face = find.byKey(const ValueKey('jelly-face-sleepy'));
      // The first image is the face. Each Z adds one independent draw.
      await tester.pump(const Duration(milliseconds: 400));
      expect(face, paintsExactlyCountTimes(#drawImageRect, 2));
      await tester.pump(const Duration(milliseconds: 1050));
      expect(face, paintsExactlyCountTimes(#drawImageRect, 4));
      await tester.pump(const Duration(milliseconds: 3900));
      expect(face, paintsExactlyCountTimes(#drawImageRect, 4));
      await mountAssistant(
        tester,
        [],
        greeting: sleepy,
        ambientMotion: true,
        reduced: true,
      );
      await tester.pump(const Duration(milliseconds: 1200));
      expect(face, paintsExactlyCountTimes(#drawImageRect, 2));
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets(
    'static expressions clear the previous effect and add no overlays',
    (tester) async {
      const plain = [
        JellyExpression.uneven,
        JellyExpression.wink,
        JellyExpression.surprise,
        JellyExpression.excited,
      ];
      await preloadFaces(tester, [JellyExpression.listening, ...plain]);
      await mountAssistant(tester, [], greeting: JellyExpression.listening);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1100));
      expect(
        find.byKey(const ValueKey('jelly-face-listening')),
        paintsExactlyCountTimes(#drawPath, 2),
      );

      for (final face in plain) {
        await mountAssistant(tester, [], greeting: face);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 420));
        final portrait = find.byKey(ValueKey('jelly-face-${face.name}'));
        expect(portrait, paintsExactlyCountTimes(#drawPath, 0));
        expect(portrait, paintsExactlyCountTimes(#drawImageRect, 1));
        expect(tester.binding.hasScheduledFrame, isFalse);
      }
    },
  );

  testWidgets('puzzled keeps one question mark throughout the reaction', (
    tester,
  ) async {
    await preloadFaces(tester, [JellyExpression.puzzled]);
    await mountAssistant(tester, [], greeting: JellyExpression.puzzled);
    await tester.pump();
    final face = find.byKey(const ValueKey('jelly-face-puzzled'));
    for (final elapsed in [700, 850, 1100, 1400]) {
      await tester.pump(Duration(milliseconds: elapsed));
      // One portrait and one question mark.
      expect(face, paintsExactlyCountTimes(#drawImageRect, 2));
    }
  });

  testWidgets('love hearts rise in sequence and stop on the next face', (
    tester,
  ) async {
    await preloadFaces(tester, [JellyExpression.love, JellyExpression.excited]);
    await mountAssistant(tester, [], greeting: JellyExpression.love);
    await tester.pump();
    final face = find.byKey(const ValueKey('jelly-face-love'));
    // The portrait and its forehead heart remain under the floating hearts.
    await tester.pump(const Duration(milliseconds: 150));
    expect(face, paintsExactlyCountTimes(#drawImageRect, 2));
    await tester.pump(const Duration(milliseconds: 350));
    expect(face, paintsExactlyCountTimes(#drawImageRect, 3));
    await tester.pump(const Duration(milliseconds: 500));
    expect(face, paintsExactlyCountTimes(#drawImageRect, 4));
    await tester.pump(const Duration(milliseconds: 500));
    expect(face, paintsExactlyCountTimes(#drawImageRect, 5));
    await tester.tap(find.byKey(assistant));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.byKey(const ValueKey('jelly-face-excited')),
      paintsExactlyCountTimes(#drawImageRect, 1),
    );
  });

  testWidgets('love settles to one heart and respects reduced motion', (
    tester,
  ) async {
    await preloadFaces(tester, [JellyExpression.love]);
    final face = find.byKey(const ValueKey('jelly-face-love'));
    await mountAssistant(tester, [], greeting: JellyExpression.love);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(face, paintsExactlyCountTimes(#drawImageRect, 2));
    await tester.pumpWidget(const SizedBox.shrink());
    await mountAssistant(
      tester,
      [],
      reduced: true,
      greeting: JellyExpression.love,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(face, paintsExactlyCountTimes(#drawImageRect, 2));
  });

  testWidgets(
    'the resting face blinks and a fifth tap interrupts falling tears',
    (tester) async {
      await preloadFaces(tester, [
        JellyExpression.laugh,
        JellyExpression.teary,
        JellyExpression.angry,
      ]);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: JellyAssistant(key: assistant),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final portrait = find.descendant(
        of: find.byKey(assistant),
        matching: find.byType(CustomPaint),
      );
      await tester.pump(const Duration(milliseconds: 2450));
      expect(portrait, paintsExactlyCountTimes(#drawPath, 2));
      await tester.pump(const Duration(milliseconds: 150));
      expect(portrait, paintsExactlyCountTimes(#drawPath, 0));
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(assistant));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }
      expectFace('teary');
      await tester.pump(const Duration(milliseconds: 500));
      // Two strokes for the mouth and two per falling drop.
      expect(portrait, paintsExactlyCountTimes(#drawPath, 6));
      await tester.tap(find.byKey(assistant));
      await tester.pump();
      expectFace('angry');
      expect(portrait, paintsExactlyCountTimes(#drawPath, 0));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('spaced taps cycle through the eight casual expressions', (
    tester,
  ) async {
    await mountAssistant(tester, [], reduced: true);
    expectFace('laugh');
    for (final name in [
      'wink',
      'surprise',
      'love',
      'excited',
      'listening',
      'sleepy',
      'uneven',
      'laugh',
    ]) {
      await tester.tap(find.byKey(assistant));
      await tester.pump();
      expectFace(name);
      await tester.pump(const Duration(milliseconds: 1300));
    }
  });

  testWidgets('rapid taps escalate, a pause starts a fresh interaction', (
    tester,
  ) async {
    await mountAssistant(tester, []);
    for (final name in [
      'wink',
      'surprise',
      'puzzled',
      'teary',
      'angry',
      'puzzled',
    ]) {
      await tester.tap(find.byKey(assistant));
      await tester.pump(const Duration(milliseconds: 160));
      expectFace(name);
    }
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byKey(assistant));
    await tester.pump();
    expectFace('laugh');
  });

  testWidgets('each tap restarts the minute and idle faces stay happy', (
    tester,
  ) async {
    await mountAssistant(tester, []);
    await tester.pump(const Duration(seconds: 59));
    expectFace('laugh');
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(assistant));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 59));
    expectFace('angry');
    await tester.pump(const Duration(seconds: 1));
    expectFace('laugh');
    for (final name in ['wink', 'love', 'excited', 'laugh']) {
      await tester.pump(const Duration(minutes: 1));
      expectFace(name);
    }
  });

  testWidgets('a background tab stops timers and clears the tap streak', (
    tester,
  ) async {
    Future<void> show(bool visible) => tester.pumpWidget(
      MaterialApp(
        home: TickerMode(
          enabled: visible,
          child: Center(
            child: SizedBox(width: 300, child: JellyAssistant(key: assistant)),
          ),
        ),
      ),
    );
    await show(true);
    await tester.tap(find.byKey(assistant));
    await tester.pump();
    await tester.tap(find.byKey(assistant));
    await tester.pump();
    expectFace('surprise');
    await show(false);
    await tester.pump(const Duration(minutes: 2));
    await show(true);
    expectFace('surprise');
    await tester.tap(find.byKey(assistant));
    await tester.pump();
    expectFace('love');
    await tester.pump(const Duration(minutes: 1));
    expectFace('excited');
  });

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
