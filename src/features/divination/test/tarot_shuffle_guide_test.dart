import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show LogicalKeyboardKey, MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../view/ritual/local_tarot.dart';

// Each frame rotates the orbit around the real pile before placing the hand.
class _GestureFrame extends TestRecordingCanvas {
  double? angle;
  Rect? trail;
  bool _placingHand = false;

  @override
  void rotate(double radians) {
    _placingHand = angle != null;
    angle ??= radians;
  }

  // Capture the trail in fingertip coordinates before the wrist turns.
  @override
  void drawPath(Path path, Paint paint) {
    if (!_placingHand) trail = path.getBounds();
  }

  @override
  void drawCircle(Offset center, double radius, Paint paint) {
    if (!_placingHand) fail('The gesture should not draw a full ring.');
  }
}

void main() {
  testWidgets('shuffle guide returns on every visit and never advances the deck', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    // Returning players may already have both of the old first-use flags.
    final tutorialCalls = <String>[];
    const storage = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(storage, (
      call,
    ) async {
      final key = call.arguments['key'];
      if (key is String && key.startsWith('jovian.tarot.')) {
        tutorialCalls.add(key);
        if (call.method == 'read') return 'seen';
      }
      return null;
    });
    final guide = find.byKey(const ValueKey('tarot-shuffle-guide'));
    final replay = find.byKey(const ValueKey('tarot-shuffle-replay'));
    final dismiss = find.byKey(const ValueKey('tarot-shuffle-dismiss'));
    final gesture = find.byKey(const ValueKey('tarot-shuffle-gesture'));
    _GestureFrame snapshot() {
      final frame = _GestureFrame();
      tester
          .widget<CustomPaint>(gesture)
          .painter!
          .paint(frame, tester.getSize(gesture));
      return frame;
    }

    final reduce = ValueNotifier(false);
    addTearDown(reduce.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [interfaceStringsDelegate],
        builder: (context, child) => ValueListenableBuilder<bool>(
          valueListenable: reduce,
          builder: (context, still, _) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: still,
              textScaler: const TextScaler.linear(1.4),
            ),
            child: child!,
          ),
        ),
        home: const Scaffold(body: LocalTarotEntry()),
      ),
    );
    final enter = find.byKey(const ValueKey('try-tarot'));
    await tester.tap(enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 480));
    expect(guide, findsNothing);
    await tester.pumpAndSettle();
    expect(guide, findsOneWidget);
    expect(
      find.text('Move in circles over the deck to shuffle'),
      findsOneWidget,
    );
    expect(find.text('Got it'), findsOneWidget);
    expect(tutorialCalls, isEmpty);
    await tester.tap(replay, kind: PointerDeviceKind.mouse);
    await tester.pump();
    final start = snapshot();
    await tester.pump(const Duration(milliseconds: 120));
    final early = snapshot().trail!;
    await tester.pump(const Duration(milliseconds: 480));
    final moving = snapshot();
    expect(moving.angle! - start.angle!, closeTo(1.5708, .001));
    // The taper grows on replay and stays behind the fingertip within one quadrant.
    final trail = moving.trail!;
    expect(trail.height, greaterThan(early.height));
    expect(trail.left, greaterThan(0));
    expect(trail.bottom, closeTo(0, .001));

    // Reduced motion keeps the gesture visible and the button keyboard-accessible.
    reduce.value = true;
    await tester.pumpAndSettle();
    expect(replay, findsNothing);
    final still = snapshot();
    await tester.pump(const Duration(seconds: 1));
    expect(snapshot().angle, still.angle);
    expect(still.trail, trail);
    final button = find.descendant(of: dismiss, matching: find.byType(InkWell));
    Focus.of(tester.element(find.text('Got it'))).requestFocus();
    await tester.pump();
    expect(button, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(guide, findsNothing);
    expect(find.byKey(const ValueKey('tarot-repeat')), findsOneWidget);
    expect(find.byKey(const ValueKey('tarot-cut')), findsNothing);
    expect(tutorialCalls, isEmpty);

    final pause = find.byTooltip('Pause ritual');
    await tester.tap(pause);
    await tester.pumpAndSettle();
    await tester.tap(enter);
    await tester.pumpAndSettle();
    expect(guide, findsOneWidget);
    await tester.tap(pause);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shuffle again'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tarot-shuffle')), findsOneWidget);
    expect(guide, findsOneWidget);
    expect(tutorialCalls, isEmpty);
  });

  testWidgets('each new deal shows a two-second hint on the live wheel', (
    tester,
  ) async {
    const capture = ValueKey('tarot-guide-capture');
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: RepaintBoundary(key: capture, child: child!),
        ),
        home: const Scaffold(body: LocalTarotEntry()),
      ),
    );
    Future<void> press(Finder button) async {
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    // Compare a blank strip across the title and the first-card prompt.
    // Showing the gesture on the cards must leave the paper here unchanged.
    Future<List<int>?> paperStrip() {
      final layer = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(capture),
      );
      final paper = tester.getRect(
        find.byKey(const ValueKey('tarot-parchment')),
      );
      final x = paper.left.round() + 18;
      final top = tester.getCenter(find.text('请抽取三张塔罗牌')).dy.round();
      final bottom = tester.getCenter(find.text('抽取第一张牌')).dy.round();
      return tester.runAsync(() async {
        final image = await layer.toImage();
        try {
          final data = (await image.toByteData())!;
          return [
            for (var y = top; y <= bottom; y++)
              data.getUint32(4 * (y * image.width + x)),
          ];
        } finally {
          image.dispose();
        }
      });
    }

    final next = find.byKey(const ValueKey('tarot-next'));
    final guide = find.byKey(const ValueKey('tarot-wheel-guide'));
    final wheel = find.byKey(const ValueKey('tarot-wheel'));
    for (var round = 0; round < 2; round++) {
      await press(find.text(round == 0 ? '每日塔罗' : '重新洗牌'));
      expect(find.byKey(const ValueKey('tarot-shuffle-guide')), findsOneWidget);
      await press(next);
      await press(next);
      expect(find.byKey(const ValueKey('tarot-cut-guide')), findsOneWidget);
      await press(find.byKey(const ValueKey('tarot-auto-cut')));
      await tester.tap(next);
      await tester.pump();
      expect(wheel, findsOneWidget);
      expect(guide, findsOneWidget);
      expect(next, findsNothing);
      expect(find.text('双指开合，缩放牌轮'), findsNothing);
      expect(find.text('滑动浏览全部卡片'), findsNothing);
      expect(tester.widget<IgnorePointer>(guide).ignoring, isTrue);
      final hand = tester.getCenter(guide);
      final area = tester.getRect(wheel);
      expect(hand.dx, lessThan(area.center.dx));
      expect(hand.dy, closeTo(area.center.dy, area.height * .15));
      final paper = await paperStrip();
      await tester.pump(const Duration(milliseconds: 1999));
      expect(guide, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(guide, findsNothing);
      expect(wheel, findsOneWidget);
      expect(await paperStrip(), paper);
      await press(find.byTooltip('暂停仪式'));
    }
  });
}
