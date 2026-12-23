import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kPrimaryMouseButton;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/app/app_shell.dart' show JovianShell, JovianViewport;
import '../src/app/main.dart';
import '../src/features/synastry/view/synastry_orb_field.dart';
import '../src/ui/interface_language.dart';
import '../src/ui/tab_dock.dart';
import '../src/ui/glyph_style.dart';
import '../src/ui/liquid_glass.dart' show GlassMotion;
import '../src/ui/tab_lens.dart';
import '../src/ui/theme.dart';
import 'support/birth_picker_fixture.dart';

Finder _tab(JovianTab value) => find.byKey(ValueKey(value));
final _lens = find.byKey(const ValueKey('tab-glass-lens'));

List<Invocation> _flatArtworkCommands(WidgetTester tester, Finder artwork) {
  final render = tester.renderObject<RenderCustomPaint>(artwork);
  final canvas = TestRecordingCanvas();
  render.painter!.paint(canvas, render.size);
  final commands = canvas.invocations.map((entry) => entry.invocation).toList();
  for (final call in commands) {
    expect(call.memberName, isNot(#drawShadow));
    for (final paint in call.positionalArguments.whereType<Paint>()) {
      expect(paint.shader, isNull);
      expect(paint.maskFilter, isNull);
    }
  }
  return commands;
}

// All tabs share an accent, so check the position of the blue fill to tell
// which icon is selected, including before a drag commits its destination.
void _expectBlueTab(WidgetTester tester, Finder artwork, JovianTab tab) {
  final centers = <double>{};
  var center = 0.0;
  for (final call in _flatArtworkCommands(tester, artwork)) {
    if (call.memberName == #translate) {
      final x = call.positionalArguments.first as double;
      if (x > 0) center = x;
    }
    for (final paint in call.positionalArguments.whereType<Paint>()) {
      if (paint.style == PaintingStyle.fill &&
          paint.color.toARGB32() == JovianPastels.dockBlue.toARGB32()) {
        centers.add(center);
      }
    }
  }
  final expected =
      tester.getCenter(_tab(tab)).dx - tester.getTopLeft(artwork).dx;
  expect(centers, hasLength(1), reason: tab.name);
  expect(centers.single, closeTo(expected, 2), reason: tab.name);
}

void main() {
  testWidgets('all five dock selections use flat blue icons and blue labels', (
    tester,
  ) async {
    await tester.pumpWidget(_dockTestApp());
    await tester.pumpAndSettle();
    final artwork = find.byKey(const ValueKey('tab-dock-artwork'));
    for (final tab in JovianTab.values) {
      await tester.tap(_tab(tab));
      await tester.pumpAndSettle();
      _expectBlueTab(tester, artwork, tab);
      final label = find.descendant(
        of: _tab(tab),
        matching: find.byType(RichText),
      );
      expect(
        tester.widget<RichText>(label).text.style?.color?.toARGB32(),
        JovianPastels.dockLabel(Brightness.light).toARGB32(),
      );
    }
  });

  testWidgets('dock sits 4px above the visible bottom with no system inset', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_dockTestApp());
    await tester.pumpAndSettle();
    final surface = find.byKey(const ValueKey('tab-dock-glass-surface'));
    expect(tester.getRect(surface).bottom, 840);
    expect(tester.getSize(find.byType(NavigationBar)).height, 56);
  });
  testWidgets(
    'the main pages and dock move together and support both swipes and taps',
    (tester) async {
      await tester.pumpWidget(_dockTestApp());
      await tester.pumpAndSettle();
      final pages = find.byType(PageView);
      final navigation = find.byType(NavigationBar);
      final lens = find.byKey(const ValueKey('tab-glass-lens'));
      final controller = tester.widget<PageView>(pages).controller!;
      int selected() => tester.widget<NavigationBar>(navigation).selectedIndex;
      Duration? selectionDuration() =>
          tester.widget<NavigationBar>(navigation).animationDuration;
      final width = tester.getSize(pages).width;
      final synastry = find.byKey(const ValueKey('body-synastry'));
      final divination = find.byKey(const ValueKey('body-divination'));
      final initialCenter = tester.getCenter(synastry);

      final swipe = await tester.startGesture(tester.getCenter(pages));
      await swipe.moveBy(Offset(-width * .06, 0));
      await swipe.moveBy(Offset(-width * .6, 0));
      await tester.pump();
      expect(controller.page, inExclusiveRange(1.0, 2.0));
      expect(tester.getCenter(synastry).dx, lessThan(initialCenter.dx));
      expect(tester.getCenter(divination).dx, greaterThan(initialCenter.dx));
      final startLens = tester.getCenter(_tab(JovianTab.synastry));
      final endLens = tester.getCenter(_tab(JovianTab.divination));
      expect(
        tester.getCenter(lens).dx,
        closeTo(Offset.lerp(startLens, endLens, controller.page! - 1)!.dx, 1),
      );
      expect(selected(), JovianTab.synastry.index);
      await swipe.up();
      await tester.pumpAndSettle();
      expect(selected(), JovianTab.divination.index);
      expect(selectionDuration(), tabDockSnapDuration ~/ 2);
      expect(tester.getCenter(divination), initialCenter);

      final mouseSwipe = await tester.startGesture(
        tester.getRect(pages).centerLeft.translate(width * .2, 0),
        kind: PointerDeviceKind.mouse,
        buttons: kPrimaryMouseButton,
      );
      await mouseSwipe.moveBy(Offset(width * .06, 0));
      await mouseSwipe.moveBy(Offset(width * .6, 0));
      await mouseSwipe.up();
      await tester.pumpAndSettle();
      expect(selected(), JovianTab.synastry.index);
      expect(selectionDuration(), tabDockSnapDuration ~/ 2);
      expect(controller.page, JovianTab.synastry.index);

      await tester.tap(_tab(JovianTab.messages));
      await tester.pumpAndSettle();
      expect(selected(), JovianTab.messages.index);
      expect(selectionDuration(), tabDockSnapDuration);
      expect(
        tester.getCenter(find.byKey(const ValueKey('body-messages'))),
        initialCenter,
      );
    },
  );

  testWidgets(
    'vertical scrolling leaves the tray, buttons and selection fixed',
    (tester) async {
      const scrollKey = ValueKey('dock-scroll-list');
      await tester.pumpWidget(
        MaterialApp(
          home: JovianShell(
            initialTab: JovianTab.destiny,
            buildPage: (_, tab, __, ___) => ListView(
              key: scrollKey,
              children: [
                for (var i = 0; i < 40; i++)
                  ListTile(title: Text('${tab.label} $i')),
              ],
            ),
          ),
        ),
      );
      final nav = find.byType(NavigationBar);
      final scroll = find.byKey(scrollKey);
      final glass = find.byKey(const ValueKey('tab-dock-glass-surface'));
      final lens = find.byKey(const ValueKey('tab-glass-lens'));
      // Scrollable content must paint behind the tray, not stop above it.
      expect(
        tester.getRect(scroll).bottom,
        greaterThan(tester.getRect(glass).bottom),
      );
      final initial = [
        for (final item in [glass, nav, lens]) tester.getRect(item),
      ];
      void expectFixed() => expect([
        for (final item in [glass, nav, lens]) tester.getRect(item),
      ], initial);
      expect(tester.getSize(nav).height, 56);
      await tester.drag(scroll, const Offset(0, -260));
      await tester.pumpAndSettle();
      expectFixed();
      await tester.drag(scroll, const Offset(0, 90));
      await tester.pumpAndSettle();
      expect(tester.getSize(nav).height, 56);
      expectFixed();
    },
  );

  test(
    'the displaced outline stays centered vertically and within both edges',
    () {
      const tray = Size(432, 66);
      const resting = Size(76.4, 56);
      final right = tabLensOutline(
        pose: const TabLensPose(500, press: 1, travel: 1),
        tray: tray,
        resting: resting,
      );
      final left = tabLensOutline(
        pose: const TabLensPose(-40, press: 1, travel: -1),
        tray: tray,
        resting: resting,
      );
      final idle = tabLensOutline(
        pose: const TabLensPose(216, press: 1),
        tray: tray,
        resting: resting,
      );
      expect(right.bounds.right, closeTo(430, .01));
      expect(left.bounds.left, closeTo(2, .01));
      expect(right.bounds.center.dy, 33);
      expect(left.bounds.center.dy, 33);
      expect(right.bounds.height, 62);
      expect(left.bounds.height, idle.bounds.height);
      expect(right.bounds.width, greaterThan(idle.bounds.width));
      expect(right.points, isNot(equals(left.points)));
      expect(right.path().getBounds().right, closeTo(right.bounds.width, .01));
    },
  );

  testWidgets('the five tabs keep form state and share the desktop viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 820);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _disableContinuousGuideMotion(tester);
    await tester.pumpWidget(const JovianApp(themeMode: ThemeMode.light));
    await tester.pump();

    final navigation = find.byType(NavigationBar);
    final viewportBackground = find
        .descendant(
          of: find.byType(JovianViewport),
          matching: find.byType(ColoredBox),
        )
        .first;
    expect(
      tester.getSize(navigation).width,
      jovianPageWidth - 2 * tabDockMargin - 10,
    );
    final bar = tester.widget<NavigationBar>(navigation);
    expect(bar.selectedIndex, 0);
    expect(
      bar.destinations.cast<NavigationDestination>().map((item) => item.label),
      ['命理', '合盘', '算事', '消息', '个人中心'],
    );
    final chart = find.descendant(
      of: find.byKey(const ValueKey('destiny-shortcut-switcher')),
      matching: find.text('命理'),
    );
    await tester.ensureVisible(chart);
    await tester.pump();
    await tester.tap(chart);
    await tester.pump();
    final edit = find.widgetWithText(TextButton, '修改信息');
    await tester.ensureVisible(edit);
    await tester.pumpAndSettle();
    await tester.tap(edit);
    await tester.pump();
    final date = find.widgetWithText(OutlinedButton, '2000 年 1 月 1 日');
    await selectBirthDate(tester, '2000-01-01');
    for (final tab in JovianTab.values.skip(1)) {
      await tester.tap(_tab(tab));
      await tester.pumpAndSettle();
      expect(tester.widget<NavigationBar>(navigation).selectedIndex, tab.index);
      if (tab == JovianTab.divination) {
        final input = find.byType(TextFormField);
        final assistant = find.byKey(const ValueKey('guide-assistant-head'));
        expect(find.byTooltip('会话历史'), findsOneWidget);
        expect(input, findsOneWidget);
        final centerX = tester.getCenter(navigation).dx;
        final composer = find.byKey(const ValueKey('guide-composer-row'));
        expect(tester.getCenter(composer).dx, closeTo(centerX, 1));
        expect(tester.getCenter(assistant).dx, closeTo(centerX, 1));
        continue;
      }
      if (tab == JovianTab.synastry) {
        expect(find.byTooltip('合盘记录'), findsOneWidget);
        expect(find.text('邀请好友合盘'), findsOneWidget);
        continue;
      }
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(tab.label),
        ),
        findsOneWidget,
      );
      if (tab == JovianTab.messages) {
        final inboxToolbar = find.ancestor(
          of: find.text(tab.label),
          matching: find.byType(AppBar),
        );
        expect(
          tester.widget<ColoredBox>(viewportBackground).color,
          tester.widget<AppBar>(inboxToolbar).backgroundColor,
        );
      }
    }
    await tester.tap(_tab(JovianTab.destiny));
    await tester.pump(const Duration(milliseconds: 250));
    expect(date, findsOneWidget);
    expect(find.widgetWithText(ListTile, '周期运势'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a direct synastry route paints the entire desktop viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 820);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _disableContinuousGuideMotion(tester);
    await tester.pumpWidget(const JovianApp(initialTab: JovianTab.synastry));
    await tester.pumpAndSettle();

    final field = find.byType(SynastryOrbField);
    expect(tester.getRect(field), const Rect.fromLTWH(0, 0, 1280, 820));
    await tester.tap(_tab(JovianTab.destiny));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(NavigationBar)).width,
      jovianPageWidth - 2 * tabDockMargin - 10,
    );
  });

  testWidgets(
    'dark layout keeps all tabs on a narrow screen and avoids the keyboard',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      _disableContinuousGuideMotion(tester);
      await tester.pumpWidget(
        const JovianApp(
          initialTab: JovianTab.divination,
          themeMode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();
      final nav = find.byType(NavigationBar);
      expect(tester.getSize(nav).width, 320 - 2 * tabDockMargin - 10);
      expect(Theme.of(tester.element(nav)).brightness, Brightness.dark);
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      final glass = find.byKey(const ValueKey('tab-dock-glass-surface'));
      final fill =
          tester.widget<DecoratedBox>(glass).decoration as BoxDecoration;
      expect(fill.gradient, isNull);
      expect(fill.color!.a, lessThan(.4));
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pump();
      expect(nav, findsNothing);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(nav, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('narrow English tabs use the original captions and full names', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [interfaceStringsDelegate],
        theme: jovianTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: JovianShell(
          initialTab: JovianTab.destiny,
          buildPage: (_, tab, __, ___) =>
              Center(child: Text('Screen ${tab.name}')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = find.byType(NavigationBar);
    expect(tester.getSize(bar).height, 56);
    // Shu's resting lens keeps its original 1.36 aspect ratio on narrow screens.
    final slotWidth = tester.getSize(bar).width / 5;
    final width = (slotWidth - 8).clamp(1.0, 56 * 1.36);
    expect(
      tester.getSize(_lens).height,
      closeTo((width / 1.36).clamp(22.0, 56.0), .5),
    );
    final captions = ['Chart', 'Match', 'Reading', 'Messages', 'Profile'];
    final fullNames = [
      'Birth chart',
      'Compatibility',
      'AI reading',
      'Messages',
      'Profile',
    ];
    for (final (index, caption) in captions.indexed) {
      final label = find.text(caption);
      expect(label, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(label);
      final width = paragraph.getMaxIntrinsicWidth(double.infinity);
      expect(paragraph.size.width + .1, greaterThanOrEqualTo(width));

      final destination = _tab(JovianTab.values[index]);
      expect(tester.getSize(destination).width, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(destination).label,
        contains(fullNames[index]),
      );
      expect(
        find.descendant(
          of: destination,
          matching: find.byWidgetPredicate(
            (widget) => widget is Tooltip && widget.message == fullNames[index],
          ),
        ),
        findsOneWidget,
      );
    }

    final focusColor = tester.widget<NavigationBar>(bar).overlayColor!;
    expect(
      focusColor.resolve({WidgetState.focused}),
      isNot(Colors.transparent),
    );
    expect(focusColor.resolve({WidgetState.pressed}), Colors.transparent);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(bar).selectedIndex,
      JovianTab.synastry.index,
    );

    final start = tester.getCenter(_tab(JovianTab.synastry));
    final profile = tester.getCenter(_tab(JovianTab.account));
    final gesture = await tester.startGesture(start);
    await gesture.moveTo(profile);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(bar).selectedIndex,
      JovianTab.account.index,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('one glass surface refracts icons along a touch drag', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.viewPadding = const FakeViewPadding(bottom: 72);
    tester.view.padding = const FakeViewPadding(bottom: 72);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(_dockTestApp());
    await tester.pumpAndSettle();
    final lens = find.byKey(const ValueKey('tab-glass-lens'));
    final rim = find.byKey(const ValueKey('tab-glass-rim'));
    final dockBlur = find.byType(BackdropFilter);
    final artwork = find.byKey(const ValueKey('tab-dock-artwork'));
    final fill = find.descendant(of: lens, matching: find.byType(ColoredBox));
    List<Invocation> artworkCommands() => _flatArtworkCommands(tester, artwork);

    List<Path> iconMasks() => [
      for (final call in artworkCommands())
        if (call.memberName == #clipPath)
          call.positionalArguments.first as Path,
    ];

    ({double pull, double width, double height}) faceTransform() {
      final commands = artworkCommands();
      final exterior = commands.indexWhere(
        (call) => call.memberName == #clipPath,
      );
      final face = commands.indexWhere(
        (call) => call.memberName == #clipPath,
        exterior + 1,
      );
      final normalX =
          commands
                  .skip(exterior + 1)
                  .firstWhere((call) => call.memberName == #translate)
                  .positionalArguments
                  .first
              as double;
      final faceX =
          commands
                  .skip(face + 1)
                  .firstWhere((call) => call.memberName == #translate)
                  .positionalArguments
                  .first
              as double;
      expect(faceX, closeTo(normalX, .001));
      final origin = tester.getTopLeft(artwork).dx;
      final centers = JovianTab.values.map(
        (tab) => tester.getCenter(_tab(tab)).dx - origin,
      );
      final slot = centers.reduce(
        (a, b) => (a - faceX).abs() < (b - faceX).abs() ? a : b,
      );
      final scale = commands
          .skip(face + 1)
          .firstWhere((call) => call.memberName == #scale)
          .positionalArguments;
      return (
        pull: faceX - slot,
        width: scale[0] as double,
        height: scale[1] as double,
      );
    }

    expect(find.byType(GlassMotion), findsNothing);
    expect(iconMasks(), isEmpty);
    expect(dockBlur, findsOneWidget);
    expect(find.ancestor(of: lens, matching: dockBlur), findsOneWidget);
    final restingTint = tester.widget<ColoredBox>(fill).color;
    expect(restingTint.a, closeTo(.07, .003));
    final resting = tester.getRect(lens);
    expect(resting.width / resting.height, closeTo(1.36, 0.02));
    final tray = find.ancestor(of: dockBlur, matching: find.byType(ClipRRect));
    expect(tester.getRect(tray).bottom, 640 - 24);
    final start = tester.getCenter(_tab(JovianTab.synastry));
    final target = tester.getCenter(_tab(JovianTab.messages));
    final pages = tester.widget<PageView>(find.byType(PageView)).controller!;
    final gesture = await tester.startGesture(start);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(dockBlur, findsOneWidget);
    expect(rim, findsOneWidget);
    final pressed = tester.getRect(lens);
    final fullLift = (resting.height + 20).clamp(
      resting.height,
      tester.getSize(tray).height - 4,
    );
    expect(pressed.height, closeTo(fullLift, .01));
    expect(tester.widget<ColoredBox>(fill).color.a, 0);
    expect(faceTransform(), (pull: 0.0, width: 1.0, height: 1.0));
    expect(tester.getRect(tray).contains(pressed.topLeft), isTrue);
    expect(tester.getRect(tray).contains(pressed.bottomRight), isTrue);
    await gesture.moveTo(start.translate(0, -55));
    await tester.pump();
    expect(tester.getRect(lens), pressed);
    final between = Offset.lerp(start, target, .25)!;
    await gesture.moveTo(between.translate(0, -50));
    await tester.pump();
    final right = faceTransform();
    expect(right.pull, greaterThan(.6));
    expect(right.width, inExclusiveRange(1.05, 1.121));
    expect(right.height, 1);
    await tester.pump(const Duration(milliseconds: 72));
    expect(faceTransform().pull, inExclusiveRange(0, right.pull));
    await tester.pump(const Duration(milliseconds: 128));
    expect(faceTransform(), (pull: 0.0, width: 1.0, height: 1.0));
    expect(pages.page, closeTo(1.5, .02));
    final masksBetweenTabs = iconMasks();
    expect(tester.widget<ColoredBox>(fill).color.a, 0);
    // Each passing icon has one outline and one matching flat fill.
    expect(masksBetweenTabs, hasLength(4));
    // The leading edge splits the receiving icon into a coloured portion and
    // an outline. The trailing edge clears the original icon the same way.
    final origin = tester.getTopLeft(artwork);
    final next = tester.getCenter(_tab(JovianTab.divination)) - origin;
    final previous = start - origin;
    for (final (exterior, point, direction) in [
      (masksBetweenTabs[0], previous, 1.0),
      (masksBetweenTabs[2], next, -1.0),
    ]) {
      expect(exterior.contains(point.translate(10 * direction, -6)), isFalse);
      expect(exterior.contains(point.translate(-10 * direction, -6)), isTrue);
    }
    await gesture.moveTo(Offset.lerp(start, target, .5)!.translate(0, -50));
    await tester.pump();
    _expectBlueTab(tester, artwork, JovianTab.divination);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      JovianTab.synastry.index,
    );
    await gesture.moveTo(target.translate(0, -50));
    await tester.pump();
    expect(dockBlur, findsOneWidget);
    expect(tester.widget<ColoredBox>(fill).color.a, 0);
    _expectBlueTab(tester, artwork, JovianTab.messages);
    final artworkLeft = tester.getTopLeft(artwork).dx;
    final lensFace = iconMasks()[1].getBounds();
    expect(lensFace.center.dx + artworkLeft, closeTo(target.dx, 1));
    expect(tester.getCenter(lens).dx, closeTo(target.dx, 1));
    expect(tester.getCenter(lens).dy, pressed.center.dy);
    expect(
      tester.getSize(lens).height,
      inInclusiveRange(resting.height, pressed.height),
    );
    await gesture.moveTo(between.translate(0, -50));
    await tester.pump();
    final left = faceTransform();
    expect(left.pull, lessThan(-.6));
    expect(left.width, inExclusiveRange(1.05, 1.121));
    expect(left.height, 1);
    await gesture.moveTo(target.translate(0, -50));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(tester.getSize(lens).height, closeTo(pressed.height, .01));
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      JovianTab.synastry.index,
    );
    await gesture.up();
    await tester.pump();
    final messageBody = find.byKey(const ValueKey('body-messages'));
    expect(TickerMode.valuesOf(tester.element(messageBody)).enabled, isTrue);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      JovianTab.messages.index,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<ColoredBox>(fill).color, restingTint);
    expect(iconMasks(), isEmpty);
    _expectBlueTab(tester, artwork, JovianTab.messages);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      JovianTab.messages.index,
    );
    final firstTouch = await tester.startGesture(target, pointer: 41);
    await firstTouch.moveTo(start);
    await tester.pump();
    final secondTouch = await tester.startGesture(
      const Offset(25, 215),
      pointer: 42,
    );
    await firstTouch.up();
    await secondTouch.up();
    await tester.pumpAndSettle();
    expect(pages.page, JovianTab.messages.index);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      JovianTab.messages.index,
    );
    expect(dockBlur, findsOneWidget);
    expect(tester.getSize(lens).height, closeTo(resting.height, 0.01));

    final interrupted = await tester.startGesture(target);
    await interrupted.moveTo(start);
    await tester.pump();
    await interrupted.cancel();
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      JovianTab.messages.index,
    );
    await tester.tap(_tab(JovianTab.synastry));
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      JovianTab.synastry.index,
    );
  });

  testWidgets('a touch still activates a destination after the pressed frame', (
    tester,
  ) async {
    await tester.pumpWidget(_dockTestApp());
    await tester.pumpAndSettle();
    final navigation = find.byType(NavigationBar);
    final press = await tester.startGesture(
      tester.getCenter(_tab(JovianTab.messages)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(
      tester.widget<NavigationBar>(navigation).selectedIndex,
      JovianTab.synastry.index,
    );
    await press.up();
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(navigation).selectedIndex,
      JovianTab.messages.index,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('back-to-back taps keep the most recent route before a frame', (
    tester,
  ) async {
    _disableContinuousGuideMotion(tester);
    await tester.pumpWidget(const JovianApp(initialTab: JovianTab.divination));
    await tester.pumpAndSettle();
    await tester.tap(_tab(JovianTab.messages));
    await tester.tap(_tab(JovianTab.divination));
    await tester.pumpAndSettle();
    final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(nav.selectedIndex, JovianTab.divination.index);
    expect(find.byTooltip('会话历史'), findsOneWidget);
    expect(
      tester.getCenter(_lens).dx,
      closeTo(tester.getCenter(_tab(JovianTab.divination)).dx, 1),
    );
  });

  for (final (platform, bottom, gestures) in const [
    (TargetPlatform.iOS, 34.0, 0.0),
    (TargetPlatform.android, 0.0, 24.0),
    (TargetPlatform.android, 48.0, 0.0),
  ]) {
    testWidgets(
      '${platform.name} dock respects a ${bottom + gestures}px system inset',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        tester.view.viewPadding = FakeViewPadding(bottom: bottom);
        tester.view.padding = FakeViewPadding(bottom: bottom);
        tester.view.systemGestureInsets = FakeViewPadding(bottom: gestures);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetViewPadding);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetSystemGestureInsets);
        _disableContinuousGuideMotion(tester);
        await tester.pumpWidget(
          MaterialApp(
            theme: jovianTheme(Brightness.light).copyWith(platform: platform),
            home: JovianShell(
              initialTab: JovianTab.destiny,
              buildPage: (_, tab, _, _) => Center(child: Text(tab.label)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final surface = find.byKey(const ValueKey('tab-dock-glass-surface'));
        expect(tester.getRect(surface).bottom, 640 - bottom - gestures);
        for (final tab in JovianTab.values) {
          expect(tester.getSize(_tab(tab)).width, greaterThanOrEqualTo(48));
          expect(tester.getSize(_tab(tab)).height, greaterThanOrEqualTo(48));
        }
        await tester.tap(_tab(JovianTab.messages));
        await tester.pump();
        expect(
          tester.getCenter(_lens).dx,
          closeTo(tester.getCenter(_tab(JovianTab.messages)).dx, 1),
        );
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .animationDuration,
          Duration.zero,
        );
      },
    );
  }

  for (final nativePlatform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('${nativePlatform.name} status bar follows effective theme', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = nativePlatform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      addTearDown(tester.view.resetViewPadding);
      addTearDown(tester.view.resetPadding);
      _disableContinuousGuideMotion(tester);
      final dispatcher = tester.binding.platformDispatcher;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);

      void expectStatusBar(Brightness background, {Color? color}) {
        final style = SystemChrome.latestStyle!;
        expect(style.statusBarBrightness, background);
        expect(
          style.statusBarIconBrightness,
          background == Brightness.light ? Brightness.dark : Brightness.light,
        );
        expect(style.statusBarColor, color);
        if (nativePlatform == TargetPlatform.android) {
          expect(
            style.systemNavigationBarColor,
            jovianTheme(background).scaffoldBackgroundColor,
          );
          expect(
            style.systemNavigationBarIconBrightness,
            style.statusBarIconBrightness,
          );
          expect(style.systemNavigationBarContrastEnforced, isFalse);
        } else {
          expect(style.systemNavigationBarColor, isNull);
          expect(style.systemNavigationBarIconBrightness, isNull);
        }
      }

      dispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpWidget(
        const JovianApp(initialTab: JovianTab.divination),
      );
      await tester.pumpAndSettle();
      expectStatusBar(Brightness.dark);

      dispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expectStatusBar(Brightness.light);
      await tester.tap(_tab(JovianTab.synastry));
      await tester.pumpAndSettle();
      expectStatusBar(Brightness.light, color: Colors.transparent);

      await tester.pumpWidget(
        const JovianApp(
          key: ValueKey('dark-synastry'),
          initialTab: JovianTab.synastry,
          themeMode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();
      expectStatusBar(Brightness.dark, color: Colors.transparent);
    });
  }

  testWidgets('small touch movement still switches tabs on release', (
    tester,
  ) async {
    await tester.pumpWidget(_dockTestApp());
    await tester.pumpAndSettle();
    final pages = tester.widget<PageView>(find.byType(PageView)).controller!;
    final destination = tester.getCenter(_tab(JovianTab.messages));

    final vertical = await tester.startGesture(destination);
    await vertical.moveBy(const Offset(20, -30));
    await tester.pump();
    expect(pages.page, JovianTab.synastry.index);
    await vertical.up();
    await tester.pumpAndSettle();
    expect(pages.page, JovianTab.synastry.index);

    final tap = await tester.startGesture(destination);
    await tap.moveBy(const Offset(9, 3));
    await tester.pump();
    expect(pages.page, JovianTab.synastry.index);
    await tap.up();
    await tester.pump();
    expect(pages.page, JovianTab.messages.index);
  });

  testWidgets('an unconfirmed dock drag restores the active page', (
    tester,
  ) async {
    final selections = <JovianTab>[];
    await tester.pumpWidget(_dockTestApp(onTabSelected: selections.add));
    await tester.pumpAndSettle();
    final pages = tester.widget<PageView>(find.byType(PageView)).controller!;
    final drag = await tester.startGesture(
      tester.getCenter(_tab(JovianTab.synastry)),
    );
    await drag.moveTo(tester.getCenter(_tab(JovianTab.messages)));
    await tester.pump();
    expect(pages.page, closeTo(JovianTab.messages.index, .02));
    await drag.up();
    await tester.pumpAndSettle();
    expect(selections, [JovianTab.messages]);
    expect(pages.page, JovianTab.synastry.index);
    expect(
      find.byKey(const ValueKey('body-synastry')).hitTestable(),
      findsOneWidget,
    );
  });
}

Widget _dockTestApp({ValueChanged<JovianTab>? onTabSelected}) => MaterialApp(
  theme: jovianTheme(Brightness.light),
  home: JovianShell(
    initialTab: JovianTab.synastry,
    onTabSelected: onTabSelected,
    buildPage: (_, tab, _, _) => SizedBox.expand(
      child: Center(key: ValueKey('body-${tab.name}'), child: Text(tab.label)),
    ),
  ),
);

void _disableContinuousGuideMotion(WidgetTester tester) {
  final dispatcher = tester.binding.platformDispatcher;
  dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
    disableAnimations: true,
  );
  addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
}
