import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/ui/frosted_glass.dart';
import '../src/ui/glass_popup.dart';

void main() {
  testWidgets(
    'sheet insets survive scrolling and respect the bottom safe area',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GlassSheet(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (var i = 0; i < 20; i++)
                    ListTile(title: Text('Option $i')),
                ],
              ),
            ),
          ),
        ),
      );
      final pane = tester.getRect(find.byType(PopupSurface));
      final viewport = tester.getRect(find.byType(ListView));
      expect(viewport.top - pane.top, 20);
      expect(pane.bottom - viewport.bottom, 34);
      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(find.text('Option 19').hitTestable(), findsOneWidget);
      expect(tester.getRect(find.byType(ListView)), viewport);
    },
  );

  testWidgets(
    'short dialogs grow with their contents and leave room below actions',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: GlassDialog(
            child: SingleChildScrollView(
              child: SizedBox(width: 280, height: 140),
            ),
          ),
        ),
      );
      final pane = tester.getRect(find.byType(PopupSurface));
      final body = tester.getRect(find.byType(SingleChildScrollView));
      expect(body.top - pane.top, 20);
      expect(pane.bottom - body.bottom, 20);
      expect(pane.height, 180);
    },
  );

  testWidgets('glass menu keeps one pane and returns only enabled selections', (
    tester,
  ) async {
    int? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlassMenuButton<int>(
            tooltip: 'Menu',
            icon: const Icon(Icons.more_horiz),
            onSelected: (value) => result = value,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 1, enabled: false, child: Text('Disabled')),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 2,
                child: PopupHeading(
                  Icons.star,
                  Text('Choose'),
                  tone: PopupTone.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<FrostedGlass>(find.byType(FrostedGlass)).tintOpacity,
      .75,
    );
    await tester.tap(find.text('Disabled'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    expect(result, 2);
    expect(find.byType(PopupSurface), findsNothing);
  });

  testWidgets(
    'dark editor actions stay accessible with keyboard and scaled text',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.reset);
      String? result;
      final input = TextEditingController();
      addTearDown(input.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(1.6)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showDialog<String>(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => GlassAlert(
                      bottom: true,
                      scrollable: true,
                      icon: Icons.edit,
                      title: const Text('Edit signature'),
                      content: TextField(controller: input),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, input.text),
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Edit'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<FrostedGlass>(find.byType(FrostedGlass)).tintOpacity,
        .75,
      );
      await tester.enterText(find.byType(TextField), 'Jovian');
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(result, 'Jovian');
      expect(find.byType(GlassAlert), findsNothing);
    },
  );
}
