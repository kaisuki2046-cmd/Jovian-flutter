import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/ui/jovian_artwork.dart';
import '../src/ui/jovian_icon.dart';
import '../src/ui/theme.dart';

void main() {
  testWidgets('a pressed glyph lights up without taking over the button', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.light),
        home: Scaffold(
          body: IconButton(
            onPressed: () => taps++,
            icon: const JovianIcon(Icons.camera_alt_outlined),
          ),
        ),
      ),
    );
    final icon = find.byIcon(Icons.camera_alt_outlined);
    JovianArtwork face() =>
        tester
                .widget<CustomPaint>(
                  find.descendant(of: icon, matching: find.byType(CustomPaint)),
                )
                .painter!
            as JovianArtwork;
    expect(face().selected, isFalse);
    final drag = await tester.startGesture(tester.getCenter(icon));
    await tester.pump();
    expect(face().selected, isTrue);
    await drag.moveBy(const Offset(0, 35));
    await tester.pump();
    expect(face().selected, isFalse);
    await drag.up();
    await tester.pumpAndSettle();
    expect(taps, 0);
    await tester.tap(icon);
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(face().selected, isFalse);
  });

  testWidgets('page actions and expanded rows use the common icon painter', (
    tester,
  ) async {
    final controller = ExpansibleController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: jovianTheme(Brightness.dark),
        home: Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            actions: const [CloseButton()],
          ),
          body: ExpansionTile(
            controller: controller,
            title: const Text('更多'),
            trailing: const JovianExpansionIcon(),
            children: const [Text('内容')],
          ),
        ),
      ),
    );
    for (final data in [Icons.arrow_back_rounded, Icons.close_rounded]) {
      expect(tester.widget(find.byIcon(data)), isA<JovianIcon>());
    }
    bool filled() =>
        tester.widget<JovianIcon>(find.byIcon(Icons.expand_more)).selected;
    expect(filled(), isFalse);
    controller.expand();
    await tester.pumpAndSettle();
    expect(filled(), isTrue);
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(filled(), isFalse);
  });
}
