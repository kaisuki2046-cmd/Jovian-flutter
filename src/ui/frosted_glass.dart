import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

final frostedGlassBlur = ImageFilter.blur(sigmaX: 11, sigmaY: 11);
const subtleDarkGlassOpacity = .36;
const _pill = BorderRadius.all(Radius.circular(999));
const _buttonCorners = BorderRadius.all(Radius.circular(14));

// The dock and the control faces share the same diffuse base. A slight
// falloff makes the rim legible when the content behind a button is white.
const _milk = Color(0x38ffffff);
const _smoke = Color(0x94272727);
const bareIconStyle = ButtonStyle(
  backgroundBuilder: useParentGlass,
  backgroundColor: WidgetStatePropertyAll(Colors.transparent),
  side: WidgetStatePropertyAll(BorderSide.none),
);

BoxDecoration frostedControlDecoration({
  required bool dark,
  required BorderRadius borderRadius,
  bool subtle = false,
}) {
  final base = dark ? _smoke : _milk;
  return BoxDecoration(
    borderRadius: borderRadius,
    border: Border.all(
      width: .75,
      color: dark ? const Color(0x36ffffff) : const Color(0x304c5663),
    ),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0, .48, 1],
      colors: [
        dark ? const Color(0x88565a5d) : const Color(0x99ffffff),
        subtle ? base.withValues(alpha: subtleDarkGlassOpacity) : base,
        dark ? const Color(0x91313234) : const Color(0x1c909aa5),
      ],
    ),
  );
}

BoxDecoration frostedControlShadow(bool dark, BorderRadius radius) =>
    BoxDecoration(
      borderRadius: radius,
      boxShadow: [
        BoxShadow(
          color: dark ? const Color(0x36000000) : const Color(0x17454d57),
          blurRadius: 7,
          offset: const Offset(0, 2),
        ),
      ],
    );

class FrostedGlass extends StatelessWidget {
  const FrostedGlass({
    super.key,
    required this.borderRadius,
    required this.child,
    this.tintOpacity,
    this.blur,
    this.hasShadow = false,
  }) : control = false;

  const FrostedGlass.control({
    super.key,
    this.borderRadius = _pill,
    required this.child,
    this.hasShadow = true,
  }) : control = true,
       blur = null,
       tintOpacity = null;

  final BorderRadius borderRadius;
  final Widget child;
  final double? tintOpacity;
  final ImageFilter? blur;
  final bool hasShadow;
  final bool control;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final glass = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: blur ?? frostedGlassBlur,
        child: DecoratedBox(
          decoration: control
              ? frostedControlDecoration(dark: dark, borderRadius: borderRadius)
              : frostedGlassDecoration(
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
      decoration: frostedControlShadow(dark, borderRadius),
      child: glass,
    );
  }
}

// Paint under the padded content. The Material button still owns layout,
// focus, hit testing and its pressed/disabled states.
enum FrostedButton {
  icon,
  text,
  filled,
  outlined;

  Widget layer(BuildContext context, Set<WidgetState> states, Widget? child) {
    final inset = this == text ? 2.0 : 0.0;
    final face = FrostedGlass.control(
      borderRadius: this == icon || this == text ? _pill : _buttonCorners,
      hasShadow: !states.contains(WidgetState.disabled),
      child: const SizedBox.expand(),
    );
    return Stack(
      fit: StackFit.passthrough,
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          left: inset,
          right: inset,
          top: inset,
          bottom: inset,
          child: this == icon
              ? Center(child: SizedBox.square(dimension: 32, child: face))
              : face,
        ),
        ?child,
      ],
    );
  }
}

// Composite controls supply a single shared backdrop for their tap regions.
Widget useParentGlass(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) => child ?? const SizedBox.shrink();

BoxDecoration frostedGlassDecoration({
  required bool dark,
  required BorderRadius borderRadius,
  double? tintOpacity,
}) {
  final tint = dark ? _smoke : _milk;
  return BoxDecoration(
    borderRadius: borderRadius,
    border: Border.all(
      color: dark ? const Color(0x29ffffff) : const Color(0x9effffff),
    ),
    color: tintOpacity == null ? tint : tint.withValues(alpha: tintOpacity),
  );
}

/// Choice, filter and action chips keep their Material hit targets, including
/// the space outside the visible pill, with a single blurred plate behind.
class FrostedChip extends StatelessWidget {
  const FrostedChip({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = theme.colorScheme.onSurface;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        const Positioned.fill(
          top: 4,
          bottom: 4,
          child: IgnorePointer(
            child: FrostedGlass.control(
              hasShadow: false,
              child: SizedBox.expand(),
            ),
          ),
        ),
        ChipTheme(
          data: theme.chipTheme.copyWith(
            color: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? tint.withValues(
                      alpha: theme.brightness == Brightness.dark ? .18 : .10,
                    )
                  : Colors.transparent,
            ),
            side: BorderSide.none,
            shape: const StadiumBorder(),
            checkmarkColor: tint,
            labelStyle: theme.textTheme.labelLarge?.copyWith(color: tint),
          ),
          child: child,
        ),
      ],
    );
  }
}
