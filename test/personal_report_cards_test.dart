import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/app/app_shell.dart';
import '../src/features/account/history/model/personal_report_data.dart';
import '../src/features/account/history/view/personal_report_page.dart';
import '../src/ui/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    // The widget host has no native audio events. Exercise silent fallback.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers.global/events'),
          (_) async => null,
        );
  });
  test('完整卡序按不同柱数排列，同一柱只记一次，未知名称不丢失', () {
    final report = PersonalReportData.fromSnapshot({
      'version': 1,
      'bazi': {
        'rawResult': [
          {
            'shenSha': {
              'year': [
                {'name': '新神煞'},
                {'name': '天乙贵人'},
                {'name': '天乙贵人'},
              ],
              'month': [
                {'name': '文昌贵人'},
                {'name': '新神煞'},
              ],
              'day': [
                {'name': '华盖'},
                {'name': '驿马'},
                {'name': '文昌贵人'},
              ],
              'hour': [
                {'name': '文昌贵人'},
              ],
            },
          },
        ],
      },
    }, origin: PersonalReportOrigin.archive)!;
    expect(report.rankedShenSha, ['文昌贵人', '新神煞', '天乙贵人', '华盖', '驿马']);
    expect(report.featuredShenSha, report.rankedShenSha.take(3));
  });

  final orbit = find.byKey(const ValueKey('personal-report-shensha-orbit'));
  final pack = find.byKey(const ValueKey('shen-pack'));
  final collect = find.byKey(const ValueKey('shen-collect'));
  final album = find.byKey(const ValueKey('shen-album-open'));
  Finder card(String name) => find.byKey(ValueKey(('shen-card', name)));

  Future<void> enter(WidgetTester tester) async {
    await tester.ensureVisible(orbit);
    await tester.pump();
    await tester.tap(orbit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(pack, findsOneWidget);
    expect(album, findsNothing);
    expect(collect, findsNothing);
  }

  testWidgets('神煞背景在深浅色下都铺满上下栏，拆包、翻牌时避开悬浮按钮', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 804);
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 20);
    tester.view.viewPadding = const FakeViewPadding(top: 28, bottom: 20);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final capture = GlobalKey();
    Future<void> theme(Brightness brightness) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: capture,
          child: MaterialApp(
            theme: jovianTheme(brightness),
            home: JovianShell(
              initialTab: JovianTab.destiny,
              buildPage: (context, tab, active, select) => JovianTabNavigator(
                active: active,
                child: const Scaffold(
                  body: PersonalReportPage(account: null, embedded: true),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Include the top and bottom margins behind the two floating bars.
    Future<void> checkSky(Finder control, {required bool dark}) async {
      final sky = tester.getRect(find.byKey(const ValueKey('shen-sky')));
      expect(sky, const Rect.fromLTWH(0, 0, 390, 804));
      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.forceMaterialTransparency, isTrue);
      expect(bar.backgroundColor, Colors.transparent);
      final dock = tester.getRect(
        find.byKey(const ValueKey('tab-dock-glass-surface')),
      );
      expect(dock.bottom, lessThanOrEqualTo(sky.bottom));
      expect(tester.getBottomLeft(control).dy, lessThan(dock.top));
      expect(
        tester.getTopLeft(control).dy,
        greaterThan(tester.getBottomLeft(find.byType(AppBar)).dy),
      );
      final levels = await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(capture),
        );
        final image = await boundary.toImage();
        try {
          final rgba = (await image.toByteData())!;
          final levels = <double>[];
          for (final y in [22, 140, 400, 690, 780]) {
            var total = 0;
            for (final x in [8, image.width - 9]) {
              for (var dy = -10; dy <= 10; dy++) {
                final index = 4 * ((y + dy) * image.width + x);
                total +=
                    rgba.getUint8(index) +
                    rgba.getUint8(index + 1) +
                    rgba.getUint8(index + 2);
              }
            }
            levels.add(total / (2 * 21 * 3));
          }
          return levels;
        } finally {
          image.dispose();
        }
      });
      expect(levels, everyElement(dark ? lessThan(95) : greaterThan(185)));
    }

    final flip = find.byKey(const ValueKey('shen-flip'));
    final progress = find.byKey(const ValueKey('shen-progress'));
    await theme(Brightness.light);
    await enter(tester);
    await checkSky(pack, dark: false);
    await theme(Brightness.dark);
    expect(pack, findsOneWidget);
    await checkSky(pack, dark: true);
    expect(find.text('神煞'), findsNothing);
    // Start over the illustration, far from the seam. The real app's nested
    // navigator must not consume the rightward stroke.
    final box = tester.getRect(pack);
    await tester.timedDragFrom(
      box.center - const Offset(0, 22),
      Offset(box.width * .44, 5),
      const Duration(milliseconds: 430),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    await checkSky(flip, dark: true);
    await tester.tap(flip);
    await tester.pumpAndSettle();
    expect(card('桃花'), findsOneWidget);
    await checkSky(progress, dark: true);
    await theme(Brightness.light);
    expect(card('桃花'), findsOneWidget);
    await checkSky(progress, dark: false);
    expect(find.text('下一张'), findsNothing);
    await tester.dragFrom(tester.getCenter(card('桃花')), const Offset(160, 0));
    await tester.pumpAndSettle();
    await tester.tap(flip);
    await tester.pumpAndSettle();
    expect(card('天乙贵人'), findsOneWidget);
    await checkSky(progress, dark: false);
    await tester.dragFrom(const Offset(25, 320), const Offset(124, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 530));
    await tester.pump();
    expect(pack, findsNothing);
    expect(orbit, findsOneWidget);
  });

  testWidgets('卡包内右滑不返回，在上半部靠右也能向左拆，卡片外侧右滑才退出', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.light),
        home: const Scaffold(
          body: PersonalReportPage(account: null, embedded: true),
        ),
      ),
    );
    await enter(tester);
    final box = tester.getRect(pack);
    await tester.dragFrom(
      box.center + const Offset(-50, 80),
      const Offset(126, 0),
    );
    await tester.pumpAndSettle();
    expect(pack, findsOneWidget);
    expect(find.byKey(const ValueKey('shen-torn-seam')), findsNothing);
    await tester.timedDragFrom(
      box.center + Offset(box.width * .29, -box.height * .13),
      Offset(-box.width * .46, 3),
      const Duration(milliseconds: 460),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shen-flip')), findsOneWidget);
    await tester.dragFrom(const Offset(16, 340), const Offset(137, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 530));
    await tester.pump();
    expect(orbit, findsOneWidget);
  });

  testWidgets('窄屏逐段拆同一包，左右滑和轻点都只翻当前牌，仅翻到 UR 时闪金', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.light),
        home: const Scaffold(
          body: PersonalReportPage(account: null, embedded: true),
        ),
      ),
    );
    await enter(tester);
    expect(find.text('向右滑动或轻点拆包'), findsNothing);
    final guide = find.byKey(const ValueKey('shen-gesture'));
    expect(guide, findsOneWidget);
    final rect = tester.getRect(pack);
    final seam = find.byKey(const ValueKey('shen-torn-seam'));
    Offset tip(double x) =>
        rect.topLeft + Offset(rect.width * x, rect.height * .11);
    final swipe = await tester.startGesture(tip(.08));
    for (final (x, dy) in [(.26, -6.0), (.48, 8.0), (.67, -4.0)]) {
      await swipe.moveTo(tip(x) + Offset(0, dy));
      await tester.pump(const Duration(milliseconds: 70));
      expect(tester.getRect(seam).right, closeTo(tip(x).dx, .5));
    }
    expect(guide, findsNothing);
    await swipe.moveTo(tip(.45));
    await tester.pump();
    expect(tester.getRect(seam).right, closeTo(tip(.67).dx, .5));
    await swipe.up();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(seam).right, closeTo(tip(.67).dx, .5));
    final resume = await tester.startGesture(tip(.64));
    await resume.moveTo(tip(.82));
    await tester.pump();
    await resume.moveTo(tip(1.04));
    await resume.up();
    await tester.pump();
    final back = find.byKey(const ValueKey('shen-card-back'));
    final flip = find.byKey(const ValueKey('shen-flip'));
    final light = find.byKey(const ValueKey('shen-gold-leak'));
    const order = ['桃花', '天乙贵人', '驿马', '文昌贵人', '华盖'];
    for (final (i, name) in order.indexed) {
      if (i > 0) {
        final face = card(order[i - 1]);
        final center = tester.getCenter(face);
        expect(find.byKey(const ValueKey('shen-next')), findsNothing);
        expect(find.text('下一张'), findsNothing);
        expect(find.byKey(const ValueKey('shen-progress')), findsOneWidget);
        await tester.timedDragFrom(
          center,
          const Offset(25, 0),
          const Duration(milliseconds: 450),
        );
        await tester.pumpAndSettle();
        expect(tester.getCenter(face), center);
        final swipe = await tester.startGesture(center);
        final side = i.isOdd ? -1.0 : 1.0;
        await swipe.moveBy(Offset(side * 86, 1));
        await tester.pump(const Duration(milliseconds: 120));
        final dragged = tester.getCenter(face).dx;
        expect((dragged - center.dx) * side, closeTo(86, 2));
        expect(flip, findsNothing);
        expect(find.text('$i / 5'), findsOneWidget);
        await swipe.up();
        await tester.pump();
        expect(
          (tester.getCenter(face).dx - dragged) * side,
          greaterThanOrEqualTo(-1),
        );
        await tester.pump(const Duration(milliseconds: 80));
        expect((tester.getCenter(face).dx - dragged) * side, greaterThan(0));
      }
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 6));
      expect(pack, findsNothing);
      expect(back, findsOneWidget);
      expect(flip, findsOneWidget);
      expect(light, findsNothing);
      expect(collect, findsNothing);
      for (final n in order) {
        expect(card(n), findsNothing);
      }
      expect(find.textContaining('超稀有'), findsNothing);
      expect(find.text('${i + 1} / 5'), findsOneWidget);
      expect(find.text('点击翻牌'), findsNothing);
      if (i == 0 || i == 1) {
        await tester.timedDrag(
          flip,
          const Offset(23, 0),
          const Duration(milliseconds: 480),
        );
        await tester.pumpAndSettle();
        expect(flip, findsOneWidget);
        expect(light, findsNothing);
        final side = i == 0 ? -1.0 : 1.0;
        final center = tester.getCenter(back);
        final turn = await tester.startGesture(center);
        await turn.moveBy(Offset(side * 76, 4));
        await tester.pump(const Duration(milliseconds: 130));
        expect((tester.getCenter(back).dx - center.dx) * side, greaterThan(1));
        expect(light, findsNothing);
        expect(card(name), findsNothing);
        await turn.moveBy(Offset(side * 50, 0));
        await turn.up();
      } else if (i.isEven) {
        await tester.tapAt(tester.getCenter(back));
      } else {
        await tester.tap(flip);
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      expect(light, i == 1 ? findsOneWidget : findsNothing);
      if (i == 1) {
        await tester.pump(const Duration(milliseconds: 840));
        expect(
          find.byKey(const ValueKey(('shen-companion', 3))),
          findsOneWidget,
        );
        for (final n in order) {
          expect(card(n), findsNothing);
        }
        await tester.tapAt(tester.getCenter(back));
      }
      await tester.pumpAndSettle();
      expect(card(name), findsOneWidget);
      expect(
        find.textContaining('超稀有'),
        i == 1 ? findsOneWidget : findsNothing,
      );
    }
    expect(find.text('5 / 5'), findsOneWidget);
    expect(find.text('全部收下'), findsOneWidget);
    await tester.dragFrom(tester.getCenter(card('华盖')), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(collect, findsOneWidget);
    await tester.tap(collect);
    await tester.pump();
    expect(card('天乙贵人'), findsNothing);
    expect(find.text('神煞'), findsOneWidget);
    expect(find.textContaining('整理、写作与系统学习'), findsOneWidget);
    await tester.tap(album);
    await tester.pumpAndSettle();
    for (int i = 0; i < 5; i++) {
      await tester.tap(find.byKey(ValueKey(('shen-style', i))));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(('shen-gallery', i))), findsOneWidget);
      final peach = find.byKey(const ValueKey(('shen-thumb', '桃花')));
      final ur = find.byKey(const ValueKey(('shen-thumb', '天乙贵人')));
      if (i == 1) {
        final firstPosition = tester.getTopLeft(peach);
        await tester.tap(find.text('稀有度'));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(ur), firstPosition);
        await tester.tap(find.text('命盘顺序'));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(peach), firstPosition);
      } else if (i == 2) {
        await tester.tap(peach);
        await tester.pumpAndSettle();
        expect(
          tester.getSize(peach).width,
          greaterThan(tester.getSize(ur).width),
        );
      }
      for (final name in order) {
        final thumb = find.byKey(ValueKey(('shen-thumb', name)));
        if (i == 3) {
          final list = find.descendant(
            of: find.byKey(const ValueKey(('shen-gallery', 3))),
            matching: find.byType(Scrollable),
          );
          await tester.scrollUntilVisible(thumb, 105, scrollable: list);
          await tester.pumpAndSettle();
        }
        expect(thumb, findsOneWidget, reason: 'gallery $i');
      }
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.byKey(const ValueKey(('shen-thumb', '桃花'))));
    await tester.pumpAndSettle();
    final pager = find.byKey(const ValueKey('shen-album'));
    expect(find.text('1  /  5'), findsOneWidget);
    for (final name in order.skip(1)) {
      await tester.drag(pager, const Offset(-260, 0));
      await tester.pumpAndSettle();
      expect(find.descendant(of: pager, matching: card(name)), findsOneWidget);
    }
    expect(find.text('5  /  5'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shen-album-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey(('shen-gallery', 4))), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shen-gallery-close')));
    await tester.pumpAndSettle();
    expect(album, findsOneWidget);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await enter(tester);
    await tester.tap(pack);
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(back, findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('报告弹层支持减少动效，短拖不自动开包，按钮可直接收卡', (tester) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.dark),
        home: const PersonalReportPage(account: null),
      ),
    );
    await enter(tester);
    await tester.timedDrag(
      pack,
      const Offset(40, 0),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();
    expect(pack, findsOneWidget);
    await tester.tap(pack);
    await tester.pump();
    for (int i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const ValueKey('shen-flip')));
      await tester.pump();
      if (i == 4) break;
      await tester.drag(
        find.byKey(const ValueKey('shen-slide')),
        const Offset(-140, 0),
      );
      await tester.pump();
    }
    expect(collect, findsOneWidget);
    await tester.tap(collect);
    await tester.pump();
    expect(album, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
