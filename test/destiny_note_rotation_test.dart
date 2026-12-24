import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/destiny/view/destiny_dashboard.dart';
import '../src/ui/theme.dart';
import '../src/features/fortune/model/fortune_note_content.dart';
import '../src/features/fortune/view/fortune_note_sheet.dart';
import '../src/features/fortune/view/fortune_page.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Finder icon(FortuneNoteTopic topic) =>
      find.byKey(ValueKey(('fortune-topic-icon', topic)));

  testWidgets(
    'daily title and topic icons keep the two existing section buttons',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 720);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _mount(tester, active: false);
      expect(find.text('今日运势'), findsOneWidget);
      for (final topic in FortuneNoteTopic.values) {
        final button = find.ancestor(
          of: icon(topic),
          matching: find.byType(TextButton),
        );
        expect(
          tester.getCenter(find.text('今日运势')).dy,
          lessThan(tester.getCenter(button).dy),
        );
        expect(tester.getSize(button).width, greaterThanOrEqualTo(44));
        expect(
          find.descendant(of: button, matching: find.byType(BackdropFilter)),
          findsNothing,
        );
      }
      final strip = find.byKey(const ValueKey('destiny-shortcut-switcher'));
      final topics = tester.getRect(
        find.ancestor(
          of: icon(FortuneNoteTopic.daily),
          matching: find.byType(TextButton),
        ),
      );
      final paper = tester.getRect(_front);
      final above = topics.top - tester.getRect(find.text('今日运势')).bottom;
      final below = paper.top - topics.bottom;
      expect(above, closeTo(below, .01));
      expect(below, closeTo(26, .01));
      final setup = find.byKey(const ValueKey('destiny-widget-setup'));
      final sheets = find.byType(FortuneNotePaper);
      final lowestCorner = [
        for (var i = 0; i < sheets.evaluate().length; i++) ...[
          tester.getBottomLeft(sheets.at(i)).dy,
          tester.getBottomRight(sheets.at(i)).dy,
        ],
      ].reduce((a, b) => a > b ? a : b);
      expect(lowestCorner, greaterThan(paper.bottom));
      final status = tester.getRect(
        find.byKey(const ValueKey('destiny-set-status')),
      );
      final widgetSetup = tester.getRect(setup);
      expect(status.top - lowestCorner, closeTo(below, .01));
      expect(status.size, widgetSetup.size);
      expect(status.top, widgetSetup.top);
      expect(status.right, lessThan(widgetSetup.left));
      expect(
        (status.left + widgetSetup.right) / 2,
        closeTo(paper.center.dx, .01),
      );
      expect(
        tester.getRect(strip).top - widgetSetup.bottom,
        closeTo(below, .01),
      );
      final buttons = find.descendant(
        of: strip,
        matching: find.byType(FilledButton),
      );
      expect(buttons, findsNWidgets(2));
      expect(tester.getSize(buttons.first), tester.getSize(buttons.last));
      expect(tester.getSize(buttons.first).height, greaterThanOrEqualTo(48));
      final track = tester.widget<DecoratedBox>(
        find.descendant(of: strip, matching: find.byType(DecoratedBox)).first,
      );
      expect(
        (track.decoration as BoxDecoration).color,
        const Color(0x99ffffff),
      );
      expect(find.byKey(const ValueKey('chart-body')), findsOneWidget);
      for (final (i, label) in ['命理', '运势', '命理'].indexed) {
        final button = find.descendant(of: strip, matching: find.text(label));
        await tester.ensureVisible(button);
        if (i > 0) await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          find.byKey(ValueKey(label == '命理' ? 'chart-body' : 'fortune-body')),
          findsOneWidget,
        );
        final selected = tester.widget<FilledButton>(
          find.ancestor(of: button, matching: find.byType(FilledButton)),
        );
        final style = selected.style!;
        expect(DefaultTextStyle.of(tester.element(button)).style.fontSize, 16);
        expect(style.backgroundColor!.resolve({}), const Color(0xffd3e6f5));
        expect(style.foregroundColor!.resolve({}), const Color(0xff3b5d78));
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('only the selected note icon has colour, even without motion', (
    tester,
  ) async {
    await _mount(tester, reduceMotion: true);
    final baseline = tester.getCenter(icon(FortuneNoteTopic.daily)).dy;
    for (final selected in FortuneNoteTopic.values) {
      await tester.tap(icon(selected));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      expect(tester.getCenter(icon(selected)).dy, closeTo(baseline, .01));
      await tester.pumpAndSettle();
      _expectTopic(tester, selected);
      for (final topic in FortuneNoteTopic.values) {
        final glyph = tester.widget<CustomPaint>(icon(topic));
        final canvas = TestRecordingCanvas();
        glyph.painter!.paint(canvas, glyph.size);
        expect(
          canvas.invocations.any(
            (call) => call.invocation.memberName == #drawShadow,
          ),
          isFalse,
        );
        final paints = canvas.invocations.expand(
          (call) => call.invocation.positionalArguments.whereType<Paint>(),
        );
        expect(
          paints.every(
            (paint) => paint.shader == null && paint.maskFilter == null,
          ),
          isTrue,
          reason: topic.name,
        );
        final colors = paints.map((paint) => paint.color.toARGB32()).toSet();
        if (topic == selected) {
          expect(colors.length, greaterThanOrEqualTo(2));
        } else {
          expect(colors, hasLength(1));
          expect(
            paints.any((paint) => paint.style == PaintingStyle.stroke),
            isTrue,
          );
        }
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tap, retap and swipe lift only the target icon once', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _mount(tester);
    Finder dot(FortuneNoteTopic topic) =>
        find.byKey(ValueKey(('fortune-topic-dot', topic)));
    final baseline = tester.getCenter(icon(FortuneNoteTopic.daily)).dy;
    final dotY = tester.getCenter(dot(FortuneNoteTopic.daily)).dy;
    Future<void> expectJump(FortuneNoteTopic target) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      for (final topic in FortuneNoteTopic.values) {
        final center = tester.getCenter(icon(topic));
        final marker = tester.getCenter(dot(topic));
        expect(center.dx, closeTo(marker.dx, .01));
        expect(center.dy, closeTo(baseline - (topic == target ? 6 : 0), .1));
        expect(marker.dy, closeTo(dotY, .01));
      }
      await tester.pump(const Duration(milliseconds: 180));
      expect(tester.getCenter(icon(target)).dy, closeTo(baseline, .01));
      await tester.pumpAndSettle();
      _expectTopic(tester, target);
    }

    await tester.tap(icon(FortuneNoteTopic.outfit));
    await expectJump(FortuneNoteTopic.outfit);
    await tester.tap(icon(FortuneNoteTopic.outfit));
    await expectJump(FortuneNoteTopic.outfit);
    await tester.drag(_front, const Offset(-120, 0));
    await expectJump(FortuneNoteTopic.wealth);
    await tester.drag(_front, const Offset(120, 0));
    await expectJump(FortuneNoteTopic.outfit);

    // The timer changes the selection without replaying a tap.
    await tester.pump(const Duration(seconds: 15));
    await tester.pump(const Duration(milliseconds: 180));
    expect(
      tester.getCenter(icon(FortuneNoteTopic.wealth)).dy,
      closeTo(baseline, .01),
    );
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.wealth);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the three star frames share one text style on narrow phones', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 704);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _mount(tester, reduceMotion: true);

    final frame = find.descendant(
      of: _front,
      matching: find.byKey(const ValueKey('destiny-note-summary-frame')),
    );
    final paper = tester.getRect(_front);
    final typography = <(double?, FontWeight?, double?)>{};
    for (final topic in FortuneNoteTopic.values) {
      await tester.tap(find.byKey(ValueKey(('fortune-topic-dot', topic))));
      await tester.pumpAndSettle();
      _expectTopic(tester, topic);
      expect(tester.getRect(_front), paper);
      final star = switch (topic) {
        FortuneNoteTopic.daily => const Color(0xfffff0b3),
        FortuneNoteTopic.wealth => const Color(0xffd7b2f5),
        FortuneNoteTopic.romance => const Color(0xffc6f7da),
        FortuneNoteTopic.outfit => null,
      };
      if (star == null) {
        expect(frame, findsNothing);
        continue;
      }

      expect(
        frame,
        paints
          ..path(color: star)
          ..path(style: PaintingStyle.stroke)
          ..path(color: star)
          ..path(style: PaintingStyle.stroke),
      );
      final rect = tester.getRect(frame);
      final date = find.byKey(const ValueKey('destiny-note-date'));
      final assistant = find.byKey(const ValueKey('destiny-note-assistant'));
      expect(rect.center.dx, closeTo(paper.center.dx, 1));
      expect(rect.top, greaterThan(tester.getBottomLeft(date).dy));
      expect(rect.bottom, lessThan(tester.getTopLeft(assistant).dy));
      final lines = find.descendant(of: frame, matching: find.byType(Text));
      expect(lines, findsNWidgets(topic == FortuneNoteTopic.daily ? 4 : 1));
      for (final line in lines.evaluate()) {
        final text = find.byWidget(line.widget);
        final style = tester.widget<Text>(text).style!;
        typography.add((style.fontSize, style.fontWeight, style.height));
        final box = tester.renderObject<RenderBox>(text);
        expect(box.getTransformTo(null).getMaxScaleOnAxis(), closeTo(1, .01));
        expect(rect.deflate(8).contains(tester.getTopLeft(text)), isTrue);
        expect(rect.deflate(8).contains(tester.getBottomRight(text)), isTrue);
      }
    }
    expect(typography, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('only non-outing notes show speech bubbles with one text size', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 704);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _mount(tester, reduceMotion: true);

    void expectBubble(
      String title, {
      required bool blue,
      required bool tailOnLeft,
    }) {
      final label = find.descendant(of: _front, matching: find.text(title));
      final bubble = find.byWidget(
        tester.element(label).findAncestorWidgetOfExactType<CustomPaint>()!,
      );
      final lines = find.descendant(of: bubble, matching: find.byType(Text));
      expect(lines, findsNWidgets(2));
      for (final line in tester.widgetList<Text>(lines)) {
        expect(line.style?.fontSize, 13);
        final box = tester.renderObject<RenderBox>(find.byWidget(line));
        expect(box.getTransformTo(null).getMaxScaleOnAxis(), closeTo(1, .01));
      }
      final size = tester.getSize(bubble);
      final drawing = paints;
      if (!tailOnLeft) drawing.scale(x: -1, y: 1);
      expect(
        bubble,
        drawing
          ..path(
            color: blue ? const Color(0xffa4d7f2) : const Color(0xfff9faef),
            includes: [Offset(15, size.height - 5)],
            excludes: [Offset(size.width / 2, size.height - 5)],
          )
          ..path(color: const Color(0xff494d4d), style: PaintingStyle.stroke),
      );
    }

    final leftGroup = find.byKey(const ValueKey('destiny-note-left-callouts'));
    final rightGroup = find.byKey(
      const ValueKey('destiny-note-right-callouts'),
    );
    expect(leftGroup, findsNothing);
    expect(rightGroup, findsNothing);
    final assistant = find.byKey(const ValueKey('destiny-note-assistant'));
    final center = tester.getCenter(assistant).dx;
    for (final (topic, left, right) in [
      (FortuneNoteTopic.outfit, '主色', '搭配'),
      (FortuneNoteTopic.wealth, '账单', '购物'),
      (FortuneNoteTopic.romance, '开场', '见面'),
    ]) {
      await tester.tap(find.byKey(ValueKey(('fortune-topic-dot', topic))));
      await tester.pumpAndSettle();
      expectBubble(left, blue: false, tailOnLeft: false);
      expectBubble(right, blue: true, tailOnLeft: true);
      final portrait = tester.getRect(assistant);
      expect(portrait.center.dx, closeTo(center, 1));
      expect(tester.getRect(leftGroup).right, lessThan(portrait.left));
      expect(tester.getRect(rightGroup).left, greaterThan(portrait.right));
      expect(
        tester.getRect(leftGroup).left,
        lessThan(tester.getRect(_front).left),
      );
      expect(
        tester.getRect(rightGroup).right,
        greaterThan(tester.getRect(_front).right),
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  final stickers = find.descendant(of: _front, matching: find.byType(Image));
  List<Offset> stickerPositions(WidgetTester tester) => [
    for (var i = 0; i < 2; i++) tester.getTopLeft(stickers.at(i)),
  ];

  testWidgets('both stickers move on each note without moving the text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _mount(tester);
    for (final topic in FortuneNoteTopic.values) {
      await tester.tap(icon(topic));
      // Complete the page turn without also settling the sticker animation.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      _expectTopic(tester, topic);
      expect(stickers, findsNWidgets(2));
      final title = find.descendant(
        of: _front,
        matching: find.text(topic.label),
      );
      final titleRect = tester.getRect(title);
      final rest = stickerPositions(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 1350));
      final moving = stickerPositions(tester);
      for (var i = 0; i < 2; i++) {
        expect(
          (moving[i] - rest[i]).distance,
          greaterThan(.25),
          reason: '$topic sticker $i',
        );
      }
      expect(tester.getRect(title), titleRect);

      final hold = await tester.startGesture(tester.getCenter(_front));
      await tester.pump(const Duration(seconds: 1));
      expect(stickerPositions(tester), moving);
      await hold.cancel();
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('fortune notes advance after 15 seconds and wrap in order', (
    tester,
  ) async {
    await _mount(tester);
    _expectTopic(tester, FortuneNoteTopic.daily);

    for (final next in [
      FortuneNoteTopic.outfit,
      FortuneNoteTopic.wealth,
      FortuneNoteTopic.romance,
      FortuneNoteTopic.daily,
    ]) {
      final previous = _topic(tester);
      await tester.pump(const Duration(seconds: 14));
      _expectTopic(tester, previous);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      _expectTopic(tester, next);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('holding a note pauses rotation and dot selection restarts it', (
    tester,
  ) async {
    await _mount(tester);
    await tester.pump(const Duration(seconds: 14));
    final gesture = await tester.startGesture(tester.getCenter(_front));
    await tester.pump(const Duration(seconds: 20));
    _expectTopic(tester, FortuneNoteTopic.daily);
    await gesture.cancel();

    await tester.pump(const Duration(seconds: 14));
    _expectTopic(tester, FortuneNoteTopic.daily);
    await tester.tap(
      find.byKey(
        const ValueKey(('fortune-topic-dot', FortuneNoteTopic.wealth)),
      ),
    );
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.wealth);
    await tester.pump(const Duration(seconds: 14));
    _expectTopic(tester, FortuneNoteTopic.wealth);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.romance);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('leaving the foreground or opening a detail pauses rotation', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await _mount(tester, navigator: navigator);
    await tester.pump(const Duration(seconds: 14));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 20));
    _expectTopic(tester, FortuneNoteTopic.daily);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 14));
    _expectTopic(tester, FortuneNoteTopic.daily);
    navigator.currentState!.push<void>(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('详情页'))),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('详情页'), findsOneWidget);
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 14));
    _expectTopic(tester, FortuneNoteTopic.daily);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.outfit);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('no autoplay on inactive tabs or with reduced motion', (
    tester,
  ) async {
    await _mount(tester, active: false);
    await tester.pump(const Duration(seconds: 20));
    _expectTopic(tester, FortuneNoteTopic.daily);

    await _mount(tester, reduceMotion: true);
    final rest = stickerPositions(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 1350));
    expect(stickerPositions(tester), rest);
    await tester.pump(const Duration(seconds: 20));
    _expectTopic(tester, FortuneNoteTopic.daily);
    await tester.tap(
      find.byKey(
        const ValueKey(('fortune-topic-dot', FortuneNoteTopic.outfit)),
      ),
    );
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.outfit);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a note topic tap can interrupt a previous selection', (
    tester,
  ) async {
    await _mount(tester);
    Finder dot(FortuneNoteTopic topic) =>
        find.byKey(ValueKey(('fortune-topic-dot', topic)));
    await tester.tap(dot(FortuneNoteTopic.outfit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 42));
    await tester.tap(dot(FortuneNoteTopic.romance));
    await tester.pump();
    expect(
      tester
          .widget<AnimatedContainer>(dot(FortuneNoteTopic.romance))
          .constraints!
          .minWidth,
      8,
    );
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.romance);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an incoming note opens one forecast while changing topics', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final navigator = GlobalKey<NavigatorState>();
    final observer = _PushCounter();
    await _mount(tester, navigator: navigator, observer: observer);

    Finder dot(FortuneNoteTopic topic) =>
        find.byKey(ValueKey(('fortune-topic-dot', topic)));
    await tester.tap(dot(FortuneNoteTopic.outfit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 42));
    await tester.tap(dot(FortuneNoteTopic.romance));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    _expectTopic(tester, FortuneNoteTopic.daily);
    final incoming = find.byWidgetPredicate(
      (widget) =>
          widget is FortuneNoteSheet &&
          widget.topic == FortuneNoteTopic.romance,
    );
    final details = find.descendant(
      of: incoming,
      matching: find.text('点击查看详细'),
    );
    expect(details.hitTestable(), findsOneWidget);
    await tester.tap(details);
    await tester.tap(details, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(observer.pushes, 2); // Home and one forecast.
    expect(find.byType(FortunePage), findsOneWidget);
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.byType(FortunePage), findsNothing);
    _expectTopic(tester, FortuneNoteTopic.daily);

    await tester.drag(_front, const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(observer.pushes, 2);
    _expectTopic(tester, FortuneNoteTopic.outfit);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _PushCounter extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => pushes++;
}

final _front = find.byKey(const ValueKey('destiny-note-front'));

FortuneNoteTopic _topic(WidgetTester tester) => tester
    .widget<FortuneNoteSheet>(
      find.descendant(of: _front, matching: find.byType(FortuneNoteSheet)),
    )
    .topic;

void _expectTopic(WidgetTester tester, FortuneNoteTopic topic) =>
    expect(_topic(tester), topic);

Future<void> _mount(
  WidgetTester tester, {
  GlobalKey<NavigatorState>? navigator,
  NavigatorObserver? observer,
  bool active = true,
  bool reduceMotion = false,
}) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpWidget(
    MaterialApp(
      theme: jovianTheme(Brightness.light),
      navigatorKey: navigator,
      navigatorObservers: [if (observer != null) observer],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: Scaffold(
        body: DestinyDashboard(
          motion: active,
          report: const SizedBox(key: ValueKey('chart-body')),
          fortune: const SizedBox(key: ValueKey('fortune-body')),
          onOpenPeriod: null,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
