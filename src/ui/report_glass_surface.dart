import 'package:material_ui/material_ui.dart';

class ReportGlassSurface extends StatelessWidget {
  const ReportGlassSurface({super.key, required this.child, this.radius = 21});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final corners = BorderRadius.circular(radius);
    final fill = Color.alphaBlend(
      colors.onSurface.withValues(alpha: dark ? .035 : .055),
      colors.surface,
    );
    final material = Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: corners,
        side: BorderSide(
          color: dark ? const Color(0x69d2d2d2) : const Color(0xe6ffffff),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: [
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
