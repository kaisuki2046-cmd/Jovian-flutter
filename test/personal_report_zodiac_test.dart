import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/view/personal_report_page.dart';

void main() {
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
