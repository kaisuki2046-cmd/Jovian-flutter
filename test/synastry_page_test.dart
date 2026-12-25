import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart'
    show DeviceGestureSettings, PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey, MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jovian_destiny/jovian_destiny.dart';
import 'package:material_ui/material_ui.dart';

import '../src/bootstrap/destiny.dart' show loadBirthPlaces;
import '../src/bootstrap/synastry.dart';
import '../src/ui/glass_popup.dart';
import '../src/ui/tab_glyph.dart';
import '../src/ui/tab_lens_glass.dart';
import '../src/features/synastry/view/synastry_relationship_rim.dart';
import '../src/features/account/account.dart';
import '../src/features/account/settings/model/agreements.dart';
import '../src/features/synastry/control/synastry_page_controller.dart';
import '../src/features/synastry/model/synastry_birth_time.dart';
import '../src/features/synastry/model/synastry_relationship.dart';
import '../src/features/synastry/synastry.dart';
import '../src/features/synastry/view/synastry_action_panel.dart';
import '../src/features/synastry/view/synastry_connection_paint.dart';
import '../src/features/synastry/view/synastry_dial_shape.dart';
import '../src/features/synastry/view/synastry_ornament_frame.dart';
import '../src/features/synastry/view/synastry_orb_field.dart';
import '../src/features/synastry/view/synastry_pair_header.dart';
import '../src/features/synastry/view/synastry_relationship_picker.dart';
import '../src/features/synastry/view/synastry_circuit.dart';
import '../src/features/synastry/view/synastry_report_page.dart'
    show SynastryCurrentReading, SynastryReadingPaper;
import '../src/features/synastry/view/synastry_report_transition.dart';
import '../src/shared/http/json_client.dart';
import '../src/ui/reading_glass.dart';
import '../src/ui/interface_language.dart';
import '../src/ui/tab_dock.dart' show tabDockHeightWithSafeArea;
import '../src/ui/theme.dart'
    show jovianTabToolbarHeight, jovianTabToolbarActionMetrics;
import '../src/ui/reading_theme.dart';
import 'support/birth_picker_fixture.dart';

const _place = BirthPlace(
  id: 'sample',
  name: '杭州市',
  countryCode: 'CN',
  country: '中国',
  region: '浙江省',
  city: '杭州市',
  latitude: 30.27,
  longitude: 120.15,
  timeZone: 'Asia/Shanghai',
);

final _compassStart = find.byKey(const ValueKey('synastry-compass-start'));
final _startLabel = find.text('开始\n合盘');
final _thumb = find.byKey(const ValueKey('synastry-relationship-thumb'));
final _thumbClip = find.byKey(
  const ValueKey('synastry-relationship-thumb-clip'),
);
final _thumbFace = find.byKey(
  const ValueKey('synastry-relationship-thumb-face'),
);

