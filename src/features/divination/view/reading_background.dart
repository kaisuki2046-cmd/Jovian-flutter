import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// The same wash throughout the reading, with the light placed around each
/// stage's content. Positions are fractions of the dialog, not the viewport.
enum ReadingStage {
  preparation(Offset(.36, .45), Offset(.97, .84)),
  draw(Offset(.36, .45), Offset(.97, .60)),
  cast(Offset(.65, .55), Offset(.97, .91)),
  report(Offset(.57, .46), Offset(1.19, .76));

  const ReadingStage(this.light, this.tint);

  final Offset light, tint;
}

class ReadingBackground extends StatelessWidget {
  const ReadingBackground({super.key, required this.stage, this.child});

  final ReadingStage stage;
  final Widget? child;

  static Color baseColor(bool night) =>
      night ? const Color(0xff1d1d25) : const Color(0xfffcfbfb);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _PaperWash(
        stage,
        Theme.of(context).brightness == Brightness.dark,
      ),
      child: child,
    ),
  );
}

class _PaperWash extends CustomPainter {
  const _PaperWash(this.stage, this.night);

  final ReadingStage stage;
  final bool night;

  // Keep the same light and shadow, but soften the blue on the coin table.
  Color _tone(Color color) {
    if (stage != ReadingStage.cast) return color;
    final gray = color.r * .2126 + color.g * .7152 + color.b * .0722;
    final neutral = color.withValues(red: gray, green: gray, blue: gray);
    return Color.lerp(color, neutral, .5)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final base = _tone(ReadingBackground.baseColor(night));
    final tint = _tone(
      night ? const Color(0xff383745) : const Color(0xffdfdfe9),
    );
    final light = _tone(night ? const Color(0xff8787af) : Colors.white);
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = base);

    // Keep the slope constant on short and tall screens.
    final axis = Offset.fromDirection(77 * math.pi / 180);
    final span = axis * ((axis.dx * size.width + axis.dy * size.height) / 2);
    final clear = tint.withValues(alpha: 0);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.linear(
          bounds.center - span,
          bounds.center + span,
          [
            tint.withValues(alpha: .60),
            clear,
            clear,
            tint.withValues(alpha: .40),
          ],
          const [0, .37, .67, 1],
        ),
    );

    void wash(Offset center, double width, double height, Color color) {
      final origin = Offset(center.dx / width, center.dy / height);
      canvas.save();
      canvas.scale(size.width * width, size.height * height);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, 1 / width, 1 / height),
        Paint()
          ..shader = ui.Gradient.radial(origin, 1, [
            color,
            color.withValues(alpha: 0),
          ]),
      );
      canvas.restore();
    }

    wash(const Offset(.03, 0), 1.03 * .88, .31 * .88, tint);
    wash(stage.tint, .90, .30, tint.withValues(alpha: .84));
    wash(stage.light, .80 * .87, .35 * .87, light.withValues(alpha: .28));
    if (stage == ReadingStage.report) {
      canvas.drawRect(bounds, Paint()..color = base.withValues(alpha: .25));
    }
  }

  @override
  bool shouldRepaint(_PaperWash oldDelegate) =>
      stage != oldDelegate.stage || night != oldDelegate.night;
}
