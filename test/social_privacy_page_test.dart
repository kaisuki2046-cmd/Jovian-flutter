import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/social/control/social_controller.dart';
import '../src/features/social/model/social.dart';
import '../src/features/social/view/social_privacy_page.dart';
import '../src/ui/theme.dart';

class _PrivacyController extends Fake implements SocialController {
  @override
  final ValueNotifier<bool> sessionChanges = ValueNotifier(true);
  @override
  bool get isCurrentMember => sessionChanges.value;
  final discoveries = <bool>[];
  final unblocked = <String>[];

  @override
  Future<({bool discoverable, List<BlockedMember> blocks})> privacy() async => (
    discoverable: false,
    blocks: const [
      BlockedMember('one', '1234567890'),
      BlockedMember('two', null),
    ],
  );

  @override
  Future<bool> setDiscoverability(bool value) async {
    discoveries.add(value);
    return value;
  }

  @override
  Future<void> unblock(String id) async {
    unblocked.add(id);
  }
}

void main() {
  for (final (width, scale, brightness) in [
    (390.0, 1.0, Brightness.light),
    (320.0, 1.5, Brightness.dark),
  ]) {
    testWidgets(
      'social privacy handles discoverability and unblocking at width $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 700);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final controller = _PrivacyController();
        addTearDown(controller.sessionChanges.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: jovianTheme(brightness),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: SocialPrivacyPage(controller: controller),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('UID 1234567890'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        await tester.tap(find.text('允许其他用户找到我'));
        await tester.pumpAndSettle();
        expect(controller.discoveries, [true]);
        expect(
          tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isTrue,
        );
        for (final id in ['one', 'two']) {
          final unblock = find.text('解除拉黑').first;
          await tester.ensureVisible(unblock);
          await tester.pumpAndSettle();
          await tester.tap(unblock);
          await tester.pumpAndSettle();
          expect(controller.unblocked.last, id);
        }
        expect(find.text('暂无拉黑用户。'), findsOneWidget);
        expect(find.text('0'), findsOneWidget);
        expect(tester.takeException(), isNull);
        controller.sessionChanges.value = false;

        await tester.pumpAndSettle();
        expect(find.text('当前会话已变更。'), findsOneWidget);
        expect(find.byType(SwitchListTile), findsNothing);
      },
    );
  }
}
