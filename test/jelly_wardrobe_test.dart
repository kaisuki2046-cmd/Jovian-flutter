import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/guide_form.dart';
import '../src/features/divination/view/jelly_assistant.dart';
import '../src/features/divination/view/jelly_outfit.dart';

void main() {
  testWidgets(
    'Old mouse clips become wings without changing the hat or clothes',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'jovian.guide.outfit.v1': 'scarf/sprout/mouse',
      });
      addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
      await tester.pumpWidget(
        const MaterialApp(home: GuideForm(previewOfflineRitual: true)),
      );
      await tester.pumpAndSettle();
      final head = tester.widget<JellyAssistant>(
        find.byKey(const ValueKey('guide-assistant-head')),
      );
      expect(head.outfit, (
        clothes: JellyClothes.scarf,
        hat: JellyHat.sprout,
        ears: JellyEars.wings,
        tone: JellyTone.original,
      ));
    },
  );

  testWidgets(
    'Wardrobe previews, cancels, saves, restores and resets on a small screen',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const app = MaterialApp(home: GuideForm(previewOfflineRitual: true));
      Future<void> tap(Finder item) async {
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      JellyOutfit current() => tester
          .widget<JellyAssistant>(
            find.byKey(const ValueKey('guide-assistant-head')),
          )
          .outfit;
      final open = find.byKey(const ValueKey('guide-wardrobe'));
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(current(), plainJelly);
      await tap(open);
      expect(find.text('女仆套装'), findsNothing);
      expect(find.text('圣诞套装'), findsNothing);
      JellyOutfit preview() => tester
          .widget<JellyAssistant>(find.byType(JellyAssistant).last)
          .outfit;
      for (final item in ['女仆上衣', '眼镜', '蕾丝边']) {
        await tap(find.text(item));
      }
      const maid = (
        clothes: JellyClothes.maid,
        hat: JellyHat.glasses,
        ears: JellyEars.lace,
        tone: JellyTone.original,
      );
      expect(preview(), maid);
      await tap(find.text('不戴'));
      expect(preview().ears, JellyEars.lace);
      expect(preview().hat, JellyHat.none);
      await tap(find.text('眼镜'));
      expect(preview(), maid);
      await tap(find.text('恢复默认'));
      for (final item in ['圣诞裙', '圣诞帽', '冬青铃']) {
        await tap(find.text(item));
      }
      await tap(find.byTooltip('圣诞红'));
      expect(preview(), (
        clothes: JellyClothes.christmas,
        hat: JellyHat.santa,
        ears: JellyEars.holly,
        tone: JellyTone.red,
      ));
      await tap(find.text('云朵裙'));
      expect(preview(), (
        clothes: JellyClothes.sailor,
        hat: JellyHat.santa,
        ears: JellyEars.holly,
        tone: JellyTone.red,
      ));
      await tap(find.byType(CloseButton).last);
      expect(current(), plainJelly);
      await tap(open);
      await tap(find.text('星空斗篷'));
      await tap(find.text('小皇冠'));
      for (final name in ['天使翅膀', '樱桃海豹', '糖果鹿', '卷羊角']) {
        await tap(find.text(name));
      }
      await tap(find.byTooltip('松绿'));
      const mixed = (
        clothes: JellyClothes.cape,
        hat: JellyHat.crown,
        ears: JellyEars.ram,
        tone: JellyTone.pine,
      );
      expect(
        tester.widget<JellyAssistant>(find.byType(JellyAssistant).last).outfit,
        mixed,
      );
      await tap(find.text('保存装扮'));
      expect(current(), mixed);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(current(), mixed);
      await tap(open);
      await tap(find.text('黄色雨衣'));
      const raincoat = (
        clothes: JellyClothes.raincoat,
        hat: JellyHat.crown,
        ears: JellyEars.ram,
        tone: JellyTone.pine,
      );
      expect(preview(), raincoat);
      expect(current(), mixed);
      await tap(find.text('保存装扮'));
      expect(current(), raincoat);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(current(), raincoat);
      await tap(open);
      await tap(find.text('恢复默认'));
      await tap(find.text('保存装扮'));
      expect(current(), plainJelly);
    },
  );
}
