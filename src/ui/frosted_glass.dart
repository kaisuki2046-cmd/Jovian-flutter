import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

final frostedGlassBlur = ImageFilter.blur(sigmaX: 11, sigmaY: 11);
const subtleDarkGlassOpacity = .36;

class FrostedGlass extends StatelessWidget {
  const FrostedGlass({
    super.key,
    required this.borderRadius,
    required this.child,
    this.tintOpacity,
    this.hasShadow = false,
  });

  final BorderRadius borderRadius;
  final Widget child;
  final double? tintOpacity;
  final bool hasShadow;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final glass = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: frostedGlassBlur,
        child: DecoratedBox(
          decoration: frostedGlassDecoration(
            dark: dark,
            borderRadius: borderRadius,
            tintOpacity: tintOpacity,
          ),
          child: child,
        ),
      ),
    );
    if (!hasShadow) return glass;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .16 : .06),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: glass,
    );
  }
}

BoxDecoration frostedGlassDecoration({
  required bool dark,
  required BorderRadius borderRadius,
  double? tintOpacity,
}) {
  final tint = dark ? const Color(0x94272727) : const Color(0x38ffffff);
  return BoxDecoration(
    borderRadius: borderRadius,
    border: Border.all(
      color: dark ? const Color(0x29ffffff) : const Color(0x9effffff),
    ),
    color: tintOpacity == null ? tint : tint.withValues(alpha: tintOpacity),
  );
}
