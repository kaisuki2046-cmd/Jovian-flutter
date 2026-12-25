import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import '../src/features/synastry/model/playful_badge.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey, MethodChannel;
import '../src/features/synastry/control/local_capture.dart';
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

void expectPaperSeal(WidgetTester tester, {double side = 80}) {
  final paper = tester.renderObject<RenderBox>(
    find.byKey(const ValueKey('playful-report-art')),
  );
  final stamp = tester.renderObject<RenderBox>(
    find.byKey(const ValueKey('playful-rarity-stamp')),
  );
  final rect = MatrixUtils.transformRect(
    stamp.getTransformTo(paper),
    Offset.zero & stamp.size,
  );
  final slip = tester.renderObject<RenderBox>(
    find.byKey(const ValueKey('playful-report-slip')),
  );
  final label = MatrixUtils.transformRect(
    slip.getTransformTo(paper),
    Offset.zero & slip.size,
  );
  expect(rect.bottom, closeTo(side / 3, .01));
  expect(paper.size.width - rect.center.dx, closeTo(38, .01));
  expect(rect.overlaps(label), isTrue);
  expect(rect.center.dx, greaterThan(label.right));
  expect(rect.center.dy, lessThan(0));
  expect(rect.width, closeTo(side, .01));
  expect(rect.height, closeTo(side, .01));
}

