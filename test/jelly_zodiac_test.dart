import 'dart:ui' as ui;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/model/personal_report_data.dart';
import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/jelly_assistant.dart';
import '../src/features/divination/view/jelly_outfit.dart';

void main() {
  testWidgets(
    'Every sign covers both ear cups and leaves the forehead and face clear',
    (tester) async {
      await tester.runAsync(() async {
        for (final clip in JellyEars.zodiac) {
          final recorder = ui.PictureRecorder();
          JellyOutfitPainter((
            clothes: JellyClothes.none,
            hat: JellyHat.none,
            ears: clip,
            tone: JellyTone.original,
          )).paint(Canvas(recorder), const Size.square(640));
          final picture = recorder.endRecording();
          final image = await picture.toImage(640, 640);
          final pixels = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          image.dispose();
          picture.dispose();
          bool painted(int left, int top, int right, int bottom) {
            for (var y = top; y < bottom; y++) {
              for (var x = left; x < right; x++) {
                if (pixels.getUint8((y * 640 + x) * 4 + 3) > 60) return true;
              }
            }
            return false;
          }

          expect(painted(35, 220, 110, 330), isTrue, reason: clip.name);
          expect(painted(530, 220, 605, 330), isTrue, reason: clip.name);
          expect(painted(160, 0, 440, 439), isFalse, reason: clip.name);
          // JellyAssistant clips the painted portrait below the feet.
          expect(painted(0, 573, 640, 640), isFalse, reason: clip.name);
          if (clip == JellyEars.sagittarius) {
            expect(painted(444, 415, 625, 564), isTrue);
          }
        }
      });
    },
  );

  test(
    'Only a confirmed Sun, not the Moon or a sample fallback, awards ear clips',
    () {
      String? sun(List<num?> degrees) => sunSignFromSnapshot({
        'western': {
          'rawResult': [
            for (final degree in degrees)
              {
                'positions': [
                  {'planet': 'Moon', 'longitude': 355},
                  if (degree != null) {'planet': 'Sun', 'longitude': degree},
                ],
              },
          ],
        },
      });
      expect(JellyEars.zodiac.length, 12);
      expect(JellyEars.zodiac.map((v) => v.sign).toSet().length, 12);
      for (var i = 0; i < 12; i++) {
        expect(
          JellyEars.forSun(sun([30 * i, 30 * i + 29.999])),
          JellyEars.zodiac[i],
        );
        expect(JellyEars.forSun(JellyEars.zodiac[i].sign), JellyEars.zodiac[i]);
      }
      expect(
        JellyEars.forSun(PersonalReportData.sample.zodiacSigns['Sun']),
        JellyEars.aries,
      );
      expect(JellyEars.forSun(sun([29.99, 30])), isNull);
      expect(JellyEars.forSun(sun([60, null])), isNull);
      expect(JellyEars.forSun(sun([])), isNull);
      expect(JellyEars.forSun(sun([double.nan])), isNull);
      expect(JellyEars.forSun('未知'), isNull);
    },
  );

  testWidgets('An already worn zodiac hat is restored as an ear accessory', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'jovian.guide.outfit.v1': 'scarf/sagittarius/none/lilac',
    });
    addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
    await tester.pumpWidget(
      const MaterialApp(
        home: GuideForm(previewOfflineRitual: true, sunSign: '射手'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<JellyAssistant>(
            find.byKey(const ValueKey('guide-assistant-head')),
          )
          .outfit,
      (
        clothes: JellyClothes.scarf,
        hat: JellyHat.none,
        ears: JellyEars.sagittarius,
        tone: JellyTone.lilac,
      ),
    );
  });

  for (final compact in [false, true]) {
    testWidgets(
      'Try on all twelve, grant only the profile sign, persist and change accounts (compact: $compact)',
      (tester) async {
        FlutterSecureStorage.setMockInitialValues({
          'jovian.guide.outfit.v1': 'scarf/bow/wings/lilac',
        });
        addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
        await tester.binding.setSurfaceSize(
          compact ? const Size(320, 568) : const Size(390, 844),
        );
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final sun = ValueNotifier<String?>(null);
        addTearDown(sun.dispose);
        final app = MaterialApp(
          theme: compact ? ThemeData.dark() : ThemeData.light(),
          home: ValueListenableBuilder<String?>(
            valueListenable: sun,
            builder: (_, sign, _) =>
                GuideForm(previewOfflineRitual: true, sunSign: sign),
          ),
        );
        Future<void> tap(Finder target) async {
          await tester.ensureVisible(target);
          await tester.tap(target);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        JellyOutfit preview() => tester
            .widget<JellyAssistant>(find.byType(JellyAssistant).last)
            .outfit;
        JellyOutfit saved() => tester
            .widget<JellyAssistant>(
              find.byKey(const ValueKey('guide-assistant-head')),
            )
            .outfit;
        Future<void> open() async {
          await tap(find.byKey(const ValueKey('guide-wardrobe')));
          expect(find.text('衣橱'), findsOneWidget);
          await tap(find.text('星座耳机装饰'));
        }

        await tester.pumpWidget(app);
        await tester.pumpAndSettle();
        await open();
        expect(preview().ears, JellyEars.aries);
        expect(find.text('戴上并保存'), findsNothing);
        expect(saved().hat, JellyHat.bow);
        sun.value = '白羊';
        await tester.pumpAndSettle();
        expect(find.text('已获得'), findsOneWidget);
        for (final clip in JellyEars.zodiac) {
          await tap(find.byKey(ValueKey('jelly-sign-${clip.name}')));
          expect(preview().ears, clip);
          expect(preview().hat, JellyHat.bow);
          expect(
            find.text('戴上并保存'),
            clip == JellyEars.aries ? findsOneWidget : findsNothing,
          );
          expect(saved().hat, JellyHat.bow);
        }
        await tap(find.byTooltip('返回衣橱'));
        expect(preview(), saved());
        await tap(find.text('星座耳机装饰'));
        await tap(find.byKey(const ValueKey('jelly-sign-pisces')));
        await tap(find.text('试戴我的星座'));
        await tap(find.text('戴上并保存'));
        expect(saved(), (
          clothes: JellyClothes.scarf,
          hat: JellyHat.bow,
          ears: JellyEars.aries,
          tone: JellyTone.lilac,
        ));
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();
        expect(saved().ears, JellyEars.aries);
        sun.value = '水瓶座';
        await tester.pumpAndSettle();
        expect(saved().ears, JellyEars.none);
        expect(saved().hat, JellyHat.bow);
        await open();
        expect(preview().ears, JellyEars.aquarius);
        await tap(find.text('戴上并保存'));
        expect(saved().ears, JellyEars.aquarius);
        await tap(find.byKey(const ValueKey('guide-wardrobe')));
        expect(find.text('水瓶座'), findsOneWidget);
        await tap(find.text('眼镜'));
        expect(preview().ears, JellyEars.aquarius);
        expect(preview().hat, JellyHat.glasses);
        await tap(find.text('卷羊角'));
        expect(preview().ears, JellyEars.ram);
        expect(preview().hat, JellyHat.glasses);
        await tap(find.byType(CloseButton).last);
        expect(saved().ears, JellyEars.aquarius);
      },
    );
  }
}
