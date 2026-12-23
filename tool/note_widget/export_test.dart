// Regenerate with flutter test --no-pub tool/note_widget/export_test.dart.
// Render each palette once. Both native widgets add the local date at display time.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../src/features/fortune/model/fortune_daily_note_archive.dart';
import '../../src/features/fortune/model/fortune_note_content.dart';
import '../../src/features/fortune/view/fortune_widget_deck.dart';
import '../../src/ui/theme.dart';

void main() {
  testWidgets('export launcher artwork from the daily note sheets', (
    tester,
  ) async {
    const size = FortuneWidgetDeck.size;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final loader = FontLoader('JovianSansSC')
      ..addFont(rootBundle.load('src/ui/assets/NotoSansSC-Regular.otf'));
    await tester.runAsync(() => loader.load());
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(Navigator));
    await tester.runAsync(() async {
      final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
      for (final name in assets.listAssets()) {
        if (name.contains('/note_stickers/') && name.endsWith('.png')) {
          await precacheImage(
            AssetImage(name),
            context,
            onError: (error, _) => throw error,
          );
        }
      }
    });
    final folder = Directory('widget_art/notes')..createSync(recursive: true);
    final boundary = GlobalKey();
    final theme = jovianTheme(Brightness.light);
    for (var phase = 0; phase < 8; phase++) {
      final note = FortuneDailyNote.forDate(DateTime(1970, 1, 1 + phase));
      for (final topic in FortuneNoteTopic.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: RepaintBoundary(
              key: boundary,
              child: FortuneWidgetDeck(
                note: note,
                topic: topic,
                reserveDate: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final center = tester.getCenter(
          find.byKey(const ValueKey('widget-note-date')),
        );
        expect(center.dx, closeTo(size.width / 2, .01));
        expect(center.dy, closeTo(81, 1));
        final frame = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(boundary),
        );
        await tester.runAsync(() async {
          final img = await frame.toImage(pixelRatio: 1.5);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          img.dispose();
          File(
            '${folder.path}/note_${topic.index}_$phase.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          if (topic == FortuneNoteTopic.daily && phase == 0) {
            final directory = Directory(
              'android/app/src/main/res/drawable-nodpi',
            )..createSync(recursive: true);
            File(
              '${directory.path}/daily_note_preview.png',
            ).writeAsBytesSync(bytes.buffer.asUint8List());
          }
        });
      }
    }
  });
}
