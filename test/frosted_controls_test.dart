import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/synastry/view/synastry_action_panel.dart';
import '../src/ui/frosted_glass.dart';
import '../src/ui/theme.dart';
import '../src/ui/liquid_thumb.dart';
import '../src/ui/liquid_glass.dart';

void main() {
  testWidgets(
    'slider and switch use their native thumbs again after movement',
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
      expect(shape(), isNot(isA<LiquidSliderThumb>()));
      expect(tile().activeThumbImage, isNull);
      final drag = await tester.startGesture(tester.getCenter(slider));
      await drag.moveBy(const Offset(64, 0));
      await tester.pump();
      expect(shape(), isA<LiquidSliderThumb>());
      await tester.pump(const Duration(milliseconds: 180));
      expect(shape(), isNot(isA<LiquidSliderThumb>()));
      await drag.up();
      await tester.pumpAndSettle();
      expect(value, greaterThan(.5));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(tile().activeThumbImage, isA<LiquidSwitchThumb>());
      await tester.pumpAndSettle();
      expect(enabled, isTrue);
      expect(tile().activeThumbImage, isNull);
      expect(tile().inactiveThumbImage, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tab indicators go back to their original decoration at rest', (
    tester,
  ) async {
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
    expect(indicator(), resting);
    await tester.tap(find.text('乙'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(indicator(), isA<LiquidIndicator>());
    await tester.pumpAndSettle();
    expect(indicator(), resting);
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
                          resting: const BoxDecoration(color: Colors.amber),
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
          isNot(isA<LiquidSliderThumb>()),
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
      for (final action in actions) {
        final button = find.byWidget(action);
        final blur = find.descendant(
          of: button,
          matching: find.byType(BackdropFilter),
        );
        expect(blur, findsOneWidget);
        final filter = tester.widget<BackdropFilter>(blur);
        expect(filter.filter, frostedGlassBlur);
        final box = (filter.child! as DecoratedBox).decoration as BoxDecoration;
        expect(box.gradient, isA<LinearGradient>());
        expect(box.gradient!.colors.map((c) => c.a), everyElement(lessThan(1)));
        expect(tester.getCenter(blur), tester.getCenter(button));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
        if (action is IconButton) {
          expect(tester.getSize(blur), const Size.square(32));
        }
        await tester.tap(button);
        await tester.pumpAndSettle();
      }
      expect(taps, actions.length - 1);
      expect(tester.takeException(), isNull);
    });
  }
}
