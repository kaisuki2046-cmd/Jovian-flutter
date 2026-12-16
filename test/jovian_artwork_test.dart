import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/ui/jovian_artwork.dart';
import '../src/ui/jovian_icon.dart';
import '../src/ui/tab_glyph.dart';
import '../src/ui/tab_destinations.dart';
import '../src/ui/glyph_style.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Set<Color> palette(CustomPainter art, double size) {
    final canvas = TestRecordingCanvas();
    art.paint(canvas, Size.square(size));
    return {
      for (final call in canvas.invocations)
        for (final value in call.invocation.positionalArguments)
          if (value is Paint) value.color,
    };
  }

  for (final mode in Brightness.values) {
    test('dock uses distinct colour separations in $mode', () {
      final signatures = <String>{};
      for (final shape in TabGlyphShape.values) {
        final icon = TabGlyph(shape);
        final idle = palette(icon.artwork(mode), 24);
        final fill = palette(icon.artwork(mode, filled: true), 24);
        expect(
          idle.map((c) => c.toARGB32()),
          contains(mode == Brightness.light ? 0xff737373 : 0xffc2c2c2),
          reason: shape.name,
        );
        final dockIcon = JovianTab.values.any((tab) => tab.glyph == shape);
        if (dockIcon) {
          expect(idle, hasLength(1), reason: shape.name);
        } else {
          expect(
            idle.any((c) => c.a > .1 && c.a < .7),
            isTrue,
            reason: shape.name,
          );
        }
        expect(
          idle.every((c) => (c.r - c.b).abs() < .17),
          isTrue,
          reason: shape.name,
        );
        for (final selected in [true, false]) {
          final canvas = TestRecordingCanvas();
          icon
              .artwork(mode, filled: selected)
              .paint(canvas, const Size.square(24));
          final paints = canvas.invocations.expand(
            (call) => call.invocation.positionalArguments.whereType<Paint>(),
          );
          if (dockIcon && !selected) {
            expect(paints, isNotEmpty);
            for (final paint in paints) {
              expect(paint.style, PaintingStyle.stroke, reason: shape.name);
              expect(paint.shader, isNull);
              expect(paint.maskFilter, isNull);
            }
          } else {
            expect(
              paints.where((p) => p.shader != null).length,
              greaterThanOrEqualTo(3),
            );
            expect(paints.any((p) => p.maskFilter != null), isTrue);
          }
          expect(
            canvas.invocations.where(
              (call) => call.invocation.memberName == #saveLayer,
            ),
            isEmpty,
          );
        }
        expect(fill.length, greaterThanOrEqualTo(3), reason: shape.name);
        signatures.add(fill.map((color) => color.toARGB32()).join(','));
      }
      expect(signatures, hasLength(TabGlyphShape.values.length));
    });
  }

  test(
    'the natal orbit and cool blue profile keep their own colour families',
    () {
      final chart = const TabGlyph(
        TabGlyphShape.chart,
      ).artwork(Brightness.light, filled: true);
      expect(
        palette(chart, 24).map((c) => c.toARGB32()),
        contains(JovianPastels.sky.toARGB32()),
      );
      final avatar = const TabGlyph(
        TabGlyphShape.profile,
        selected: true,
      ).artwork(Brightness.light);
      expect(
        palette(avatar, 24).map((c) => c.toARGB32()),
        containsAll([0xff7399d3, 0xffa0d9ed, 0xfffcfaff]),
      );
    },
  );

  test('oracle stays purple in both themes and under the moving lens', () {
    const cards = TabGlyph(TabGlyphShape.oracle);
    for (final brightness in Brightness.values) {
      for (final filled in [false, true]) {
        final colors = palette(cards.artwork(brightness, filled: filled), 24);
        for (final color in colors) {
          final hsv = HSVColor.fromColor(color);
          if (hsv.saturation > .04) {
            expect(hsv.hue, inInclusiveRange(240, 285));
          }
          expect(color.b, greaterThanOrEqualTo(color.r));
        }
      }
    }
  });

  test('the filled oracle cards have no outline or neutral ink', () {
    const grey = Color(0xff64564f);
    final canvas = TestRecordingCanvas();
    const TabGlyph(
      TabGlyphShape.oracle,
      selected: true,
      color: grey,
    ).artwork(Brightness.light).paint(canvas, const Size.square(24));
    final paints = canvas.invocations
        .expand(
          (call) => call.invocation.positionalArguments.whereType<Paint>(),
        )
        .toList();
    expect(paints, isNotEmpty);
    for (final p in paints) {
      expect(p.style, PaintingStyle.fill);
      expect(p.color, isNot(grey));
    }
  });

  test('romance has just one filled heart', () {
    final canvas = TestRecordingCanvas();
    const JovianArtwork(
      JovianSymbol.heart,
      true,
      Colors.black,
    ).paint(canvas, const Size.square(24));
    expect(
      canvas.invocations
          .expand(
            (call) => call.invocation.positionalArguments.whereType<Paint>(),
          )
          .where((p) => p.style == PaintingStyle.fill),
      hasLength(1),
    );
  });

  test('all symbols paint at menu and toolbar sizes in both states', () {
    const edge = Color(0xff64564f);
    for (final shape in JovianSymbol.values) {
      final outline = palette(JovianArtwork(shape, false, edge), 15);
      expect(outline.map((c) => c.toARGB32()).toSet(), {
        edge.toARGB32(),
      }, reason: shape.name);
      expect(
        palette(JovianArtwork(shape, true, edge), 28),
        isNotEmpty,
        reason: shape.name,
      );
    }
  });

  testWidgets('selection changes the artwork without moving the button', (
    tester,
  ) async {
    for (final selected in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: JovianIcon(
              Icons.person_outline,
              selected: selected,
              size: 21,
            ),
          ),
        ),
      );
      final face = find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is JovianArtwork,
      );
      expect(tester.getSize(face), const Size.square(21));
      expect(
        (tester.widget<CustomPaint>(face).painter! as JovianArtwork).selected,
        selected,
      );
    }
  });
}
