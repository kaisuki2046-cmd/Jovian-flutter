import 'package:material_ui/material_ui.dart';

Color reportBackground(ColorScheme colors) =>
    colors.brightness == Brightness.dark
    ? colors.surface
    : const Color(0xffdeefff);

BoxDecoration reportIntroDecoration(
  ColorScheme colors, {
  List<double> stops = const [0, .22],
}) => BoxDecoration(
  color: reportBackground(colors),
  gradient: colors.brightness == Brightness.light
      ? LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.surface, reportBackground(colors)],
          stops: stops,
        )
      : null,
);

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
