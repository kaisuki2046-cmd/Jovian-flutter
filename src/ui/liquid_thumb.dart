import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

import 'liquid_glass.dart';

/// Preserve the native track, layout, labels and hit testing.
class SlidingThumb extends StatelessWidget {
  const SlidingThumb({super.key, required this.child});
  final Slider child;

  @override
  Widget build(BuildContext context) {
    final defaults = SliderTheme.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SliderTheme(
      data: defaults.copyWith(
        thumbShape: LiquidSliderThumb(dark, 1),
        overlayColor: Colors.transparent,
      ),
      child: child,
    );
  }
}

/// Keep native switch hit testing, semantics and keyboard input. A value
/// change also covers the switch's built-in tap animation.
class SlidingSwitchTile extends StatelessWidget {
  const SlidingSwitchTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget title;
  final Widget? subtitle, secondary;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: title,
    subtitle: subtitle,
    secondary: secondary,
    contentPadding: contentPadding,
    value: value,
    onChanged: onChanged,
    activeThumbImage: const LiquidSwitchThumb(true),
    inactiveThumbImage: const LiquidSwitchThumb(false),
    thumbColor: const WidgetStatePropertyAll(Color(0x24ffffff)),
  );
}

/// Let Material continue to handle scrubbing, key events and value semantics.
class LiquidSliderThumb extends SliderComponentShape {
  const LiquidSliderThumb(this.dark, this.lift);
  final double lift;
  final bool dark;
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const RoundSliderThumbShape().getPreferredSize(isEnabled, isDiscrete);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final press = activationAnimation.value * lift;
    final box = Rect.fromCenter(
      center: center,
      width: 20 + 15 * lift + press * 6,
      height: 20 + 5 * lift + press * 4,
    );
    final shell = liquidCapsule(box);
    final ink = Color.lerp(
      sliderTheme.disabledThumbColor,
      sliderTheme.activeTrackColor,
      enableAnimation.value,
    );
    // Widen the visible portion of the track just inside the glass.
    canvas.save();
    canvas.clipPath(shell);
    final line = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (sliderTheme.trackHeight ?? 4) * (1.18 + press * .27)
      ..color = (ink ?? Colors.blue).withValues(alpha: .74);
    canvas.drawLine(
      textDirection == TextDirection.ltr ? box.centerLeft : box.centerRight,
      center,
      line,
    );
    canvas.drawPath(
      shell,
      Paint()
        ..color = (dark ? const Color(0xff212930) : Colors.white).withValues(
          alpha: .47 - press * .26,
        ),
    );
    canvas.restore();
    paintLiquidGlass(
      canvas,
      box,
      shell,
      dark: dark,
      tint: ink,
      lift: press,
      tilt: 2 * value - 1,
    );
  }
}

/// A switch owns its drag and press animations. Supply the same glass artwork
/// as a cached translucent thumb image, leaving its native hit box in place.
class LiquidSwitchThumb extends ImageProvider<LiquidSwitchThumb> {
  const LiquidSwitchThumb(this.on);
  final bool on;
  @override
  Future<LiquidSwitchThumb> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    LiquidSwitchThumb key,
    ImageDecoderCallback decode,
  ) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(4);
    const box = Rect.fromLTWH(0, 0, 26, 26);
    final outline = Path()..addOval(box);
    canvas.drawPath(outline, Paint()..color = const Color(0x9effffff));
    paintLiquidGlass(
      canvas,
      box,
      outline,
      dark: false,
      tint: on ? const Color(0xff56ad93) : null,
      tilt: on ? .65 : -.65,
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(104, 104);
    picture.dispose();
    return OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: image, scale: 4)),
    );
  }
}
