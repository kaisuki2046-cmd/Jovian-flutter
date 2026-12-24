import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/coin_cast_ritual.dart';
import '../src/features/divination/view/ritual/coin_cast_scene.dart';
import '../src/features/divination/view/ritual/coin_ink_floor.dart';
import '../src/features/divination/view/ritual/coin_shake.dart';
import '../src/features/divination/view/ritual/coin_toss_motion.dart';
import '../src/features/divination/view/ritual/guide_ritual_dialog.dart';
import '../src/ui/interface_language.dart';

const _tossButton = ValueKey('coin-ritual-toss-button');
const _lines = ValueKey('coin-ritual-lines');
const _guide = ValueKey('coin-ritual-gesture');
const _audioChannel = MethodChannel('jovian/coin_audio');

Future<bool> _firstVisit() async => true;

AccelerometerEvent _sample(int ms, double x) => AccelerometerEvent(
  x,
  0,
  9.81,
  DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
);

void _shake(StreamController<AccelerometerEvent> phone, int start) {
  for (var i = 0; i < 6; i++) {
    phone.add(_sample(start + i * 100, [0.0, 0.0, 0.0, 12.0, -12.0, 12.0][i]));
  }
}

Widget _rig({
  required List<List<int>> tosses,
  required VoidCallback toss,
  required ValueChanged<int> settled,
  bool active = true,
  bool reducedMotion = false,
  bool pending = false,
  bool english = false,
  Future<bool> Function()? claimCoinGuide,
  Stream<AccelerometerEvent>? motionSamples,
  double width = 310,
}) => MaterialApp(
  localizationsDelegates: english ? const [interfaceStringsDelegate] : null,
  home: Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width,
        child: SingleChildScrollView(
          child: CoinCastRitual(
            tosses: tosses,
            onToss: toss,
            onSettled: settled,
            active: active,
            reducedMotion: reducedMotion,
            claimCoinGuide: claimCoinGuide,
            motionSamples: motionSamples,
            pending: pending,
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('verses descend behind the cast and end above the shell', (
    tester,
  ) async {
    final verses = find.byKey(const ValueKey('coin-ritual-verses'));
    List<Offset> positions() {
      final canvas = TestRecordingCanvas();
      tester
          .widget<CustomPaint>(verses)
          .painter!
          .paint(canvas, tester.getSize(verses));
      return [
        for (final call in canvas.invocations)
          if (call.invocation.memberName == #drawParagraph)
            call.invocation.positionalArguments[1] as Offset,
      ];
    }

    Widget scene({bool reduced = false}) => _rig(
      tosses: const [],
      toss: () {},
      settled: (_) {},
      reducedMotion: reduced,
    );
    await tester.pumpWidget(scene());
    final bounds = tester.getRect(verses);
    expect(bounds.contains(tester.getCenter(find.byKey(_lines))), isTrue);
    expect(
      bounds.bottom,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(_tossButton)).dy),
    );
    final before = positions();
    expect(before, isNotEmpty);
    await tester.pump(const Duration(milliseconds: 300));
    final after = positions();
    expect(after, hasLength(before.length));
    for (final (i, point) in after.indexed) {
      expect(point.dx, before[i].dx);
      expect(point.dy, greaterThan(before[i].dy));
    }
    await tester.pumpWidget(scene(reduced: true));
    final paused = positions();
    await tester.pump(const Duration(seconds: 2));
    expect(positions(), paused);
  });

  testWidgets('taiji keeps turning during a toss, at rest and across a loop', (
    tester,
  ) async {
    final floor = find.descendant(
      of: find.byType(CoinInkFloor),
      matching: find.byType(CustomPaint),
    );
    double taijiAngle() {
      final canvas = TestRecordingCanvas();
      tester
          .widget<CustomPaint>(floor)
          .painter!
          .paint(canvas, tester.getSize(floor));
      final rotations = canvas.invocations
          .where((call) => call.invocation.memberName == #rotate)
          .map((call) => call.invocation.positionalArguments.single as double);
      expect(rotations, hasLength(3));
      return rotations.last;
    }

    final tosses = <List<int>>[];
    Widget scene() => _rig(tosses: tosses, toss: () {}, settled: (_) {});
    await tester.pumpWidget(scene());
    await tester.pump(const Duration(milliseconds: 143750));
    final before = taijiAngle();
    tosses.add([2, 3, 2]);
    await tester.pumpWidget(scene());
    expect(taijiAngle(), closeTo(before, 1e-6));
    for (var step = 1; step <= 4; step++) {
      await tester.pump(const Duration(milliseconds: 500));
      final turn = (taijiAngle() - before) % (2 * math.pi);
      expect(turn, closeTo(step * math.pi / 18, 1e-6));
    }
  });

  testWidgets('six casts use distinct motion styles', (tester) async {
    final styles = <CoinTossStyle>{};
    final tosses = <List<int>>[];
    for (var step = 0; step <= 6; step++) {
      await tester.pumpWidget(
        _rig(tosses: tosses, toss: () {}, settled: (_) {}),
      );
      if (step > 0) {
        final scene = tester.widget<CoinCastScene>(find.byType(CoinCastScene));
        expect(scene.moving, isTrue);
        expect(styles.add(scene.style), isTrue);
        await tester.pump();
        await tester.pump(coinTossDuration + const Duration(milliseconds: 30));
      }
      tosses.add([2, 3, 2]);
    }
    expect(styles, CoinTossStyle.values.toSet());
  });

  void expectMatchingPerspective(WidgetTester tester) {
    final ground = tester
        .widget<CoinInkFloor>(find.byType(CoinInkFloor))
        .ground;
    final shell = find.descendant(
      of: find.byKey(_tossButton),
      matching: find.byType(Image),
    );
    final size = tester.getSize(shell);
    final discAspect = .77 * (size.height / 1041) / (size.width / 1510);
    expect(discAspect, closeTo(math.cos(ground.tilt), .01));
  }

  testWidgets('shell engraving follows the resting coin perspective', (
    tester,
  ) async {
    for (final width in [310.0, 620.0, 320.0]) {
      await tester.pumpWidget(
        _rig(tosses: [], toss: () {}, settled: (_) {}, width: width),
      );
      await tester.pump();
      expectMatchingPerspective(tester);
    }
  });

  testWidgets(
    'assistant targets the actual shell without moving or blocking it',
    (tester) async {
      var presses = 0;
      final rig = _rig(
        tosses: [],
        toss: () => presses++,
        settled: (_) {},
        claimCoinGuide: _firstVisit,
      );
      await tester.pumpWidget(rig);
      final button = find.byKey(_tossButton);
      final shell = find.descendant(of: button, matching: find.byType(Image));
      final rest = tester.getCenter(shell);
      final buttonBounds = tester.getRect(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 510));
      expect(find.byKey(_guide), findsOneWidget);
      expect(find.text('轻点下方的龟壳'), findsOneWidget);
      expect(find.text('也可以上下摇一摇手机'), findsOneWidget);
      expect(find.text('一掷一爻，六次成卦'), findsOneWidget);
      final finger = find.byKey(const ValueKey('coin-guide-fingertip'));
      expect(tester.getCenter(finger), tester.getCenter(shell));
      expect(tester.getCenter(shell), rest);
      expect(tester.getRect(button), buttonBounds);
      await tester.tapAt(tester.getCenter(finger));
      expect(presses, 1);
      await tester.pump();
      expect(find.byKey(_guide), findsNothing);
      await tester.pump(const Duration(milliseconds: 950));
      expect(find.byKey(_guide), findsNothing);
      expect(tester.getCenter(shell), rest);
    },
  );

  testWidgets(
    'the phone moves vertically, then the guide leaves without casting',
    (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _rig(
          tosses: [],
          toss: () => presses++,
          settled: (_) {},
          claimCoinGuide: _firstVisit,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2920));
      expect(find.byKey(_guide), findsOneWidget);
      final phone = find.byKey(const ValueKey('coin-guide-phone'));
      final top = tester.getCenter(phone);
      await tester.pump(const Duration(milliseconds: 319));
      final bottom = tester.getCenter(phone);
      expect(bottom.dx, closeTo(top.dx, .01));
      expect(bottom.dy - top.dy, greaterThan(16));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(presses, 0);
      expect(find.byKey(_guide), findsNothing);
      expect(find.text('投掷第 1 次'), findsOneWidget);
      expect(find.byKey(_tossButton).hitTestable(), findsOneWidget);
    },
  );

  testWidgets(
    'a late first-use response cannot cover a toss or a closed screen',
    (tester) async {
      for (final close in [false, true]) {
        final claim = Completer<bool>();
        var requests = 0;
        Future<bool> check() {
          requests++;
          return claim.future;
        }

        Widget page({bool active = true, bool pending = false}) => _rig(
          tosses: [],
          toss: () {},
          settled: (_) {},
          claimCoinGuide: check,
          active: active,
          pending: pending,
        );
        await tester.pumpWidget(page(active: false));
        await tester.pumpWidget(page(pending: true));
        expect(requests, 0);
        await tester.pumpWidget(page());
        await tester.pumpWidget(page());
        expect(requests, 1);
        if (close) {
          await tester.pumpWidget(const SizedBox());
        } else {
          await tester.tap(find.byKey(_tossButton));
        }
        claim.complete(true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 900));
        expect(find.byKey(_guide), findsNothing);
        await tester.pumpWidget(const SizedBox());
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('a shake dismisses the still guide and counts exactly once', (
    tester,
  ) async {
    final motion = StreamController<AccelerometerEvent>.broadcast(sync: true);
    addTearDown(motion.close);
    var presses = 0;
    await tester.pumpWidget(
      _rig(
        tosses: [],
        toss: () => presses++,
        settled: (_) {},
        motionSamples: motion.stream,
        reducedMotion: true,
        claimCoinGuide: _firstVisit,
      ),
    );
    await tester.pump();
    expect(find.byKey(_guide), findsOneWidget);
    final phone = find.byKey(const ValueKey('coin-guide-phone'));
    final before = tester.getCenter(phone);
    await tester.pump(const Duration(milliseconds: 320));
    expect(tester.getCenter(phone), before);
    _shake(motion, 0);
    _shake(motion, 600);
    await tester.pump();
    expect(presses, 1);
    expect(find.byKey(_guide), findsNothing);
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });

  testWidgets('only settled 9 and 6 carry aligned circle and cross marks', (
    tester,
  ) async {
    final tosses = <List<int>>[
      [3, 3, 3],
      [2, 3, 2],
      [2, 3, 3],
    ];
    Widget page() => _rig(tosses: tosses, toss: () {}, settled: (_) {});
    await tester.pumpWidget(page());
    tosses.add([2, 2, 2]);
    await tester.pumpWidget(page());
    await tester.pump();
    await tester.pump(coinTossDuration * .5);
    expect(_paintedLines(tester), hasLength(7));
    final original = _inkStrokes(tester).single;
    await tester.pump(coinTossDuration);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 210));
    expect(_inkStrokes(tester), hasLength(2)); // Circle and first diagonal.
    await tester.pump(const Duration(milliseconds: 350));
    final lines = _paintedLines(tester);
    final strokes = _inkStrokes(tester);
    expect(strokes, hasLength(3));
    final circle = strokes.last;
    expect(circle.anchor, original.anchor);
    expect(circle.path.getBounds(), original.path.getBounds());
    expect(circle.path.contains(Offset.zero), isFalse);
    expect(circle.anchor.dy, lines.last.start.dy);
    expect(circle.anchor.dx, greaterThan(lines.last.end.dx));
    for (final stroke in strokes) {
      expect(stroke.color, lines.last.color);
    }
    for (final diagonal in strokes.take(2)) {
      expect(diagonal.anchor, Offset(circle.anchor.dx, lines[2].start.dy));
      expect(diagonal.path.contains(Offset.zero), isTrue);
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel('六次投掷')).value,
      '初爻 9 老阳动爻；二爻 7；三爻 8；四爻 6 老阴动爻',
    );
  });

  testWidgets('the final circle is written before leaving the cast', (
    tester,
  ) async {
    final tosses = List.filled(5, [2, 3, 2], growable: true);
    final settled = <int>[];
    Widget page() => _rig(tosses: tosses, toss: () {}, settled: settled.add);
    await tester.pumpWidget(page());
    tosses.add([3, 3, 3]);
    await tester.pumpWidget(page());
    await tester.pump();
    await tester.pump(coinTossDuration + const Duration(milliseconds: 16));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    final partial = _inkStrokes(tester).single.path.getBounds();
    expect(settled, isEmpty);
    await tester.pump(const Duration(milliseconds: 450));
    final complete = _inkStrokes(tester).single.path.getBounds();
    expect(complete.height, greaterThan(partial.height));
    expect(settled, [6]);
    await tester.pumpWidget(page());
    expect(_inkStrokes(tester).single.path.getBounds(), complete);
    expect(settled, [6]);
  });

  testWidgets('reduced motion shows both ink strokes immediately', (
    tester,
  ) async {
    final tosses = List.filled(5, [2, 3, 2], growable: true);
    final settled = <int>[];
    Widget page() => _rig(
      tosses: tosses,
      toss: () {},
      settled: settled.add,
      reducedMotion: true,
    );
    await tester.pumpWidget(page());
    tosses.add([2, 2, 2]);
    await tester.pumpWidget(page());
    expect(_inkStrokes(tester), hasLength(2));
    expect(settled, [6]);
  });

  testWidgets('interrupting the final stroke completes it only once', (
    tester,
  ) async {
    final tosses = List.filled(5, [3, 3, 2], growable: true);
    final settled = <int>[];
    Widget page(bool active) =>
        _rig(tosses: tosses, toss: () {}, settled: settled.add, active: active);
    await tester.pumpWidget(page(true));
    tosses.add([2, 2, 2]);
    await tester.pumpWidget(page(true));
    await tester.pump();
    await tester.pump(coinTossDuration + const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 120));
    expect(settled, isEmpty);
    await tester.pumpWidget(page(false));
    await tester.pump();
    expect(_inkStrokes(tester), hasLength(2));
    expect(settled, [6]);
    await tester.pumpWidget(page(true));
    await tester.pump(const Duration(milliseconds: 600));
    expect(settled, [6]);
  });

  testWidgets(
    'shakes share the toss lock, stop in the background and finish at six',
    (tester) async {
      final samples = StreamController<AccelerometerEvent>.broadcast(
        sync: true,
      );
      addTearDown(samples.close);
      final tosses = <List<int>>[];
      final settled = <int>[];
      Widget page({bool active = true, bool pending = false}) => _rig(
        tosses: tosses,
        toss: () => tosses.add([2, 3, 3]),
        settled: settled.add,
        active: active,
        pending: pending,
        motionSamples: samples.stream,
      );
      await tester.pumpWidget(page(active: false));
      expect(samples.hasListener, isFalse);
      await tester.pumpWidget(page(pending: true));
      _shake(samples, 0);
      expect(tosses, isEmpty);
      await tester.pumpWidget(page());
      samples.add(_sample(600, 0));
      samples.add(_sample(700, -12));
      samples.add(_sample(800, 12));
      expect(tosses, isEmpty);
      samples.add(_sample(900, -12));
      expect(tosses, hasLength(1));
      await tester.pumpWidget(page());
      await tester.pump();
      await tester.tap(find.byKey(_tossButton));
      _shake(samples, 1100);
      expect(tosses, hasLength(1));
      await tester.pump(coinTossDuration + const Duration(milliseconds: 16));
      expect(settled, [1]);
      _shake(samples, 1800);
      expect(tosses, hasLength(1));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(samples.hasListener, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      for (var n = 2; n <= 6; n++) {
        await tester.pump(const Duration(milliseconds: 300));
        _shake(samples, 2000 * n);
        expect(tosses, hasLength(n));
        await tester.pumpWidget(page());
        await tester.pump();
        await tester.pump(coinTossDuration + const Duration(milliseconds: 16));
        expect(settled.last, n);
      }
      expect(settled, [1, 2, 3, 4, 5, 6]);
      expect(samples.hasListener, isFalse);
      _shake(samples, 14000);
      expect(tosses, hasLength(6));
    },
  );

  for (final size in [const Size(320, 568), const Size(360, 804)]) {
    testWidgets('casting fits and can toss without scrolling at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
      addTearDown(tester.view.reset);
      final changes = ValueNotifier(0);
      addTearDown(changes.dispose);
      final ritual = GuideRitual(
        question: '这件事进展如何？',
        focus: '现状',
        automatic: false,
      );
      var presses = 0;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: SafeArea(
              child: GuideRitualDialog(
                presentation: GuideRitualPresentation(),
                changes: changes,
                snapshot: () => ritual.snapshot,
                busy: () => false,
                error: () => null,
                retry: () => null,
                toss: () => presses++,
                choose: (_) {},
                pause: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final stage = find.byKey(const ValueKey('coin-ritual-stage'));
      final button = find.byKey(_tossButton);
      final stageRect = tester.getRect(stage);
      final buttonRect = tester.getRect(button);
      expectMatchingPerspective(tester);
      expect(stageRect.height, greaterThan(80));
      expect(buttonRect.top, greaterThanOrEqualTo(stageRect.bottom));
      expect(buttonRect.bottom, lessThan(size.height - 34));
      expect(button.hitTestable(), findsOneWidget);
      expect(find.byType(Scrollable), findsNothing);
      await tester.drag(stage, const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(tester.getRect(stage), stageRect);
      expect(tester.getRect(button), buttonRect);
      await tester.tap(button);
      await tester.pump();
      expect(presses, 1);
      expect(tester.takeException(), isNull);
    });
  }

  test(
    'coin layout keeps the ordered three real faces on the casting floor',
    () {
      for (final width in [248.0, 360.0, 560.0]) {
        final height = coinStageLayout(width).height;
        for (final (index, face) in [3, 2, 3].indexed) {
          final position = coinRestingPosition(width, index);
          final launch = coinTossPose(0, index, face, width, previous: 2);
          final flying = coinTossPose(0.42, index, face, width, previous: 2);
          final landed = coinTossPose(1, index, face, width, previous: 2);
          expect(visibleCoinFace(launch), 2);
          expect(visibleCoinFace(landed), face);
          expect(landed.x, closeTo(position.x, 0.001));
          expect(landed.y, closeTo(position.y, 0.001));
          expect(landed.y, lessThan(height));
          expect(flying.y, lessThan(landed.y - 100));
          expect(flying.shadowOpacity, lessThan(landed.shadowOpacity));
        }
      }
    },
  );

  test('headroom raises the flight without enlarging the floor or coins', () {
    const width = 280.0;
    const heightLimit = 240.0;
    const headroom = 64.0;
    final original = coinStageLayout(width, heightLimit: heightLimit);
    final taller = coinStageLayout(
      width,
      heightLimit: heightLimit,
      headroom: headroom,
    );
    expect(coinTossDuration, const Duration(milliseconds: 950));
    expect(taller.height, original.height + headroom);
    expect(taller.baseHeight, original.baseHeight);
    expect(taller.coinSize, original.coinSize);
    expect(taller.thickness, original.thickness);
    for (var index = 0; index < coinLandingTimes.length; index++) {
      CoinPose pose(double time, double extra) => coinTossPose(
        time,
        index,
        2,
        width,
        heightLimit: heightLimit,
        headroom: extra,
      );
      final floor = pose(1, 0);
      final lowerFloor = pose(1, headroom);
      expect(lowerFloor.x, floor.x);
      expect(lowerFloor.y - floor.y, closeTo(headroom, 0.001));
      final originalLift = floor.y - pose(0.42, 0).y;
      final tallerLift = lowerFloor.y - pose(0.42, headroom).y;
      expect(tallerLift, greaterThan(originalLift + 40));
    }
  });

  test(
    'settled coin faces use the same perspective as the ink arrangement',
    () {
      for (final width in [248.0, 360.0, 560.0]) {
        final layout = coinStageLayout(width, heightLimit: width * .78);
        final ground = layout.ground;
        final near = ground.project(Offset(0, ground.radius));
        final far = ground.project(Offset(0, -ground.radius));
        final center = ground.project(Offset.zero);
        expect(near.dy, lessThan(layout.height));
        expect(near.dy - center.dy, greaterThan(center.dy - far.dy));
        final cluster =
            [
              for (var i = 0; i < 3; i++) ground.project(ground.contact(i)),
            ].reduce((a, b) => a + b) /
            3;
        expect((cluster - center).distance, lessThan(width * .015));

        for (var index = 0; index < 3; index++) {
          final pose = coinTossPose(
            1,
            index,
            2,
            width,
            heightLimit: width * .78,
          );
          final matrix = ground.coinTransform(pose, 0);
          final worldCenter = ground.contact(index);
          final edge = Offset(layout.coinSize / 2, 0);
          final flatEdge =
              worldCenter +
              Offset(math.cos(pose.spin), math.sin(pose.spin)) *
                  edge.dx *
                  pose.scale;
          final actual =
              MatrixUtils.transformPoint(matrix, edge) + Offset(pose.x, pose.y);
          expect((actual - ground.project(flatEdge)).distance, lessThan(.001));
        }
      }
    },
  );

  test(
    'every toss uses a continuous flight and settles inside a compact stage',
    () {
      const width = 290.0;
      final layout = coinStageLayout(width, heightLimit: 150);
      const previousStyle = CoinTossStyle.gather;
      final previous = CoinTossPath(
        width: width,
        layout: layout,
        style: previousStyle,
      );
      for (final style in CoinTossStyle.values) {
        final path = CoinTossPath(
          width: width,
          layout: layout,
          style: style,
          previousStyle: previousStyle,
        );
        for (final (index, landing) in coinLandingTimes.indexed) {
          final release = style.release[index];
          final start = path.at(0, index, 3, previous: 2);
          final rest = path.at(1, index, 3, previous: 2);
          expect(start.contact, previous.at(1, index, 2).contact);
          expect(visibleCoinFace(rest), 3);
          final quarter = (landing - release) / 4;
          final early = path.at(release + quarter, index, 3);
          final middle = path.at(release + 2 * quarter, index, 3);
          final late = path.at(release + 3 * quarter, index, 3);
          expect(late.x - middle.x, closeTo(middle.x - early.x, .001));
          expect(
            late.flip - middle.flip,
            closeTo(middle.flip - early.flip, .001),
          );
          var last = start;
          for (var frame = 1; frame <= 100; frame++) {
            final current = path.at(frame / 100, index, 3);
            expect(current.y, greaterThan(layout.coinSize * .60));
            expect(
              (current.x - last.x) * (rest.x - start.x),
              greaterThanOrEqualTo(-.001),
            );
            last = current;
          }
        }
      }
    },
  );

  test(
    'coins slow on ascent and speed up on descent under the same gravity',
    () {
      const width = 360.0;
      final accelerations = <double>[];
      final layout = coinStageLayout(width);
      for (final style in CoinTossStyle.values) {
        final path = CoinTossPath(width: width, layout: layout, style: style);
        double y(double time) => path.at(time, 0, 2).y;
        accelerations.add(y(.46) - 2 * y(.36) + y(.26));
      }
      for (final (index, landing) in coinLandingTimes.indexed) {
        double y(double time) => coinTossPose(time, index, 2, width).y;
        final positions = [
          for (var step = 0; step < 6; step++) y(0.16 + step * 0.1),
        ];
        final distances = [
          for (var step = 1; step < positions.length; step++)
            positions[step] - positions[step - 1],
        ];
        expect(distances.first, lessThan(-40));
        expect(distances[1], lessThan(0));
        expect(distances[3], greaterThan(0));
        expect(distances.last, greaterThan(40));
        accelerations.addAll([
          for (var step = 1; step < distances.length; step++)
            distances[step] - distances[step - 1],
        ]);
        final rest = coinRestingPosition(width, index).y;
        expect(y(landing), closeTo(rest, 0.001));
        expect(y(landing + 0.06), lessThan(rest));
        expect(y(1), closeTo(rest, 0.001));
      }
      expect(accelerations.first, greaterThan(0));
      expect(accelerations, everyElement(closeTo(accelerations.first, 0.001)));
    },
  );

  testWidgets(
    'animates the sixth recorded toss once before showing its actual result',
    (tester) async {
      final tosses = <List<int>>[
        [2, 2, 2],
        [2, 2, 3],
        [2, 3, 2],
        [3, 2, 3],
        [3, 3, 3],
      ];
      final settled = <int>[];
      var attempts = 0;
      late StateSetter update;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return _rig(
              tosses: tosses,
              settled: settled.add,
              toss: () {
                attempts++;
                update(() {
                  tosses.add([3, 2, 3]);
                });
              },
            );
          },
        ),
      );
      await tester.pump(coinTossDuration);
      expect(settled, isEmpty);
      expect(find.text('静心凝神，每次投掷时想着问题。'), findsOneWidget);
      expect(
        tester.widget<CoinInkFloor>(find.byType(CoinInkFloor)).flowing,
        isTrue,
      );
      final firstCoin = find.byKey(const ValueKey('coin-ritual-coin-0'));
      final restingY = tester.getCenter(firstCoin).dy;
      expect(find.text('投掷第 6 次'), findsOneWidget);
      await tester.tap(find.byKey(_tossButton));
      await tester.pump();
      expect(find.text('正在投掷…'), findsOneWidget);
      expect(
        tester.widget<CoinCastScene>(find.byType(CoinCastScene)).values,
        hasLength(5),
      );
      expect(find.text('已完成 6 / 6 次'), findsNothing);
      expect(tester.widget<InkWell>(find.byKey(_tossButton)).onTap, isNull);
      await tester.pump(coinTossDuration * 0.42);
      expect(tester.getCenter(firstCoin).dy, lessThan(restingY - 90));
      await tester.pump(coinTossDuration * 0.55);
      expect(settled, isEmpty);
      await tester.pump(const Duration(milliseconds: 60));
      expect(attempts, 1);
      expect(settled, [6]);
      expect(find.text('六爻已成'), findsOneWidget);
      expect(tester.getCenter(firstCoin).dy, closeTo(restingY, 1));
      expect(find.text('上爻 · 背 / 字 / 背 · 8'), findsNothing);
      expect(find.textContaining('已完成'), findsNothing);
      expect(tester.widget<CoinCastScene>(find.byType(CoinCastScene)).values, [
        6,
        7,
        7,
        8,
        9,
        8,
      ]);
      expect(
        find.bySemanticsLabel('第 1 枚铜钱，背面；第 2 枚铜钱，字面；第 3 枚铜钱，背面'),
        findsOneWidget,
      );
      expect(tester.widget<InkWell>(find.byKey(_tossButton)).onTap, isNull);
      final completedLines = _paintedLines(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(_paintedLines(tester), completedLines);
    },
  );

  testWidgets(
    'only uncast lines pulse and the regular caption advances after the toss',
    (tester) async {
      final tosses = <List<int>>[];
      var presses = 0;
      Widget page() =>
          _rig(tosses: tosses, toss: () => presses++, settled: (_) {});
      await tester.pumpWidget(page());
      final prompt = find.text('投掷第 1 次');
      expect(find.byKey(_guide), findsNothing);
      expect(prompt, findsOneWidget);
      final visible = _paintedLines(tester);
      expect(visible, hasLength(6));
      for (final line in visible) {
        expect(line.color.toARGB32(), 0xFFBDBBB2);
        expect(line.end.dx - line.start.dx, greaterThan(72));
      }
      await tester.pump(const Duration(milliseconds: 400));
      for (final line in _paintedLines(tester)) {
        expect(line.color.a, closeTo(.5, .005));
        expect(line.color.toARGB32() & 0xFFFFFF, 0xBDBBB2);
      }
      await tester.pump(const Duration(milliseconds: 400));
      for (final line in _paintedLines(tester)) {
        expect(line.color.a, 0);
      }
      await tester.pump(const Duration(milliseconds: 800));
      expect(_paintedLines(tester), visible);
      expect(prompt, findsOneWidget);
      expect(find.text('初爻'), findsNothing);

      await tester.tap(find.byKey(_tossButton));
      await tester.pump();
      expect(presses, 1);

      tosses.add([3, 2, 3]);
      await tester.pumpWidget(page());
      expect(prompt, findsNothing);
      await tester.pump();
      await tester.pump(coinTossDuration + const Duration(milliseconds: 50));
      expect(find.text('投掷第 2 次'), findsOneWidget);
      final first = _paintedLines(tester);
      expect(first, hasLength(7));
      expect(first[5].start.dy, first[6].start.dy);
      expect(first[5].end.dx, lessThan(first[6].start.dx));
      expect(first[5].start.dy, greaterThan(first[4].start.dy));
      final yin = first.skip(5).toList();
      await tester.pump(const Duration(milliseconds: 800));
      final later = _paintedLines(tester);
      for (var index = 0; index < 5; index++) {
        expect(later[index].color, isNot(first[index].color));
      }
      expect(later.skip(5), yin);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 2);
      tosses.add([2, 2, 3]);
      await tester.pumpWidget(page());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(_paintedLines(tester).skip(5), yin);
      await tester.pump(coinTossDuration);
      final second = _paintedLines(tester);
      expect(second.skip(5), yin);
      expect(second[4].color, yin.first.color);
      expect(second[4].start.dx, yin.first.start.dx);
      expect(second[4].end.dx, yin.last.end.dx);
    },
  );

  testWidgets(
    'reduced motion and pending state keep authoritative results without replay',
    (tester) async {
      final settled = <int>[];
      final tosses = <List<int>>[];
      var pressed = 0;
      Widget page({bool pending = false}) => _rig(
        tosses: tosses,
        toss: () => pressed++,
        settled: settled.add,
        pending: pending,
        reducedMotion: true,
        width: 250,
      );
      await tester.pumpWidget(page(pending: true));
      for (final line in _paintedLines(tester)) {
        expect(line.color.toARGB32(), 0xFFBDBBB2);
      }
      expect(
        tester.widget<CoinInkFloor>(find.byType(CoinInkFloor)).flowing,
        isFalse,
      );
      expect(find.text('正在投掷…'), findsOneWidget);
      expect(tester.widget<InkWell>(find.byKey(_tossButton)).onTap, isNull);
      await tester.pumpWidget(page());
      await tester.tap(find.byKey(_tossButton));
      tosses.add([3, 2, 2]);
      await tester.pumpWidget(page());
      await tester.pump();
      expect(pressed, 1);
      expect(settled, [1]);
      expect(tester.getSemantics(find.bySemanticsLabel('六次投掷')).value, '初爻 7');
      expect(find.byKey(_guide), findsNothing);
      expect(find.text('正在投掷…'), findsNothing);
      await tester.pumpWidget(page());
      await tester.pump(coinTossDuration);
      expect(settled, [1]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('localizes coin controls and ordered face semantics in English', (
    tester,
  ) async {
    Widget page(List<List<int>> tosses, {bool pending = false}) => _rig(
      tosses: tosses,
      toss: () {},
      settled: (_) {},
      pending: pending,
      english: true,
      claimCoinGuide: _firstVisit,
      width: 286,
    );

    await tester.pumpWidget(page([]));
    await tester.pump();
    expect(find.text('Or shake your phone up and down'), findsOneWidget);
    expect(
      find.text(
        'Clear your mind and hold your question in mind with each toss.',
      ),
      findsOneWidget,
    );
    expect(find.text('Line 1'), findsNothing);
    expect(find.bySemanticsLabel('Six tosses'), findsOneWidget);
    expect(find.bySemanticsLabel('Three coins ready to toss'), findsOneWidget);

    await tester.pumpWidget(page([], pending: true));
    expect(find.bySemanticsLabel('Tossing…'), findsOneWidget);

    const first = [
      [3, 2, 3],
    ];
    await tester.pumpWidget(page(first));
    expect(find.text('Tossing…'), findsOneWidget);
    expect(find.text('Waiting for the coins to land…'), findsNothing);
    expect(find.bySemanticsLabel('Tossing three coins'), findsOneWidget);
    await tester.pump();
    await tester.pump(coinTossDuration + const Duration(milliseconds: 50));

    await tester.ensureVisible(find.byKey(_tossButton));
    await tester.pump();
    expect(find.bySemanticsLabel('Toss 2'), findsOneWidget);
    expect(find.text('Completed 1 / 6'), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Six tosses')).value,
      'Line 1 8',
    );
    expect(find.text('Line 1 · Reverse / Marked / Reverse · 8'), findsNothing);
    expect(
      find.bySemanticsLabel(
        'Coin 1: reverse side; Coin 2: marked side; Coin 3: reverse side',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(page(List.filled(6, first.single)));
    await tester.pump(coinTossDuration);
    expect(find.text('Six lines complete'), findsOneWidget);
    expect(find.text('Completed 6 / 6'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settles and stops an in-flight toss when hidden', (
    tester,
  ) async {
    final settled = <int>[];
    Widget page(List<List<int>> tosses, {bool active = true}) =>
        _rig(tosses: tosses, toss: () {}, settled: settled.add, active: active);
    await tester.pumpWidget(page([]));
    final result = [
      [2, 3, 2],
    ];
    await tester.pumpWidget(page(result));
    expect(find.text('正在投掷…'), findsOneWidget);
    await tester.pumpWidget(page(result, active: false));
    await tester.pump();
    expect(settled, [1]);
    expect(tester.getSemantics(find.bySemanticsLabel('六次投掷')).value, '初爻 7');
    expect(tester.widget<InkWell>(find.byKey(_tossButton)).onTap, isNull);
    await tester.pumpWidget(page(result));
    await tester.pump(coinTossDuration);
    expect(settled, [1]);
    expect(find.text('正在投掷…'), findsNothing);
  });

  testWidgets('native sound follows the toss and stops when the view leaves', (
    tester,
  ) async {
    final audio = _recordAudio(tester);
    final haptics = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    // A device without native vibration control uses Flutter impacts.
    const motor = MethodChannel('jovian/ritual_haptics');
    messenger.setMockMethodCallHandler(motor, (call) async => false);
    addTearDown(() => messenger.setMockMethodCallHandler(motor, null));
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final result = [
      [2, 3, 2],
    ];
    Widget page(List<List<int>> tosses, {bool active = true}) =>
        _rig(tosses: tosses, toss: () {}, settled: (_) {}, active: active);
    await tester.pumpWidget(page([]));
    expect(audio.single.method, 'prepare');
    expect(audio.single.arguments, hasLength(3));
    await tester.tap(find.byKey(_tossButton));
    await tester.pump();
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
    await tester.pumpWidget(page(result));
    expect(_variants(audio), [0]);
    const afterShakeCues = Duration(milliseconds: 400);
    await tester.pump(afterShakeCues);
    expect(_variants(audio), [0, 1, 0]);
    final firstLanding = coinTossDuration * coinLandingTimes.first;
    await tester.pump(
      firstLanding - afterShakeCues + const Duration(milliseconds: 10),
    );
    expect(_variants(audio), [0, 1, 0, 2]);
    await tester.pump(coinTossDuration * coinLandingTimes[1] - firstLanding);
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
    await tester.pumpWidget(page(result, active: false));
    expect(audio.last.method, 'stop');
    await tester.pump(coinTossDuration);
    await tester.pump(coinTossDuration);
    expect(_variants(audio), [0, 1, 0, 2]);
  });

  testWidgets('reduced motion plays one sound and never replays saved tosses', (
    tester,
  ) async {
    final audio = _recordAudio(tester);
    final first = [
      [2, 3, 2],
    ];
    final second = [
      ...first,
      [2, 2, 3],
    ];
    Widget page(List<List<int>> tosses) =>
        _rig(tosses: tosses, toss: () {}, settled: (_) {}, reducedMotion: true);
    await tester.pumpWidget(page(first));
    expect(_variants(audio), isEmpty);
    await tester.pumpWidget(page(second));
    await tester.pump(coinTossDuration);
    expect(_variants(audio), [0]);
    await tester.pumpWidget(const SizedBox());
    expect(audio.last.method, 'stop');
  });
}

List<MethodCall> _recordAudio(WidgetTester tester) {
  final audio = <MethodCall>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_audioChannel, (call) async {
    audio.add(call);
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(_audioChannel, null));
  return audio;
}

List<int> _variants(List<MethodCall> calls) => [
  for (final call in calls)
    if (call.method == 'strike') call.arguments['variant'] as int,
];

TestRecordingCanvas _lineCanvas(WidgetTester tester) {
  final lines = find.byKey(_lines);
  final canvas = TestRecordingCanvas();
  tester
      .widget<CustomPaint>(lines)
      .painter!
      .paint(canvas, tester.getSize(lines));
  return canvas;
}

List<({Offset anchor, Path path, Color color})> _inkStrokes(
  WidgetTester tester,
) {
  final strokes = <({Offset anchor, Path path, Color color})>[];
  var anchor = Offset.zero;
  for (final call in _lineCanvas(tester).invocations) {
    final args = call.invocation.positionalArguments;
    if (call.invocation.memberName == #translate) {
      anchor = Offset(args[0] as double, args[1] as double);
    } else if (call.invocation.memberName == #drawPath) {
      strokes.add((
        anchor: anchor,
        path: args[0] as Path,
        color: (args[1] as Paint).color,
      ));
    }
  }
  return strokes;
}

List<({Offset start, Offset end, Color color})> _paintedLines(
  WidgetTester tester,
) {
  final canvas = _lineCanvas(tester);
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawLine)
        (
          start: call.invocation.positionalArguments[0] as Offset,
          end: call.invocation.positionalArguments[1] as Offset,
          color: (call.invocation.positionalArguments[2] as Paint).color,
        ),
  ];
}