void main() {
  final dispatcher =
      TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
  setUp(() {
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  });
  tearDown(dispatcher.clearAccessibilityFeaturesTestValue);

  testWidgets(
    'avatar effects play one pass for each selected relationship in order',
    (tester) async {
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      Widget scene(Set<SynastryRelationship> relationships) => MaterialApp(
        home: Center(
          child: SynastryPairHeader(
            owner: 'A',
            partner: 'B',
            onOwnerPressed: null,
            onPartnerPressed: null,
            diameter: 84,
            gap: 14,
            relationships: relationships,
          ),
        ),
      );

      void expectMark(SynastryRelationship current) {
        for (final relationship in SynastryRelationship.values) {
          expect(
            find.byKey(ValueKey(('synastry-relationship-mark', relationship))),
            relationship == current ? findsOneWidget : findsNothing,
          );
        }
      }

      const pass = synastryRelationshipPassDuration;
      const lastFrame = Duration(milliseconds: 1);
      await tester.pumpWidget(
        scene(SynastryRelationship.values.reversed.toSet()),
      );
      await tester.pump();
      for (final relationship in SynastryRelationship.values) {
        expectMark(relationship);
        await tester.pump(pass - lastFrame);
        expectMark(relationship);
        await tester.pump(lastFrame * 2);
        await tester.pump();
      }
      expectMark(SynastryRelationship.family);

      await tester.pumpWidget(
        scene({
          SynastryRelationship.collaboration,
          SynastryRelationship.friendship,
        }),
      );
      expectMark(SynastryRelationship.friendship);
      await tester.pump(pass + lastFrame);
      await tester.pump();
      expectMark(SynastryRelationship.collaboration);

      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pump();
      await tester.pump(pass);
      expectMark(SynastryRelationship.collaboration);
    },
  );

  testWidgets('large text and two long names stay clear of the dial', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 620);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.dark),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(
                  width: 204,
                  child: SynastryPairHeader(
                    owner: '一位名字很长的合盘参与者',
                    partner: 'A partner with a long name',
                    onOwnerPressed: null,
                    onPartnerPressed: null,
                    diameter: 72,
                    gap: 60,
                    relationships: {SynastryRelationship.romance},
                  ),
                ),
                const SynastryRelationshipLabel(),
                SizedBox.square(
                  dimension: 200,
                  child: SynastryRelationshipPicker(
                    selected: SynastryRelationship.friendship,
                    onSelected: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final heart = tester.getRect(
      find.byKey(
        const ValueKey((
          'synastry-relationship-mark',
          SynastryRelationship.romance,
        )),
      ),
    );
    final header = tester.getRect(find.byType(SynastryPairHeader));
    expect(heart.center.dx, closeTo(header.center.dx, .01));
    expect(heart.center.dy, closeTo(header.top + 9 + 72 / 2, .01));
    expect(heart.width, 32.0);
    for (final name in ['一位名字很长的合盘参与者', 'A partner with a long name']) {
      expect(heart.bottom, lessThan(tester.getTopLeft(find.text(name)).dy));
    }
    expect(
      tester.getBottomLeft(find.byType(SynastryPairHeader)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.text('选择你想测试的关系')).dy),
    );
    for (final option in SynastryRelationship.values) {
      expect(find.text(option.label).hitTestable(), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the dial retargets a moving rim without moving the controls', (
    tester,
  ) async {
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    SynastryRelationship? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 240,
              child: StatefulBuilder(
                builder: (context, setState) => SynastryRelationshipPicker(
                  selected: selected,
                  onSelected: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final art = find.byKey(const ValueKey('synastry-circuit-artwork'));
    SynastryDialShape shape() =>
        (tester.widget<CustomPaint>(art).painter! as SynastryCircuit).shape;
    final center = tester.getCenter(_compassStart);
    final start = shape().radiusAt(15);
    await tester.tap(find.text('友情'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    final middle = shape().radiusAt(15);
    final flower = SynastryDialShape.forRelationship(
      SynastryRelationship.friendship,
    );
    expect(middle, inExclusiveRange(flower.radiusAt(15), start));
    await tester.tap(find.text('爱情'));
    await tester.pump();
    expect(shape().radiusAt(15), closeTo(middle, .001));
    await tester.pump(const Duration(milliseconds: 400));
    final heart = shape();
    expect(heart.radiusAt(0), lessThan(heart.radiusAt(60)));
    expect(tester.getCenter(_compassStart), center);
    expect(_compassStart.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compass turns its solid tip toward each relationship', (
    tester,
  ) async {
    SynastryRelationship? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 152,
              child: StatefulBuilder(
                builder: (context, setState) => SynastryRelationshipPicker(
                  selected: selected,
                  onSelected: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final needle = find.byKey(const ValueKey('synastry-relationship-needle'));
    final glass = find.byKey(const ValueKey('synastry-relationship-glass'));
    final center = tester.getCenter(glass);
    final face = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is SynastryCompass,
    );
    void expectTip(Offset direction) {
      final rotation = tester.widget<Transform>(needle).transform;
      // The solid point is at (0, -62) before rotation.
      final tip = Offset(-rotation.entry(0, 1), -rotation.entry(1, 1));
      expect((tip - direction).distance, lessThan(.001));
      expect(
        tester.getCenter(_compassStart),
        within(distance: .01, from: center),
      );
      expect(tester.getCenter(face), within(distance: .01, from: center));
      expect(tester.getCenter(needle), within(distance: .01, from: center));
      if (selected == null) {
        expect(_startLabel, findsNothing);
        expect(find.byTooltip('开始合盘'), findsNothing);
        return;
      }
      final text = tester.widget<Text>(_startLabel);
      expect(text.textAlign, TextAlign.center);
      expect(text.semanticsLabel, '开始合盘');
      final title = tester.getRect(_startLabel);
      expect(title.center, within(distance: .01, from: center));
      expect(tester.getRect(face).contains(title.topLeft), isTrue);
      expect(tester.getRect(face).contains(title.bottomRight), isTrue);
    }

    expectTip(Offset.fromDirection(-math.pi / 4));
    final preview = await tester.startGesture(center);
    await preview.moveBy(const Offset(0, 52));
    await tester.pump();
    expect(selected, isNull);
    expectTip(const Offset(0, 1));
    await preview.cancel();
    await tester.pumpAndSettle();
    expectTip(Offset.fromDirection(-math.pi / 4));

    for (final (choice, direction) in const [
      (SynastryRelationship.family, Offset(0, -1)),
      (SynastryRelationship.friendship, Offset(1, 0)),
      (SynastryRelationship.romance, Offset(0, 1)),
      (SynastryRelationship.collaboration, Offset(-1, 0)),
    ]) {
      await tester.tap(find.text(choice.label));
      await tester.pumpAndSettle();
      expect(selected, choice);
      expectTip(direction);
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.byKey(const ValueKey('synastry-circuit-artwork')),
                  )
                  .painter!
              as SynastryCircuit;
      expect(painter.shape, same(SynastryDialShape.forRelationship(choice)));
      final label = tester.getRect(find.text(choice.label));
      expect(tester.getRect(face).overlaps(label), isFalse);
    }
  });

  testWidgets(
    'the fixed compass matches the selected disc and its title pulses with the star',
    (tester) async {
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      final light = AnimationController(vsync: tester);
      addTearDown(light.dispose);
      SynastryRelationship? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (context, setState) => SynastryRelationshipPicker(
                  light: light,
                  selected: selected,
                  onSelected: (value) => setState(() => selected = value),
                  onStart: () => fail('Changing selection cannot submit'),
                ),
              ),
            ),
          ),
        ),
      );
      final ring = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.foregroundPainter is SynastryCompassBorder,
      );
      SynastryCompassBorder border() =>
          tester.widget<CustomPaint>(ring).foregroundPainter!
              as SynastryCompassBorder;
      final star = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is SynastryCompassNeedle,
      );
      SynastryCompassNeedle needle() =>
          tester.widget<CustomPaint>(star).painter! as SynastryCompassNeedle;
      final wave = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.foregroundPainter is SynastryRimWave,
      );
      SynastryRimWave rim() =>
          tester.widget<CustomPaint>(wave).foregroundPainter!
              as SynastryRimWave;
      expect(wave, findsNothing);
      final target = tester.getRect(_compassStart);
      final face = find.byKey(const ValueKey('synastry-compass-frost'));
      final resting = tester.getRect(face);
      expect(_startLabel, findsNothing);
      final restingGlass = tester.widget<FrostedGlass>(face);
      expect(restingGlass.control, isFalse);
      expect(restingGlass.blur, isNotNull);
      expect(
        find.descendant(of: _compassStart, matching: face),
        findsOneWidget,
      );
      final filter = find.descendant(
        of: face,
        matching: find.byType(BackdropFilter),
      );
      expect(tester.widget<BackdropFilter>(filter).filter, restingGlass.blur);
      expect(restingGlass.blur, isNot(frostedGlassBlur));
      expect(border().selected, isFalse);
      await tester.tap(find.text('友情'));
      await tester.pumpAndSettle();
      expect(border().glow, synastryFriendshipGlow);
      expect(tester.getRect(face), resting);
      await tester.tap(find.text('爱情'));
      await tester.pumpAndSettle();
      expect(border().selected, isTrue);
      expect(border().glow, synastryRomanceGlow);
      expect(needle().light, same(light));
      expect(rim().light, same(light));
      final selection = tester
          .widget<ClipPath>(_thumbClip)
          .clipper!
          .getClip(tester.getSize(_thumbClip))
          .getBounds();
      expect(resting.width, closeTo(selection.width, .01));
      expect(resting.height, closeTo(selection.height, .01));
      final title = _startLabel;
      final fade = find.descendant(
        of: _compassStart,
        matching: find.byType(FadeTransition),
      );
      double opacity() => tester.widget<FadeTransition>(fade).opacity.value;
      final restingRim = rim().outerScale;
      final option = tester.getRect(find.text('爱情'));
      final selectedGlass = tester.widget<FrostedGlass>(face);
      expect(restingGlass.tintOpacity, greaterThanOrEqualTo(.7));
      expect(selectedGlass.tintOpacity, restingGlass.tintOpacity);
      expect(selectedGlass.blur, same(restingGlass.blur));
      expect(
        tester.widget<BackdropFilter>(filter).filter,
        isNot(frostedGlassBlur),
      );
      light.value = .12 / 18;
      await tester.pump();
      final strong = opacity();
      expect(strong, greaterThan(.90));
      final titleAtPeak = tester.getRect(title);
      final peak = tester.getRect(face);
      expect(peak.center, within(distance: .01, from: target.center));
      expect(peak, resting);
      light.value = .405 / 18;
      await tester.pump();
      expect(opacity(), lessThan(strong));
      expect(rim().outerScale, greaterThan(restingRim + .05));
      light.value = 1.50 / 18;
      await tester.pump();
      final dim = opacity();
      expect(dim, inExclusiveRange(.55, strong - .2));
      light.value = 1.62 / 18;
      await tester.pump();
      expect(opacity(), inExclusiveRange(dim, strong));
      expect(tester.getRect(title), titleAtPeak);
      expect(tester.getRect(face), resting);
      expect(tester.getRect(find.text('爱情')), option);
      expect(tester.getRect(_compassStart), target);
      expect(_compassStart.hitTestable(), findsOneWidget);

      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pump();
      final frozen = needle().light.value;
      light.value = .54;
      await tester.pump();
      expect(needle().light.value, frozen);
      expect(opacity(), 1);
      expect(tester.getRect(face), resting);
      expect(rim().light, isNull);
      expect(rim().outerScale, 1);
      expect(rim().innerScale, .965);
      expect(tester.getRect(_compassStart), target);
      expect(selected, SynastryRelationship.romance);
    },
  );

  testWidgets(
    'tap cue waits for a ready pair and its palm starts the reading',
    (tester) async {
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      final light = AnimationController(vsync: tester, value: .96);
      addTearDown(light.dispose);
      final cue = find.byKey(const ValueKey('synastry-compass-tap-cue'));
      var starts = 0;
      Widget scene(double width, {bool ready = true, bool active = true}) =>
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox.square(
                  dimension: width,
                  child: SynastryRelationshipPicker(
                    light: light,
                    active: active,
                    selected: SynastryRelationship.family,
                    onSelected: (_) =>
                        fail('Tapping the cue must not select a neighbour'),
                    onStart: ready ? () => starts++ : null,
                  ),
                ),
              ),
            ),
          );
      await tester.pumpWidget(scene(152, ready: false));
      expect(cue, findsNothing);
      await tester.pumpWidget(scene(152, active: false));
      expect(cue, findsNothing);
      for (final width in [152.0, 276.0]) {
        await tester.pumpWidget(scene(width));
        expect(cue, findsOneWidget);
        // The centered title paints above the moving star, below the tap cue.
        final layers = find.descendant(
          of: find.byKey(const ValueKey('synastry-compass-layer')),
          matching: find.byWidgetPredicate(
            (w) =>
                w is TextButton ||
                w is Text && w.data == '开始\n合盘' ||
                w is CustomPaint &&
                    (w.painter is SynastryCompassNeedle ||
                        w.painter is SynastryTapCue ||
                        w.foregroundPainter is SynastryCompassBorder),
          ),
        );
        expect(tester.widgetList<Widget>(layers), [
          isA<TextButton>(),
          isA<CustomPaint>().having(
            (w) => w.painter,
            'needle',
            isA<SynastryCompassNeedle>(),
          ),
          isA<Text>().having((w) => w.data, 'title', '开始\n合盘'),
          isA<CustomPaint>().having(
            (w) => w.foregroundPainter,
            'bezel',
            isA<SynastryCompassBorder>(),
          ),
          isA<CustomPaint>().having(
            (w) => w.painter,
            'cue',
            isA<SynastryTapCue>(),
          ),
        ]);
        final painter =
            tester.widget<CustomPaint>(cue).painter! as SynastryTapCue;
        final title = tester.getRect(_startLabel);
        expect(
          title.center,
          within(distance: .01, from: tester.getCenter(cue)),
        );
        int traces(double seconds) {
          light.value = (painter.origin + seconds / 18) % 1;
          final canvas = TestRecordingCanvas();
          painter.paint(canvas, tester.getSize(cue));
          if (seconds == 1.5) {
            final tip = canvas.invocations
                .firstWhere((call) => call.invocation.memberName == #translate)
                .invocation
                .positionalArguments;
            final tipY = tester.getTopLeft(cue).dy + (tip[1] as double);
            expect(tipY - title.bottom, greaterThan(6));
          }
          return canvas.invocations
              .where((c) => c.invocation.memberName == #drawLine)
              .length;
        }

        expect(traces(.15), 0);
        expect(traces(1.5), 3);
        expect(traces(2.95), 0);
        expect(traces(4.5), 3);
        expect(traces(7.5), 3);
        light.value = (painter.origin + .9 / 18) % 1;
        await tester.pump();
        final center = tester.getCenter(_compassStart);
        final d = width / 2 * SynastryCompass.diameterRatio;
        final tip = center + Offset(d * .28, d * .28);
        final palm = tip + const Offset(10, 8) * (d / 60).clamp(.86, 1.22);
        final previous = starts;
        await tester.tapAt(palm);
        await tester.pumpAndSettle();
        expect(starts, previous + 1);
      }
    },
  );

  testWidgets('ring choices keep one keyboard selection at a time', (
    tester,
  ) async {
    SynastryRelationship? selected;
    var comparisons = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SynastryRelationshipPicker(
              selected: selected,
              onStart: selected == null ? null : () => comparisons++,
              onSelected: (relationship) =>
                  setState(() => selected = relationship),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, SynastryRelationship.family);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(selected, SynastryRelationship.friendship);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(selected, SynastryRelationship.friendship);
    expect(comparisons, 0);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(comparisons, 1);
  });

  for (final (choice, direction) in const [
    (SynastryRelationship.romance, Offset(0, -1)),
    (SynastryRelationship.friendship, Offset(-1, 0)),
    (SynastryRelationship.collaboration, Offset(1, 0)),
    (SynastryRelationship.family, Offset(0, 1)),
  ]) {
    testWidgets('${choice.name} stays still until the user drags it inward', (
      tester,
    ) async {
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      var starts = 0;
      Widget scene({bool active = true}) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 220,
              child: SynastryRelationshipPicker(
                active: active,
                selected: choice,
                onSelected: (_) {},
                onStart: () => starts++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(scene());
      final label = find.text(choice.label);
      final resting = tester.getCenter(label);
      Offset disc() =>
          tester.getTopLeft(_thumbClip) +
          tester
              .widget<ClipPath>(_thumbClip)
              .clipper!
              .getClip(tester.getSize(_thumbClip))
              .getBounds()
              .center;
      final origin = disc();
      final button = tester.getRect(_compassStart);
      for (final ms in [120, 690, 990, 3010, 15800]) {
        await tester.pump(Duration(milliseconds: ms));
        expect(disc(), origin);
        expect(tester.getCenter(label), resting);
        expect(tester.getRect(_compassStart), button);
        expect(starts, 0);
      }
      await tester.tapAt(origin);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 810));
      expect(disc(), origin);
      await tester.pumpWidget(scene(active: false));
      await tester.pumpWidget(scene());
      await tester.pump(const Duration(milliseconds: 810));
      expect(disc(), origin);
      final pressed = disc();
      final finger = await tester.startGesture(pressed);
      await tester.pump(const Duration(seconds: 4));
      expect(disc(), pressed);
      await finger.moveBy(direction * 40);
      await tester.pump();
      expect(starts, 0);
      await finger.moveBy(direction * 12);
      await finger.up();
      await tester.pump();
      expect(starts, 1);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('pulling ${choice.name} inward starts once before lift', (
      tester,
    ) async {
      SynastryRelationship? selected;
      final started = <SynastryRelationship>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 220,
                child: StatefulBuilder(
                  builder: (context, setState) => SynastryRelationshipPicker(
                    selected: selected,
                    onSelected: (value) => setState(() => selected = value),
                    onStart: selected == null
                        ? null
                        : () => started.add(selected!),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final label = find.text(choice.label);
      await tester.tap(label);
      await tester.pumpAndSettle();
      expect(selected, choice);
      expect(started, isEmpty);
      final center = tester.getCenter(_compassStart);
      final origin = center - direction * 77;
      final resting = tester.getCenter(label);

      final short = await tester.startGesture(origin);
      await short.moveBy(direction * 22);
      await tester.pump();
      final selection = find.byType(SynastrySelection);
      expect(
        tester.widget<SynastrySelection>(selection).rim.progress,
        greaterThan(0),
      );
      expect(selection, isNot(paints..arc()));
      expect(
        (tester.getCenter(label) - resting - direction * 22).distance,
        lessThan(.01),
      );
      await short.up();
      await tester.pumpAndSettle();
      expect(tester.getCenter(label), resting);
      expect(started, isEmpty);

      final cancelled = await tester.startGesture(origin);
      await cancelled.moveBy(direction * 32);
      await cancelled.cancel();
      await tester.pumpAndSettle();
      expect(tester.getCenter(label), resting);
      expect(started, isEmpty);

      final outward = await tester.startGesture(origin);
      await outward.moveBy(direction * -29);
      await outward.up();
      await tester.pumpAndSettle();
      expect(started, isEmpty);
      expect(selected, choice);

      final swipe = await tester.startGesture(origin);
      await swipe.moveBy(direction * 26);
      await tester.pump();
      await swipe.moveBy(direction * 26);
      await tester.pump();
      expect(started, [choice]);
      await swipe.moveTo(center + direction * 15);
      await swipe.up();
      await tester.pumpAndSettle();
      expect(started, [choice]);
      expect(selected, choice);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'orbital selection follows a drag and owns gestures over the whole disc',
    (tester) async {
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      var selected = SynastryRelationship.family;
      SynastryRelationship? preview;
      final pages = PageController();
      addTearDown(pages.dispose);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              gestureSettings: const DeviceGestureSettings(touchSlop: 8),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: PageView(
              controller: pages,
              scrollBehavior: const MaterialScrollBehavior().copyWith(
                dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
              ),
              children: [
                SingleChildScrollView(
                  controller: scroll,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 360,
                        child: Center(
                          child: StatefulBuilder(
                            builder: (context, setState) =>
                                SynastryRelationshipPicker(
                                  selected: selected,
                                  onStart: () => fail(
                                    'A rotation must not start a reading',
                                  ),
                                  onSelected: (relationship) =>
                                      setState(() => selected = relationship),
                                  onPreview: (relationship) =>
                                      preview = relationship,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 440),
                    ],
                  ),
                ),
                const Text('next tab'),
              ],
            ),
          ),
        ),
      );
      final ring = tester.getRect(
        find.byKey(const ValueKey('synastry-relationship-glass')),
      );
      final needle = find.byKey(const ValueKey('synastry-relationship-needle'));
      expect(tester.getCenter(needle).dx, closeTo(ring.center.dx, .01));
      expect(
        tester.getCenter(_compassStart),
        within(distance: .01, from: ring.center),
      );
      final friendshipIcon = find.descendant(
        of: find.byKey(
          const ValueKey((
            'synastry-relationship-option',
            SynastryRelationship.friendship,
          )),
        ),
        matching: find.byType(TabGlyph),
      );
      final firstIcon = find.descendant(
        of: find.byKey(
          const ValueKey((
            'synastry-relationship-option',
            SynastryRelationship.family,
          )),
        ),
        matching: find.byType(TabGlyph),
      );
      final restingIcon = tester.getCenter(firstIcon);

      Offset point(double degrees) =>
          ring.center +
          Offset.fromDirection(
            (degrees - 90) * math.pi / 180,
            ring.width * .35,
          );
      Path arc() =>
          tester.widget<ClipPath>(_thumbClip).clipper!.getClip(ring.size);
      Color face() => tester.widget<ColoredBox>(_thumbFace).color;
      double restingShadow() => tester
          .widget<TabLensGlass>(
            find.ancestor(of: _thumbFace, matching: find.byType(TabLensGlass)),
          )
          .restingShadowOpacity;
      SynastryRelationshipRim lens() =>
          tester.widget<ClipPath>(_thumbClip).clipper!
              as SynastryRelationshipRim;
      void expectThumb(double degrees) {
        final path = arc();
        expect(path.contains(point(degrees) - ring.topLeft), isTrue);
        expect(path.contains(point(degrees + 180) - ring.topLeft), isFalse);
        expect(path.contains(ring.size.center(Offset.zero)), isFalse);
        final rotation = tester.widget<Transform>(needle).transform;
        expect(
          rotation.entry(0, 0),
          closeTo(math.cos(degrees * math.pi / 180), .001),
        );
        expect(
          rotation.entry(1, 0),
          closeTo(math.sin(degrees * math.pi / 180), .001),
        );
      }

      expectThumb(0);
      final restingArc = arc().getBounds();
      expect(restingArc.width, closeTo(restingArc.height, .01));
      expect(
        restingArc.width,
        closeTo(ring.width * synastrySelectedSatellite, .01),
      );
      expect(
        restingArc.width,
        greaterThan(ring.width * synastryRestingSatellite * 1.12),
      );
      final outside = SynastryPlateExclusion(lens()).getClip(ring.size);
      expect(outside.contains(point(0) - ring.topLeft), isFalse);
      expect(outside.contains(point(90) - ring.topLeft), isTrue);
      expect(
        find.descendant(of: _thumbClip, matching: find.byType(BackdropFilter)),
        findsNothing,
      );
      expect(face(), Colors.white);
      expect(restingShadow(), inExclusiveRange(0, .15));
      expect(tester.widget<TabGlyph>(firstIcon).shape, TabGlyphShape.family);
      expect(tester.widget<TabGlyph>(firstIcon).selected, isTrue);
      final drag = await tester.startGesture(point(0));
      await drag.moveTo(point(4));
      await drag.moveTo(point(8));
      await drag.moveTo(point(12));
      await drag.moveTo(point(25));
      await tester.pump();
      expect(face().a, 0);
      expect(restingShadow(), 0);
      expect(lens().press, greaterThan(.5));
      expect(
        find.byKey(const ValueKey('synastry-moving-glyphs')),
        findsOneWidget,
      );
      await tester.pump(const Duration(milliseconds: 140));
      expectThumb(25);
      expect(face().a, 0);
      expect(restingShadow(), 0);
      expect(lens().press, greaterThan(.5));
      expect(
        find.byKey(const ValueKey('synastry-moving-glyphs')),
        findsOneWidget,
      );
      expect(tester.getCenter(firstIcon), restingIcon);
      expect(selected, SynastryRelationship.family);
      await drag.moveTo(point(70));
      await tester.pump();
      expectThumb(70);
      expect(
        find.byKey(const ValueKey('synastry-moving-glyphs')),
        findsOneWidget,
      );
      expect(preview, SynastryRelationship.friendship);
      expect(selected, SynastryRelationship.family);
      expect(
        tester.widget<TabGlyph>(friendshipIcon).shape,
        TabGlyphShape.friendship,
      );
      expect(
        tester.widget<TabGlyph>(friendshipIcon).selected,
        isFalse,
      ); // Color is clipped by the moving lens.
      await drag.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 55));
      expect(face().a, 0);
      expect(restingShadow(), 0);
      await tester.pumpAndSettle();
      expect(selected, SynastryRelationship.friendship);
      expect(preview, isNull);
      expectThumb(90);
      expect(tester.widget<TabGlyph>(friendshipIcon).selected, isTrue);
      expect(face(), Colors.white);
      expect(restingShadow(), inExclusiveRange(0, .15));
      expect(tester.widget<TabGlyph>(firstIcon).selected, isFalse);
      expect(tester.getCenter(firstIcon), restingIcon);
      expect(pages.page, 0);
      expect(scroll.offset, 0);

      final cancelled = await tester.startGesture(point(90));
      await cancelled.moveTo(point(150));
      await tester.pump();
      expectThumb(150);
      expect(preview, SynastryRelationship.romance);
      await cancelled.cancel();
      await tester.pumpAndSettle();
      expect(selected, SynastryRelationship.friendship);
      expect(preview, isNull);
      expectThumb(90);

      await tester.tap(find.text('合作'));
      await tester.pumpAndSettle();
      final wrap = await tester.startGesture(point(266));
      await wrap.moveTo(point(305));
      await tester.pump();
      expectThumb(305);
      await wrap.moveTo(point(344));
      await wrap.up();
      await tester.pumpAndSettle();
      expect(selected, SynastryRelationship.family);
      expectThumb(0);

      final centerDrag = await tester.startGesture(ring.center);
      await centerDrag.moveTo(point(270));
      await tester.pump();
      expectThumb(270);
      expect(pages.page, 0);
      await centerDrag.up();
      await tester.pumpAndSettle();
      expect(selected, SynastryRelationship.collaboration);
      expect(scroll.offset, 0);

      final mouseDrag = await tester.startGesture(
        ring.center,
        kind: PointerDeviceKind.mouse,
      );
      await mouseDrag.moveBy(const Offset(-1.2, 0));
      await mouseDrag.moveBy(const Offset(-.6, 0));
      await mouseDrag.moveTo(point(271));
      await tester.pump();
      expect(pages.page, 0);
      await mouseDrag.moveTo(point(5));
      await mouseDrag.up();
      await tester.pumpAndSettle();
      expect(selected, SynastryRelationship.family);

      await tester.dragFrom(
        ring.topRight + const Offset(-2, 2),
        const Offset(-435, 0),
      );
      // The PageView has its own ballistic animation after leaving the dial.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(pages.page, 1);
    },
  );

  testWidgets('a locked reading only shows the selected relationship', (
    tester,
  ) async {
    final readings = {
      for (final relation in SynastryRelationship.values)
        relation: '${relation.label}专属解读。',
    };
    final body = readings.entries
        .map((entry) => '## ${entry.key.label}\n\n${entry.value}')
        .join('\n\n');

    for (final edition in SynastryEdition.choices) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SynastryReadingPaper(
              key: ValueKey(edition),
              body: body,
              edition: SynastryEdition.kinship,
              savedAt: null,
              fromArchive: false,
              lockedRelationships: {edition.relationship},
            ),
          ),
        ),
      );
      expect(find.byType(ChoiceChip), findsNothing);
      for (final entry in readings.entries) {
        final expected = entry.key == edition.relationship
            ? findsOneWidget
            : findsNothing;
        expect(find.text(entry.key.label), expected);
        expect(find.text(entry.value, findRichText: true), expected);
      }
    }

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SynastryReadingPaper(
            body: '## 亲情\n\n只有亲情解读。',
            edition: SynastryEdition.kinship,
            savedAt: null,
            fromArchive: true,
            lockedRelationships: {SynastryRelationship.friendship},
          ),
        ),
      ),
    );
    expect(find.text('本次未生成所选关系的解读。'), findsOneWidget);
    expect(find.text('只有亲情解读。', findRichText: true), findsNothing);
  });

  testWidgets('orbit stays fixed while the selection follows each option', (
    tester,
  ) async {
    // Only invite a tap once both charts and a relationship are available.
    final places = (await tester.runAsync(loadBirthPlaces))!;
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.light),
        home: SynastryPage(
          useSampleProfiles: true,
          loadPlaces: () async => places,
          calculate: (_, _) async => _chart('1990-06-01T00:00:00.000Z'),
          compare: (_, _, _) async => _comparison,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final art = find.byKey(const ValueKey('synastry-circuit-artwork'));
    final orbit = tester.getRect(art);
    expect(tester.widget<CustomPaint>(art).painter, isA<SynastryCircuit>());
    expect(_thumb, findsNothing);
    final initialHint = find.text('选择你想测试的关系');
    expect(initialHint, findsOneWidget);
    final startHint = find.byKey(const ValueKey('synastry-compass-tap-cue'));
    expect(startHint, findsNothing);
    for (final relationship in SynastryRelationship.values) {
      final text = find.text(relationship.label);
      await tester.tap(text);
      await tester.pumpAndSettle();
      expect(initialHint, findsNothing);
      expect(startHint, findsOneWidget);
      expect(
        tester.getCenter(startHint),
        within(distance: .01, from: orbit.center),
      );
      expect(find.text('轻点中央星星开始合盘'), findsOneWidget);
      expect(tester.widget<TextButton>(_compassStart).onPressed, isNotNull);
      expect(tester.getRect(art), orbit);
      final bounds = tester
          .widget<ClipPath>(_thumbClip)
          .clipper!
          .getClip(orbit.size)
          .getBounds()
          .shift(orbit.topLeft);
      expect(bounds.contains(tester.getCenter(text)), isTrue);
      expect(
        (bounds.center - orbit.center).distance,
        closeTo(orbit.width * synastryOrbit / 2, .1),
      );
      expect(
        tester.getCenter(_compassStart),
        within(distance: .01, from: orbit.center),
      );
      expect(tester.widget<Text>(text).style?.fontWeight, FontWeight.w500);
      expect(_startLabel.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'selected relationship orbs ease in together and return independently',
    (tester) async {
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      Widget scene(Set<SynastryRelationship> relationships) => MaterialApp(
        theme: ThemeData.dark(),
        home: SynastryOrbField(
          merge: const AlwaysStoppedAnimation(0.0),
          merging: false,
          active: false,
          relationships: relationships,
        ),
      );
      await tester.pumpWidget(scene({}));
      final field = find.descendant(
        of: find.byType(SynastryOrbField),
        matching: find.byType(CustomPaint),
      );
      final size = tester.getSize(field);

      List<(Offset, double)> circles() =>
          _paintedOrbCircles(tester.widget<CustomPaint>(field).painter!, size);

      final center = size.center(Offset.zero);
      expect(circles(), isEmpty);
      await tester.pumpWidget(
        scene({SynastryRelationship.romance, SynastryRelationship.family}),
      );
      expect(circles(), isEmpty);
      await tester.pump(const Duration(milliseconds: 400));
      final [(top, topRadius), (family, familyRadius)] = circles();
      expect(familyRadius, topRadius);
      expect(top.dy + topRadius, inExclusiveRange(0, center.dy));
      expect(family.dx, closeTo(center.dx, .001));
      expect(
        family.dy - familyRadius,
        inExclusiveRange(size.height * .60, size.height),
      );
      await tester.pump(const Duration(milliseconds: 450));
      final [(upper, upperRadius), (lower, lowerRadius)] = circles();
      expect(upperRadius, lowerRadius);
      expect(upper.dy + upperRadius, closeTo(size.height * .56, .001));
      expect(lower.dx, closeTo(center.dx, .001));
      expect(lower.dy - lowerRadius, closeTo(size.height * .44, .001));

      await tester.pumpWidget(scene({SynastryRelationship.romance}));
      await tester.pump(const Duration(milliseconds: 550));
      expect(circles(), hasLength(1));
      expect(circles().single, (upper, upperRadius));
    },
  );

  testWidgets('the selected orb survives idle time and switching tabs', (
    tester,
  ) async {
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    Widget scene(bool active) => MaterialApp(
      home: SynastryPage(
        active: active,
        loadPlaces: () async => [_place],
        calculate: (_, _) async => _chart('1990-06-01T00:00:00.000Z'),
        compare: (_, _, _) async => _comparison,
      ),
    );
    await tester.pumpWidget(scene(true));
    final field = find.byType(SynastryOrbField);
    final art = find.descendant(of: field, matching: find.byType(CustomPaint));
    List<(Offset, double)> circles() => _paintedOrbCircles(
      tester.widget<CustomPaint>(art).painter!,
      tester.getSize(art),
    );
    expect(circles(), isEmpty);

    await tester.tap(find.text('合作'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 860));
    final resting = circles().single;
    expect(resting.$1.dx, greaterThan(tester.getSize(art).width / 2));
    await tester.pump(const Duration(seconds: 31));
    await tester.pump(const Duration(minutes: 3));
    expect(circles().single, resting);

    await tester.pumpWidget(scene(false));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpWidget(scene(true));
    await tester.pump(const Duration(seconds: 1));
    expect(circles().single, resting);
    await tester.tap(find.text('友情'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final next = circles().single;
    expect(next.$1.dx, lessThan(tester.getSize(art).width / 2));
    await tester.pump(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(circles().single, next);
  });

  testWidgets('opposite glows are wider for friendship and collaboration', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Widget scene(Set<SynastryRelationship> relationships) => MaterialApp(
      theme: ThemeData.dark(),
      home: SynastryOrbField(
        merge: const AlwaysStoppedAnimation(0.0),
        merging: false,
        active: false,
        relationships: relationships,
      ),
    );
    final paintFinder = find.descendant(
      of: find.byType(SynastryOrbField),
      matching: find.byType(CustomPaint),
    );
    const directions = {
      SynastryRelationship.romance: Offset(0, -1),
      SynastryRelationship.friendship: Offset(-1, 0),
      SynastryRelationship.collaboration: Offset(1, 0),
      SynastryRelationship.family: Offset(0, 1),
    };
    for (final (size, pixelRatio) in const [
      (Size(320, 568), 2.0),
      (Size(360, 800), 2.5),
      (Size(390, 844), 3.0),
      (Size(430, 932), 3.0),
      (Size(844, 390), 3.0),
      (Size(1280, 720), 1.0),
    ]) {
      tester.view.devicePixelRatio = pixelRatio;
      tester.view.physicalSize = size * pixelRatio;
      await tester.pumpWidget(scene({}));
      expect(tester.getSize(paintFinder), size);
      final screenCenter = size.center(Offset.zero);
      for (final entry in directions.entries) {
        await tester.pumpWidget(scene({entry.key}));
        final painter = tester.widget<CustomPaint>(paintFinder).painter!;
        final (end, radius) = _paintedOrbCircles(painter, size).single;
        final side = entry.value.dx != 0;
        expect(radius, closeTo(size.height * (side ? .60 : .50), .001));
        expect(
          (end - entry.value * (size.height * .44) - screenCenter).distance,
          lessThan(.001),
          reason: '${entry.key} on $size',
        );
      }
    }
  });

  test('more unique time clues narrow the estimate', () {
    const range = SynastryTimeRange(12 * 60, 14 * 60);
    const knownMinute = 13 * 60 + 17;
    final answers = <int, BirthTimeAnswer>{};
    expect(estimateBirthTime(range, answers).confidence, 0);

    BirthTimeEstimate round() {
      final questions = birthTimeQuestions(range, answers);
      expect(questions.toSet(), hasLength(10));
      expect(
        questions.every((question) => !answers.containsKey(question)),
        isTrue,
      );
      for (final question in questions) {
        answers[question] = knownMinute < question
            ? BirthTimeAnswer.yes
            : BirthTimeAnswer.no;
      }
      return estimateBirthTime(range, answers);
    }

    final first = round();
    final second = round();
    expect(second.clueCount, 20);
    expect(second.confidence, greaterThan(first.confidence));
    expect(second.minute, closeTo(knownMinute, 1));
  });

  testWidgets('China-only profiles can use the estimate from two rounds', (
    tester,
  ) async {
    const foreign = BirthPlace(
      id: 'new-york',
      name: '纽约',
      countryCode: 'US',
      country: '美国',
      region: '纽约州',
      city: '纽约',
      latitude: 40.7,
      longitude: -74,
      timeZone: 'America/New_York',
    );
    BirthProfile? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          loadPlaces: () async => [_place, foreign],
          calculate: (profile, _) async {
            submitted = profile;
            return _chart('2026-10-20T09:00:00.000Z');
          },
          compare: (_, _, _) async => _comparison,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tapAvatar(tester, SynastrySide.a);
    await _tap(tester, '手动填写 A 方资料');
    await selectBirthDate(tester, '1990-06-01');
    await openBirthPicker(tester, '选择出生地点');
    expect(find.text('浙江省'), findsOneWidget);
    expect(find.text('美国'), findsNothing);
    final search = find.widgetWithText(TextField, '搜索城市');
    await tester.enterText(search, '纽约');
    await tester.pumpAndSettle();
    expect(find.text('目录中没有匹配的地点。'), findsOneWidget);
    await tester.enterText(search, '杭州');
    await tester.pumpAndSettle();
    await _tap(tester, '杭州市');
    await confirmBirthPicker(tester);
    await _tap(tester, '女');

    expect(find.text('知道出生时间段'), findsNothing);
    expect(find.text('推测精确出生时间'), findsNothing);
    await openBirthPicker(tester, '选择出生时间');
    await _tap(tester, '知道精确出生时间');
    final wheels = find.byType(ListWheelScrollView);
    expect(wheels, findsNWidgets(2));
    final hours =
        tester.widget<ListWheelScrollView>(wheels.first).controller!
            as FixedExtentScrollController;
    final minutes =
        tester.widget<ListWheelScrollView>(wheels.last).controller!
            as FixedExtentScrollController;
    await tester.drag(
      wheels.first,
      const Offset(0, -100),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(hours.selectedItem, greaterThan(12));
    await tester.drag(
      wheels.last,
      const Offset(0, -100),
      kind: PointerDeviceKind.touch,
    );
    await tester.pumpAndSettle();
    expect(minutes.selectedItem, greaterThan(0));
    final chosenTime = clockMinuteLabel(
      hours.selectedItem * 60 + minutes.selectedItem,
    );
    await confirmBirthPicker(tester);
    expect(find.text(chosenTime), findsOneWidget);

    await openBirthPicker(tester, '选择出生时间');
    await _tap(tester, '知道出生时间段');
    expect(find.byType(ListWheelScrollView), findsNWidgets(4));
    await _tap(tester, '使用这个时间段');
    expect(find.text('12:00–14:00 · 按 13:00 排盘'), findsOneWidget);
    await openBirthPicker(tester, '选择出生时间');
    await _tap(tester, '推测精确出生时间');

    final question = find.textContaining(RegExp(r'^\d+\. 出生时间在 '));
    expect(question, findsNWidgets(10));
    final firstRound = tester
        .widgetList<Text>(question)
        .map((line) => line.data)
        .toSet();
    for (var index = 0; index < 10; index++) {
      await _tapTarget(
        tester,
        find.widgetWithText(ChoiceChip, '不确定').at(index),
      );
    }
    await _tap(tester, '查看推测结果');
    expect(find.text('参考可信度 0%'), findsOneWidget);
    expect(find.text('累计 10 题 · 0 条明确线索'), findsOneWidget);

    await _tap(tester, '继续测十题');
    final secondRound = tester
        .widgetList<Text>(question)
        .map((line) => line.data)
        .toSet();
    expect(secondRound, hasLength(10));
    expect(secondRound.intersection(firstRound), isEmpty);
    for (var index = 0; index < 10; index++) {
      await _tapTarget(tester, find.widgetWithText(ChoiceChip, '是').at(index));
    }
    await _tap(tester, '查看推测结果');
    expect(find.text('累计 20 题 · 10 条明确线索'), findsOneWidget);
    await _tap(tester, '使用这个时间');
    expect(find.textContaining('· 推测时间'), findsOneWidget);
    await _tap(tester, '确认A 方资料');
    expect(submitted?.place.id, _place.id);
    final time = submitted?.time as SynastryApproximateTime;
    expect(time.estimated, isTrue);
    expect(birthTimeMinute(time), inInclusiveRange(12 * 60, 14 * 60));
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('${mode.name} keeps the compass centered and reachable', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.light),
          darkTheme: jovianTheme(Brightness.dark),
          themeMode: mode,
          home: Scaffold(
            extendBody: true,
            bottomNavigationBar: const SizedBox(height: 90),
            body: SynastryPage(
              loadPlaces: () async => [_place],
              calculate: (_, _) async => _chart('1990-06-01T00:00:00.000Z'),
              compare: (_, _, _) async => _comparison,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollViewport = tester.getRect(find.byType(SingleChildScrollView));
      for (final relationship in SynastryRelationship.values) {
        final label = find.text(relationship.label);
        expect(label.hitTestable(), findsOneWidget);
        expect(tester.getRect(label).top, greaterThan(scrollViewport.top));
        expect(tester.getRect(label).bottom, lessThan(scrollViewport.bottom));
      }
      await tester.tap(find.text('爱情'));
      await tester.pumpAndSettle();
      final field = tester.widget<SynastryOrbField>(
        find.byType(SynastryOrbField),
      );
      expect(field.relationships, {SynastryRelationship.romance});

      final invite = find.widgetWithText(TextButton, '邀请好友合盘');
      final toolbarMode = find.byKey(const ValueKey('synastry-items'));
      final toolbarPosition = tester.getRect(toolbarMode);
      expect(
        tester.getRect(invite).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(SynastryRelationshipLabel)).bottom,
        ),
      );
      await tester.dragFrom(
        Offset(26, scrollViewport.bottom - 12),
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      expect(_startLabel, findsOneWidget);
      final surface = tester.widget<FrostedGlass>(
        find.byKey(const ValueKey('synastry-compass-frost')),
      );
      expect(surface.tintOpacity, greaterThanOrEqualTo(.7));
      expect(_compassStart.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(_compassStart).bottom,
        lessThan(scrollViewport.bottom),
      );
      expect(tester.getRect(toolbarMode), toolbarPosition);
      await tester.ensureVisible(invite);
      await tester.pumpAndSettle();
      expect(invite.hitTestable(), findsOneWidget);
      expect(tester.widget<TextButton>(_compassStart).onPressed, isNull);

      tester.view.physicalSize = const Size(1190, 800);
      await tester.pumpAndSettle();
      Scrollable.of(tester.element(_compassStart)).position.jumpTo(0);
      await tester.pumpAndSettle();
      final desktopViewport = tester.getRect(
        find.byType(SingleChildScrollView),
      );
      expect(_compassStart.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(_compassStart).bottom,
        lessThan(desktopViewport.bottom),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final (platform, size, top, bottom, scale) in const [
    (TargetPlatform.iOS, Size(320, 568), 0.0, 0.0, 1.0),
    (TargetPlatform.iOS, Size(375, 667), 20.0, 0.0, 1.0),
    (TargetPlatform.iOS, Size(390, 844), 47.0, 34.0, 1.0),
    (TargetPlatform.iOS, Size(430, 932), 59.0, 34.0, 1.3),
    (TargetPlatform.android, Size(320, 680), 28.0, 24.0, 1.0),
    (TargetPlatform.android, Size(360, 800), 28.0, 24.0, 1.0),
    (TargetPlatform.android, Size(412, 915), 32.0, 48.0, 1.3),
  ]) {
    testWidgets('${platform.name} $size keeps controls inside system bars', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final insets = EdgeInsets.only(top: top, bottom: bottom);
      final dock = tabDockHeightWithSafeArea(bottom);
      final android = platform == TargetPlatform.android;
      final places = (await tester.runAsync(loadBirthPlaces))!;
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(
            scale > 1 ? Brightness.dark : Brightness.light,
          ).copyWith(platform: platform),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: insets,
              viewPadding: insets,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: Scaffold(
            extendBody: true,
            bottomNavigationBar: SizedBox(height: dock),
            body: SynastryPage(
              useSampleProfiles: true,
              loadPlaces: () async => places,
              calculate: (_, _) async => _chart('1990-06-01T00:00:00.000Z'),
              compare: (_, _, _) async => _comparison,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final history = tester.getRect(find.byTooltip('合盘记录'));
      final pair = tester.getRect(find.byType(SynastryPairHeader));
      final wheel = tester.getRect(find.byType(SynastryRelationshipPicker));
      final start = tester.getRect(_compassStart);
      final invite = tester.getRect(find.byType(SynastryInviteButton));
      final frame = tester.getRect(
        find.byKey(const ValueKey('synastry-ornament-frame')),
      );
      expect(find.byKey(const ValueKey('synastry-status-bar')), findsNothing);
      expect(
        tester.widget<AppBar>(find.byType(AppBar)).forceMaterialTransparency,
        isTrue,
      );
      expect(frame.left, closeTo(6, .01));
      expect(size.width - frame.right, closeTo(6, .01));
      final controlsHeight = size.height - dock - frame.top;
      expect(
        controlsHeight / frame.width,
        inInclusiveRange(1.5, 862 / 425 + .001),
      );
      expect(frame.top, greaterThanOrEqualTo(top - .01));
      expect(frame.bottom, closeTo(size.height - dock + 4, .01));
      expect(pair.top, greaterThanOrEqualTo(frame.top + controlsHeight * .11));
      final inviteGlass = tester.getRect(
        find.descendant(
          of: find.byType(SynastryInviteButton),
          matching: find.byType(FrostedGlass),
        ),
      );
      // Compare visible edges with the side arches, ignoring the central tip.
      final artworkUnit = frame.width / 425;
      final topGap = pair.top + 7 - (frame.top + artworkUnit * 103);
      final bottomGap = frame.bottom - artworkUnit * 84 - inviteGlass.bottom;
      expect(topGap, closeTo(bottomGap, .5));
      expect(inviteGlass.bottom, lessThan(frame.bottom - artworkUnit * 118));
      expect(
        pair.expandToInclude(invite).center.dx,
        closeTo(frame.center.dx, .01),
      );
      expect(wheel.width, lessThanOrEqualTo(frame.width * .80));
      expect(frame.center.dx, closeTo(pair.center.dx, .01));
      expect(
        size.height - dock - wheel.bottom,
        greaterThan(frame.width * 117 / 425 + 4),
      );
      expect(find.text('xw211'), findsOneWidget);
      expect(find.text('Ljoslundr'), findsOneWidget);
      expect(history.top, greaterThanOrEqualTo(top));
      expect(pair.top, greaterThanOrEqualTo(history.bottom));
      expect(wheel.top - pair.bottom, inInclusiveRange(2, 115));
      expect(wheel.center.dx, closeTo(size.width / 2, .01));
      expect(start.center, within(distance: .01, from: wheel.center));
      final modeButton = tester.getRect(
        find.byKey(const ValueKey('synastry-items')),
      );
      expect(modeButton.center.dy, closeTo(history.center.dy, .01));
      Rect glassRect(Finder parent) => tester.getRect(
        find.descendant(of: parent, matching: find.byType(FrostedGlass)),
      );
      final switchGlass = glassRect(find.byType(SynastryModeButton));
      final historyGlass = glassRect(find.byTooltip('合盘记录'));
      expect(inviteGlass.height, closeTo(switchGlass.height, .01));
      expect(
        tester
            .widget<FrostedGlass>(
              find.descendant(
                of: find.byType(SynastryInviteButton),
                matching: find.byType(FrostedGlass),
              ),
            )
            .hasShadow,
        isTrue,
      );
      expect(switchGlass.top, closeTo(historyGlass.top, .01));
      expect(switchGlass.bottom, closeTo(historyGlass.bottom, .01));
      expect(switchGlass.height, closeTo(34, .01));
      expect(tester.widget<Text>(find.text('趣味合盘')).style?.fontSize, 17);
      final metrics = jovianTabToolbarActionMetrics(
        tester.element(find.byType(AppBar)),
      );
      final pageScale = size.width.clamp(0, 460) / 576;
      expect(metrics.iconSize, closeTo(34 * pageScale + 2, .01));
      expect(
        modeButton.left,
        closeTo(
          metrics.edge + (metrics.width - metrics.iconSize - 10) / 2,
          .01,
        ),
      );
      expect(
        history.center.dx,
        closeTo(size.width - metrics.edge - metrics.width / 2, .01),
      );
      expect(modeButton.bottom, lessThanOrEqualTo(pair.top));
      final prompt = tester.getRect(find.byType(SynastryRelationshipLabel));
      expect(invite.top, greaterThanOrEqualTo(prompt.bottom));
      expect(invite.center.dx, closeTo(frame.center.dx, .01));
      expect(invite.bottom, lessThanOrEqualTo(size.height - dock));
      expect(find.text('邀请好友合盘').hitTestable(), findsOneWidget);
      for (final button in [
        find.byType(SynastryInviteButton),
        find.byType(SynastryModeButton),
        find.byTooltip('合盘记录'),
      ]) {
        final glass = tester.widget<BackdropFilter>(
          find.descendant(of: button, matching: find.byType(BackdropFilter)),
        );
        expect(glass.filter, frostedGlassBlur);
        final plate =
            (glass.child! as DecoratedBox).decoration as BoxDecoration;
        expect(
          plate,
          frostedGlassDecoration(
            dark: scale > 1,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }
      expect(invite.height, greaterThanOrEqualTo(android ? 48 : 44));
      expect(
        find.byIcon(android ? Icons.share_rounded : Icons.ios_share_rounded),
        findsOneWidget,
      );
      await tester.tap(find.text('爱情'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(SynastryPairHeader)), pair);
      expect(tester.getRect(find.byType(SynastryInviteButton)), invite);
      expect(
        tester.getRect(find.byKey(const ValueKey('synastry-ornament-frame'))),
        frame,
      );
      await tester.tap(find.text('友情'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SynastryRelationshipPicker>(
              find.byType(SynastryRelationshipPicker),
            )
            .selected,
        SynastryRelationship.friendship,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('pair controls sit over the orb field on a narrow screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          extendBody: true,
          bottomNavigationBar: const SizedBox(height: 90),
          body: SynastryPage(
            loadPlaces: () async => [_place],
            calculate: (_, _) async => _chart('1990-06-01T00:00:00.000Z'),
            compare: (_, _, _) async => _comparison,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SynastryOrbField), findsOneWidget);
    expect(find.byKey(const ValueKey('synastry-status-bar')), findsNothing);
    final bar = find.byType(AppBar);
    final toolbar = tester.widget<AppBar>(bar);
    expect(find.text('你们之间，有着怎样的羁绊？'), findsNothing);
    expect(find.text('点击双方头像输入信息'), findsNothing);
    expect(find.byKey(const ValueKey('synastry-heading-flower')), findsNothing);
    expect(find.byKey(const ValueKey('synastry-heading-sprigs')), findsNothing);
    final metrics = jovianTabToolbarActionMetrics(tester.element(bar));
    final history = find.byTooltip('合盘记录');
    expect(toolbar.toolbarHeight, jovianTabToolbarHeight(tester.element(bar)));
    expect(toolbar.title, isNull);
    expect(tester.getRect(history).width, closeTo(metrics.width, .01));
    expect(tester.getRect(history).right, closeTo(320 - metrics.edge, .01));
    expect(
      tester.widget<Icon>(find.byIcon(Icons.history_rounded)).size,
      metrics.iconSize,
    );
    final invite = tester.getRect(find.text('邀请好友合盘'));
    final start = tester.getRect(_compassStart);
    final leftAvatar = tester.getRect(_avatar(SynastrySide.a));
    final rightAvatar = tester.getRect(_avatar(SynastrySide.b));
    expect(start.bottom, lessThan(590));
    expect(
      invite.top,
      greaterThan(
        tester.getRect(find.byType(SynastryRelationshipLabel)).bottom,
      ),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('synastry-items'))).bottom,
      lessThanOrEqualTo(leftAvatar.top),
    );
    final pair = tester.getRect(find.byType(SynastryPairHeader));
    expect(pair.center.dx, closeTo(160, .01));
    final inviteButton = find.widgetWithText(TextButton, '邀请好友合盘');
    final inviteStyle = tester.widget<TextButton>(inviteButton).style!;
    final inviteFill = inviteStyle.backgroundColor!.resolve({})!;
    expect(inviteStyle.shape!.resolve({}), isA<StadiumBorder>());
    expect(inviteFill.a, 0);
    final startButton = _compassStart;
    final actionPanel = find.byType(SynastryInviteButton);
    final actionGlass = find.descendant(
      of: actionPanel,
      matching: find.byType(FrostedGlass),
    );
    expect(actionGlass, findsOneWidget);
    final glassFilter = tester.widget<BackdropFilter>(
      find.descendant(of: actionGlass, matching: find.byType(BackdropFilter)),
    );
    final inviteDecoration =
        (glassFilter.child! as DecoratedBox).decoration as BoxDecoration;
    expect(inviteDecoration.gradient, isNull);
    expect(
      inviteDecoration,
      frostedGlassDecoration(
        dark:
            Theme.of(tester.element(actionGlass)).brightness == Brightness.dark,
        borderRadius: BorderRadius.circular(999),
      ),
    );
    final inviteIcon = tester.getRect(find.byIcon(Icons.share_rounded));
    final inviteContent = invite.expandToInclude(inviteIcon);
    expect(
      tester.getSize(inviteButton).width - inviteContent.width,
      closeTo(20, .01),
    );
    expect(find.ancestor(of: inviteButton, matching: bar), findsNothing);
    expect(
      tester.getCenter(actionGlass).dy,
      closeTo(tester.getCenter(inviteButton).dy, .01),
    );
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('synastry-items')),
        matching: bar,
      ),
      findsOneWidget,
    );
    expect(tester.getSize(actionGlass).height, closeTo(34, .01));
    expect(tester.getCenter(startButton).dx, closeTo(pair.center.dx, .01));
    final border = tester.getRect(
      find.byKey(const ValueKey('synastry-ornament-frame')),
    );
    expect(start.left, greaterThan(border.left + border.width * .13));
    expect(start.right, lessThan(border.right - border.width * .13));
    final glass = find.byKey(const ValueKey('synastry-relationship-glass'));
    Finder option(SynastryRelationship relationship) =>
        find.byKey(ValueKey(('synastry-relationship-option', relationship)));
    void expectOptionAlignment(SynastryRelationship relationship) {
      final button = option(relationship);
      final label = find.text(relationship.label);
      final icon = find.descendant(of: button, matching: find.byType(TabGlyph));
      final labelRect = tester.getRect(label);
      final iconRect = tester.getRect(icon);
      expect(iconRect.center.dx, closeTo(labelRect.center.dx, .01));
      expect(labelRect.top - iconRect.bottom, closeTo(2, .01));
      final panel = tester.getRect(glass);
      final radialOffset =
          iconRect.expandToInclude(labelRect).center - panel.center;
      final direction = switch (relationship) {
        SynastryRelationship.family => const Offset(0, -1),
        SynastryRelationship.friendship => const Offset(1, 0),
        SynastryRelationship.romance => const Offset(0, 1),
        SynastryRelationship.collaboration => const Offset(-1, 0),
      };
      expect(radialOffset.dx, closeTo(direction.dx * panel.width * .35, 1));
      expect(radialOffset.dy, closeTo(direction.dy * panel.height * .35, 1));
    }

    void expectControlLayout() {
      final avatars = tester.getRect(find.byType(SynastryPairHeader));
      expect(avatars.top, greaterThanOrEqualTo(tester.getRect(history).bottom));
      expect(_avatar(SynastrySide.a).hitTestable(), findsOneWidget);
      expect(_avatar(SynastrySide.b).hitTestable(), findsOneWidget);
      expect(glass, findsOneWidget);
      expect(find.byType(ListWheelScrollView), findsNothing);
      for (final relationship in SynastryRelationship.values) {
        expectOptionAlignment(relationship);
      }
      final panel = tester.getRect(glass);
      final compass = tester.getRect(startButton);
      final heading = tester.getRect(find.byType(SynastryRelationshipLabel));
      expect(panel.top - avatars.bottom, inInclusiveRange(1.99, 4.01));
      expect(heading.top - panel.bottom, greaterThanOrEqualTo(5.99));
      expect(panel.width, closeTo(panel.height, .01));
      expect(
        panel.width,
        inInclusiveRange(152, SynastryRelationshipPicker.maxDiameter),
      );
      expect(compass.width, greaterThanOrEqualTo(48));
      expect(compass.center, within(distance: .01, from: panel.center));
      for (final relationship in SynastryRelationship.values) {
        expect(
          tester.getSize(option(relationship)).height,
          greaterThanOrEqualTo(44),
        );
      }
      final frame = tester.getRect(
        find.byKey(const ValueKey('synastry-ornament-frame')),
      );
      expect(frame.center.dx, closeTo(avatars.center.dx, .01));
      expect(
        tester.getRect(find.byType(SingleChildScrollView)).bottom,
        closeTo(tester.view.physicalSize.height - 90, .01),
      );
    }

    expect(
      find.descendant(
        of: find.byType(SynastryPairHeader),
        matching: find.byType(BackdropFilter),
      ),
      findsNWidgets(2),
    );
    expect(find.byIcon(Icons.add_rounded), findsNWidgets(2));
    expect(tester.getSize(startButton).height, greaterThanOrEqualTo(48));
    final actionBlur = tester.widget<BackdropFilter>(
      find.descendant(of: actionGlass, matching: find.byType(BackdropFilter)),
    );
    expect(actionBlur.filter, frostedGlassBlur);
    expect(_startLabel, findsNothing);
    expect(find.byTooltip('开始合盘'), findsNothing);
    expect(
      find.byKey(const ValueKey('synastry-circuit-artwork')),
      findsOneWidget,
    );
    expect(
      tester.getCenter(find.byIcon(Icons.share_rounded)).dx,
      greaterThan(invite.center.dx),
    );
    final frame = tester.getRect(
      find.byKey(const ValueKey('synastry-ornament-frame')),
    );
    final controlsHeight = 590 - frame.top;
    expect(leftAvatar.width, closeTo(controlsHeight * 425 / 862 * .27, .01));
    expect(rightAvatar.width, closeTo(leftAvatar.width, .01));
    expect(
      rightAvatar.left - leftAvatar.right,
      closeTo(controlsHeight * 425 / 862 * .19, .01),
    );
    expect(find.text('A 方'), findsNothing);
    expect(find.text('B 方'), findsNothing);
    expect(find.text('唱片盒'), findsNothing);

    expectControlLayout();
    final picker = tester.getRect(glass);
    expect(picker.center.dx, pair.center.dx);
    for (final label in ['亲情', '友情', '爱情', '合作']) {
      final text = find.text(label);
      expect(text.hitTestable(), findsOneWidget);
      expect(tester.widget<Text>(text).style?.fontSize, 14);
      expect(tester.widget<Text>(text).style?.fontWeight, FontWeight.w500);
    }
    expect(find.byType(SynastryRelationshipLabel), findsOneWidget);
    expect(_compassStart, findsOneWidget);
    expect(
      find.byKey(const ValueKey('synastry-fingerprint-start')),
      findsNothing,
    );
    Finder mark(SynastryRelationship relationship) =>
        find.byKey(ValueKey(('synastry-relationship-mark', relationship)));
    final wire = find.byKey(const ValueKey('synastry-pair-connection'));
    final heart = mark(SynastryRelationship.romance);
    SynastryOrbField field() => tester.widget(find.byType(SynastryOrbField));
    Color thumbTint() => tester.widget<ColoredBox>(_thumbFace).color;
    void expectContour(SynastryRelationship relationship) {
      final bounds = tester.getRect(_thumbClip);
      final path = tester
          .widget<ClipPath>(_thumbClip)
          .clipper!
          .getClip(bounds.size);
      expect(path.contains(bounds.size.center(Offset.zero)), isFalse);
      for (final other in SynastryRelationship.values) {
        final label = tester.getCenter(find.text(other.label));
        expect(path.contains(label - bounds.topLeft), other == relationship);
      }
    }

    TabGlyph relationshipIcon(SynastryRelationship relationship) =>
        tester.widget<TabGlyph>(
          find.descendant(
            of: option(relationship),
            matching: find.byType(TabGlyph),
          ),
        );

    void expectThemeIcon(SynastryRelationship relationship) {
      final glyph = relationshipIcon(relationship);
      expect(glyph.selected, isTrue);
      expect(glyph.shape.name, relationship.name);
      expect(glyph.color, isNull);
    }

    final positions = {
      for (final relationship in SynastryRelationship.values)
        relationship: tester.getRect(option(relationship)),
    };
    expect(field().relationships, isEmpty);
    expect(_thumb, findsNothing);
    expect(heart, findsNothing);
    expect(tester.getRect(wire), pair);
    void expectMaterial(SynastryRelationship? relation) {
      final frame = tester.widget<SynastryOrnamentFrame>(
        find.byType(SynastryOrnamentFrame),
      );
      expect(frame.relationship, relation);
      final layer = find.descendant(
        of: find.byKey(const ValueKey('synastry-relationship-needle')),
        matching: find.byType(CustomPaint),
      );
      final needle =
          tester.widget<CustomPaint>(layer).painter! as SynastryCompassNeedle;
      final colors = synastryConnectionColors(
        Theme.of(tester.element(layer)),
        relation,
      );
      expect((needle.ink, needle.glow), colors);
    }

    expectMaterial(null);

    const friendship = SynastryRelationship.friendship;
    const family = SynastryRelationship.family;
    await tester.tapAt(picker.center);
    await tester.pumpAndSettle();
    expect(field().relationships, isEmpty);
    await tester.tapAt(
      picker.center + Offset(picker.width * .32, -picker.height * .17),
    );
    await tester.pumpAndSettle();
    expect(field().relationships, {friendship});
    expectMaterial(friendship);
    final markBounds = tester.getRect(mark(friendship));
    final friendshipSize = markBounds.size;
    expect(markBounds.center.dx, closeTo(pair.center.dx, .01));
    expect(markBounds.left, greaterThan(leftAvatar.right));
    expect(markBounds.right, lessThan(rightAvatar.left));
    expect(
      markBounds.center.dy,
      closeTo(leftAvatar.top + 9 + leftAvatar.width / 2, .01),
    );
    expect(thumbTint(), Colors.white);
    expectContour(friendship);
    expect(relationshipIcon(friendship).selected, isTrue);
    await tester.tap(option(family));
    await tester.pumpAndSettle();
    expect(field().relationships, {family});
    expect(thumbTint(), Colors.white);
    expectContour(family);
    expect(relationshipIcon(friendship).selected, isFalse);
    expect(relationshipIcon(family).selected, isTrue);
    expectThemeIcon(family);
    expectMaterial(family);
    expect(mark(family), findsOneWidget);
    expect(tester.getSize(mark(family)), friendshipSize);
    for (final entry in positions.entries) {
      expect(tester.getRect(option(entry.key)), entry.value);
      expectOptionAlignment(entry.key);
    }
    await _tap(tester, '亲情');
    expect(field().relationships, {family});
    expect(thumbTint(), Colors.white);

    await _tap(tester, '友情');
    expect(field().relationships, {friendship});
    expect(thumbTint(), Colors.white);
    expectThemeIcon(friendship);
    await _tap(tester, '爱情');
    expect(field().relationships, {SynastryRelationship.romance});
    expectThemeIcon(SynastryRelationship.romance);
    expectMaterial(SynastryRelationship.romance);
    expect(thumbTint(), Colors.white);
    expectContour(SynastryRelationship.romance);
    expect(tester.getRect(heart), markBounds);
    expect(markBounds.size, const Size.square(32));
    await _tap(tester, '合作');
    expectThemeIcon(SynastryRelationship.collaboration);
    expectMaterial(SynastryRelationship.collaboration);
    expect(
      tester.getRect(mark(SynastryRelationship.collaboration)),
      markBounds,
    );
    expect(thumbTint(), Colors.white);
    expectContour(SynastryRelationship.collaboration);
    await _tap(tester, '友情');
    expect(field().relationships, {friendship});
    expect(tester.getSize(mark(friendship)), friendshipSize);
    expect(find.text('事业'), findsNothing);

    await tester.dragFrom(tester.getCenter(glass), const Offset(0, -24));
    await tester.pumpAndSettle();
    expect(field().relationships, {family});
    await tester.tapAt(const Offset(12, 60));
    await tester.pumpAndSettle();
    expect(glass, findsOneWidget);
    expect(field().relationships, {family});
    for (final size in const [Size(360, 740), Size(390, 844), Size(430, 932)]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      // Tapping options can scroll the original short viewport. Measure each
      // new layout at its initial position.
      Scrollable.of(tester.element(startButton)).position.jumpTo(0);
      await tester.pumpAndSettle();
      expectControlLayout();
      expect(
        tester.getRect(glass).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byType(SingleChildScrollView)).bottom,
        ),
        reason: '$size',
      );
    }
    expect(tester.getSize(glass).height, greaterThan(picker.height));
    tester.view.physicalSize = const Size(320, 500);
    await tester.pumpAndSettle();
    final toolbarMode = find.byKey(const ValueKey('synastry-items'));
    final toolbarPosition = tester.getRect(toolbarMode);
    await tester.ensureVisible(startButton);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(startButton).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byType(SingleChildScrollView)).bottom + .01,
      ),
    );
    expect(tester.getRect(toolbarMode), toolbarPosition);
    await tester.ensureVisible(inviteButton);
    await tester.pumpAndSettle();
    expect(inviteButton.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('test profiles compare locally with the selected relationship', (
    tester,
  ) async {
    final places = (await tester.runAsync(loadBirthPlaces))!;
    var comparisons = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          useSampleProfiles: true,
          loadPlaces: () async => places,
          calculate: (profile, _) async =>
              _chart(profile.date.utcMidnight.toIso8601String()),
          compare: (_, _, _) async {
            comparisons++;
            return _comparison;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('本人（点击修改）'), findsNothing);
    final ownerName = find.text('xw211');
    final partnerName = find.text('Ljoslundr');
    expect(tester.getTopLeft(ownerName).dy, tester.getTopLeft(partnerName).dy);
    expect(
      tester.widget<Text>(ownerName).style,
      tester.widget<Text>(partnerName).style,
    );
    final pair = tester.widget<SynastryPairHeader>(
      find.byType(SynastryPairHeader),
    );
    expect(
      pair.ownerAvatar,
      const AssetImage('src/features/synastry/assets/sample-a-sky.jpg'),
    );
    expect(
      pair.partnerAvatar,
      const AssetImage('src/features/synastry/assets/sample-b-dog.jpg'),
    );
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('synastry-relationship-glass')))
          .dy,
      greaterThan(tester.getBottomLeft(find.byType(SynastryPairHeader)).dy),
    );
    final start = _compassStart;
    expect(tester.widget<TextButton>(start).onPressed, isNull);
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(comparisons, 0);
    expect(find.byType(ListWheelScrollView), findsNothing);
    expect(tester.widget<TextButton>(start).onPressed, isNull);
    await tester.tapAt(const Offset(12, 60));
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(start).onPressed, isNull);
    await _chooseRelationship(tester, '合作');
    expect(tester.widget<TextButton>(start).onPressed, isNotNull);
    expect(
      find.byKey(const ValueKey('synastry-compass-tap-cue')),
      findsOneWidget,
    );
    expect(_startLabel.hitTestable(), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('合作')).style?.fontWeight,
      FontWeight.w500,
    );
    await _tapTarget(tester, _startLabel);
    expect(comparisons, 1);

    expect(find.text('合盘报告'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SynastryCurrentReading),
        matching: find.text('合作'),
      ),
      findsOneWidget,
    );
    expect(find.text('当前使用测试资料，未生成在线解读。'), findsOneWidget);
    expect(find.text('双人盘面对照'), findsNothing);
    await tester.tap(find.byTooltip('分享合盘报告'));
    await tester.pumpAndSettle();
    expect(find.text('xw211&Ljoslundr').hitTestable(), findsOneWidget);

    await _back(tester);
    await _back(tester);
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pumpAndSettle();
    const bookTitle = 'xw211 & Ljoslundr';
    expect(find.text(bookTitle).hitTestable(), findsOneWidget);
    expect(
      find.image(
        const AssetImage('src/features/synastry/assets/sample-a-sky.jpg'),
      ),
      findsOneWidget,
    );
    expect(
      find.image(
        const AssetImage('src/features/synastry/assets/sample-b-dog.jpg'),
      ),
      findsOneWidget,
    );
    await _tap(tester, bookTitle);
    expect(find.text('双人盘面对照'), findsOneWidget);
    await _tap(tester, '八字 · 可用');
    expect(find.text('八字真实对照事实').hitTestable(), findsOneWidget);
    await _back(tester);
    await _back(tester);

    await _tapTarget(tester, _compassStart);
    expect(comparisons, 2);
    await _back(tester);
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pumpAndSettle();
    expect(find.text(bookTitle).hitTestable(), findsNWidgets(2));
  });

  testWidgets('invites only a selected mutual friend after confirmation', (
    tester,
  ) async {
    const friendId = 'ba7347d5-bcc9-4675-9120-01c85c27350f';
    const thread = '12a19f51-79be-49ec-8821-d2a3d5a956f2';
    var sends = 0;
    final account = await _fixtureAccount((request) {
      switch (request.url.path) {
        case '/account/reading-history/latest':
          return _json(null);
        case '/social/following':
          return _json({
            'items': [
              {
                'id': friendId,
                'displayName': '小满',
                'follows': true,
                'followedBy': true,
                'following': 1,
                'followers': 1,
              },
              {
                'id': 'fe1cdde4-4831-4149-999c-fac646ade481',
                'displayName': '单向关注',
                'follows': true,
                'followedBy': false,
                'following': 0,
                'followers': 1,
              },
            ],
          });
        case '/social/conversations':
          expect((jsonDecode(request.body) as Map)['id'], friendId);
          return _json({
            'thread': {
              'id': thread,
              'kind': 'direct',
              'updatedAt': 1792490400000,
              'pinned': false,
              'unread': 0,
            },
          });
        case '/social/conversations/$thread/messages':
          sends++;
          final body = (jsonDecode(request.body) as Map)['body'];
          expect(body, contains('邀请你一起合盘。'));
          return _json({
            'message': {
              'id': 1,
              'senderId': friendId,
              'createdAt': 1792490400000,
              'body': body,
            },
          });
        default:
          return fail('Unexpected invitation request: ${request.url.path}');
      }
    }, member: true);
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(loadPlaces: () async => [_place], account: account),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, '邀请好友合盘');
    final share = find.widgetWithText(ListTile, '发送到第三方平台邀请');
    expect(tester.widget<ListTile>(share).enabled, isFalse);
    expect(find.text('当前版本未连接合盘邀请服务。'), findsOneWidget);
    await _tap(tester, '邀请互相关注的好友');
    expect(find.text('单向关注'), findsNothing);
    await _tap(tester, '小满');
    expect(sends, 0);
    await _tap(tester, '发送邀请');
    expect(sends, 1);
    expect(find.text('合盘邀请已发送'), findsOneWidget);
  });

  testWidgets('both participants switch between locally entered choices', (
    tester,
  ) async {
    final account = await _fixtureAccount((_) => _json(null));
    final scope = account.authorizedSession!.scope;
    const store = ProfileAvatarStore();
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = tester.binding.defaultBinaryMessenger;
    final root = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('jovian-synastry-avatar-'),
    ))!;
    messenger.setMockMethodCallHandler(paths, (_) async => root.path);
    addTearDown(() async {
      messenger.setMockMethodCallHandler(paths, null);
      await root.delete(recursive: true);
    });
    Future<Uint8List> saveAvatar(String file) async {
      final bytes = await tester.runAsync(() async {
        final photo = await File(
          'src/features/synastry/assets/$file',
        ).readAsBytes();
        expect(await store.save(scope, photo, () => true), isTrue);
        return photo;
      });
      return bytes!;
    }

    SynastryPairHeader pair() => tester.widget(find.byType(SynastryPairHeader));
    Future<void> expectOwnerPhoto(Uint8List expected) async {
      for (var retry = 0; retry < 20; retry++) {
        if (pair().ownerAvatar case MemoryImage(
          :final bytes,
        ) when bytes.length == expected.length) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      expect(
        pair().ownerAvatar,
        isA<MemoryImage>().having(
          (photo) => photo.bytes.length,
          'size',
          expected.length,
        ),
      );
    }

    final initialPhoto = await saveAvatar('sample-a-sky.jpg');
    var calculations = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          loadPlaces: () async => [_place],
          account: account,
          calculate: (profile, _) async {
            calculations++;
            return _chart(profile.date.utcMidnight.toIso8601String());
          },
          compare: (_, _, _) async => _comparison,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectOwnerPhoto(initialPhoto);
    final changedPhoto = await saveAvatar('sample-b-dog.jpg');
    await expectOwnerPhoto(changedPhoto);

    Future<void> openPartner() async {
      final button = _avatar(SynastrySide.b);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    Finder inSheet(String label) => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text(label),
    );

    Future<void> tapSheet(String label) async {
      final target = inSheet(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    const consent = '我已获准使用 B 方资料进行本次合盘';
    void checkPersonSheetInsets() {
      final surface = find.descendant(
        of: find.byType(GlassSheet),
        matching: find.byType(PopupSurface),
      );
      final pane = tester.getRect(surface);
      final viewport = tester.getRect(
        find.descendant(
          of: surface,
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(viewport.top - pane.top, greaterThanOrEqualTo(20));
      expect(pane.bottom - viewport.bottom, greaterThanOrEqualTo(20));
    }

    const first = '1992-07-02 09:20 · 杭州市';
    const second = '1994-03-06 09:20 · 杭州市';
    await openPartner();
    checkPersonSheetInsets();
    final add = find.ancestor(
      of: inSheet('添加对象'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(tester.widget<FilledButton>(add).onPressed, isNull);
    await tapSheet(consent);
    await tapSheet('添加对象');
    await _fillProfile(tester, '1992-07-02');
    await _tap(tester, '确认B 方资料');
    expect(find.text('未命名用户1'), findsOneWidget);
    expect(find.text('杭州市'), findsNothing);

    await openPartner();
    await tapSheet('添加对象');
    await _fillProfile(tester, '1994-03-06');
    await _tap(tester, '确认B 方资料');
    expect(find.text('未命名用户2'), findsOneWidget);

    await openPartner();
    expect(inSheet(first), findsOneWidget);
    expect(inSheet(second), findsOneWidget);
    await tapSheet(first);
    expect(find.text('未命名用户1'), findsOneWidget);
    await openPartner();
    final firstTile = find.ancestor(
      of: inSheet(first),
      matching: find.byType(ListTile),
    );
    expect(tester.widget<ListTile>(firstTile).selected, isTrue);
    expect(inSheet(second), findsOneWidget);
    expect(calculations, 2);

    await tapSheet(consent);
    expect(inSheet(first), findsNothing);
    expect(inSheet(second), findsNothing);
    await _back(tester);

    await _tapAvatar(tester, SynastrySide.a);
    await _tap(tester, '手动填写 A 方资料');
    await _fillProfile(tester, '1990-06-01');
    await _tap(tester, '确认A 方资料');
    await _tapAvatar(tester, SynastrySide.a);
    await _tap(tester, '添加其他人');
    await tester.enterText(find.byType(TextField).first, '小林');
    await _fillProfile(tester, '1993-04-04');
    await _tap(tester, '确认A 方资料');
    expect(find.text('小林'), findsOneWidget);
    expect(pair().ownerAvatar, isNull);
    await _tapAvatar(tester, SynastrySide.a);
    checkPersonSheetInsets();
    await tapSheet('本人');
    expect(find.text('未命名用户3'), findsOneWidget);
    await expectOwnerPhoto(changedPhoto);
    await _tapAvatar(tester, SynastrySide.a);
    await tapSheet('小林');
    expect(find.text('小林'), findsOneWidget);
    expect(pair().ownerAvatar, isNull);
    expect(calculations, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a slow archive read does not block a fresh local comparison', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    var latestReads = 0;
    var comparisons = 0;
    final account = await _fixtureAccount((request) {
      expect(request.url.path, '/account/reading-history/latest');
      latestReads++;
      return pending.future;
    });
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(
          loadPlaces: () async => [_place],
          account: account,
          calculate: (profile, _) async =>
              _chart(profile.date.utcMidnight.toIso8601String()),
          compare: (_, _, _) async {
            comparisons++;
            return _comparison;
          },
        ),
      ),
    );
    await tester.pump();
    expect(latestReads, 1);
    await _tapAvatar(tester, SynastrySide.a);
    final start = find.widgetWithText(OutlinedButton, '手动填写 A 方资料');
    expect(tester.widget<OutlinedButton>(start).onPressed, isNotNull);
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _fillProfile(tester, '1990-06-01');
    await _tap(tester, '确认A 方资料');

    pending.complete(_json(_archived('a' * 64, '过期返回')));
    await tester.pumpAndSettle();
    expect(find.text('查看最近报告'), findsNothing);
    await _tapAvatar(tester, SynastrySide.a);
    expect(find.text('1990-06-01 09:20 · 杭州市'), findsOneWidget);
    await _back(tester);

    await _tapAvatar(tester, SynastrySide.b);
    await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
    await _tap(tester, '添加对象');
    await _fillProfile(tester, '1992-07-02');
    await _tap(tester, '确认B 方资料');
    await _chooseRelationship(tester, '亲情');
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pump();
    final frame = find.byKey(const ValueKey('synastry-ornament-frame'));
    final originalBounds = tester.getRect(frame);
    final iridescence = find.descendant(
      of: find.byType(SynastryOrnamentFrame),
      matching: find.byType(ShaderMask),
    );
    expect(iridescence, findsNothing);
    await tester.tap(_compassStart);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));
    final field = tester.widget<SynastryOrbField>(
      find.byType(SynastryOrbField),
    );
    expect(field.merge.value, inExclusiveRange(0, 1));
    expect(tester.getRect(frame), originalBounds);
    expect(iridescence, findsNothing);
    expect(
      find.ancestor(
        of: frame,
        matching: find.byWidgetPredicate(
          (w) => w is FadeTransition && w.opacity.value == 0,
        ),
      ),
      findsNothing,
    );
    final orbPaint = find.descendant(
      of: find.byType(SynastryOrbField),
      matching: find.byType(CustomPaint),
    );
    final canvas = TestRecordingCanvas();
    tester
        .widget<CustomPaint>(orbPaint)
        .painter!
        .paint(canvas, tester.getSize(orbPaint));
    expect(
      canvas.invocations.any(
        (call) => call.invocation.memberName == #drawCircle,
      ),
      isTrue,
    );
    expect(find.text('合盘报告'), findsNothing);
    await tester.pump(
      synastryMergeDuration - const Duration(milliseconds: 1601),
    );
    expect(find.text('合盘报告'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    expect(field.merge.value, 1);
    expect(find.text('合盘报告'), findsOneWidget);
    expect(find.text('双人盘面对照'), findsNothing);
    expect(comparisons, 1);
    expect(
      ModalRoute.of(tester.element(find.text('合盘报告'))),
      isA<RawDialogRoute<void>>(),
    );
    final panel = find.byKey(const ValueKey('synastry-report-panel'));
    final originalWidth = tester.getSize(panel).width;
    final orb = find.byKey(const ValueKey('synastry-report-dismiss-orb'));
    final history = tester.getCenter(find.byTooltip('合盘记录'));
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.pump();
    await tester.tap(find.byTooltip('关闭合盘报告'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    expect(tester.getRect(panel).width, lessThan(originalWidth));
    expect(orb, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 105));
    expect(panel, findsNothing);
    expect(orb, findsOneWidget);
    (Offset, double) orbGeometry() {
      final canvas = TestRecordingCanvas();
      final painter = tester.widget<CustomPaint>(orb).painter!;
      painter.paint(canvas, tester.getSize(orb));
      final args = canvas.invocations.last.invocation.positionalArguments;
      return (tester.getTopLeft(orb) + (args[0] as Offset), args[1] as double);
    }

    final light = find.byKey(const ValueKey('synastry-history-absorb-light'));
    expect(light, findsNothing);
    final (earlyCenter, earlyRadius) = orbGeometry();
    await tester.pump(const Duration(milliseconds: 720));
    final (arrived, intakeRadius) = orbGeometry();
    expect(
      (arrived - history).distance,
      lessThan((earlyCenter - history).distance * .1),
    );
    expect(intakeRadius, lessThan(earlyRadius * .6));
    expect(tester.getCenter(light), history);
    final bright = tester.widget<Icon>(light).color!.a;
    await tester.pump(const Duration(milliseconds: 165));
    expect(tester.widget<Icon>(light).color!.a, lessThan(bright));
    await tester.pump(
      synastryReportDismissDuration - const Duration(milliseconds: 1115),
    );
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    expect(orb, findsNothing);
    expect(light, findsNothing);
    expect(find.text('合盘报告'), findsNothing);
    expect(_compassStart.hitTestable(), findsOneWidget);
    expect(iridescence, findsNothing);
    expect(tester.getRect(frame), originalBounds);
    expect(
      _paintedOrbCircles(
        tester.widget<CustomPaint>(orbPaint).painter!,
        tester.getSize(orbPaint),
      ),
      hasLength(1),
    );
  });

  testWidgets('history opens immediately with motion enabled', (tester) async {
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(home: SynastryPage(loadPlaces: () async => [_place])),
    );
    final button = find.byTooltip('合盘记录');
    final heading = find.text('合盘记录');
    await tester.tap(button);
    await tester.pump();
    expect(heading.hitTestable(), findsOneWidget);
    final route = ModalRoute.of(tester.element(heading))!;
    expect(route.transitionDuration, Duration.zero);
    expect(route.animation!.status, AnimationStatus.completed);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(button.hitTestable(), findsOneWidget);
  });

  testWidgets('can retry the latest report without entering birth details', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    var latestReads = 0;
    final id = 'a' * 64;
    final title = SynastryEdition.romance.archiveTitleForPair(
      'xw211',
      'Ljoslundr',
    );
    final archive = {..._archived(id, '恢复后'), 'title': title};
    final account = await _fixtureAccount((request) {
      return switch (request.url.path) {
        '/account/reading-history/latest' =>
          ++latestReads == 1
              ? _json({'error': 'unavailable'}, 503)
              : _json(archive),
        '/account/reading-history' => _json({
          'entries': [_entry(id, title)],
          'nextCursor': null,
        }),
        final path when path == '/account/reading-history/$id' => _json(
          archive,
        ),
        final path => throw StateError('Unexpected path $path'),
      };
    }, member: true);
    await tester.pumpWidget(
      MaterialApp(
        home: SynastryPage(loadPlaces: () async => [_place], account: account),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('暂时无法读取已存合盘。'), findsOneWidget);
    await _tap(tester, '重试读取');
    expect(find.text('查看最近报告'), findsNothing);
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pumpAndSettle();
    await _tap(tester, 'xw211 & Ljoslundr');
    expect(find.text('恢复后爱情正文'), findsOneWidget);
    await tester.tap(find.byTooltip('分享合盘报告'));
    await tester.pumpAndSettle();
    for (final platform in ['微信好友', '朋友圈', 'QQ好友', 'QQ空间', '微博']) {
      expect(find.text(platform).hitTestable(), findsOneWidget);
    }
    expect(find.text('xw211&Ljoslundr').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('表情包：是人与人之间的关系'), findsOneWidget);
    expect(find.text('爱一个人的眼神是藏不住的').hitTestable(), findsOneWidget);
    final joke = find.textContaining('面包糠呢？');
    await tester.ensureVisible(joke);
    expect(joke.hitTestable(), findsOneWidget);
    final card = find.byKey(const ValueKey('synastry-share-preview'));
    expect(
      tester.getTopLeft(find.text('分享至')).dy - tester.getBottomLeft(card).dy,
      inInclusiveRange(8.0, 38.0),
    );
    expect(find.text('系统分享'), findsNothing);
    expect(find.text('复制预览'), findsNothing);
    expect(find.text('暂时无法读取已存合盘。'), findsNothing);
    expect(latestReads, 2);
  });

  testWidgets(
    'a long report only shows the selected relationship on a narrow page',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final result = Completer<Map<String, String>>();
      final account = await _fixtureAccount(
        (request) {
          if (request.method == 'POST' &&
              request.url.path == '/account/reading-history') {
            final report = (jsonDecode(request.body) as Map)['report'] as Map;
            expect((report['sections'] as List).first['title'], '亲情');
            expect(report['title'], '合盘 · 友情 · Avery & Riley');
            return _json(_entry('a' * 64, '合盘 · 友情 · Avery & Riley'));
          }
          if (request.url.path == '/account/reading-history') {
            return _json({'entries': [], 'nextCursor': null});
          }
          return _json(null);
        },
        share: true,
        member: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [interfaceStringsDelegate],
          home: SynastryPage(
            loadPlaces: () async => [_place],
            account: account,
            calculate: (profile, _) async =>
                _chart(profile.date.utcMidnight.toIso8601String()),
            compare: (_, __, ___) async => _comparison,
            summarize: (_, __, ___) => result.future,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_avatar(SynastrySide.a), findsOneWidget);
      await _tapAvatar(tester, SynastrySide.a);
      await _tap(tester, 'Enter person A manually');
      expect(find.text('Person A’s birth details'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Avery');
      await _fillProfile(tester, '1990-06-01');
      await _tap(tester, 'Confirm person A’s details');
      await _tapAvatar(tester, SynastrySide.b);
      await _tap(
        tester,
        'I have permission to use person B’s details for this comparison',
      );
      await _tap(tester, 'Add a person');
      expect(find.text('Person B’s birth details'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Riley');
      await _fillProfile(tester, '1992-07-02');
      await _tap(tester, 'Confirm person B’s details');
      await _tap(tester, 'Family');
      await _tap(tester, 'Friendship');
      final start = _compassStart;
      await tester.ensureVisible(start);
      await tester.pump();
      await tester.tap(start);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Compatibility report'), findsOneWidget);
      final panel = tester.getRect(
        find.byKey(const ValueKey('synastry-report-panel')),
      );
      expect(panel, const Rect.fromLTWH(8, 8, 304, 684));
      result.complete({
        'family': 'Family interpretation.',
        'friendship': [
          'Friendship interpretation.',
          ...List.filled(30, '保存在同一份合盘报告中的段落。'),
        ].join('\n\n'),
        'romance': 'Romance interpretation.',
        'collaboration': 'Collaboration interpretation.',
      });
      await tester.pumpAndSettle();

      expect(find.text('Overview').hitTestable(), findsOneWidget);
      await _tap(tester, 'Full reading');
      expect(find.text('Compatibility reading').hitTestable(), findsOneWidget);
      final reading = find.byType(SynastryReadingPaper);
      final friendship = find.descendant(
        of: reading,
        matching: find.text('Friendship'),
      );
      expect(friendship, findsOneWidget);
      expect(
        find.text('Friendship interpretation.', findRichText: true),
        findsOneWidget,
      );
      for (final text in [
        'Family interpretation.',
        'Romance interpretation.',
        'Collaboration interpretation.',
        'Chart comparison',
        'BaZi · Available',
      ]) {
        expect(find.text(text, findRichText: true), findsNothing);
      }
      expect(
        find.descendant(of: reading, matching: find.byType(ChoiceChip)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await _back(tester);
      await tester.tap(find.byTooltip('Compatibility history'));
      await tester.pumpAndSettle();
      await _tap(tester, 'Avery & Riley');
      expect(
        find.text('Loaded from saved compatibility readings'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'guest edits both profiles, retries the draft and compares locally',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final calculations = <BirthProfile>[];
      final inputs = <Map<String, Object?>>[];
      final cancelledResult = Completer<Map<String, Object?>>();
      var cancelSeen = false;
      var onlineCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: SynastryPage(
            loadPlaces: () async => [_place],
            calculate: (profile, cancel) async {
              calculations.add(profile);
              if (profile.date.day == 3)
                throw const FormatException('bad chart');
              if (profile.date.day == 5) {
                unawaited(cancel.then((_) => cancelSeen = true));
                return cancelledResult.future;
              }
              return _chart(profile.date.utcMidnight.toIso8601String());
            },
            compare: (a, b, _) async {
              inputs.addAll([a, b]);
              return _comparison;
            },
            summarize: (request, _, _) async {
              onlineCalls++;
              return {};
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _tapAvatar(tester, SynastrySide.b);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, '添加对象'))
            .onPressed,
        isNull,
      );
      await _back(tester);

      await _tapAvatar(tester, SynastrySide.a);
      await _tap(tester, '手动填写 A 方资料');
      await _fillProfile(tester, '1990-06-01');
      await _tap(tester, '确认A 方资料');
      await _tapAvatar(tester, SynastrySide.a);
      expect(find.text('1990-06-01 09:20 · 杭州市'), findsOneWidget);
      await _back(tester);

      await _tapAvatar(tester, SynastrySide.b);
      await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
      await _tap(tester, '添加对象');
      await _fillProfile(tester, '1992-07-02');
      await _tap(tester, '确认B 方资料');
      await _tapAvatar(tester, SynastrySide.b);
      await _tap(tester, '修改 B 方资料');
      expect(
        find.widgetWithText(OutlinedButton, '1992 年 7 月 2 日'),
        findsOneWidget,
      );
      expect(find.widgetWithText(OutlinedButton, '09:20'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, '杭州市'), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '女'))
            .selected,
        isTrue,
      );
      await selectBirthDate(tester, '1992-07-03');
      await _tap(tester, '确认B 方资料');
      expect(find.text('排盘失败，请核对出生资料后重试。'), findsOneWidget);
      expect(
        find.widgetWithText(OutlinedButton, '1992 年 7 月 3 日'),
        findsOneWidget,
      );
      await selectBirthDate(tester, '1992-07-04');
      await _tap(tester, '确认B 方资料');
      await _tapAvatar(tester, SynastrySide.b);
      expect(find.text('1992-07-04 09:20 · 杭州市'), findsOneWidget);
      await _back(tester);

      await _chooseRelationship(tester, '亲情');
      await _tapTarget(tester, _compassStart);
      expect(inputs.map((input) => input['mode']), [
        'manual_subject',
        'manual_subject',
      ]);
      expect(
        (inputs.last['chart'] as Map)['calculatedAt'],
        '1992-07-04T00:00:00.000Z',
      );
      expect(find.text('双人盘面对照'), findsNothing);
      expect(find.text('八字 · 可用'), findsNothing);
      expect(find.text('登录或进入游客体验后生成解读'), findsOneWidget);
      expect(calculations.map((profile) => profile.date.day), [1, 2, 3, 4]);
      expect(onlineCalls, 0);

      await _back(tester);
      await _tapAvatar(tester, SynastrySide.a);
      await _tap(tester, '修改 A 方资料');
      await selectBirthDate(tester, '1990-06-05');
      final confirm = find.text('确认A 方资料');
      await tester.ensureVisible(confirm);
      await tester.pump();
      await tester.tap(confirm);
      await tester.pump();
      expect(find.bySemanticsLabel('正在计算盘面'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(cancelSeen, isTrue);
      cancelledResult.complete(_chart('1990-06-05T00:00:00.000Z'));
      await tester.pumpAndSettle();
      await _tapAvatar(tester, SynastrySide.a);
      expect(find.text('1990-06-01 09:20 · 杭州市'), findsOneWidget);
      expect(find.text('1990-06-05 09:20 · 杭州市'), findsNothing);
      await _back(tester);

      await _tapAvatar(tester, SynastrySide.b);
      await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
      expect(find.text('1992-07-04 09:20 · 杭州市'), findsNothing);
      expect(find.text('双人盘面对照'), findsNothing);
      await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
      await _tap(tester, '添加对象');
      expect(find.widgetWithText(OutlinedButton, '选择出生年月日'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'opens the active guest account archive and keeps interpretation private',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final latest = 'a' * 64;
      final older = 'b' * 64;
      final romance = 'c' * 64;
      final requests = <String>[];
      final contexts = <String?>[];
      final destinations = <AccountDestination>[];
      final account = await _fixtureAccount((request) {
        final path = request.url.path;
        expect(request.method, 'GET');
        expect(request.url.queryParameters['expectedOwnerId'], 'guest-fixture');
        expect(request.url.queryParameters['kind'], 'synastry');
        requests.add(path);
        return switch (path) {
          '/account/reading-history' => _json({
            'entries': [
              _entry(
                latest,
                SynastryEdition.friend.archiveTitleForPair('小满', '林舟'),
              ),
              _entry(
                older,
                SynastryEdition.friend.archiveTitleForPair('若宁', '许川'),
              ),
              _entry(
                romance,
                SynastryEdition.lover.archiveTitleForPair('青禾', '小远'),
              ),
            ],
            'nextCursor': null,
          }),
          '/account/reading-history/latest' => () {
            final context = request.url.queryParameters['contextKey'];
            contexts.add(context);
            return context == null
                ? _json(_archived(latest, '最近'))
                : _json(_archived(older, '匹配'));
          }(),
          _ when path.endsWith(latest) => _json(_archived(latest, '最近')),
          _ when path.endsWith(older) => _json(_archived(older, '早期')),
          _ => throw StateError('Unexpected path $path'),
        };
      });
      expect(account.authorizedSession?.id, 'guest-fixture');
      await tester.pumpWidget(
        MaterialApp(
          builder: _reducedMotion,
          home: AccountSectionLinks(
            open: (destination) async => destinations.add(destination),
            child: SynastryPage(
              loadPlaces: () async => [_place],
              account: account,
              calculate: (profile, _) async =>
                  _chart(profile.date.utcMidnight.toIso8601String()),
              compare: (a, b, _) async => _comparison,
              summarize: (request, isCurrent, cancel) async =>
                  throw StateError('Reading an archive must not send evidence'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('查看最近报告'), findsNothing);
      await tester.tap(find.byTooltip('合盘记录'));
      await tester.pumpAndSettle();
      expect(find.text('合盘记录'), findsOneWidget);
      expect(find.textContaining('小满 & 林舟'), findsOneWidget);
      expect(find.textContaining('青禾 & 小远'), findsOneWidget);
      final first = tester.getTopLeft(find.text('小满 & 林舟'));
      final next = tester.getTopLeft(find.text('若宁 & 许川'));
      expect(first.dy, next.dy);
      expect(first.dx, lessThan(next.dx));

      await tester.tap(find.text('小满 & 林舟'));
      await tester.pump();
      expect(find.byKey(const ValueKey('synastry-book-cover')), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('从合盘存档读取'), findsOneWidget);
      expect(find.text('最近友情正文'), findsOneWidget);
      expect(find.text('读取本人盘面'), findsNothing);
      await _back(tester);

      final categories = find.byKey(
        const PageStorageKey('synastry-history-categories'),
      );
      expect(find.widgetWithText(ChoiceChip, '收藏'), findsNothing);
      final strip = find.byKey(
        const PageStorageKey('synastry-history-filters'),
      );
      List<TabGlyph> filterIcons() => tester
          .widgetList<TabGlyph>(
            find.descendant(of: strip, matching: find.byType(TabGlyph)),
          )
          .toList();
      final icons = filterIcons();
      expect(icons.map((icon) => icon.shape), [
        TabGlyphShape.collection,
        TabGlyphShape.romance,
        TabGlyphShape.friendship,
        TabGlyphShape.family,
        TabGlyphShape.collaboration,
      ]);
      expect(icons.every((icon) => icon.flat), isTrue);
      expect(icons.map((icon) => icon.selectedColor).toSet(), hasLength(5));
      TabGlyphShape highlighted() =>
          filterIcons().singleWhere((icon) => icon.selected).shape;
      expect(highlighted(), TabGlyphShape.collection);
      final all = find.widgetWithText(ChoiceChip, '全部');
      final work = find.widgetWithText(ChoiceChip, '合作');
      expect(tester.widget<ChoiceChip>(all).selected, isTrue);
      final chipX = tester.getCenter(work).dx;
      await tester.drag(
        strip,
        const Offset(-260, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(tester.getCenter(work).dx, lessThan(chipX));
      expect(tester.widget<ChoiceChip>(all).selected, isTrue);
      expect(find.text('小满 & 林舟').hitTestable(), findsOneWidget);
      await tester.tap(work);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(work).selected, isTrue);
      expect(highlighted(), TabGlyphShape.collaboration);
      expect(find.text('小满 & 林舟').hitTestable(), findsNothing);
      await tester.drag(strip, const Offset(260, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(work).selected, isTrue);
      await tester.tap(all);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(all).selected, isTrue);
      await tester.drag(categories, const Offset(-330, 0));
      await tester.pumpAndSettle();
      final romanceFilter = find.widgetWithText(ChoiceChip, '爱情');
      expect(tester.widget<ChoiceChip>(romanceFilter).selected, isTrue);
      expect(highlighted(), TabGlyphShape.romance);
      expect(find.text('小满 & 林舟').hitTestable(), findsNothing);
      expect(find.text('青禾 & 小远').hitTestable(), findsOneWidget);

      await tester.drag(
        categories,
        const Offset(-330, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '友情'))
            .selected,
        isTrue,
      );
      expect(find.text('青禾 & 小远').hitTestable(), findsNothing);
      expect(find.text('若宁 & 许川').hitTestable(), findsOneWidget);

      await tester.drag(categories, const Offset(330, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(romanceFilter).selected, isTrue);
      await tester.tap(find.widgetWithText(ChoiceChip, '友情'));
      await tester.pumpAndSettle();
      expect(find.text('青禾 & 小远'), findsNothing);
      await _tap(tester, '若宁 & 许川');
      final collaboration = find.descendant(
        of: find.byKey(const ValueKey('synastry-report-panel')),
        matching: find.widgetWithText(ChoiceChip, '合作'),
      );
      expect(collaboration, findsOneWidget);
      await tester.ensureVisible(collaboration);
      await tester.tap(collaboration);
      await tester.pumpAndSettle();
      expect(find.text('早期合作正文'), findsOneWidget);
      expect(find.text('最近合作正文'), findsNothing);
      expect(
        requests,
        containsAll([
          '/account/reading-history/latest',
          '/account/reading-history',
          '/account/reading-history/$older',
        ]),
      );
      await _back(tester);
      await _back(tester);
      await _tapAvatar(tester, SynastrySide.a);
      await _tap(tester, '手动填写 A 方资料');
      await _fillProfile(tester, '1990-06-01');
      await _tap(tester, '确认A 方资料');
      await _tapAvatar(tester, SynastrySide.b);
      await _tap(tester, '我已获准使用 B 方资料进行本次合盘');
      await _tap(tester, '添加对象');
      await _fillProfile(tester, '1992-07-02');
      await _tap(tester, '确认B 方资料');
      await _chooseRelationship(tester, '亲情');
      await _tapTarget(tester, _compassStart);
      await _tap(tester, '前往 AI 授权');
      expect(destinations, [accountDestination(AccountSection.aiPermissions)]);
      await _tap(tester, '查看此组合已存解读');
      expect(find.text('从合盘存档读取'), findsOneWidget);
      expect(find.text('匹配亲情正文'), findsOneWidget);
      expect(contexts, [
        null,
        '["1990-06-01T00:00:00.000Z","1992-07-02T00:00:00.000Z"]',
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('confirmed deletion removes a book from search and the shelf', (
    tester,
  ) async {
    final id = 'd' * 64;
    var deleted = false;
    final account = await _fixtureAccount((request) {
      if (request.method == 'DELETE') {
        expect(request.url.path, '/account/reading-history/$id');
        expect(request.url.queryParameters, {
          'expectedOwnerId': 'guest-fixture',
          'kind': 'synastry',
        });
        deleted = true;
        return _json({'deleted': true});
      }
      return _json({
        'entries': [
          if (!deleted)
            _entry(id, SynastryEdition.lover.archiveTitleForPair('青禾', '小远')),
        ],
        'nextCursor': null,
      });
    });
    Future<void> openHistory() async {
      await tester.pumpWidget(
        MaterialApp(
          builder: _reducedMotion,
          home: SynastryPage(
            loadPlaces: () async => [_place],
            account: account,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('合盘记录'));
      await tester.pumpAndSettle();
    }

    final card = find.byKey(ValueKey(id));
    Future<void> menu(String action) async {
      await tester.tap(
        find.descendant(
          of: card.hitTestable(),
          matching: find.byTooltip('合盘记录选项'),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, action);
    }

    await openHistory();
    expect(find.byIcon(Icons.star_border_rounded), findsNothing);
    expect(find.byTooltip('刷新报告'), findsNothing);
    await _tapTarget(tester, find.byTooltip('搜索合盘记录'));
    await tester.enterText(find.byType(TextField), '青禾 小远');
    await tester.pumpAndSettle();
    expect(card.hitTestable(), findsOneWidget);
    await menu('删除合盘记录');
    await _tap(tester, '取消');
    expect(deleted, isFalse);
    expect(card.hitTestable(), findsOneWidget);
    await menu('删除合盘记录');
    await _tap(tester, '删除');
    expect(deleted, isTrue);
    expect(find.text('没有找到匹配的合盘记录。'), findsOneWidget);
    await _back(tester);
    expect(card.hitTestable(), findsNothing);
  });

  testWidgets('a scrolled archive book opens and returns to its own bounds', (
    tester,
  ) async {
    dispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final ids = [for (var i = 0; i < 14; i++) i.toRadixString(16) * 64];
    final target = ids[7];
    final account = await _fixtureAccount((request) {
      if (request.url.path.endsWith(target)) {
        return _json(_archived(target, '便签'));
      }
      return _json({
        'entries': [
          for (var i = 0; i < ids.length; i++) _entry(ids[i], '合盘记录 ${i + 1}'),
        ],
        'nextCursor': null,
      });
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.windows),
        home: SynastryPage(loadPlaces: () async => [_place], account: account),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    final card = find.byKey(ValueKey(target));
    await tester.drag(
      find.byType(CustomScrollView).hitTestable().first,
      const Offset(0, -270),
    );
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(Scrollbar), findsNothing);
    await tester.ensureVisible(card);
    await tester.pump();
    final origin = tester.getRect(card);
    expect(origin.height, greaterThan(origin.width));

    final coverMenu = find.descendant(
      of: card,
      matching: find.byTooltip('合盘记录选项'),
    );
    await tester.tap(coverMenu);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('选择封面照片'), findsOneWidget);
    expect(find.text('设置 A 方头像'), findsNothing);
    expect(find.text('设置 B 方头像'), findsNothing);
    expect(find.text('收藏合盘记录'), findsNothing);
    expect(find.text('删除合盘记录'), findsOneWidget);
    await tester.tapAt(const Offset(5, 6));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final flight = find.byKey(const ValueKey('synastry-archive-card-flight'));
    final cover = find.byKey(const ValueKey('synastry-book-cover'));
    final leaf = find.byKey(const ValueKey('synastry-turning-page'));
    Finder face() => find.byWidget(tester.widget<Transform>(cover).child!);

    // A back action halfway through the turn must allow an immediate reopen.
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 270));
    expect(cover, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(synastryArchiveCloseDuration);
    await tester.pump();
    expect(flight, findsNothing);
    expect(card.hitTestable(), findsOneWidget);

    await tester.tap(card);
    await tester.pump();
    expect(tester.getRect(flight), origin);
    expect(tester.getRect(face()), origin);
    await tester.pump(const Duration(milliseconds: 216));
    final spine = tester.getTopLeft(flight).dx;
    expect(tester.getTopLeft(face()).dx, closeTo(spine, .01));
    expect(
      tester.getTopRight(face()).dx,
      inExclusiveRange(spine, tester.getTopRight(flight).dx),
    );

    await tester.pump(const Duration(milliseconds: 144));
    expect(
      tester.getTopRight(face()).dx,
      lessThan(tester.getTopLeft(flight).dx),
    );
    expect(leaf, findsOneWidget);
    expect(find.byTooltip('关闭合盘报告').hitTestable(), findsNothing);
    final mid = tester.getRect(flight);
    expect(mid.width, inExclusiveRange(origin.width, 374));
    expect(mid.center, isNot(origin.center));
    await tester.pump(synastryArchiveOpenDuration);
    expect(cover, findsNothing);
    expect(leaf, findsNothing);
    expect(find.text('便签亲情正文').hitTestable(), findsOneWidget);
    final panel = tester.getRect(flight);

    await tester.tap(find.byTooltip('关闭合盘报告'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 290));
    expect(leaf, findsOneWidget);
    expect(
      tester.getTopRight(face()).dx,
      lessThan(tester.getTopLeft(flight).dx),
    );
    expect(
      tester.getRect(flight).width,
      inExclusiveRange(origin.width, panel.width),
    );
    await tester.pump(const Duration(milliseconds: 285));
    expect(
      tester.getRect(flight).center,
      within(distance: 1, from: origin.center),
    );
    await tester.pump(synastryArchiveCloseDuration);
    await tester.pump();
    expect(flight, findsNothing);
    expect(tester.getRect(card), origin);
    expect(card.hitTestable(), findsOneWidget);
  });

  testWidgets('searches all saved reports and retries an older cursor', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final cursor = 'd' * 64;
    final older = 'e' * 64;
    final cursors = <String?>[];
    var olderReads = 0;
    final account = await _fixtureAccount((request) {
      expect(request.url.queryParameters['expectedOwnerId'], 'guest-fixture');
      expect(request.url.queryParameters['kind'], 'synastry');
      final path = request.url.path;
      if (path == '/account/reading-history/latest') return _json({}, 404);
      if (path.endsWith(older)) {
        olderReads++;
        return _json(_archived(older, '第二页'));
      }
      expect(path, '/account/reading-history');
      final before = request.url.queryParameters['before'];
      cursors.add(before);
      if (before == null) {
        return _json({
          'entries': [
            _entry('a' * 64, '第一页第一篇'),
            _entry('b' * 64, '第一页第二篇'),
            _entry('c' * 64, '第一页第三篇'),
            _entry(cursor, '第一页第四篇'),
          ],
          'nextCursor': cursor,
        });
      }
      expect(before, cursor);
      if (cursors.length == 2) return _json({}, 503);
      return _json({
        'entries': [_entry(older, '第二页合盘')],
        'nextCursor': null,
      });
    });

    await tester.pumpWidget(
      MaterialApp(
        builder: _reducedMotion,
        home: SynastryPage(loadPlaces: () async => [_place], account: account),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('合盘记录'));
    await tester.pumpAndSettle();
    expect(find.text('第一页第一篇'), findsOneWidget);
    final first = tester.getTopLeft(find.text('第一页第一篇'));
    final next = tester.getTopLeft(find.text('第一页第二篇'));
    expect(first.dy, next.dy);
    expect(first.dx, lessThan(next.dx));
    expect(cursors, [null]);

    await _tapTarget(tester, find.byTooltip('搜索合盘记录'));
    expect(cursors, [null]);
    await tester.enterText(find.byType(TextField), '第二页');
    await tester.pumpAndSettle();
    expect(cursors, [null, cursor]);
    expect(find.text('暂时无法读取报告列表。'), findsOneWidget);
    expect(find.text('第一页第一篇'), findsNothing);
    await _tap(tester, '加载更多');
    expect(cursors, [null, cursor, cursor]);

    await _tap(tester, '第二页合盘');
    expect(find.text('第二页亲情正文'), findsOneWidget);
    expect(olderReads, 1);
    expect(cursors, [null, cursor, cursor]);

    await _back(tester);
    expect(find.text('第二页合盘'), findsOneWidget);
    expect(cursors, [null, cursor, cursor]);
    await tester.enterText(find.byType(TextField), '不存在的姓名');
    await tester.pumpAndSettle();
    expect(find.text('没有找到匹配的合盘记录。'), findsOneWidget);
    expect(find.text('第二页合盘'), findsNothing);
    await _tapTarget(tester, find.byTooltip('清空搜索'));
    expect(find.text('第一页第一篇'), findsOneWidget);
    await _back(tester);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('第一页第一篇'), findsOneWidget);
    expect(cursors, [null, cursor, cursor]);
    expect(tester.takeException(), isNull);
  });

  for (final kind in [
    'B-side consent',
    'AI authorization',
    'archived A account session',
  ]) {
    final revokeAi = kind == 'AI authorization';
    final archiveA = kind == 'archived A account session';
    test('withdrawing $kind aborts the actual model request', () async {
      final requestArrived = Completer<void>();
      final disconnected = Completer<void>();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      Socket? connection;
      addTearDown(() async {
        connection?.destroy();
        await server.close(force: true);
      });
      server.listen((request) async {
        expect(request.method, 'POST');
        expect(request.uri.path, '/synastry/summary');
        expect(
          jsonDecode(await utf8.decoder.bind(request).join()),
          _comparison['summaryRequest'],
        );
        final socket = await request.response.detachSocket(writeHeaders: false);
        connection = socket;
        socket.listen(
          (_) {},
          onDone: () => disconnected.complete(),
          onError: (Object _) {
            if (!disconnected.isCompleted) disconnected.complete();
          },
          cancelOnError: true,
        );
        requestArrived.complete();
      });
      final account = await _fixtureAccount(
        (request) {
          expect(request.method, 'GET');
          return switch (request.url.path) {
            '/account/synastry-chart-snapshots/latest' when archiveA => _json(
              _snapshot(_ownedChart()),
            ),
            '/account/reading-history/latest' => _json(null),
            _ => fail('Unexpected archive request: $request'),
          };
        },
        share: true,
        member: archiveA,
      );
      final controller = SynastryPageController(
        account: account,
        calculate: (profile, _) async =>
            _chart(profile.date.utcMidnight.toIso8601String()),
        compare: (a, b, _) async => _comparison,
        summarize: configureSynastrySummary(
          value: Uri.http('127.0.0.1:' + server.port.toString()).toString(),
        ),
      );
      addTearDown(controller.dispose);
      await _prepareComparison(controller, archiveA: archiveA);
      final response = HttpOverrides.runWithHttpOverrides(
        controller.generateSummary,
        _LoopbackHttpOverrides(),
      );
      await requestArrived.future.timeout(const Duration(seconds: 5));
      if (revokeAi) {
        await account.choose(account.catalog!.ai, _permission, false);
      } else if (archiveA) {
        await account.signOut();
      } else {
        controller.confirmConsent(false);
      }
      await disconnected.future.timeout(const Duration(seconds: 5));
      await response;
      expect(controller.report, isNull);
      expect(controller.needsSave, isFalse);
      expect(controller.busy, isFalse);
      if (revokeAi) {
        expect(controller.result, _comparison);
        expect(controller.needsPermission, isTrue);
      } else if (archiveA) {
        expect(account.authorizedSession, isNull);
      } else {
        expect(controller.b, isNull);
        expect(controller.result, isNull);
      }
    });
  }

  test(
    'reloading archived A discards stale data and rejects invalid projections',
    () async {
      var response = _json(_snapshot(_ownedChart()));
      final account = await _fixtureAccount((request) {
        expect(request.url.path, '/account/synastry-chart-snapshots/latest');
        expect(request.url.queryParameters, {
          'expectedOwnerId': 'member-fixture',
        });
        return response;
      }, member: true);
      var comparisons = 0;
      final controller = SynastryPageController(
        account: account,
        calculate: (profile, _) async =>
            _chart(profile.date.utcMidnight.toIso8601String()),
        compare: (a, b, _) async {
          comparisons++;
          expect(a['mode'], 'account_owner');
          expect(a['chart'], _ownedChart());
          return _comparison;
        },
      );
      addTearDown(controller.dispose);

      await _prepareComparison(controller, archiveA: true);
      expect(controller.ownChartStatus, OwnSynastryChartStatus.available);
      response = _json({}, 403);
      final refresh = controller.readOwnChart();
      expect(controller.a, isNull);
      expect(controller.result, isNull);
      await refresh;
      expect(controller.ownChartStatus, OwnSynastryChartStatus.failed);
      expect(controller.canCompare, isFalse);
      expect(controller.aFromArchive, isFalse);
      expect(controller.b, isNotNull);

      response = _json(_snapshot({..._ownedChart(), 'snapshotId': 'b' * 64}));
      await controller.readOwnChart();
      expect(controller.ownChartStatus, OwnSynastryChartStatus.failed);
      expect(controller.canCompare, isFalse);

      response = _json({
        'status': 'missing_snapshot',
        'archiveId': 'a' * 64,
        'calculatedAt': '2026-10-20T09:00:00.000Z',
      });
      await controller.readOwnChart();
      expect(controller.ownChartStatus, OwnSynastryChartStatus.missingSnapshot);
      expect(controller.a, isNull);

      response = _json(_snapshot({..._ownedChart(), 'timeKnown': false}));
      await controller.readOwnChart();
      expect(controller.ownChartStatus, OwnSynastryChartStatus.unknownTime);
      expect(controller.a, isNull);
      expect(comparisons, 1);

      response = _json(_snapshot(_ownedChart()));
      await controller.readOwnChart();
      expect(controller.ownChartStatus, OwnSynastryChartStatus.available);
      expect(controller.canCompare, isTrue);
    },
  );

  test('an unknown chart version cannot open or generate a report', () async {
    final account = await _fixtureAccount(
      (request) => throw StateError('Unexpected archive request'),
      share: true,
    );
    final controller = SynastryPageController(
      account: account,
      calculate: (profile, _) async => _chart('not-a-date'),
      compare: (a, b, _) async => _comparison,
      summarize: (_, _, _) async => throw StateError('Unexpected model call'),
    );
    addTearDown(controller.dispose);
    await _prepareComparison(controller);
    await controller.restoreComparedReport();
    expect(controller.report, isNull);
    expect(controller.message, '暂时无法确认双方盘面版本，请重新排盘。');
    await controller.generateSummary();
    expect(controller.report, isNull);
    expect(controller.message, '暂时无法确认双方盘面版本，请重新排盘。');
  });
}

const _permission = 'synastry.cloud_interpretation';

class _LoopbackHttpOverrides extends HttpOverrides {}

Future<AccountController> _fixtureAccount(
  FutureOr<http.Response> Function(http.Request) readArchives, {
  bool share = false,
  bool member = false,
}) async {
  Map<String, Object?> agreements(bool shared) => {
    'requiredAccepted': true,
    'permissions': {
      for (final purpose in aiPurposes.keys)
        purpose: shared && purpose == _permission,
    },
  };
  final api = AccountApi(
    JsonHttpClient(
      base: Uri.https('fixture.invalid'),
      client: MockClient(
        (request) async => switch (request.url.path) {
          '/account/session' =>
            member
                ? _json({
                    'user': {'id': 'member-fixture', 'displayName': '测试会员'},
                  })
                : _json({}, 401),
          '/account/auth/logout' => http.Response('', 204),
          '/account/auth/guest' => _json({
            'id': 'guest-fixture',
            'expiresAt': 4102444800000,
          }),
          '/account/auth/capabilities' => _json({}),
          '/account/agreements/catalog' => _json({
            'documents': [
              for (final id in ['privacy', 'terms', 'ai'])
                {
                  'id': id,
                  'title': id,
                  'version': '1',
                  'hash': 'sha',
                  'state': 'preview',
                  'sections': [],
                },
            ],
          }),
          '/account/agreements' => _json(agreements(share)),
          '/account/agreements/permission' => _json(agreements(false)),
          final path
              when path.startsWith('/account/reading-history') ||
                  path.startsWith('/social/') ||
                  path == '/account/synastry-chart-snapshots/latest' =>
            readArchives(request),
          final path => throw StateError('Unexpected path $path'),
        },
      ),
    ),
  );
  final account = AccountController(api, AgreementsApi(api));
  addTearDown(account.dispose);
  await account.initialize();
  return account;
}

Future<void> _prepareComparison(
  SynastryPageController controller, {
  bool archiveA = false,
}) async {
  BirthProfile profile(int day) => BirthProfile(
    date: BirthDate(1990, 6, day),
    time: const BirthTime(hour: 9, minute: 20),
    place: _place,
    gender: BirthGender.female,
  );
  controller.confirmConsent(true);
  if (archiveA) {
    await controller.readOwnChart();
    expect(controller.aFromArchive, isTrue);
  } else {
    expect(await controller.setManual(SynastrySide.a, profile(1)), isTrue);
  }
  expect(await controller.setManual(SynastrySide.b, profile(2)), isTrue);
  await controller.compareCharts();
  expect(controller.result, _comparison);
}

const _comparison = <String, Object?>{
  'comparison': {
    'sections': [
      {
        'system': 'bazi',
        'coverage': 'complete',
        'evidence': [
          {'observation': '八字真实对照事实'},
        ],
      },
    ],
  },
  'summaryRequest': {'rulesVersion': 'fixture', 'facts': []},
};

Map<String, Object?> _chart(String calculatedAt) => {
  'calculatedAt': calculatedAt,
  'bazi': {'status': 'complete'},
  'ziwei': {'status': 'complete'},
  'western': {'status': 'complete'},
};

Map<String, Object?> _ownedChart() => {
  ..._chart('2026-10-20T09:00:00.000Z'),
  'schemaVersion': 1,
  'snapshotId': 'a' * 64,
  'archiveId': 'a' * 64,
  'timeKnown': true,
  'ziwei': {'status': 'unavailable', 'reason': 'calculation_failed'},
};

Map<String, Object?> _snapshot(Map<String, Object?> chart) => {
  'status': 'available',
  'snapshot': chart,
};

Map<String, Object?> _entry(String id, String title) => {
  'id': id,
  'title': title,
  'calculatedAt': '2026-10-20T09:00:00.000Z',
  'savedAt': 1792490400000,
  'kind': 'synastry',
};

Map<String, Object?> _archived(String id, String prefix) => {
  ..._entry(id, '${prefix}合盘'),
  'report': {
    'version': 1,
    'kind': 'synastry',
    'sections': [
      for (final label in ['亲情', '友情', '爱情', '合作'])
        {'title': label, 'body': '$prefix${label}正文'},
    ],
  },
};

http.Response _json(Object? value, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(value)),
  status,
  headers: {'Content-Type': 'application/json; charset=utf-8'},
);

Future<void> _fillProfile(WidgetTester tester, String date) async {
  await selectBirthDate(tester, date);
  final timePicker = tester.element(find.byKey(const ValueKey('选择出生时间')));
  final method = timePicker.uiLabel('知道精确出生时间');
  await openBirthPicker(tester, '选择出生时间');
  await _tap(tester, method);
  await scrollBirthWheel(tester, 0, 9);
  await scrollBirthWheel(tester, 1, 20);
  await confirmBirthPicker(tester);
  await openBirthPicker(tester, '选择出生地点');
  final context = tester.element(find.byType(TextField).last);
  final search = find.widgetWithText(TextField, context.uiLabel('搜索城市'));
  await tester.enterText(search, '杭州');
  await tester.pumpAndSettle();
  await _tap(tester, '杭州市');
  final gender = context.uiLabel('女');
  await confirmBirthPicker(tester);
  await _tap(tester, gender);
}

List<(Offset, double)> _paintedOrbCircles(CustomPainter painter, Size size) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size);
  return [
    for (final call in canvas.invocations.map((call) => call.invocation))
      if (call.memberName == #drawCircle)
        (
          call.positionalArguments[0] as Offset,
          call.positionalArguments[1] as double,
        ),
  ];
}

Finder _avatar(SynastrySide side) => find
    .descendant(
      of: find.byType(SynastryPairHeader),
      matching: find.byType(InkWell),
    )
    .at(side.index);

Future<void> _tapAvatar(WidgetTester tester, SynastrySide side) =>
    _tapTarget(tester, _avatar(side));

Future<void> _tap(WidgetTester tester, String label) =>
    _tapTarget(tester, find.text(label));

Future<void> _chooseRelationship(WidgetTester tester, String label) =>
    _tap(tester, label);

Future<void> _tapTarget(WidgetTester tester, Finder found) async {
  if (found.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      found,
      180,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(found);
  await tester.pumpAndSettle();
  await tester.tap(found);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);
