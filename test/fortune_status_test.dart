import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/destiny/view/destiny_widget_setup.dart';
import '../src/features/fortune/model/fortune_daily_note_archive.dart';
import '../src/features/fortune/model/fortune_note_content.dart';
import '../src/features/fortune/view/fortune_note_sheet.dart';
import '../src/features/social/control/fortune_status_controller.dart';
import '../src/features/social/model/fortune_status.dart';
import '../src/features/social/view/message_stories.dart';
import '../src/ui/theme.dart';

void main() {
  test('status keeps topic order and rejects stale or unknown notes', () {
    final status = FortuneStatus.forDay(DateTime.now(), [
      FortuneNoteTopic.romance,
      FortuneNoteTopic.outfit,
    ]);
    final json = status.toJson();
    expect(FortuneStatus.parse(json)?.topics, [
      FortuneNoteTopic.outfit,
      FortuneNoteTopic.romance,
    ]);
    expect(FortuneStatus.parse({...json, 'expiresAt': 1}), isNull);
    expect(
      FortuneStatus.parse({
        ...json,
        'topics': ['private'],
      }),
      isNull,
    );
    expect(
      FortuneStatus.parse({
        ...json,
        'topics': ['outfit', 'outfit'],
      }),
      isNull,
    );
  });

  testWidgets('status viewer keeps mouse and keyboard navigation', (
    tester,
  ) async {
    final status = FortuneStatus.forDay(DateTime.now(), [
      FortuneNoteTopic.outfit,
      FortuneNoteTopic.wealth,
    ]);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => openFortuneStory(context, status, author: '好友'),
              child: const Text('查看状态'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('查看状态'));
    await tester.pumpAndSettle();
    expect(find.byType(MessageStoryPage), findsOneWidget);
    expect(
      tester
          .widget<MessageStoryPage>(find.byType(MessageStoryPage))
          .status
          .topics,
      [FortuneNoteTopic.outfit, FortuneNoteTopic.wealth],
    );
    await tester.tap(find.byType(FortuneNoteSheet).first);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FortuneNoteSheet>(find.byType(FortuneNoteSheet).first)
          .topic,
      FortuneNoteTopic.outfit,
    );
    await tester.drag(
      find.byKey(const ValueKey('status-pages')),
      const Offset(-270, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FortuneNoteSheet>(find.byType(FortuneNoteSheet).first)
          .topic,
      FortuneNoteTopic.wealth,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FortuneNoteSheet>(find.byType(FortuneNoteSheet).first)
          .topic,
      FortuneNoteTopic.outfit,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(MessageStoryPage), findsNothing);
  });

  testWidgets(
    'choose, confirm and end notes without opening a preview on a small phone',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final note = FortuneDailyNote.forDate(DateTime.now());
      await tester.pumpWidget(
        MaterialApp(
          theme: jovianTheme(Brightness.light),
          home: Scaffold(body: DestinyWidgetButton(note: note)),
        ),
      );
      final entry = find.byKey(const ValueKey('destiny-set-status'));
      final setup = find.byKey(const ValueKey('destiny-widget-setup'));
      expect(tester.getCenter(entry).dy, tester.getCenter(setup).dy);
      expect(tester.getCenter(entry).dx, lessThan(tester.getCenter(setup).dx));
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Finder option(String name) => find.byKey(ValueKey('status-$name'));
      final save = find.byKey(const ValueKey('save-fortune-status'));
      final controller = FortuneStatusController(null);
      await tap(entry);
      expect(
        tester.getCenter(find.text('设为状态').last).dx,
        closeTo(tester.getCenter(save).dx, .01),
      );
      final first = tester.getRect(option('daily'));
      for (final topic in FortuneNoteTopic.values) {
        final tile = option(topic.name);
        final rect = tester.getRect(tile);
        expect(rect.top, first.top);
        expect(rect.size, first.size);
        expect(rect.height, inInclusiveRange(48, 72));
        expect(
          find.descendant(
            of: tile,
            matching: find.byIcon(Icons.check_circle_rounded),
          ),
          findsOneWidget,
        );
        await tap(tile);
      }
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tap(option('outfit'));
      await tap(option('wealth'));
      expect(find.text('预览'), findsNothing);
      expect(find.text('保存到本机'), findsNothing);
      expect(find.text('确定'), findsOneWidget);
      expect(await controller.load(), isNull);
      await tap(find.text('确定'));
      expect(save, findsNothing);
      expect(find.byType(MessageStoryPage), findsNothing);
      expect((await controller.load())?.topics, [
        FortuneNoteTopic.outfit,
        FortuneNoteTopic.wealth,
      ]);
      await tap(entry);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
      expect(find.text('确定'), findsOneWidget);
      expect(
        tester.getCenter(find.text('结束状态')).dy,
        lessThan(tester.getCenter(option('daily')).dy),
      );
      await tap(find.text('结束状态'));
      expect(await controller.load(), isNull);
      expect(find.byType(MessageStoryPage), findsNothing);
    },
  );
}
