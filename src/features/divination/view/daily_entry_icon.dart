import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_glyph.dart';
import '../../../ui/glyph_style.dart';
import '../../../ui/reading_glass.dart';
import '../../../ui/tab_glyph.dart';

// Match the synastry switch's glass face, preserving the full tap target.
final dailyEntryButtonStyle =
    OutlinedButton.styleFrom(
      backgroundColor: Colors.transparent,
      overlayColor: Colors.transparent,
      side: BorderSide.none,
      shape: const StadiumBorder(),
    ).copyWith(
      backgroundBuilder: (context, states, child) {
        // Keep the landing's extra tint for darker skies inside the pill, not
        // behind the larger rectangular touch target.
        final tint = OutlinedButtonTheme.of(
          context,
        ).style?.backgroundColor?.resolve(states);
        return FrostedButton.toolbarPill.clearToolbarLayer(
          context,
          states,
          child,
          tintOpacity: tint?.a,
        );
      },
    );

/// The landing buttons use the outlines. The report dock reveals the colour
/// through its sliding lens, using the same paths for both states.
class DailyEntryIcon extends TabGlyph {
  const DailyEntryIcon.tarot({super.key, super.size = 18})
    : super(TabGlyphShape.oracle);
  const DailyEntryIcon.liuyao({super.key, super.size = 18})
    : super(TabGlyphShape.liuyao);

  @override
  CustomPainter artwork(Brightness brightness, {bool? filled}) => _DailyPainter(
    shape == TabGlyphShape.oracle,
    brightness,
    filled ?? selected,
  );
}

class _DailyPainter extends CustomPainter {
  const _DailyPainter(this.tarot, this.brightness, this.filled);

  final bool tarot;
  final Brightness brightness;
  final bool filled;

  static final _fan = Path()
    ..moveTo(7.4, 6.1)
    ..lineTo(3, 8)
    ..quadraticBezierTo(1.5, 8.6, 2.1, 10.1)
    ..lineTo(6.5, 20.3)
    ..quadraticBezierTo(7, 21.4, 8.3, 21)
    ..lineTo(10, 20.3)
    ..moveTo(16.6, 6.1)
    ..lineTo(21, 8)
    ..quadraticBezierTo(22.5, 8.6, 21.9, 10.1)
    ..lineTo(17.5, 20.3)
    ..quadraticBezierTo(17, 21.4, 15.7, 21)
    ..lineTo(14, 20.3);
  static final _card = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(7.4, 2.5, 9.2, 16.8),
        const Radius.circular(1.6),
      ),
    );
  static final _diamond = Path()
    ..moveTo(12, 7.1)
    ..lineTo(14.3, 10.9)
    ..lineTo(12, 14.7)
    ..lineTo(9.7, 10.9)
    ..close();
  static final _octagon = Path()
    ..moveTo(8, 2.1)
    ..lineTo(16, 2.1)
    ..lineTo(21.9, 8)
    ..lineTo(21.9, 16)
    ..lineTo(16, 21.9)
    ..lineTo(8, 21.9)
    ..lineTo(2.1, 16)
    ..lineTo(2.1, 8)
    ..close();
  static final _lines = Path()
    ..moveTo(7, 8.5)
    ..lineTo(17, 8.5)
    ..moveTo(7, 12)
    ..lineTo(10, 12)
    ..moveTo(14, 12)
    ..lineTo(17, 12)
    ..moveTo(7, 15.5)
    ..lineTo(17, 15.5);

  @override
  void paint(Canvas canvas, Size size) {
    final face = tarot ? _card : _octagon;
    final mark = tarot ? _diamond : _lines;
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    if (filled) {
      final (top, shade) = tarot
          ? (const Color(0xffab98e4), const Color(0xff7157b1))
          : (const Color(0xff79bdce), const Color(0xff367b9b));
      final dark = brightness == Brightness.dark;
      final edge = dark ? Color.lerp(top, JovianPastels.pearl, .34)! : shade;
      if (tarot) {
        canvas.glassFill(_fan, top.withValues(alpha: dark ? .55 : .36));
        canvas.drawPath(_fan, jovianGlyphOutline(edge));
      }
      canvas.glassWash(face, [top, shade]);
      canvas.drawPath(face, jovianGlyphOutline(edge, width: 1.15));
      canvas.drawPath(
        mark,
        jovianGlyphOutline(JovianPastels.pearl, width: tarot ? 1.45 : 1.85),
      );
    } else {
      final ink = jovianGlyphOutline(jovianGlyphColor(brightness));
      if (tarot) canvas.drawPath(_fan, ink);
      canvas.drawPath(face, ink);
      canvas.drawPath(mark, ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DailyPainter old) =>
      old.tarot != tarot ||
      old.brightness != brightness ||
      old.filled != filled;
}
