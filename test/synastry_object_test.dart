import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import '../src/features/synastry/model/local_art.dart';
import '../src/features/synastry/control/local_capture.dart';
import '../src/features/synastry/view/local_photo_preview.dart';
import '../src/features/synastry/view/playful_report.dart';
import 'package:image_picker/image_picker.dart';
import '../src/features/synastry/view/synastry_object_editor.dart';
import '../src/features/synastry/view/synastry_object_page.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/synastry/model/synastry_object.dart';
import '../src/features/synastry/model/synastry_relationship.dart';
import '../src/app/main.dart' show JovianApp, JovianTab;
import '../src/features/synastry/view/synastry_night_scene.dart';
import '../src/features/synastry/view/synastry_modes.dart';
import '../src/features/synastry/view/synastry_page.dart';
import '../src/features/synastry/view/synastry_pair_header.dart';
import '../src/features/synastry/view/synastry_relationship_picker.dart';
import '../src/ui/theme.dart';

final people = find.byKey(const ValueKey('synastry-people'));
final items = find.byKey(const ValueKey('synastry-items'));
final funPerson = find.byKey(const ValueKey('synastry-fun-person'));
final add = find.byKey(const ValueKey('synastry-add-object'));
final edit = find.byKey(const ValueKey('synastry-edit-object'));
final confirm = find.widgetWithText(FilledButton, '确认物品');
final go = find.byKey(const ValueKey('synastry-item-start'));

