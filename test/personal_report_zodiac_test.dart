import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/view/personal_report_page.dart';
import '../src/features/account/history/view/zodiac_emblem.dart';

void main() {
  testWidgets('each sun sign pairs its symbol with its own portrait', (
    tester,
  ) async {
    const labels = '白羊 金牛 双子 巨蟹 狮子 处女 天秤 天蝎 射手 摩羯 水瓶 双鱼';
    expect(ZodiacArt.bySign.length, 12);
    expect(ZodiacArt.bySign[''], isNull);
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    for (final (i, label) in labels.split(' ').indexed) {
      final art = ZodiacArt.bySign[label]!;
      expect(art.glyph, String.fromCharCode(0x2648 + i));
      final number = (i + 1).toString().padLeft(2, '0');
      expect(art.file, '${number}_${art.name}');
      final context = tester.element(find.byType(Scaffold));
      await tester.runAsync(() => precacheImage(art.image, context));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 80,
              height: 108,
              child: FittedBox(child: ZodiacEmblem(art)),
            ),
          ),
        ),
      );
      await tester.pump();
      final emblem = find.byType(ZodiacEmblem);
      final layers = find.descendant(
        of: emblem,
        matching: find.byType(CustomPaint),
      );
      expect(
        layers.first,
        paints
          ..path(style: PaintingStyle.stroke)
          ..path(style: PaintingStyle.stroke)
          ..something(
            (method, args) =>
                method == #drawPath &&
                (args.last as Paint).color != Colors.black,
          ),
      );
      double ornamentAngle() {
        late double angle;
        expect(
          layers.last,
          paints..something((method, args) {
            if (method != #rotate) return false;
            angle = args.first as double;
            return true;
          }),
        );
        return angle;
      }

      final before = ornamentAngle();
      final portrait = tester.getRect(
        find.descendant(of: emblem, matching: find.byType(RawImage)),
      );
      // A single ornament can be at rest for up to 3.25 seconds.
      for (var sample = 0; sample < 12; sample++) {
        await tester.pump(const Duration(milliseconds: 400));
        if (ornamentAngle() != before) break;
      }
      expect(ornamentAngle(), isNot(before), reason: label);
      expect(
        tester.getRect(
          find.descendant(of: emblem, matching: find.byType(RawImage)),
        ),
        portrait,
      );
      expect(
        find.descendant(of: emblem, matching: find.image(art.image)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<RawImage>(
              find.descendant(of: emblem, matching: find.byType(RawImage)),
            )
            .image,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Aries keeps staggered tip blossoms and its seasonal accents', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ZodiacEmblem(ZodiacArt.aries))),
    );
    await tester.pump();
    final ornaments = find
        .descendant(
          of: find.byType(ZodiacEmblem),
          matching: find.byType(CustomPaint),
        )
        .last;
    List<double> turns() {
      final angles = <double>[];
      final pattern = paints;
      for (final pivot in [
        const Offset(12.4, 40.2),
        const Offset(69.2, 35.4),
      ]) {
        pattern.something(
          (method, args) =>
              method == #translate &&
              args[0] == pivot.dx &&
              args[1] == pivot.dy,
        );
        pattern.something((method, args) {
          if (method != #rotate) return false;
          angles.add((args.first as double).abs());
          return true;
        });
      }
      expect(ornaments, pattern);
      return angles;
    }

    // Five daisies (two circles per centre) and two coloured dots.
    expect(ornaments, paintsExactlyCountTimes(#drawCircle, 5 * 2 + 2));
    expect(turns(), [0, 0]);
    final peaks = [0.0, 0.0];
    for (var i = 1; i <= 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final angles = turns();
      if (i == 8) {
        expect(angles.where((a) => a == 0), hasLength(1));
        expect(angles, contains(greaterThan(.04)));
      }
      for (final (index, value) in angles.indexed) {
        if (value > peaks[index]) peaks[index] = value;
      }
    }
    expect(peaks, everyElement(greaterThan(.4)));
  });

  testWidgets('seasonal motion pauses offscreen and respects reduced motion', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final platform = tester.binding.platformDispatcher;
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scroll,
            child: const Column(
              children: [ZodiacEmblem(ZodiacArt.aries), SizedBox(height: 1000)],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    scroll.jumpTo(400);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    scroll.jumpTo(0);
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('report cards multiply the matching sign beneath their text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final platform = tester.binding.platformDispatcher;
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    const signs = [
      '01_aries',
      '05_leo',
      '06_virgo',
      '12_pisces',
      '03_gemini',
      '12_pisces',
      '01_aries',
      '04_cancer',
      '02_taurus',
    ];
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final context = tester.element(find.byType(Scaffold));
    await tester.runAsync(() async {
      for (final sign in signs.toSet()) {
        await precacheImage(
          ResizeImage(
            AssetImage('src/features/account/history/assets/zodiac/$sign.png'),
            width: 256,
          ),
          context,
        );
      }
    });
    await tester.pumpWidget(
      const MaterialApp(home: PersonalReportPage(account: null)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('星座'));
    await tester.pumpAndSettle();
    expect(find.byType(ZodiacEmblem), findsNothing);
    final deck = find.byKey(const ValueKey('personal-report-zodiac-deck'));
    final art = find.byKey(const ValueKey('personal-report-zodiac-art'));
    for (final (index, sign) in signs.indexed) {
      if (index > 0) await tester.tap(find.byTooltip('下一张星座卡'));
      await tester.pumpAndSettle();
      final provider = tester.widget<Image>(art).image as ResizeImage;
      expect(
        (provider.imageProvider as AssetImage).assetName,
        endsWith('/$sign.png'),
      );
      final ring = tester
          .widget<RawImage>(
            find.descendant(of: art, matching: find.byType(RawImage)),
          )
          .image!;
      expect(
        deck,
        paints..something((method, args) {
          if (method != #drawImageRect || !ring.isCloneOf(args.first)) {
            return false;
          }
          final paint = args.last as Paint;
          return paint.blendMode == BlendMode.multiply &&
              paint.color.a > 0 &&
              paint.color.a < .5;
        }),
        reason: sign,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
