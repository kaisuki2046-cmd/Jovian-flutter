import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show LogicalKeyboardKey, MethodChannel;
import '../src/features/synastry/model/local_art.dart';
import '../src/features/synastry/model/playful_archive.dart';
import '../src/features/synastry/model/playful_rarity.dart';
import '../src/features/synastry/model/local_report.dart';
import '../src/features/synastry/model/synastry_object.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../src/features/synastry/view/playful_report.dart';
import '../src/features/synastry/view/playful_history.dart';
import '../src/features/synastry/view/playful_result.dart';
import '../src/features/synastry/view/synastry_page.dart';
import '../src/features/synastry/view/synastry_object_page.dart';
import '../src/ui/theme.dart';

// Simulate the confirmed photo returned by the modal. The real picker and
// recognition path are covered separately in synastry_object_test.
void returnPhoto(WidgetTester tester) {
  final art = LocalDoodle(
    color: File('src/features/synastry/assets/chips.png').readAsBytesSync(),
    suggestion: null,
    seed: 42,
    segmented: true,
    wide: false,
  );
  Navigator.pop(
    tester.element(find.text('从相册选择')),
    SynastryObject(name: '小水杯', drawing: art),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'plain color, color panels, repeats and intricate multicolor patterns rank in order',
    () {
      const inks = [0xff2828, 0xffa020, 0x10cc44, 0x2038dd, 0xbf25c8, 0x15c8d5];
      PlayfulRarity grade(int Function(int x, int y) pixel) {
        final data = Uint8List(96 * 96 * 4);
        for (var y = 0; y < 96; y++) {
          for (var x = 0; x < 96; x++) {
            final color = pixel(x, y);
            final i = 4 * (y * 96 + x);
            data.setAll(i, [color >> 16, (color >> 8) & 255, color & 255, 255]);
          }
        }
        return classifyDrawingRarity(data, 96, 96);
      }

      expect(grade((x, y) => inks.first), PlayfulRarity.r);
      expect(
        grade(
          (x, y) => x > 26 && x < 70 && y > 8 && y < 80 ? 0x303030 : 0xffffff,
        ),
        PlayfulRarity.r,
      );
      expect(
        grade((x, y) => x ~/ 2 % 2 == 0 ? 0xffffff : 0x222222),
        PlayfulRarity.ssr,
      );
      expect(grade((x, y) => inks[x ~/ 32]), PlayfulRarity.sr);
      expect(grade((x, y) => inks[(x ~/ 3 + y ~/ 3) % 2]), PlayfulRarity.ssr);
      expect(grade((x, y) => inks[(x ~/ 2 + y ~/ 2) % 6]), PlayfulRarity.ur);
    },
  );

  test(
    'only rendered art survives a fresh archive, isolated by owner',
    () async {
      final dir = await Directory.systemTemp.createTemp('jovian-playful-');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      messenger.setMockMethodCallHandler(channel, (call) async => dir.path);
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await dir.delete(recursive: true);
      });
      // Use the rendered asset here. The platform drawing bridge runs in a
      // WebView and is tested separately from owner-scoped storage.
      final art = LocalDoodle(
        color: await File(
          'src/features/synastry/assets/chips.png',
        ).readAsBytes(),
        suggestion: null,
        seed: 42,
        segmented: true,
        wide: false,
        rarity: PlayfulRarity.sr,
      );
      final report = localReport('薯片', art);
      final entry = PlayfulEntry.create('小可', report: report);
      final manual = PlayfulEntry.create(
        '小可',
        manual: const SynastryObject(name: '鼠标'),
        score: 82,
      );
      final store = PlayfulArchive('owner-a');
      await Future.wait([store.add(entry, art.color), store.add(manual, null)]);
      expect(store.temporary(entry.id), isFalse);
      expect(await PlayfulArchive('owner-b').read(), isEmpty);
      final reopened = PlayfulArchive('owner-a');
      final entries = await reopened.read();
      expect(entries, hasLength(2));
      expect(entries.singleWhere((e) => e.id == manual.id).score, 82);
      final original = entries.singleWhere((e) => e.id == entry.id);
      final replay = original.fullReport(await reopened.image(entry.id));
      expect(replay.title, report.title);
      expect(replay.meters, report.meters);
      expect(replay.outcomes.first.values, report.outcomes.first.values);
      expect(replay.drawing!.rarity, PlayfulRarity.sr);
      final variants = {
        for (var i = 0; i < 12; i++)
          localReport('薯片', art, meterSeed: i).meters.join('/'),
      };
      expect(variants.length, greaterThan(5));
      final old = entry.toJson()
        ..remove('meterSeed')
        ..remove('rarity');
      final previous = PlayfulEntry.parse(old)!.fullReport(art.color);
      expect(previous.meters, ['形影不离', '默契程度', '下班概率']);
      expect(previous.outcomes.first.values, [100, 93, 0]);
      expect(replay.lines, report.lines);
      expect(replay.drawing!.png, orderedEquals(art.color));
      expect(PlayfulEntry.parse(old)!.staffRole, report.replies.first);
      final duplicate = PlayfulEntry.create('小可', report: report);
      await store.add(duplicate, art.color);
      await store.assignRole(entry.id, report.replies[1].label);
      final unaffected = (await reopened.read()).singleWhere(
        (e) => e.id == duplicate.id,
      );
      expect(unaffected.staffRole, report.replies.first);
      await store.remove(duplicate.id);
      final issued = (await reopened.read()).singleWhere(
        (e) => e.id == entry.id,
      );
      expect(issued.staffRole, report.replies[1]);
      expect(issued.staffNumber, entry.staffNumber);
      expect(issued.staffNumber, matches(RegExp(r'^\d{4}$')));
      expect((await reopened.image(entry.id)), orderedEquals(art.color));
      await reopened.remove(entry.id);
      await store.assignRole(entry.id, report.replies.last.label);
      expect((await store.read()).single.name, '鼠标');
      expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
    },
  );

  testWidgets(
    'manual records have readable badges without photos on a narrow phone',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final archive = PlayfulArchive('badge-manual');
      for (final score in [82, 95]) {
        await archive.add(
          PlayfulEntry.create(
            '小可',
            manual: const SynastryObject(name: '一起加班的无线鼠标'),
            score: score,
          ),
          null,
        );
      }
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.dark),
          home: Scaffold(
            body: PlayfulHistory(
              archive: archive,
              terms: const [],
              confirmDelete: () async => false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final cards = find.byType(PlayfulStaffBadge);
      expect(cards, findsNWidgets(2));
      expect(find.text('搭子事务所'), findsNWidgets(2));
      expect(find.text('默契度 82%'), findsOneWidget);
      expect(find.text('默契度 95%'), findsOneWidget);
      expect(
        tester.getRect(cards.first).bottom,
        lessThan(tester.getRect(cards.last).top),
      );
      await tester.tap(find.byTooltip('删除合盘记录').first);
      await tester.pumpAndSettle();
      expect(cards, findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty fun slot requests input and only saves the actual object', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: SynastryPage(
            useSampleProfiles: true,
            loadPlaces: () async => [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder item) async {
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    await tap(find.byKey(const ValueKey('synastry-items')));
    // Force the in-memory fallback instead of waiting for host file IO in fake time.
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final start = find.byKey(const ValueKey('synastry-item-start'));
    final archive = tester
        .widget<SynastryObjectPage>(find.byType(SynastryObjectPage))
        .archive!;
    for (final (index, demo) in playfulSamples.indexed) {
      await archive.add(
        PlayfulEntry.create('测试', report: demo, sample: index),
        null,
      );
    }
    await tap(start);
    expect(find.byType(PlayfulReport), findsNothing);
    expect(find.text('从相册选择'), findsOneWidget);
    expect(
      tester.getBottomRight(find.byTooltip('关闭')).dy,
      lessThan(tester.getTopRight(find.text('拍照识别')).dy),
    );
    await tap(find.byTooltip('关闭'));
    await tap(find.byKey(const ValueKey('synastry-add-object')));
    returnPhoto(tester);
    await tester.pumpAndSettle();
    final garden = tester.state(find.byType(SynastryObjectPage));
    await tap(start);
    final report = find.byType(PlayfulReport);
    expect(ModalRoute.of(tester.element(report)), isA<PopupRoute<void>>());
    final glass = find.byKey(const ValueKey('playful-report-glass'));
    expect(tester.widget(glass), isA<BackdropFilter>());
    expect(
      tester.widget<Dialog>(find.byType(Dialog)).backgroundColor,
      Colors.transparent,
    );
    final page = find.descendant(of: report, matching: find.byType(Scaffold));
    expect(tester.widget<Scaffold>(page).backgroundColor, Colors.transparent);
    expect(tester.state(find.byType(SynastryObjectPage)), same(garden));
    expect(start.hitTestable(), findsNothing);
    final panel = tester.getRect(report);
    expect((panel.center - const Offset(195, 422)).distance, lessThan(.01));
    expect(panel.left, greaterThan(16));
    expect(panel.top, greaterThan(48));
    expect(find.text('分享').hitTestable(), findsOneWidget);
    await tap(find.text('合盘解读'));
    expect(find.text('相处建议'), findsOneWidget);
    expect(tester.getRect(report), panel);
    expect(
      tester.widget<PlayfulReport>(find.byType(PlayfulReport)).report.partner,
      '小水杯',
    );
    await tap(find.text('签发'));
    await tap(find.text('带薪躺平官'));
    final badge = find.byType(PlayfulStaffBadge);
    final number = tester.widget<PlayfulStaffBadge>(badge).number;
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(find.text('返回趣味合盘'));
    expect(tester.state(find.byType(SynastryObjectPage)), same(garden));
    expect(start.hitTestable(), findsOneWidget);
    await tap(find.byTooltip('合盘记录'));
    expect(find.text('小水杯'), findsOneWidget);
    expect(badge, findsOneWidget);
    expect(find.text('在岗'), findsOneWidget);
    expect(find.text('带薪躺平官'), findsOneWidget);
    expect(find.text(number), findsOneWidget);
    for (final s in playfulSamples) {
      expect(find.text(s.partner), findsNothing);
    }
    await tap(find.text('小水杯'));
    expect(tester.getSize(report), const Size(390, 844));
    expect(tester.getRect(glass), tester.getRect(report));
    await tap(find.text('签发'));
    await tap(find.text('下班提醒员'));
    expect(find.text('职位未能同步到合盘记录，请重试'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(find.text('返回合盘记录'));
    expect(find.text('下班提醒员'), findsOneWidget);
    expect(find.text('早退'), findsOneWidget);
    expect(find.text(number), findsOneWidget);
    await tap(find.byTooltip('搜索合盘记录'));
    await tester.enterText(find.byType(TextField), '水杯');
    await tester.pumpAndSettle();
    await tap(find.byTooltip('删除合盘记录'));
    await tap(find.text('删除'));
    expect(find.text('小水杯'), findsNothing);
    expect(find.text('没有找到匹配的合盘记录。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'small fun report scrolls and dismisses without leaving the garden',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final sample = playfulSamples.first;
      final entry = PlayfulEntry.create('测试', report: sample, sample: 0);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(1.45)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(playfulResultRoute(context, entry, report: sample)),
                child: const Text('开始合盘'),
              ),
            ),
          ),
        ),
      );
      final report = find.byType(PlayfulReport);
      Future<void> open() async {
        await tester.tap(find.text('开始合盘'));
        await tester.pumpAndSettle();
        final panel = tester.getRect(report);
        expect(panel.left, greaterThan(12));
        expect(panel.top, greaterThan(32));
        expect(find.text('返回趣味合盘').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      await open();
      await tester.ensureVisible(find.text(sample.cta));
      await tester.pumpAndSettle();
      await tester.tap(find.text(sample.cta));
      await tester.pumpAndSettle();
      expect(find.text(sample.sheetTitle), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(report, findsOneWidget);
      await tester.tap(find.byTooltip('关闭'));
      await tester.pumpAndSettle();
      expect(report, findsNothing);
      await open();
      await tester.tapAt(const Offset(5, 120));
      await tester.pumpAndSettle();
      expect(report, findsNothing);
      await open();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(report, findsNothing);
      expect(find.text('开始合盘').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('leaving a new report sends a light to the real history button', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.light),
        home: Scaffold(
          body: SynastryPage(
            useSampleProfiles: true,
            loadPlaces: () async => [],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const ValueKey('synastry-items')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    final history = tester.getCenter(find.byTooltip('合盘记录'));
    await tester.tap(find.byKey(const ValueKey('synastry-add-object')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    returnPhoto(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final trigger = find.byKey(const ValueKey('synastry-item-start'));
    final origin = tester.getCenter(trigger);
    await tester.tap(trigger);
    await tester.pump();
    final window = find.byKey(const ValueKey('playful-opening-window'));
    await tester.pump(const Duration(milliseconds: 32));
    final first = tester.getRect(window);
    expect((first.center - origin).distance, lessThan(2));
    await tester.pump(const Duration(milliseconds: 288));
    final halfway = tester.getRect(window);
    expect(halfway.width, greaterThan(first.width));
    expect(halfway.height, greaterThan(first.height));
    expect(halfway.center.dy, lessThan(first.center.dy));
    await tester.pump(const Duration(milliseconds: 360));
    expect(tester.getRect(window), const Rect.fromLTWH(0, 0, 390, 844));
    await tester.tap(find.text('返回趣味合盘'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 270));
    final orb = find.byKey(const ValueKey('synastry-report-dismiss-orb'));
    expect(orb, findsOneWidget);
    expect(find.byType(PlayfulReport), findsNothing);
    await tester.pump(const Duration(milliseconds: 675));
    final canvas = TestRecordingCanvas();
    tester.widget<CustomPaint>(orb).painter!.paint(canvas, tester.getSize(orb));
    final args = canvas.invocations.last.invocation.positionalArguments;
    expect(
      (tester.getTopLeft(orb) + (args[0] as Offset) - history).distance,
      lessThan(2),
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(orb, findsNothing);
    expect(
      find.byKey(const ValueKey('synastry-add-object')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('the photo is centered with each grade inside its upper right', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final png = File(
      'src/features/synastry/assets/chips.png',
    ).readAsBytesSync();
    for (final rank in PlayfulRarity.values) {
      tester.view.physicalSize = rank == PlayfulRarity.ssr
          ? const Size(320, 568)
          : const Size(390, 844);
      final drawing = LocalDoodle(
        color: png,
        suggestion: null,
        seed: rank == PlayfulRarity.sr ? 23 : 42,
        segmented: true,
        wide: true,
        rarity: rank,
      );
      final sample = localReport(
        rank == PlayfulRarity.sr ? '神秘搭子' : '薯片',
        drawing,
        meterSeed: 9,
      );
      await tester.pumpWidget(MaterialApp(home: PlayfulReport(report: sample)));
      await tester.pumpAndSettle();
      final art = find.byKey(const ValueKey('playful-report-art'));
      final stamp = find.byKey(const ValueKey('playful-rarity-stamp'));
      expect(
        find.byTooltip('手绘稀有度 ${rank.label} · ${rank.description}'),
        findsOneWidget,
      );
      final title = tester.getRect(find.text(sample.title));
      final seal = tester.getRect(stamp);
      final photo = tester.getRect(art);
      final memo = tester.getRect(find.byKey(const ValueKey('playful-speech')));
      final frame = tester.renderObject<RenderBox>(art);
      final imprint = tester.renderObject<RenderBox>(stamp);
      final local = MatrixUtils.transformRect(
        imprint.getTransformTo(frame),
        Offset.zero & imprint.size,
      );
      expect(local.left, greaterThan(0));
      expect(local.top, greaterThan(0));
      expect(local.right, lessThan(frame.size.width));
      expect(local.bottom, lessThan(frame.size.height / 2));
      expect(seal.center.dx, greaterThan(photo.center.dx));
      final page = tester.getRect(find.byType(PlayfulReport));
      expect(photo.center.dx, closeTo(page.center.dx, 2));
      expect(photo.width, greaterThan(page.width * .5));
      if (rank == PlayfulRarity.ssr) {
        expect(local.width, greaterThanOrEqualTo(frame.size.width * .5));
      }
      expect(seal.overlaps(title), isFalse);
      expect(seal.bottom, lessThan(memo.top));
      expect(
        seal.bottom,
        lessThan(tester.getRect(find.text(sample.outcomes.first.setup)).top),
      );
      await tester.tap(art);
      await tester.pumpAndSettle();
      expect(find.text(sample.lines[1]), findsOneWidget);
      expect(tester.getRect(stamp), seal);
    }
  });
  for (final sample in playfulSamples) {
    testWidgets(sample.title + ' fits a narrow phone with larger text', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(1.45)),
            child: child!,
          ),
          home: PlayfulReport(report: sample),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final art = find.byKey(const ValueKey('playful-report-art'));
      final bubble = find.byKey(const ValueKey('playful-speech'));
      final picture = tester.getRect(art);
      final memo = tester.getRect(bubble);
      expect(memo.left, greaterThan(picture.center.dx + picture.width * .25));
      expect(memo.top, greaterThan(picture.center.dy));
      expect(
        memo.bottom,
        lessThan(tester.getRect(find.text(sample.outcomes.first.setup)).top),
      );
      expect(find.text('戳我换一句'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text(sample.lines.first), findsOneWidget);
      for (var i = 0; i < sample.lines.length; i++) {
        await tester.tap(
          i.isEven ? find.text('戳我换一句') : find.text(sample.lines[i]),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(sample.lines[(i + 1) % sample.lines.length]),
          findsOneWidget,
        );
        expect(tester.getRect(art), picture);
      }
      Focus.of(tester.element(find.text('戳我换一句'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text(sample.lines[1]), findsOneWidget);
      await tester.ensureVisible(find.text(sample.cta));
      await tester.tap(find.text(sample.cta));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(sample.replies.last.label));
      await tester.tap(find.text(sample.replies.last.label));
      await tester.pumpAndSettle();
      expect(find.text(sample.replies.last.footer), findsOneWidget);
      if (sample.souvenir == '工牌') {
        expect(find.text(sample.cardTitle), findsOneWidget);
        expect(find.text(sample.replies.last.stamp), findsOneWidget);
        expect(find.text('存下这张工牌'), findsOneWidget);
        await tester.ensureVisible(find.text(sample.again));
        await tester.tap(find.text(sample.again));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(sample.replies.first.label));
        await tester.tap(find.text(sample.replies.first.label));
        await tester.pumpAndSettle();
        expect(find.text(sample.replies.first.label), findsOneWidget);
        expect(find.text(sample.replies.last.label), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
