import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../view/ritual/coin_cast_dialog.dart';

void main() {
  testWidgets('empty coin dialogs replay only in preview without claiming', (
    tester,
  ) async {
    const repeat = bool.fromEnvironment('JOVIAN_REPEAT_COIN_GUIDE');
    var claims = 0;
    final guide = find.byKey(const ValueKey('coin-ritual-gesture'));
    Future<void> open({bool started = false}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CoinCastDialog(
            key: UniqueKey(),
            tosses: started
                ? const [
                    [2, 3, 3],
                  ]
                : const [],
            onToss: () => fail('the guide must not toss'),
            onSettled: (_) {},
            onClose: () {},
            claimCoinGuide: () async {
              claims++;
              return false;
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    for (var visit = 0; visit < 2; visit++) {
      await open();
      expect(guide, repeat ? findsOneWidget : findsNothing);
      await tester.pump(const Duration(seconds: 6));
      expect(guide, findsNothing);
    }
    await open(started: true);
    expect(guide, findsNothing);
    expect(claims, repeat ? 0 : 2);
    await tester.pumpWidget(const SizedBox());
  });
}
