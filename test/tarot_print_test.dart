import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/ritual/tarot_deck.dart';
import '../src/features/divination/view/tarot_cards.dart';

void main() {
  testWidgets(
    'the deck bundles the back and 78 distinct full-bleed blue prints',
    (tester) async {
      final assets = (await AssetManifest.loadFromAssetBundle(
        rootBundle,
      )).listAssets().toSet();
      final prints = {
        for (final card in tarotDeck) TarotFaceArt.imageFor(card.id).assetName,
      };
      expect(prints, hasLength(78));
      const folder = 'src/features/divination/assets/tarot';
      expect(assets, containsAll([tarotBack, ...prints]));
      expect(assets, isNot(contains('$folder/nocturne-front.jpg')));
      for (final card in tarotDeck) {
        expect(
          TarotFaceArt.imageFor(card.id).assetName,
          '$folder/blue/${card.id}.webp',
        );
      }
    },
  );

  testWidgets(
    'daylight keeps the original back treatment and the blue face colors',
    (tester) async {
      expect(tarotRingImage.imageProvider, tarotBackImage);
      for (final theme in [ThemeData.light(), ThemeData.dark()]) {
        for (final (widget, image) in [
          (const TarotBackArt(), tarotBackImage),
          (
            const TarotFaceArt(cardId: 'major-0'),
            TarotFaceArt.imageFor('major-0'),
          ),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              themeAnimationDuration: Duration.zero,
              home: Center(
                child: SizedBox(width: 94, height: 188, child: widget),
              ),
            ),
          );
          final print = find.descendant(
            of: find.byWidget(widget),
            matching: find.byType(Image),
          );
          expect(tester.widget<Image>(print).image, image);
          expect(tester.widget<Image>(print).color, isNull);
          expect(
            find.descendant(
              of: find.byWidget(widget),
              matching: find.byType(ColorFiltered),
            ),
            widget is TarotBackArt && theme.brightness == Brightness.light
                ? findsNWidgets(2)
                : findsNothing,
          );
        }
      }
    },
  );

  testWidgets(
    'turning the card keeps the selected ID and rotates the full print',
    (tester) async {
      final draw = TarotDraw.fromJson({
        'deck': 'rider-waite-smith',
        'deckVersion': 1,
        'spread': TarotSpread.situationInfluenceTrend.id,
        'drawnAt': '2026-12-14T12:00:00Z',
        'cards': [
          for (final (index, id) in [
            'major-2',
            'cups-9',
            'pentacles-8',
          ].indexed)
            {
              'card': tarotDeck.singleWhere((c) => c.id == id).toJson(),
              'orientation': index == 1 ? 'reversed' : 'upright',
              'slot': [6, 41, 76][index],
              'position': TarotPosition.values[index].id,
            },
        ],
      });
      for (final dark in [false, true]) {
        for (final card in draw.cards) {
          Widget view(bool face) => MaterialApp(
            theme: dark ? ThemeData.dark() : ThemeData.light(),
            themeAnimationDuration: Duration.zero,
            home: Center(
              child: SizedBox(
                width: 94,
                height: 188,
                child: TarotTurningCard(
                  card: card,
                  revealed: face,
                  reducedMotion: dark,
                ),
              ),
            ),
          );
          await tester.pumpWidget(view(false));
          await tester.pump(const Duration(milliseconds: 440));
          expect(find.image(tarotBackImage), findsOneWidget);
          expect(find.byType(TarotFaceArt), findsNothing);
          final back = tester.getRect(find.byType(TarotBackArt));
          await tester.pumpWidget(view(true));
          if (!dark) {
            await tester.pump(const Duration(milliseconds: 42));
            expect(find.image(tarotBackImage), findsOneWidget);
            await tester.pump(const Duration(milliseconds: 430));
          }
          expect(find.image(tarotBackImage), findsNothing);
          final face = find.byType(TarotFaceArt);
          expect(tester.getRect(face), back);
          final rotation = tester.widget<RotatedBox>(
            find.ancestor(of: face, matching: find.byType(RotatedBox)),
          );
          expect(
            rotation.quarterTurns,
            card.face.orientation == TarotOrientation.reversed ? 2 : 0,
          );
          final print = find.descendant(of: face, matching: find.byType(Image));
          expect(print, findsOneWidget);
          expect(tester.getRect(print), back);
          expect(tester.widget<Image>(print).fit, BoxFit.fill);
          expect(
            find.descendant(
              of: face,
              matching: find.image(TarotFaceArt.imageFor(card.face.card.id)),
            ),
            findsOneWidget,
          );
          expect(
            find.ancestor(
              of: find.image(TarotFaceArt.imageFor(card.face.card.id)),
              matching: find.byType(ColorFiltered),
            ),
            findsNothing,
            reason: 'daylight ink must stay outside the illustration',
          );
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
}