// An unissued badge animates throughout the report. Advance past the
// finite layout and sheet transitions without waiting for idle frames.
Future<void> pumpReport(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    // A widget host has no native player. Exercise the silent fallback.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers.global/events'),
          (_) async => null,
        );
  });

  test(
    'a reissue always changes both draws and legacy roles retain their seal',
    () {
      expect(StaffPalette.values, hasLength(10));
      expect(StaffStamp.values.map((s) => s.label).toSet(), hasLength(10));
      final report = localReport(
        '水杯',
        LocalDoodle(
          color: Uint8List(0),
          seed: 42,
          suggestion: null,
          segmented: true,
          wide: false,
        ),
      );
      final raw = PlayfulEntry.create('小可', report: report).toJson();
      for (final (i, palette) in StaffPalette.values.indexed) {
        final stamp = StaffStamp.values[i];
        raw['badgePalette'] = palette.name;
        raw['badgeStamp'] = stamp.name;
        final design = PlayfulEntry.parse(raw)!.staffDesign;
        expect(design, (palette: palette, stamp: stamp));
        final next = drawStaffDesign(previous: design);
        expect(next.palette, isNot(design.palette));
        expect(next.stamp, isNot(design.stamp));
      }
      raw
        ..remove('badgePalette')
        ..remove('badgeStamp');
      for (final reply in report.replies) {
        raw['role'] = reply.label;
        final old = PlayfulEntry.parse(raw)!;
        expect(old.issuedBadge!.role, reply.label);
        expect(old.staffDesign.palette, StaffPalette.mint);
        expect(old.staffDesign.stamp.label, reply.stamp);
      }
    },
  );

  test('only a round silhouette supports a ball, and ears require a toy', () {
    LocalDoodle shape(bool round, {String? hint, bool segmented = true}) {
      final pixels = Uint8List(96 * 96 * 4);
      for (var y = 0; y < 96; y++) {
        for (var x = 0; x < 96; x++) {
          final dx = x - 48, dy = y - 48;
          final inside = round
              ? dx * dx + dy * dy < 39 * 39
              : y > 5 && y < 91 && dx.abs() < (y < 26 ? 10 : 23);
          if (inside) pixels[(y * 96 + x) * 4 + 3] = 255;
        }
      }
      return LocalDoodle(
        color: Uint8List(0),
        suggestion: hint,
        seed: 7,
        segmented: segmented,
        wide: false,
        analysis: analyzeDrawingPixels(pixels, 96, 96),
      );
    }

    final tall = shape(false), disk = shape(true);
    expect(resolveObjectName(tall, '乒乓球'), isNot('乒乓球'));
    expect(resolveObjectName(tall, '玩偶'), '长耳兔玩偶');
    expect(resolveObjectName(tall, '水瓶'), '水瓶');
    expect(resolveObjectName(disk, '乒乓球'), '乒乓球');
    expect(resolveObjectName(disk, '玩偶'), '玩偶');
    expect(resolveObjectName(shape(false, hint: '水杯'), '玩偶'), '水杯');
    expect(resolveObjectName(shape(false, segmented: false), '漫画书'), '表情包');
  });

  test(
    'photo subjects, nicknames and specific corrections choose relevant stories',
    () {
      final art = LocalDoodle(
        color: Uint8List(0),
        suggestion: '玩偶',
        seed: 42,
        segmented: true,
        wide: false,
      );
      final pet = localReport('团团', art, recognized: '仓鼠', meterSeed: 1);
      expect(pet.title, '原地千里');
      expect(pet.lines, contains(contains('团团')));
      expect(
        pet.meters,
        everyElement(isIn(['囤粮天分', '夜班出勤', '跑轮热情', '腮帮容量', '开饭默契', '作息重叠'])),
      );
      final saved = PlayfulEntry.create('小可', report: pet);
      final entry = PlayfulEntry.parse(saved.toJson())!;
      final again = entry.fullReport(art.color);
      expect(again.title, pet.title);
      expect(again.note, pet.note);
      expect(again.lines, pet.lines);
      expect(again.meters, pet.meters);
      expect(again.outcomes.first.values, pet.outcomes.first.values);
      expect(again.insight, pet.insight);
      expect(entry.staffRole, pet.replies.first);
      for (final (name, recognized, job) in [
        ('小葵', '水杯', '追光小队长'),
        ('耳机包', null, '物证管理员'),
        ('毛绒小熊', null, '拥抱质检员'),
        ('冰美式咖啡', null, '灵魂唤醒师'),
        ('团团', null, '拥抱质检员'),
        ('青柠味薯片', null, '袋口守门员'),
      ]) {
        final r = localReport(name, art, recognized: recognized, meterSeed: 0);
        expect(r.replies.first.label, job);
      }
    },
  );

  test(
    'each topic rotates in full with stable, distinct dialogue and scores',
    () {
      final art = LocalDoodle(
        color: Uint8List(0),
        suggestion: null,
        seed: 71,
        segmented: true,
        wide: true,
      );
      final allTitles = <String>{};
      for (final (name, count) in [
        ('神秘搭子', 12),
        ('向日葵', 4),
        ('毛绒玩具', 4),
        ('表情包', 7),
        for (final name in [
          '鼠标',
          '耳机',
          '键盘',
          '咖啡',
          '奶茶',
          '水杯',
          '手机',
          '充电线',
          '电脑',
          '枕头',
          '书',
          '猫',
          '背包',
          '雨伞',
          '眼镜',
          '口红',
          '相机',
          '钢笔',
          '饼干',
          '运动鞋',
          '仓鼠',
          '薯片',
          '茉莉清抹',
          '玩偶陈列',
          '长耳兔玩偶',
          '印花',
          '周边货架',
          '运动球',
          '汽车',
          '卡带',
          '闺蜜合照',
          '气球',
          '时钟',
          '发夹',
          '卫衣',
          '吉他',
          '球拍',
          '钥匙',
          '吉祥物',
          '摆件',
          '碗',
        ])
          (name, 3),
      ]) {
        final seen = <String>{};
        final lines = <String>{};
        var previous = <String>{};
        for (var i = 0; i < count; i++) {
          final r = localReport(name, art);
          expect(seen.add(r.title), isTrue, reason: name);
          expect(allTitles.add(r.title), isTrue, reason: '$name / ${r.title}');
          expect(lines.add(r.lines.first), isTrue);
          expect(r.lines.toSet(), hasLength(8));
          expect(r.hook, contains(r.replies.first.label));
          expect(r.question, contains(r.replies.first.label));
          final jobs = r.replies.map((o) => o.label).toSet();
          expect(jobs, hasLength(3));
          expect(jobs.intersection(previous), isEmpty, reason: name);
          expect(jobs, isNot(contains('带薪躺平官')));
          expect(jobs, isNot(contains('下班提醒员')));
          previous = jobs;
          final next = otherStaffRoles(r, r.replies, r.replies.first.label);
          expect(next.map((r) => r.label).toSet(), hasLength(3));
          for (final role in next) {
            expect(jobs, isNot(contains(role.label)));
            final record = PlayfulEntry.create('我', report: r).toJson()
              ..['role'] = role.label;
            expect(PlayfulEntry.parse(record)!.staffRole, role);
          }
          expect(r.meters.toSet(), hasLength(3));
          expect(r.outcomes.map((s) => s.setup).toSet(), hasLength(3));
          for (final outcome in r.outcomes) {
            expect(outcome.values, everyElement(inInclusiveRange(1, 100)));
          }
          final restored = PlayfulEntry.parse(
            PlayfulEntry.create('我', report: r).toJson(),
          )!.fullReport(art.png);
          expect(restored.lines, r.lines);
          expect(restored.replies, r.replies);
          expect(restored.question, r.question);
          expect(restored.title, r.title);
          expect(restored.outcomes.first.punch, r.outcomes.first.punch);
        }
        expect(localReport(name, art).title, isNot(seen.last));
      }
    },
  );

  test(
    'previous archives keep the original story even when the new vocabulary matches',
    () {
      final art = LocalDoodle(
        color: Uint8List(0),
        suggestion: null,
        seed: 1,
        segmented: true,
        wide: true,
      );
      final old = PlayfulEntry.create(
        '我',
        report: localReport('雏菊', art, legacyStory: true, meterSeed: 15),
      ).toJson()..remove('story');
      final saved = PlayfulEntry.parse(old)!;
      expect(saved.fullReport(art.png).title, '物证确凿');
      expect(saved.staffRole!.label, '搬迁办主任');
    },
  );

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

      expect(PlayfulRarity.values.map((g) => g.label), [
        'N',
        'R',
        'SR',
        'SSR',
        'UR',
      ]);
      expect(grade((x, y) => inks.first), PlayfulRarity.n);
      expect(
        grade(
          (x, y) => x > 26 && x < 70 && y > 8 && y < 80 ? 0x303030 : 0xffffff,
        ),
        PlayfulRarity.n,
      );
      expect(grade((x, y) => inks[(x ~/ 7 + y ~/ 7) % 2]), PlayfulRarity.r);
      expect(grade((x, y) => inks[(x ~/ 5 + y ~/ 5) % 2]), PlayfulRarity.sr);
      expect(
        grade((x, y) => x ~/ 2 % 2 == 0 ? 0xffffff : 0x222222),
        PlayfulRarity.sr,
      );
      expect(
        grade((x, y) => x.isEven ? 0xffffff : 0x222222),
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
      final normal = entry.toJson()..['rarity'] = 'n';
      expect(
        PlayfulEntry.parse(normal)!.fullReport(art.png).drawing!.rarity,
        PlayfulRarity.n,
      );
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
      expect(PlayfulEntry.parse(old)!.staffRole!.label, '袋口守门员');
      old['role'] = '带薪躺平官';
      expect(PlayfulEntry.parse(old)!.staffRole!.footer, '躺平也算全勤');
      final duplicate = PlayfulEntry.create('小可', report: report);
      await store.add(duplicate, art.color);
      final issue = (role: report.replies[1].label, design: drawStaffDesign());
      await store.issueBadge(entry.id, issue);
      final unaffected = (await reopened.read()).singleWhere(
        (e) => e.id == duplicate.id,
      );
      expect(unaffected.staffRole, report.replies.first);
      await store.remove(duplicate.id);
      final issued = (await reopened.read()).singleWhere(
        (e) => e.id == entry.id,
      );
      expect(issued.staffRole, report.replies[1]);
      expect(issued.issuedBadge, issue);
      final newIssue = (
        role: issue.role,
        design: drawStaffDesign(previous: issue.design),
      );
      await store.issueBadge(entry.id, newIssue);
      expect(
        (await reopened.read())
            .singleWhere((e) => e.id == entry.id)
            .issuedBadge,
        newIssue,
      );
      expect(issued.staffNumber, entry.staffNumber);
      expect(issued.staffNumber, matches(RegExp(r'^\d{4}$')));
      expect((await reopened.image(entry.id)), orderedEquals(art.color));
      await reopened.remove(entry.id);
      await store.issueBadge(entry.id, issue);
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
    final closeRect = tester.getRect(find.byTooltip('关闭'));
    final cameraRect = tester.getRect(find.widgetWithText(ListTile, '拍照识别'));
    expect(closeRect.size, const Size.square(48));
    expect(closeRect.right, greaterThan(cameraRect.right));
    expect(closeRect.bottom, lessThanOrEqualTo(cameraRect.top));
    expect(cameraRect.top - closeRect.bottom, lessThan(8));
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
    expect(find.text('签发').hitTestable(), findsOneWidget);
    await tap(find.text('合盘解读'));
    expect(find.text('相处建议'), findsOneWidget);
    expect(tester.getRect(report), panel);
    expect(
      tester.widget<PlayfulReport>(find.byType(PlayfulReport)).report.partner,
      '小水杯',
    );
    final options = tester.widget<PlayfulReport>(report).report.replies;
    await tap(find.text('签发'));
    for (final option in options) {
      expect(find.text(option.label), findsOneWidget);
    }
    await tap(find.text(options[1].label));
    final badge = find.byType(PlayfulStaffBadge);
    final firstBadge = tester.widget<PlayfulStaffBadge>(badge);
    final number = firstBadge.number;
    final backdrop = find.byType(PlayfulBadgeBackdrop);
    expect(backdrop, findsNothing);
    final capture = find
        .ancestor(of: badge, matching: find.byType(RepaintBoundary))
        .first;
    final boundary = tester.renderObject<RenderRepaintBoundary>(capture);
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final pixels = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        int alpha(double x, double y) => pixels.getUint8(
          4 *
                  ((image.height * y).floor() * image.width +
                      (image.width * x).floor()) +
              3,
        );
        expect(alpha(.12, .1), 0); // Upper stationery pattern must not leak.
        expect(alpha(.5, .05), 255); // Lanyard.
        expect(alpha(.5, .17), 0); // Centre of the metal loop.
        expect(alpha(.4, .6), 255); // Card face.
        expect(alpha(.02, .6), 0);
      } finally {
        image.dispose();
      }
    });
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(find.text('返回趣味合盘'));
    expect(tester.state(find.byType(SynastryObjectPage)), same(garden));
    expect(start.hitTestable(), findsOneWidget);
    await tap(find.byTooltip('合盘记录'));
    expect(find.text('小水杯'), findsOneWidget);
    expect(badge, findsOneWidget);
    expect(backdrop, findsOneWidget);
    expect(tester.widget<PlayfulStaffBadge>(badge).design, firstBadge.design);
    expect(find.text(firstBadge.stamp), findsOneWidget);
    expect(find.text(options[1].label), findsOneWidget);
    expect(find.text(number), findsOneWidget);
    for (final s in playfulSamples) {
      expect(find.text(s.partner), findsNothing);
    }
    await tap(find.text('小水杯'));
    expect(tester.getSize(report), const Size(390, 844));
    expect(tester.getRect(glass), tester.getRect(report));
    await tap(find.text('查看'));
    expect(tester.widget<PlayfulStaffBadge>(badge).design, firstBadge.design);
    await tap(find.text('换个职位'));
    for (final option in options) {
      expect(find.text(option.label), findsNothing);
    }
    final alternatives = find.ancestor(
      of: find.byKey(const ValueKey('staff-option')),
      matching: find.byType(OutlinedButton),
    );
    expect(alternatives, findsNWidgets(3));
    await tap(alternatives.last);
    final secondBadge = tester.widget<PlayfulStaffBadge>(badge);
    expect(secondBadge.design.palette, isNot(firstBadge.design.palette));
    expect(secondBadge.stamp, isNot(firstBadge.stamp));
    expect(find.text('工牌未能同步到合盘记录，请重试'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(find.text('返回合盘记录'));
    expect(find.text(secondBadge.role), findsOneWidget);
    expect(tester.widget<PlayfulStaffBadge>(badge).footer, secondBadge.footer);
    expect(tester.widget<PlayfulStaffBadge>(badge).design, secondBadge.design);
    expect(find.text(secondBadge.stamp), findsOneWidget);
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
  testWidgets('every grade bridges the blue slip, grid and white print', (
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
        analysis: analyzeDrawingPixels(Uint8List(96 * 96 * 4), 96, 96),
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
      await pumpReport(tester);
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
      final stage = tester.getSize(
        find.byKey(const ValueKey('playful-illustration')),
      );
      expect(frame.size.height, greaterThan(stage.height * .95));
      expectPaperSeal(tester);
      expect(seal.center.dx, greaterThan(photo.center.dx));
      final page = tester.getRect(find.byType(PlayfulReport));
      expect(photo.center.dx, closeTo(page.center.dx, 2));
      expect(photo.width, greaterThan(page.width * .72));
      final image = find.descendant(of: art, matching: find.byType(Image));
      expect(tester.getSize(image).width, greaterThan(frame.size.width * .95));
      expect(tester.getSize(image).height, greaterThan(frame.size.height * .9));
      final print = tester.renderObject<RenderBox>(image);
      expect(print.getTransformTo(frame).getMaxScaleOnAxis(), greaterThan(1.1));
      final decoration =
          tester.widget<DecoratedBox>(stamp).decoration as BoxDecoration;
      expect(
        decoration.image!.image,
        AssetImage('src/features/synastry/assets/wax-${rank.name}.png'),
      );
      expect(seal.overlaps(title), isFalse);
      expect(seal.overlaps(memo), isFalse);
      expect(
        seal.bottom,
        lessThan(tester.getRect(find.text(sample.outcomes.first.setup)).top),
      );
      await tester.tap(art);
      await pumpReport(tester);
      expect(find.text(sample.lines[1]), findsOneWidget);
      expect(tester.getRect(stamp), seal);
    }
  });
  testWidgets(
    'full photos keep their edges and long dialogue wraps on the side',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final drawing = LocalDoodle(
        color: File(
          'src/features/synastry/assets/jasmine.png',
        ).readAsBytesSync(),
        suggestion: null,
        seed: 42,
        segmented: false,
        wide: false,
        rarity: PlayfulRarity.ssr,
      );
      final sample = localReport('一个很长很长的名', drawing, meterSeed: 42);
      await tester.pumpWidget(MaterialApp(home: PlayfulReport(report: sample)));
      await pumpReport(tester);
      final art = find.byKey(const ValueKey('playful-report-art'));
      final image = find.descendant(of: art, matching: find.byType(Image));
      final photo = tester.widget<Image>(image);
      expect(photo.fit, BoxFit.contain);
      expect(photo.alignment, Alignment.center);
      expect(tester.getRect(image), tester.getRect(art));
      final bubble = find.byKey(const ValueKey('playful-speech'));
      final hint = find.text('戳我换一句');
      final fixedHint = tester.getCenter(hint);
      for (final line in sample.lines) {
        final memo = tester.getRect(bubble);
        final caption = tester.getRect(find.text(line));
        expect(memo.contains(caption.topLeft), isTrue);
        expect(memo.contains(caption.bottomRight), isTrue);
        expect(memo.center.dx, greaterThan(tester.getCenter(art).dx));
        expect((tester.getCenter(hint) - fixedHint).distance, lessThan(.01));
        await tester.tap(hint);
        await pumpReport(tester);
      }
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'expression hints help unnamed drawings without overriding the subject',
    () {
      final pixels = Uint8List(96 * 96 * 4)..fillRange(0, 96 * 96 * 4, 255);
      void dot(int x, int y, int side) {
        for (var i = 0; i < side; i++) {
          for (var j = 0; j < side; j++) {
            pixels.setAll(((y + i) * 96 + x + j) * 4, [55, 40, 35, 255]);
          }
        }
      }

      dot(30, 40, 6);
      dot(60, 40, 6);
      expect(analyzeDrawingPixels(pixels, 96, 96).expression, isNull);
      dot(46, 52, 4);
      final analysis = analyzeDrawingPixels(pixels, 96, 96);
      expect(analysis.expression!.contains(const Offset(.5, .56)), isTrue);
      final art = LocalDoodle(
        color: Uint8List(0),
        suggestion: null,
        seed: 19,
        wide: true,
        segmented: true,
        analysis: analysis,
      );
      expect(
        localReport('神秘搭子', art, meterSeed: 0).replies.first.label,
        '对视冠军',
      );
      expect(
        localReport(
          '神秘搭子',
          art,
          recognized: '玩偶',
          meterSeed: 0,
        ).replies.first.label,
        '拥抱质检员',
      );
      expect(
        localReport(
          '鼠标',
          art,
          recognized: '玩偶',
          meterSeed: 0,
        ).replies.first.label,
        '首席背锅侠',
      );
    },
  );

  testWidgets('badge uses the limiting axis and includes detached fine marks', (
    tester,
  ) async {
    final pixels = Uint8List(96 * 96 * 4)..fillRange(0, 96 * 96 * 4, 255);
    for (var y = 27; y < 68; y++) {
      for (var x = 30; x < 68; x++) {
        pixels.setAll((y * 96 + x) * 4, [170, 25, 50, 255]);
      }
    }
    pixels.setAll((15 * 96 + 22) * 4, [35, 20, 10, 255]);
    final png = File(
      'src/features/synastry/assets/chips.png',
    ).readAsBytesSync();
    for (final size in const [Size(720, 1110), Size(1120, 690)]) {
      final analysis = analyzeDrawingPixels(pixels, 96, 96, size: size);
      final ink = analysis.inkBounds;
      expect(ink.contains(const Offset(22 / 96, 15 / 96)), isTrue);
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 105,
              height: 109,
              child: PlayfulBadgePortrait(
                initial: analysis,
                image: Image.memory(png, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final frame = tester
          .getRect(find.byType(PlayfulBadgePortrait))
          .deflate(3);
      final view = tester.getRect(find.byType(Image));
      final photo = Alignment.center.inscribe(
        applyBoxFit(BoxFit.contain, size, view.size).destination,
        view,
      );
      final content = Rect.fromLTWH(
        photo.left + ink.left * photo.width,
        photo.top + ink.top * photo.height,
        ink.width * photo.width,
        ink.height * photo.height,
      );
      expect((content.center - frame.center).distance, lessThan(.01));
      expect(frame.inflate(.01).contains(content.topLeft), isTrue);
      expect(frame.inflate(.01).contains(content.bottomRight), isTrue);
      expect(
        size.width > size.height ? content.width : content.height,
        closeTo(size.width > size.height ? frame.width : frame.height, .01),
      );
    }
  });

  testWidgets('speech and hint follow available paper and avoid the seal', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final png = File(
      'src/features/synastry/assets/chips.png',
    ).readAsBytesSync();
    for (final corner in ['upper-left', 'lower-right', 'solid']) {
      final pixels = Uint8List(96 * 96 * 4);
      for (var y = 0; y < 96; y++) {
        for (var x = 0; x < 96; x++) {
          final blank =
              (corner == 'upper-left' && x < 52 && y < 55) ||
              (corner == 'lower-right' && x > 42 && y > 43);
          pixels.setAll(
            (y * 96 + x) * 4,
            blank ? [255, 255, 255, 255] : [48, 130, 32, 255],
          );
        }
      }
      final analysis = analyzeDrawingPixels(pixels, 96, 96);
      final sample = localReport(
        '表情包',
        LocalDoodle(
          color: png,
          suggestion: null,
          seed: 8,
          wide: true,
          segmented: false,
          analysis: analysis,
        ),
        meterSeed: 2,
      );
      await tester.pumpWidget(MaterialApp(home: PlayfulReport(report: sample)));
      await pumpReport(tester);
      final art = find.byKey(const ValueKey('playful-report-art'));
      final memo = find.byKey(const ValueKey('playful-speech'));
      final hint = find.text('戳我换一句');
      final footprint = tester
          .getRect(memo)
          .expandToInclude(tester.getRect(hint));
      final paper = tester.getRect(art);
      final seal = tester.getRect(
        find.byKey(const ValueKey('playful-rarity-stamp')),
      );
      expect(footprint.overlaps(seal), isFalse);
      expectPaperSeal(tester);
      expect(seal.overlaps(tester.getRect(find.text(sample.title))), isFalse);
      if (corner == 'solid') {
        expect(footprint.top, greaterThan(paper.bottom - 2));
      }
      if (corner == 'upper-left') {
        expect(footprint.right, lessThan(paper.center.dx));
        expect(footprint.bottom, lessThan(paper.center.dy));
      } else if (corner == 'lower-right') {
        expect(footprint.left, greaterThan(paper.center.dx));
        expect(footprint.top, greaterThan(paper.center.dy));
      }
      final picture = find.descendant(of: art, matching: find.byType(Image));
      final before = tester.getRect(picture);
      expect(before.center.dx, closeTo(paper.center.dx, .01));
      expect(before.center.dy, closeTo(paper.center.dy, .01));
      expect(footprint.contains(paper.center), isFalse);
      await tester.tap(hint);
      await pumpReport(tester);
      expect(tester.getRect(picture), before);
      expect(find.text(sample.lines[1]), findsOneWidget);
      expect(
        tester.getRect(memo).expandToInclude(tester.getRect(hint)),
        footprint,
      );
    }
  });

  testWidgets(
    'seal size previews in place, persists across reports and resets',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      Future<void> open(PlayfulRarity rank, {bool history = false}) async {
        // Simulate a subject whose head is at the top right of the cutout.
        final pixels = Uint8List(96 * 96 * 4);
        for (var y = 7; y < 27; y++) {
          for (var x = 68; x < 92; x++) {
            pixels[(y * 96 + x) * 4 + 3] = 255;
          }
        }
        final sample = localReport(
          '神秘搭子',
          LocalDoodle(
            color: File(
              'src/features/synastry/assets/chips.png',
            ).readAsBytesSync(),
            suggestion: null,
            seed: 42,
            segmented: true,
            wide: false,
            analysis: analyzeDrawingPixels(pixels, 96, 96),
            rarity: rank,
          ),
          meterSeed: 9,
          storyTitle: '眼熟得很',
        );
        await tester.pumpWidget(
          MaterialApp(
            home: PlayfulReport(report: sample, fromHistory: history),
          ),
        );
        await pumpReport(tester);
      }

      Future<void> tap(String label) async {
        await tester.tap(find.text(label));
        await pumpReport(tester);
      }

      final slider = find.byKey(const ValueKey('playful-seal-slider'));
      final memo = find.byKey(const ValueKey('playful-speech'));
      final stamp = find.byKey(const ValueKey('playful-rarity-stamp'));
      await open(PlayfulRarity.n);
      expectPaperSeal(tester);
      final art = find.byKey(const ValueKey('playful-report-art'));
      final picture = find.descendant(of: art, matching: find.byType(Image));
      final beforePicture = tester.getRect(picture);
      await tap('印章大小');
      final before = tester.getRect(memo);
      final finger = await tester.startGesture(tester.getCenter(slider));
      await finger.moveBy(const Offset(160, 0));
      await tester.pump();
      expectPaperSeal(tester, side: 120);
      expect(tester.getRect(picture), beforePicture);
      final frame = tester.renderObject<RenderBox>(art);
      final image = tester.renderObject<RenderBox>(picture);
      final head = image.localToGlobal(
        Offset(
          image.size.width / 2,
          (image.size.height - image.size.width) / 2 +
              image.size.width * 7 / 96,
        ),
        ancestor: frame,
      );
      expect(head.dy, greaterThan(120 / 3));
      expect(
        tester.getRect(stamp).overlaps(tester.getRect(find.text('眼熟得很'))),
        isFalse,
      );
      expect(tester.getRect(memo), before);
      expect(tester.getRect(stamp).overlaps(before), isFalse);
      await finger.up();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('缩小印章'));
      await tester.pumpAndSettle();
      expect(find.text('149%'), findsOneWidget);
      await tap('完成');
      expectPaperSeal(tester, side: 119.2);
      await tester.pumpWidget(const SizedBox.shrink());
      await open(PlayfulRarity.ur, history: true);
      expectPaperSeal(tester, side: 119.2);
      await tap('印章大小');
      await tester.drag(slider, const Offset(-160, 0));
      await tester.pumpAndSettle();
      expectPaperSeal(tester, side: 40);
      final focus = tester.widget<FocusableActionDetector>(
        find.descendant(
          of: slider,
          matching: find.byType(FocusableActionDetector),
        ),
      );
      focus.focusNode!.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expectPaperSeal(tester, side: 40.8);
      await tap('重置');
      expectPaperSeal(tester);
      await tap('完成');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the issue pill moves continuously until activation and respects reduced motion',
    (tester) async {
      final sample = playfulSamples.singleWhere((s) => s.souvenir == '工牌');
      final action = find.byKey(const ValueKey('playful-issue-action'));
      final pill = find.byKey(const ValueKey('playful-issue-pulse'));
      double offset() => tester.widget<Transform>(pill).transform.entry(0, 3);
      for (final reduced in [true, false]) {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: PlayfulReport(report: sample),
            ),
          ),
        );
        final row = tester.getRect(action);
        // Check both directions over several seconds, including the former
        // quiet interval. The full touch target must never shift.
        for (var i = 0; i < 24; i++) {
          await tester.pump(Duration(milliseconds: i == 0 ? 80 : 160));
          final peak = reduced ? 0.0 : (i.isEven ? 4.0 : -4.0);
          expect(offset(), closeTo(peak, .01));
          expect(tester.getRect(action), row);
        }
        if (!reduced) {
          Focus.of(tester.element(find.text('签发'))).requestFocus();
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(find.text(sample.replies.first.label), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tester.pump(const Duration(milliseconds: 850));
          await tester.pump(const Duration(milliseconds: 104));
          expect(offset(), 0);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('only issuing a badge drops, swings twice and stamps it once', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final sample = playfulSamples.singleWhere((s) => s.souvenir == '工牌');
    final issued = <StaffIssue>[];
    await tester.pumpWidget(
      MaterialApp(
        home: PlayfulReport(
          report: sample,
          onIssue: (value) async {
            issued.add(value);
          },
        ),
      ),
    );
    await pumpReport(tester);
    Future<void> tap(String label) async {
      final item = find.text(label);
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    final badge = find.byType(PlayfulStaffBadge);
    final drop = find.byKey(const ValueKey('badge-drop'));
    final swing = find.byKey(const ValueKey('badge-swing'));
    final press = find.byKey(const ValueKey('badge-press'));
    final save = find.text('存下这张工牌').hitTestable();
    PlayfulStaffBadge card() => tester.widget<PlayfulStaffBadge>(badge);
    await tap('签发');
    Focus.of(
      tester.element(find.text(sample.replies.first.label)),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(issued, hasLength(1));
    expect(tester.getBottomLeft(badge).dy, lessThan(0));
    expect(card().showSeal, isFalse);
    expect(save, findsNothing);
    var ms = 0;
    Future<void> advanceTo(int time) async {
      await tester.pump(Duration(milliseconds: time - ms));
      ms = time;
    }

    double last = 1;
    for (final time in [420, 650, 880, 1110]) {
      await advanceTo(time);
      final angle = tester.widget<Transform>(swing).transform.entry(1, 0);
      expect(angle.abs(), lessThan(last.abs()));
      expect(angle.sign, time == 420 || time == 880 ? 1 : -1);
      last = angle;
    }
    await advanceTo(1399);
    expect(press, findsOneWidget);
    expect(card().showSeal, isFalse);
    await advanceTo(1400);
    expect(card().showSeal, isTrue);
    expect(save, findsNothing);
    await advanceTo(1800);
    await tester.pumpAndSettle();
    expect(save, findsOneWidget);
    expect(drop, findsNothing);
    expect(press, findsNothing);
    expect(card().design, issued.single.design);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap('查看');
    expect(drop, findsNothing);
    expect(card().showSeal, isTrue);
    expect(card().design, issued.single.design);
    await tap(sample.again);
    await tester.tap(find.text(sample.replies.last.label));
    await tester.pump();
    expect(drop, findsOneWidget);
    expect(issued, hasLength(2));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(badge, findsNothing);
    expect(tester.takeException(), isNull);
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
      await pumpReport(tester);
      expect(tester.takeException(), isNull);
      final art = find.byKey(const ValueKey('playful-report-art'));
      final bubble = find.byKey(const ValueKey('playful-speech'));
      final picture = tester.getRect(art);
      final memo = tester.getRect(bubble);
      final hint = tester.getRect(
        find.ancestor(of: find.text('戳我换一句'), matching: find.byType(Row)),
      );
      expect(picture.contains(memo.topLeft), isTrue);
      expect(picture.contains(memo.bottomRight), isTrue);
      expect(picture.contains(hint.bottomRight), isTrue);
      expect(memo.contains(picture.center), isFalse);
      expect(
        memo.center.dx,
        sample.chips
            ? lessThan(picture.center.dx)
            : greaterThan(picture.center.dx),
      );
      expect(hint.top, greaterThan(memo.bottom));
      expect(hint.center.dx, closeTo(memo.center.dx, 3));
      final hintStyle = tester.widget<Text>(find.text('戳我换一句')).style!;
      expect(hintStyle.fontFamily, 'JovianSansSC');
      for (final label in [
        sample.title,
        sample.note,
        sample.outcomes.first.setup,
        sample.outcomes.first.punch,
      ]) {
        final style = tester.widget<Text>(find.text(label)).style!;
        expect(style.fontFamily, hintStyle.fontFamily, reason: label);
      }
      expect(
        find.descendant(of: bubble, matching: find.text('戳我换一句')),
        findsNothing,
      );
      expect(
        memo.bottom,
        lessThan(tester.getRect(find.text(sample.outcomes.first.setup)).top),
      );
      expect(find.text('戳我换一句'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await pumpReport(tester);
      expect(find.text(sample.lines.first), findsOneWidget);
      for (var i = 0; i < sample.lines.length; i++) {
        final lineStyle = tester
            .widget<Text>(find.text(sample.lines[i]))
            .style!;
        expect(lineStyle.fontFamily, hintStyle.fontFamily);
        expect(lineStyle.fontWeight, hintStyle.fontWeight);
        expect(lineStyle.fontSize, greaterThan(hintStyle.fontSize!));
        await tester.tap(
          i.isEven ? find.text('戳我换一句') : find.text(sample.lines[i]),
        );
        await pumpReport(tester);
        expect(
          find.text(sample.lines[(i + 1) % sample.lines.length]),
          findsOneWidget,
        );
        expect(tester.getRect(art), picture);
      }
      Focus.of(tester.element(find.text('戳我换一句'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpReport(tester);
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
        final first = tester.widget<PlayfulStaffBadge>(
          find.byType(PlayfulStaffBadge),
        );
        expect(find.text(first.stamp), findsOneWidget);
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
