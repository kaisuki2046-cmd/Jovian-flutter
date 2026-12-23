import 'package:material_ui/material_ui.dart';

const reportModuleGap = 26.0;
const reportDetailChevronSize = 24.0;

Color reportBackground(ColorScheme colors) =>
    colors.brightness == Brightness.dark
    ? colors.surface
    : const Color(0xffdeefff);

BoxDecoration reportIntroDecoration(
  ColorScheme colors, {
  List<double>? stops,
}) => BoxDecoration(
  color: reportBackground(colors),
  gradient: colors.brightness == Brightness.light
      ? LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.surface, reportBackground(colors)],
          stops: stops,
          transform: stops == null ? const _ReportIntroFade() : null,
        )
      : null,
);

// The chart scrolls with its cards, while the forecast fills the viewport.
// Keep the same fade distance from the top of either body as its height changes.
class _ReportIntroFade extends GradientTransform {
  const _ReportIntroFade();

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    if (bounds.isEmpty) return null;
    const distance = 224.0;
    final scale = distance / bounds.height;
    return Matrix4.diagonal3Values(1, scale, 1)
      ..setTranslationRaw(0, bounds.top * (1 - scale), 0);
  }
}

/// The dashboard switch and the pinned report tabs share the same selection.
class ReportSwitchStyle {
  const ReportSwitchStyle(this.colors);

  final ColorScheme colors;
  bool get _dark => colors.brightness == Brightness.dark;

  Color get selectedFill => _dark ? colors.primary : const Color(0xffd3e6f5);
  Color get selectedInk => _dark ? colors.onPrimary : const Color(0xff3b5d78);
  Color get idleInk =>
      _dark ? colors.onSecondaryContainer : colors.onSurfaceVariant;
  BorderSide get selectedSide => _dark
      ? BorderSide.none
      : BorderSide(color: selectedInk.withValues(alpha: .20));
}

class ReportGlassSurface extends StatelessWidget {
  const ReportGlassSurface({
    super.key,
    required this.child,
    this.radius = 21,
    this.translucent = false,
  });

  static const translucentFill = Color(0x99ffffff);
  static const lightBorder = Color(0xe6ffffff);

  final Widget child;
  final double radius;
  final bool translucent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final corners = BorderRadius.circular(radius);
    final lightGlass = translucent && !dark;
    final fill = lightGlass
        ? translucentFill
        : Color.alphaBlend(
            colors.onSurface.withValues(alpha: dark ? .035 : .055),
            colors.surface,
          );
    final material = Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: corners,
        side: BorderSide(color: dark ? const Color(0x69d2d2d2) : lightBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: [
          if (lightGlass)
            const BoxShadow(
              color: Color(0x26527fa8),
              blurRadius: 14,
              blurStyle: BlurStyle.outer,
            )
          else
            BoxShadow(
              color: dark ? const Color(0x56000000) : const Color(0x30050c1b),
              blurRadius: 20,
              offset: const Offset(0, 9),
            ),
        ],
      ),
      child: material,
    );
  }
}
