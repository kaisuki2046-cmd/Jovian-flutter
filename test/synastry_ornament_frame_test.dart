import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/synastry/model/synastry_relationship.dart';
import '../src/features/synastry/view/synastry_ornament_frame.dart';

void main() {
  testWidgets('ornament spreads from both crests and can be retargeted', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final context = tester.element(find.byType(Scaffold));
    await tester.runAsync(
      () => precacheImage(
        const ExactAssetImage(SynastryOrnamentFrame.asset),
        context,
      ),
    );
    const key = ValueKey('frame');
    Future<void> select(
      SynastryRelationship? relationship, {
      bool reduced = false,
    }) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 240,
                height: 480,
                child: SynastryOrnamentFrame(
                  merge: const AlwaysStoppedAnimation(0),
                  relationship: relationship,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Future<Uint8List> capture() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return Uint8List.sublistView(data!);
      }))!;
    }

    int peakAlpha(Uint8List pixels, int x, int y) {
      var peak = 0;
      for (var dy = y; dy < y + 48; dy++) {
        for (var dx = x; dx < x + 24; dx++) {
          final alpha = pixels[(dy * 240 + dx) * 4 + 3];
          if (alpha > peak) peak = alpha;
        }
      }
      return peak;
    }

    await select(null);
    await tester.pumpAndSettle();
    final neutral = await capture();
    const romance = SynastryRelationship.romance;
    await select(romance);
    await tester.pump(const Duration(milliseconds: 575));
    final middle = await capture();
    for (final y in [0, 432]) {
      expect(peakAlpha(neutral, 108, y), inInclusiveRange(70, 85));
      expect(peakAlpha(middle, 108, y), greaterThan(240));
      for (final x in [0, 216]) {
        expect(peakAlpha(middle, x, y), closeTo(peakAlpha(neutral, x, y), 1));
      }
    }

    await select(SynastryRelationship.friendship);
    final interrupted = await capture();
    expect(interrupted, orderedEquals(middle));
    await tester.pumpAndSettle();
    final finished = await capture();
    for (final x in [0, 216]) {
      expect(peakAlpha(finished, x, 210), greaterThan(240));
    }
    await select(null, reduced: true);
    expect(await capture(), orderedEquals(neutral));
  });
}
