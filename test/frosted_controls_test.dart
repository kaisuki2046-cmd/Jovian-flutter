import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/synastry/view/synastry_action_panel.dart';
import '../src/ui/frosted_glass.dart';
import '../src/ui/theme.dart';
import '../src/ui/liquid_thumb.dart';
import '../src/ui/liquid_glass.dart';

void main() {
  testWidgets(
    'control glass defines pale backgrounds and preserves underlying hues',
    (tester) async {
      const key = ValueKey('control-glass-colour-sample');
      const colours = [Colors.white, Color(0xfff4d0a3), Color(0xff243b54)];
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.light),
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final colour in colours)
                      ColoredBox(
                        color: colour,
                        child: const SizedBox(
                          width: 112,
                          height: 100,
                          child: Center(
                            child: FrostedGlass.control(
                              child: SizedBox(width: 88, height: 48),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          Color at(int x, int y) {
            final offset = (y * image.width + x) * 4;
            return Color.fromARGB(
              bytes.getUint8(offset + 3),
              bytes.getUint8(offset),
              bytes.getUint8(offset + 1),
              bytes.getUint8(offset + 2),
            );
          }

          // The white control should be clearly distinct from blank white space.
          final whiteOutside = at(56, 5);
          final whiteInside = at(56, 50);
          expect(whiteOutside.r - whiteInside.r, greaterThan(.055));
          expect(whiteInside.r, greaterThan(.83));
          // Colour still comes from the actual background, not a fixed grey fill.
          final pastelInside = at(168, 50);
          expect(pastelInside.r - pastelInside.b, greaterThan(.15));
          final darkOutside = at(280, 5);
          final darkInside = at(280, 50);
          expect(darkInside.b - darkInside.r, greaterThan(.10));
          expect(darkInside.r, greaterThan(darkOutside.r));
        } finally {
          image.dispose();
        }
      });
      expect(tester.takeException(), isNull);
    },
  );

  test('shared frosted faces preserve colour from the real backdrop', () {
    const radius = BorderRadius.all(Radius.circular(999));
    final light = frostedGlassDecoration(dark: false, borderRadius: radius);
    final dark = frostedGlassDecoration(dark: true, borderRadius: radius);
    final soft = frostedGlassDecoration(
      dark: true,
      borderRadius: radius,
      softBackdrop: true,
    );
    expect(light.color!.a, lessThan(.18));
    expect(dark.color!.a, lessThan(.5));
    expect(soft.color!.a, lessThan(.35));
    expect(light.gradient, isNull);
    expect(dark.gradient, isNull);
  });

  test(
    'round and wide glass thumbs have one continuous fill without a rim',
    () {
      for (final dark in [false, true]) {
        for (final width in [26.0, 94.0]) {
          for (final lift in [0.0, .5, 1.0]) {
            final box = Rect.fromLTWH(0, 0, width, 26);
            final canvas = TestRecordingCanvas();
            paintLiquidGlass(
              canvas,
              box,
              liquidCapsule(box),
              dark: dark,
              lift: lift,
            );
            final call = canvas.invocations.single.invocation;
            expect(call.memberName, #drawPath);
            final paint = call.positionalArguments.last as Paint;
            expect(paint.style, PaintingStyle.fill);
            expect(paint.maskFilter, isNull);
          }
        }
      }
    },
  );

  testWidgets(
    'slider and switch retain glass before, during and after movement',
    (tester) async {
      double value = .5;
      bool enabled = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.light),
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: StatefulBuilder(
                builder: (context, refresh) => Column(
                  children: [
                    SlidingThumb(
                      child: Slider(
                        value: value,
                        onChanged: (v) => refresh(() => value = v),
                      ),
                    ),
                    SlidingSwitchTile(
                      title: const Text('测试开关'),
                      value: enabled,
                      onChanged: (v) => refresh(() => enabled = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final slider = find.byType(Slider);
      SliderComponentShape? shape() =>
          SliderTheme.of(tester.element(slider)).thumbShape;
      SwitchListTile tile() => tester.widget(find.byType(SwitchListTile));
      expect(shape(), isA<LiquidSliderThumb>());
      expect(tile().activeThumbImage, isA<LiquidSwitchThumb>());
      final drag = await tester.startGesture(tester.getCenter(slider));
      await drag.moveBy(const Offset(64, 0));
      await tester.pump();
      expect(shape(), isA<LiquidSliderThumb>());
      await tester.pump(const Duration(milliseconds: 180));
      expect(shape(), isA<LiquidSliderThumb>());
      await drag.up();
      await tester.pumpAndSettle();
      expect(value, greaterThan(.5));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(tile().activeThumbImage, isA<LiquidSwitchThumb>());
      await tester.pumpAndSettle();
      expect(enabled, isTrue);
      expect(tile().activeThumbImage, isA<LiquidSwitchThumb>());
      expect(tile().inactiveThumbImage, isA<LiquidSwitchThumb>());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tab indicators keep their glass at rest', (tester) async {
    const resting = BoxDecoration(color: Colors.amber);
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultTabController(
          length: 2,
          child: Scaffold(
            body: SlidingTabs(
              builder: (moving) => TabBar(
                indicator: moving ? const LiquidIndicator(false) : resting,
                tabs: const [
                  Tab(text: '甲'),
                  Tab(text: '乙'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    Decoration? indicator() =>
        tester.widget<TabBar>(find.byType(TabBar)).indicator;
    expect(indicator(), isA<LiquidIndicator>());
    await tester.tap(find.text('乙'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(indicator(), isA<LiquidIndicator>());
    await tester.pumpAndSettle();
    expect(indicator(), isA<LiquidIndicator>());
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'glass controls support large text and reduced motion ($brightness)',
      (tester) async {
        double position = .5;
        bool toggle = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: jovianTheme(brightness),
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(
                  textScaler: TextScaler.linear(1.6),
                  disableAnimations: true,
                ),
                child: SizedBox(
                  width: 320,
                  child: StatefulBuilder(
                    builder: (context, refresh) => Column(
                      children: [
                        LiquidSegments(
                          position: .45,
                          restingColor: Colors.amber,
                          count: 2,
                          thumbKey: const ValueKey('lens'),
                          child: const SizedBox(height: 48, width: 310),
                        ),
                        SlidingThumb(
                          child: Slider(
                            value: position,
                            onChanged: (v) => refresh(() => position = v),
                          ),
                        ),
                        SlidingSwitchTile(
                          title: const Text('允许其他用户找到我'),
                          value: toggle,
                          onChanged: (v) => refresh(() => toggle = v),
                        ),
                        FrostedChip(
                          child: ChoiceChip(
                            label: const Text('选择关系'),
                            selected: toggle,
                            onSelected: (v) => refresh(() => toggle = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(LiquidRefraction), findsNothing);
        expect(
          SliderTheme.of(tester.element(find.byType(Slider))).thumbShape,
          isA<LiquidSliderThumb>(),
        );
        await tester.drag(find.byType(Slider), const Offset(84, 0));
        await tester.pumpAndSettle();
        expect(position, greaterThan(.5));
        await tester.tap(find.byType(SwitchListTile));
        await tester.pumpAndSettle();
        expect(toggle, isTrue);
        await tester.tap(find.byType(ChoiceChip));
        await tester.pumpAndSettle();
        expect(toggle, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets('system actions share one glass face each ($brightness)', (
      tester,
    ) async {
      var taps = 0;
      void press() => taps++;
      final actions = <Widget>[
        IconButton(onPressed: press, icon: const Icon(Icons.history_rounded)),
        TextButton(onPressed: press, child: const Text('取消')),
        OutlinedButton(onPressed: press, child: const Text('上一步')),
        FilledButton(onPressed: press, child: const Text('确定')),
        SynastryModeButton(playful: false, onPressed: press),
        SynastryInviteButton(onPressed: press),
        const IconButton(onPressed: null, icon: Icon(Icons.close)),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(brightness),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.4)),
              child: SizedBox(width: 320, child: Column(children: actions)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      for (final action in actions) {
        final button = find.byWidget(action);
        final blur = find.descendant(
          of: button,
          matching: find.byType(BackdropFilter),
        );
        expect(blur, findsOneWidget);
        final filter = tester.widget<BackdropFilter>(blur);
        final clear =
            action is SynastryInviteButton || action is SynastryModeButton;
        expect(
          filter.filter,
          clear
              ? frostedGlassBlur
              : frostedControlBlur(brightness == Brightness.dark),
        );
        final box = (filter.child! as DecoratedBox).decoration as BoxDecoration;
        expect(
          box,
          frostedGlassDecoration(
            dark: brightness == Brightness.dark,
            control: !clear,
            borderRadius: box.borderRadius! as BorderRadius,
          ),
        );
        expect(box.gradient, isNull);
        expect(
          tester
              .widget<FrostedGlass>(
                find.descendant(
                  of: button,
                  matching: find.byType(FrostedGlass),
                ),
              )
              .hasShadow,
          isFalse,
        );
        expect(tester.getCenter(blur), tester.getCenter(button));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
        if (action is IconButton) {
          expect(tester.getSize(blur), const Size.square(32));
        }
        await mouse.moveTo(tester.getCenter(button));
        await tester.pumpAndSettle();
        final ink = tester.widget<InkWell>(
          find.descendant(of: button, matching: find.byType(InkWell)),
        );
        for (final state in [WidgetState.hovered, WidgetState.pressed]) {
          expect(ink.overlayColor?.resolve({state}), Colors.transparent);
        }
        final highlight = find.descendant(
          of: blur,
          matching: find.byType(ColoredBox),
        );
        expect(
          tester.getRect(blur).contains(tester.getCenter(highlight)),
          isTrue,
        );
        expect(
          tester.getSize(highlight).width,
          lessThanOrEqualTo(tester.getSize(blur).width),
        );
        expect(
          tester.getSize(highlight).height,
          lessThanOrEqualTo(tester.getSize(blur).height),
        );
        expect(
          tester.widget<ColoredBox>(highlight).color.a > 0,
          action != actions.last,
        );
        await tester.tap(button);
        await tester.pumpAndSettle();
      }
      expect(taps, actions.length - 1);
      expect(tester.takeException(), isNull);
    });
  }
}