Future<void> showPage(
  WidgetTester tester, {
  bool motion = false,
  double scale = 1,
  bool dark = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      theme: jovianTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: !motion,
        ),
        child: child!,
      ),
      home: Scaffold(
        extendBody: true,
        bottomNavigationBar: const SizedBox(height: 80),
        body: SynastryPage(loadPlaces: () async => []),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('the pinned vision runtime ships in the application bundle', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final data = await rootBundle.load('web/doodle/vision_wasm_internal.wasm');
    expect(
      sha256.convert(Uint8List.sublistView(data)).toString(),
      'f82a8e6c05e08a44cc9f9e7ec5f845935bcbb1b1500ebe8c2f4812fb4e2917dc',
    );
  });

  testWidgets('entering the tab always opens the pair with its normal dock', (
    tester,
  ) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      const JovianApp(
        initialTab: JovianTab.synastry,
        themeMode: ThemeMode.light,
      ),
    );
    await tester.pumpAndSettle();
    Brightness dock() =>
        Theme.of(tester.element(find.byType(NavigationBar))).brightness;
    final garden = find.image(
      const AssetImage(SynastryPlayfulGarden.asset),
      skipOffstage: false,
    );
    expect(dock(), Brightness.light);
    expect(garden, findsNothing);
    expect(find.byType(SynastryFishSchool), findsNothing);
    final entry = tester.getRect(items);
    expect(find.byKey(const ValueKey('synastry-mode-switch')), findsNothing);
    expect(find.text('邀请好友合盘').hitTestable(), findsOneWidget);
    expect(people, findsNothing);
    await tester.tap(find.text('友情'));
    await tester.pumpAndSettle();
    await tester.tap(items);
    await tester.pumpAndSettle();
    expect(dock(), Brightness.dark);
    expect(garden, findsOneWidget);
    expect(items, findsNothing);
    expect(find.text('邀请好友合盘'), findsNothing);
    expect(tester.getRect(people).topLeft, entry.topLeft);
    final orbit = find.byType(SynastryNightOrbit);
    final scene = tester.getRect(orbit);
    expect(scene.top, greaterThan(tester.getBottomLeft(people).dy));
    expect(scene.height, greaterThan(scene.width * 1.15));
    expect(scene.width, lessThanOrEqualTo(390));
    final midpoint = (tester.getCenter(funPerson) + tester.getCenter(add)) / 2;
    expect((midpoint - scene.center).distance, lessThan(.01));
    expect(go.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(go).dy, greaterThanOrEqualTo(scene.bottom));
    expect(
      tester.getBottomLeft(go).dy,
      lessThan(tester.getTopLeft(find.byType(NavigationBar)).dy),
    );
    final still = tester.widget<SynastryNightOrbit>(orbit).clock.value;
    final fish = tester.widget<SynastryFishSchool>(
      find.byType(SynastryFishSchool),
    );
    expect(fish.clock.value, still);
    final sky = tester.widget<SynastryPlayfulGarden>(
      find.byType(SynastryPlayfulGarden),
    );
    final stillSky = sky.clock.value;
    await tester.pump(const Duration(seconds: 2));
    expect(tester.widget<SynastryNightOrbit>(orbit).clock.value, still);
    expect(fish.clock.value, still);
    expect(sky.clock.value, stillSky);
    await tester.tap(find.byKey(const ValueKey(JovianTab.destiny)));
    await tester.pumpAndSettle();
    expect(dock(), Brightness.light);
    await tester.tap(find.byKey(const ValueKey(JovianTab.synastry)));
    await tester.pumpAndSettle();
    expect(dock(), Brightness.light);
    expect(garden, findsNothing);
    expect(people, findsNothing);
    expect(items.hitTestable(), findsOneWidget);
    expect(
      tester
          .widget<SynastryRelationshipPicker>(
            find.byType(SynastryRelationshipPicker),
          )
          .selected,
      SynastryRelationship.friendship,
    );
    await tester.tap(items);
    await tester.pumpAndSettle();
    expect(dock(), Brightness.dark);
    await tester.tap(people);
    await tester.pumpAndSettle();
    expect(orbit, findsNothing);
    expect(garden, findsNothing);
    expect(find.byType(SynastryFishSchool), findsNothing);
    expect(dock(), Brightness.light);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each garden moon dodges a touch and returns to its orbit', (
    tester,
  ) async {
    await showPage(tester, motion: true, size: const Size(320, 680));
    final context = tester.element(items);
    await tester.runAsync(
      () =>
          precacheImage(const AssetImage(SynastryPlayfulGarden.asset), context),
    );
    await tester.tap(items);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    final garden = tester.getRect(
      find.byKey(const ValueKey('synastry-garden-motion')),
    );
    final layer = find.descendant(
      of: find.byType(SynastryMoonTargets),
      matching: find.byType(CustomPaint),
    );
    bool hit(Offset point) => tester
        .widget<CustomPaint>(layer)
        .painter!
        .hitTest(point - tester.getTopLeft(layer))!;
    Offset at(double x, double y) =>
        garden.topLeft +
        Offset(garden.width * x / 887, garden.height * .99 * y / 1774);
    final rainbow = at(649, 102), violet = at(787, 304);
    expect(hit(rainbow), isTrue);
    expect(hit(violet), isTrue);
    expect(hit(garden.center), isFalse);
    await tester.tapAt(rainbow);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(hit(rainbow), isFalse);
    final dodged = rainbow + const Offset(-28, 16);
    expect(hit(dodged), isTrue);
    expect(hit(violet), isTrue);
    await tester.tapAt(violet);
    await tester.tapAt(dodged);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(hit(violet), isFalse);
    expect(hit(violet + const Offset(-28, -20)), isTrue);
    expect(hit(rainbow + const Offset(-58, 31)), isTrue);
    expect(find.byTooltip('合盘记录').hitTestable(), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    expect(hit(rainbow), isTrue);
    expect(hit(violet), isTrue);
    expect(hit(rainbow + const Offset(-58, 31)), isFalse);
    // Off-centre taps push away from the finger. At the right edge the
    // second moon slides down rather than leaving the viewport.
    await tester.tapAt(rainbow + const Offset(13, 0));
    await tester.tapAt(violet - const Offset(12, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(hit(rainbow - const Offset(37, 0)), isTrue);
    expect(hit(violet + const Offset(0, 37)), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'both schools scatter at the tap and rejoin the moving course across a clock wrap',
    (tester) async {
      const size = Size(320, 360);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final clock = AnimationController(
        vsync: tester,
        duration: SynastryFishSchool.cycle,
        value: .99,
      )..repeat();
      // The untouched school underneath provides the exact route at each time.
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            fit: StackFit.expand,
            children: [
              for (int i = 0; i < 2; i++)
                SynastryFishSchool(clock: clock, radius: 35, paired: false),
            ],
          ),
        ),
      );
      await tester.pump();
      final painters = find.byKey(const ValueKey('synastry-swimmers'));
      Future<Uint8List> frame(Finder finder) async {
        final painter = tester.widget<CustomPaint>(finder).painter!;
        final pixels = await tester.runAsync(() async {
          final recorder = ui.PictureRecorder();
          painter.paint(Canvas(recorder), size);
          final picture = recorder.endRecording();
          final image = await picture.toImage(320, 360);
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          image.dispose();
          picture.dispose();
          return Uint8List.sublistView(bytes!);
        });
        return pixels!;
      }

      int inkNear(Uint8List pixels, Offset target) {
        var opacity = 0;
        for (int dy = -30; dy <= 30; dy++) {
          for (int dx = -30; dx <= 30; dx++) {
            if (dx * dx + dy * dy > 900) continue;
            final index =
                (target.dy.toInt() + dy) * 320 + target.dx.toInt() + dx;
            opacity += pixels[4 * index + 3];
          }
        }
        return opacity;
      }

      const upper = Offset(144, 90), lower = Offset(93, 260);
      await tester.tapAt(upper);
      await tester.pump(const Duration(milliseconds: 110));
      await tester.tapAt(lower);
      await tester.pump(const Duration(milliseconds: 370));
      final course = await frame(painters.first);
      final scattered = await frame(painters.last);
      for (final point in [upper, lower]) {
        expect(
          inkNear(scattered, point),
          lessThan(inkNear(course, point) * .5),
        );
      }
      await tester.pump(const Duration(seconds: 4));
      expect(
        await frame(painters.last),
        orderedEquals(await frame(painters.first)),
      );
      await tester.pump(const Duration(seconds: 16));
      expect(
        await frame(painters.last),
        orderedEquals(await frame(painters.first)),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      clock.dispose();
    },
  );

  testWidgets('the playful orbit fits short and tall viewports', (
    tester,
  ) async {
    await showPage(tester, size: const Size(430, 932));
    await tester.tap(items);
    await tester.pumpAndSettle();
    for (final size in const [
      Size(430, 932),
      Size(360, 720),
      Size(320, 680),
      Size(844, 390),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      final orbit = tester.getRect(find.byType(SynastryNightOrbit));
      final swimmers = tester.getRect(
        find.byKey(const ValueKey('synastry-swimmers')),
      );
      expect(swimmers.width, closeTo(size.width, .01));
      expect(swimmers.center, orbit.center);
      expect(swimmers.bottom, lessThan(tester.getTopLeft(go).dy));
      final painting = tester.getRect(
        find.image(
          AssetImage(
            size.width > size.height
                ? SynastryPlayfulGarden.wideAsset
                : SynastryPlayfulGarden.asset,
          ),
        ),
      );
      expect(painting.center.dx, closeTo(orbit.center.dx, .01));
      expect(painting.contains(orbit.center), isTrue);
      expect(painting.width, greaterThanOrEqualTo(size.width));
      final dusk = tester.getRect(
        find.byKey(const ValueKey('synastry-garden-dusk')),
      );
      expect(dusk.width, size.width);
      expect(dusk.bottom, closeTo(size.height - 80, .01));
      expect(orbit.width, lessThanOrEqualTo(size.width - 12));
      if (size.height > size.width) {
        expect(painting.width, size.width);
        expect(orbit.height, greaterThan(orbit.width));
        expect(dusk.contains(tester.getCenter(go)), isTrue);
      }
      expect(orbit.top, greaterThanOrEqualTo(tester.getBottomLeft(people).dy));
      expect(orbit.bottom, lessThan(tester.getTopLeft(go).dy));
      expect(tester.getBottomLeft(go).dy, lessThanOrEqualTo(size.height - 80));
      expect(add.hitTestable(), findsOneWidget);
      expect(go.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'the garden and orbit pause during editing and resume from the same beat',
    (tester) async {
      await showPage(tester, motion: true);
      await tester.tap(items);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      final clock = tester
          .widget<SynastryNightOrbit>(find.byType(SynastryNightOrbit))
          .clock;
      final garden = tester
          .widget<SynastryPlayfulGarden>(find.byType(SynastryPlayfulGarden))
          .clock;
      final fish = tester.widget<SynastryFishSchool>(
        find.byType(SynastryFishSchool),
      );
      expect(fish.clock, same(clock));
      final button = tester.getRect(go);
      await tester.pump(const Duration(milliseconds: 240));
      await tester.pump(const Duration(milliseconds: 180));
      expect(clock.value, greaterThan(0));
      expect(garden.value, greaterThan(0));
      expect(tester.getRect(go), button);
      await tester.tap(add);
      await tester.pumpAndSettle();
      final at = clock.value;
      final gardenAt = garden.value;
      await tester.pump(const Duration(seconds: 1));
      expect(clock.value, at);
      expect(garden.value, gardenAt);
      await tester.tap(find.byTooltip('关闭'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 480));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pump(const Duration(milliseconds: 130));
      expect(clock.value, greaterThan(at));
      expect(clock.value - at, lessThan(.04));
      expect(garden.value, greaterThan(gardenAt));
      expect(garden.value - gardenAt, lessThan(.04));
      expect(tester.takeException(), isNull);
    },
  );

  test('local affinity is stable and depends on both names', () {
    final first = playfulAffinity('Mia', '鼠标');
    expect(first, inInclusiveRange(60, 100));
    expect(playfulAffinity(' mia ', '鼠标 '), first);
    expect(playfulAffinity('Owen', '鼠标'), isNot(first));
    expect(playfulAffinity('Mia', '耳机'), isNot(first));
  });

  testWidgets(
    'switch modes, change and name an item, inspect result and return',
    (tester) async {
      await showPage(tester);
      expect(
        tester.getBottomLeft(items).dy,
        lessThan(tester.getTopLeft(find.byType(SynastryPairHeader)).dy),
      );
      await tester.tap(find.text('友情'));
      await tester.pumpAndSettle();
      await tester.tap(items);
      await tester.pumpAndSettle();
      expect(find.text('鼠标'), findsNothing);
      expect(find.text('双人合盘'), findsOneWidget);
      expect(find.text('本人'), findsNothing);
      expect(find.text('物品'), findsNothing);
      expect(find.text('添加物品'), findsNothing);
      expect(find.text('轻点加号，拍照识别或手动填写'), findsNothing);
      final left = tester.getRect(funPerson);
      final right = tester.getRect(add);
      expect(left.width, greaterThan(80));
      expect(left.height, closeTo(left.width, .01));
      expect(left.width, closeTo(right.width, .01));
      expect(left.center.dy, right.center.dy);
      expect(left.right - right.left, closeTo(14, .3));
      expect((left.center.dx + right.center.dx) / 2, closeTo(195, .01));
      await tester.tap(funPerson);
      await tester.pumpAndSettle();
      expect(find.text('手动填写 A 方资料'), findsOneWidget);
      Navigator.of(tester.element(find.text('手动填写 A 方资料'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('友情'), findsNothing);
      expect(find.text('开始合盘'), findsOneWidget);
      final startPosition = tester.getCenter(go);
      await tester.tap(go);
      await tester.pumpAndSettle();
      expect(find.text('选择搭子'), findsNothing);
      expect(find.text('一个人'), findsNothing);
      expect(find.text('一件物品'), findsNothing);
      expect(find.text('拍照识别'), findsOneWidget);
      expect(find.text('从相册选择'), findsOneWidget);
      await tester.tap(find.text('手动填写'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      final fields = find.byType(TextField);
      for (final (index, text) in [' 我的键盘 ', '白色', '铝合金', '无名'].indexed) {
        await tester.enterText(fields.at(index), text);
      }
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.text('我的键盘'), findsOneWidget);
      expect(find.text('开始合盘'), findsOneWidget);
      expect(tester.getCenter(go), startPosition);
      expect((tester.getCenter(edit) - right.center).distance, lessThan(.01));
      await tester.tap(go);
      await tester.pumpAndSettle();
      expect(find.text('手动填写 A 方资料'), findsOneWidget);
      Navigator.of(tester.element(find.text('手动填写 A 方资料'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(edit);
      await tester.pumpAndSettle();
      for (final text in ['我的键盘', '白色', '铝合金', '无名']) {
        expect(
          find.descendant(
            of: find.byType(ObjectDetailsEditor),
            matching: find.text(text),
          ),
          findsOneWidget,
        );
      }
      await tester.enterText(fields.first, '新物品');
      await tester.tap(find.byTooltip('关闭'));
      await tester.pumpAndSettle();
      expect(find.text('我的键盘'), findsOneWidget);
      await tester.tap(people);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SynastryRelationshipPicker>(
              find.byType(SynastryRelationshipPicker),
            )
            .selected,
        SynastryRelationship.friendship,
      );
      await tester.tap(items);
      await tester.pumpAndSettle();
      expect(find.text('我的键盘'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('leaving during a mode switch cancels the transition', (
    tester,
  ) async {
    Widget scene(bool active) => MaterialApp(
      home: SynastryPage(active: active, loadPlaces: () async => []),
    );
    await tester.pumpWidget(scene(true));
    await tester.pumpAndSettle();
    for (final elapsed in [120, 270]) {
      await tester.tap(items);
      await tester.pump();
      await tester.pump(Duration(milliseconds: elapsed));
      final progress = tester
          .widget<SynastryModes>(find.byType(SynastryModes))
          .progress;
      expect(progress.value, inExclusiveRange(0, 1));
      await tester.pumpWidget(scene(false));
      expect(progress.isAnimating, isFalse);
      expect(progress.value, 0);
      await tester.pumpWidget(scene(true));
      await tester.pumpAndSettle();
      expect(items.hitTestable(), findsOneWidget);
      expect(people, findsNothing);
      expect(find.byType(SynastryRelationshipPicker), findsOneWidget);
    }
  });

  testWidgets('toolbar opens and returns with the page transition', (
    tester,
  ) async {
    await showPage(tester, motion: true);
    final progress = tester
        .widget<SynastryModes>(find.byType(SynastryModes))
        .progress;
    expect(progress.value, 0);
    expect(find.byKey(const ValueKey('synastry-mode-switch')), findsNothing);
    await tester.tap(items);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    expect(progress.value, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(progress.value, 1);
    expect(add.hitTestable(), findsOneWidget);
    await tester.tap(people);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    expect(progress.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(progress.value, 0);
    expect(find.byType(SynastryRelationshipPicker), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching keeps both scenes at their final sizes', (
    tester,
  ) async {
    await showPage(tester, motion: true);
    final dial = find.byType(SynastryRelationshipPicker, skipOffstage: false);
    final orbit = find.byType(SynastryNightOrbit, skipOffstage: false);
    final scene = find.byType(SynastryObjectPage, skipOffstage: false);
    final dialSize = tester.getSize(dial);
    final orbitSize = tester.getSize(orbit);
    final picker = tester.widget(dial);
    final objects = tester.widget(scene);
    final clock = tester.widget<SynastryNightOrbit>(orbit).clock;
    for (final button in [items, people]) {
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final beat = clock.value;
      for (var n = 0; n < 4; n++) {
        await tester.pump(const Duration(milliseconds: 60));
        expect(tester.getSize(dial), dialSize);
        expect(tester.getSize(orbit), orbitSize);
        expect(tester.widget(dial), same(picker));
        expect(tester.widget(scene), same(objects));
        expect(clock.value, beat);
        expect(add.hitTestable(), findsNothing);
      }
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        add.hitTestable(),
        button == items ? findsOneWidget : findsNothing,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a second tap reverses the switch before the label changes', (
    tester,
  ) async {
    await showPage(tester, motion: true);
    await tester.tap(find.text('亲情'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    final progress = tester
        .widget<SynastryModes>(find.byType(SynastryModes))
        .progress;
    await tester.tap(items);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final turn = progress.value;
    expect(turn, inExclusiveRange(0, .5));
    await tester.tap(items);
    await tester.pump();
    expect(progress.value, closeTo(turn, .001));
    await tester.pump(const Duration(milliseconds: 40));
    expect(progress.value, lessThan(turn));
    await tester.pump(const Duration(milliseconds: 100));
    expect(progress.value, 0);
    expect(
      tester
          .widget<SynastryRelationshipPicker>(
            find.byType(SynastryRelationshipPicker),
          )
          .selected,
      SynastryRelationship.family,
    );
    expect(find.text('亲情').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small dark phone, large text and keyboard activation', (
    tester,
  ) async {
    await showPage(tester, dark: true, scale: 1.8, size: const Size(320, 568));
    Focus.of(tester.element(find.text('趣味合盘'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(add, findsOneWidget);
    expect(funPerson.hitTestable(), findsOneWidget);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('手动填写'));
    await tester.tap(find.text('手动填写'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '鼠标');
    await tester.pumpAndSettle();
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('鼠标'), findsOneWidget);
    expect(go.hitTestable(), findsOneWidget);
    expect(tester.getBottomLeft(go).dy, lessThanOrEqualTo(568 - 80));
    expect(tester.takeException(), isNull);
  });

  for (final rename in [false, true]) {
    testWidgets(
      'photo waits for start and supports optional rename ($rename)',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 730);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final captured = Completer<LocalCapture>();
        final png = File(
          'src/features/synastry/assets/chips.png',
        ).readAsBytesSync();
        final art = LocalDoodle(
          color: png,
          suggestion: null,
          seed: 42,
          segmented: true,
          wide: false,
        );
        var attempts = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: jovianTheme(Brightness.light),
            home: Scaffold(
              body: Center(
                child: SynastryObjectPage(
                  active: false,
                  progress: const AlwaysStoppedAnimation(1),
                  person: '测试',
                  profileKey: 'example',
                  onPersonPressed: () {},
                  width: 350,
                  available: 620,
                  pick: (source) async =>
                      source == ImageSource.camera ? null : png,
                  capture: (bytes) {
                    expect(bytes, same(png));
                    attempts++;
                    return captured.future;
                  },
                ),
              ),
            ),
          ),
        );
        await tester.tap(add);
        await tester.pumpAndSettle();
        await tester.tap(find.text('从相册选择'));
        await tester.pumpAndSettle();
        expect(attempts, 0);
        expect(find.byType(DrawingProgress), findsNothing);
        expect(find.byType(ObjectDetailsEditor), findsNothing);
        expect(edit, findsOneWidget);
        final photo = find.descendant(
          of: find.byKey(const ValueKey('synastry-object-motion')),
          matching: find.byType(Image),
        );
        expect(photo, findsOneWidget);
        final provider = tester.widget<Image>(photo).image as ResizeImage;
        expect((provider.imageProvider as MemoryImage).bytes, same(png));
        await tester.tap(go);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(attempts, 1);
        expect(find.byType(DrawingProgress), findsOneWidget);
        if (rename) {
          // A late result from a dismissed sheet must never open a report.
          await tester.tap(find.byTooltip('关闭'));
          await tester.pumpAndSettle();
          expect(photo, findsOneWidget);
          expect(find.byType(PlayfulReport), findsNothing);
        }
        captured.complete((name: '仓鼠', color: '棕色', drawing: art));
        await tester.pumpAndSettle();
        if (rename) {
          expect(find.byType(PlayfulReport), findsNothing);
          await tester.tap(go);
          await tester.pumpAndSettle();
        }
        expect(find.text('识别信息'), findsOneWidget);
        final field = find.byType(TextField).first;
        final input = tester.widget<TextField>(field);
        expect(input.controller!.text, isEmpty);
        expect(input.decoration!.hintText, '仓鼠');
        expect(find.text('给它起个名字（选填）'), findsOneWidget);
        final image = find.byKey(const ValueKey('playful-color-preview'));
        expect(
          (tester.widget<Image>(image).image as MemoryImage).bytes,
          same(png),
        );
        final submit = find.widgetWithText(FilledButton, '生成趣味合盘');
        expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
        if (rename) {
          await tester.enterText(field, '团团');
          await tester.pump();
          await tester.ensureVisible(find.text('重拍'));
          await tester.tap(find.text('重拍'));
          await tester.pumpAndSettle();
          expect(find.text('团团'), findsOneWidget);
        }
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pump(const Duration(milliseconds: 450));
        expect(
          tester
              .widget<PlayfulReport>(find.byType(PlayfulReport))
              .report
              .partner,
          rename ? '团团' : '仓鼠',
        );
        final result = tester
            .widget<PlayfulReport>(find.byType(PlayfulReport))
            .report;
        final offers = result.replies.map((r) => r.label).toSet();
        expect(offers, hasLength(3));
        expect(
          offers,
          everyElement(
            isIn(const [
              '零食仓管员',
              '腮帮快递员',
              '跑轮发电员',
              '瓜子拆迁队',
              '木屑建筑师',
              '夜班鼓手',
              '口袋称重员',
            ]),
          ),
        );
        expect(attempts, rename ? 2 : 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('photo cancellation and retry never replace entered details', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ObjectDetailsEditor(
            initial: const SynastryObject(name: '耳机', color: '蓝色'),
            pick: (source) async => source == ImageSource.camera
                ? null
                : throw const FormatException(),
            identify: (_) async => throw const FormatException(),
          ),
        ),
      ),
    );
    await tester.tap(find.text('拍照识别'));
    await tester.pumpAndSettle();
    expect(find.text('耳机'), findsOneWidget);
    await tester.tap(find.text('从相册选择'));
    await tester.pumpAndSettle();
    expect(find.textContaining('无法打开'), findsOneWidget);
    expect(find.text('蓝色'), findsOneWidget);
  });

  testWidgets(
    'complete profile can compare, mouse moves, and returning restores the plus',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SynastryObjectPage(
                active: true,
                progress: const AlwaysStoppedAnimation(1),
                person: '小可',
                profileKey: 'example',
                width: 345,
                available: 470,
                onPersonPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.tap(find.text('手动填写'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '鼠标');
      await tester.pump();
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final motion = find.byKey(const ValueKey('synastry-object-motion'));
      final start = tester.getCenter(motion);
      // Half a cycle should move the mouse, and a full cycle should return it.
      const halfCycle = Duration(milliseconds: 2560);
      await tester.pump(halfCycle);
      expect((tester.getCenter(motion) - start).distance, greaterThan(5));
      await tester.pump(halfCycle);
      expect((tester.getCenter(motion) - start).distance, lessThan(.01));
      await tester.tap(go);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('默契度'), findsOneWidget);
      expect(find.text('指哪打哪'), findsOneWidget);
      await tester.tap(find.byTooltip('关闭'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(add, findsOneWidget);
      expect(edit, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
