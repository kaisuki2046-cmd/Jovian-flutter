import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/model/report_history.dart';
import '../src/features/synastry/model/synastry_book_art.dart';
import '../src/features/synastry/view/synastry_history_book.dart';
import '../src/features/synastry/view/synastry_notebook.dart';

void main() {
  test('the same record always draws the same one of the six solids', () {
    final ids = List.generate(100, (i) => 'sample-123456-$i');
    final initial = {for (final id in ids) id: NotebookStyle.defaultFor(id)};
    expect(
      initial.values.toSet(),
      NotebookStyle.values.where((s) => s.isSolid).toSet(),
    );
    for (final id in ids.reversed) {
      expect(NotebookStyle.defaultFor(id), initial[id]);
    }
  });

  testWidgets('shelf remembers the chosen notebook for one record only', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    addTearDown(() => FlutterSecureStorage.setMockInitialValues({}));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => throw PlatformException(code: 'unavailable'),
    );
    final date = DateTime(2026);
    const store = SynastryBookArtStore('member:test');
    Finder cover(NotebookStyle style) => find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter is NotebookBinding &&
          (w.painter as NotebookBinding).style == style,
    );
    Future<void> open([String id = 'a']) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 150,
                height: 200,
                child: SynastryHistoryBook(
                  entry: ReportEntry(id, 'Mia & Luna', date, date),
                  edition: null,
                  scope: store.scope,
                  isCurrent: () => true,
                  hidden: false,
                  onRead: (_) {},
                  onDelete: () async {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final original = NotebookStyle.defaultFor('a');
    final other = NotebookStyle.defaultFor('b');
    expect(original, isNot(other));
    await open();
    expect(cover(original), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await open();
    expect(cover(original), findsOneWidget);
    expect(find.byType(BookLabel), findsNothing);
    expect(await store.style('a'), isNull);
    await tap(find.byTooltip('合盘记录选项'));
    await tap(find.text('封面样式'));
    expect(find.text('纯色'), findsOneWidget);
    expect(find.text('花纹'), findsOneWidget);
    expect(find.text('默认'), findsOneWidget);
    expect(
      tester.getCenter(find.text('默认')).dy,
      closeTo(tester.getCenter(find.text(original.label)).dy, 1),
    );
    for (final style in NotebookStyle.values) {
      expect(find.text(style.label), findsOneWidget);
    }
    await tap(find.text('水彩星空'));
    expect(await store.style('a'), 'stars');
    expect(await store.style('b'), isNull);
    expect(await const SynastryBookArtStore('member:other').style('a'), isNull);
    await tester.pumpWidget(const SizedBox());
    await open();
    expect(cover(NotebookStyle.stars), findsOneWidget);
    expect(find.byType(BookLabel), findsOneWidget);
    await tap(find.byTooltip('合盘记录选项'));
    await tap(find.text('封面样式'));
    await tap(find.text(other.label));
    expect(await store.style('a'), other.name);
    await open('b');
    expect(cover(other), findsOneWidget);
    expect(await store.style('b'), isNull);
    await open();
    expect(cover(other), findsOneWidget);
    expect(find.byType(BookLabel), findsNothing);
    await tap(find.byTooltip('合盘记录选项'));
    await tap(find.text('恢复默认封面'));
    expect(await store.style('a'), isNull);
    expect(cover(original), findsOneWidget);
  });

  testWidgets('keyboard can pick a solid cover in the dark theme', (
    tester,
  ) async {
    NotebookStyle? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await selectNotebookStyle(
                  context,
                  NotebookStyle.midnight,
                  defaultStyle: NotebookStyle.sage,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(result, NotebookStyle.mistBlue);
  });
}
