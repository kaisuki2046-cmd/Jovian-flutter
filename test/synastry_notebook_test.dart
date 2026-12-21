import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/account/history/model/report_history.dart';
import '../src/features/synastry/model/synastry_book_art.dart';
import '../src/features/synastry/view/synastry_history_book.dart';
import '../src/features/synastry/view/synastry_notebook.dart';

void main() {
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
    Future<void> open() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 150,
                height: 200,
                child: SynastryHistoryBook(
                  entry: ReportEntry('a', 'Mia & Luna', date, date),
                  edition: null,
                  position: 0,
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
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await open();
    await tap(find.byTooltip('合盘记录选项'));
    await tap(find.text('封面样式'));
    for (final style in NotebookStyle.values) {
      expect(find.text(style.label), findsOneWidget);
    }
    await tap(find.text('水彩星空'));
    expect(await store.style('a'), 'stars');
    expect(await store.style('b'), isNull);
    expect(await const SynastryBookArtStore('member:other').style('a'), isNull);
    await tester.pumpWidget(const SizedBox());
    await open();
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter is NotebookBinding &&
            (w.painter as NotebookBinding).style == NotebookStyle.stars,
      ),
      findsOneWidget,
    );
    await tap(find.byTooltip('合盘记录选项'));
    await tap(find.text('恢复默认封面'));
    expect(await store.style('a'), isNull);
  });
}
