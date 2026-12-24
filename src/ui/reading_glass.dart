import 'dart:ui' show ColorFilter, ImageFilter;

import 'package:material_ui/material_ui.dart';

// Let real colours and soft silhouettes from the content remain visible.
final frostedGlassBlur = ImageFilter.blur(sigmaX: 7, sigmaY: 7);

const reportPopupBarrier = Color(0x59110e2b);
const reportPopupShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(24)),
  side: BorderSide(color: Color(0xbafff5e6), width: 1.2),
);
const reportPopupGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Color(0x8027204a),
    Color(0x38efedff),
    Color(0x46fff8ff),
    Color(0x38d0c8ff),
  ],
  stops: [0, .16, .65, 1],
);

// A tone adjustment on the real, blurred backdrop gives white pages a
// visible glass silhouette without painting an opaque grey panel.
// Brighter pixels lose more light; coloured or dark imagery stays visible.
final _lightControlBackdrop = ImageFilter.compose(
  outer: const ColorFilter.matrix([
    .885,
    0,
    0,
    0,
    0,
    0,
    .90,
    0,
    0,
    0,
    0,
    0,
    .92,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]),
  inner: frostedGlassBlur,
);

ImageFilter frostedControlBlur(bool dark) =>
    dark ? frostedGlassBlur : _lightControlBackdrop;

const subtleDarkGlassOpacity = .30;
const _pill = BorderRadius.all(Radius.circular(999));
const _buttonCorners = BorderRadius.all(Radius.circular(14));

// Dock and button faces use one translucent tint, with no extra gradient.
const _milk = Color(0x24ffffff);
const _smoke = Color(0x70272727);
// Keyboard focus stays visible even on controls without a painted face.
const glassFocusOverlay = WidgetStateProperty<Color>.fromMap({
  WidgetState.focused: Color(0x332988eb),
  WidgetState.any: Colors.transparent,
});
const bareIconStyle = ButtonStyle(
  backgroundBuilder: useParentGlass,
  overlayColor: glassFocusOverlay,
  backgroundColor: WidgetStatePropertyAll(Colors.transparent),
  side: WidgetStatePropertyAll(BorderSide.none),
);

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
  }) : control = false,
       softBackdrop = false;

  const FrostedGlass.control({
    super.key,
    this.borderRadius = _pill,
    required this.child,
    this.softBackdrop = false,
  }) : control = true,
       hasShadow = false,
       blur = null,
       tintOpacity = null;

  final BorderRadius borderRadius;
  final Widget child;
  final double? tintOpacity;
  final ImageFilter? blur;
  final bool hasShadow;
  final bool control;
  final bool softBackdrop;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final glass = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: blur ?? (control ? frostedControlBlur(dark) : frostedGlassBlur),
        child: DecoratedBox(
          decoration: frostedGlassDecoration(
            dark: dark,
            borderRadius: borderRadius,
            tintOpacity: tintOpacity,
            softBackdrop: softBackdrop,
            control: control,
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
  outlined,
  toolbarPill;

  // Align the painted edges even when toolbar and touch-target heights differ.
  static const _toolbarFaceHeight = 32.0;

  Widget layer(BuildContext context, Set<WidgetState> states, Widget? child) =>
      _layer(context, states, child, clear: false);

  // Use the dock's transparent white frost over artwork, without dimming it.
  Widget clearLayer(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => _layer(context, states, child, clear: true);

  Widget clearToolbarLayer(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child, {
    bool hasShadow = false,
    double? tintOpacity,
  }) => _layer(
    context,
    states,
    child,
    clear: true,
    faceHeight: 34,
    hasShadow: hasShadow,
    tintOpacity: tintOpacity,
  );

  Widget _layer(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child, {
    required bool clear,
    double faceHeight = _toolbarFaceHeight,
    bool hasShadow = false,
    double? tintOpacity,
  }) {
    final inset = this == text ? 2.0 : 0.0;
    final enabled = !states.contains(WidgetState.disabled);
    // Paint feedback inside the same rounded clip as the glass. The larger
    // invisible Material target still accepts touch and keyboard input.
    final alpha = !enabled
        ? 0.0
        : states.contains(WidgetState.pressed)
        ? .15
        : states.contains(WidgetState.focused)
        ? .12
        : states.contains(WidgetState.hovered)
        ? .08
        : 0.0;
    final radius = this == filled || this == outlined ? _buttonCorners : _pill;
    final feedback = ColoredBox(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: alpha),
      child: const SizedBox.expand(),
    );
    final face = clear
        ? FrostedGlass(
            borderRadius: radius,
            hasShadow: hasShadow,
            tintOpacity: tintOpacity,
            child: feedback,
          )
        : FrostedGlass.control(borderRadius: radius, child: feedback);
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
          child: this == icon || this == toolbarPill
              ? Center(
                  child: SizedBox(
                    width: this == icon ? faceHeight : double.infinity,
                    height: faceHeight,
                    child: face,
                  ),
                )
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
) {
  // Bare icons and shared segments have no individual plate to highlight.
  final pressed = states.contains(WidgetState.pressed);
  final hover = states.contains(WidgetState.hovered);
  return Opacity(
    opacity: pressed
        ? .65
        : hover
        ? .83
        : 1,
    child: child ?? const SizedBox.shrink(),
  );
}

BoxDecoration frostedGlassDecoration({
  required bool dark,
  required BorderRadius borderRadius,
  double? tintOpacity,
  bool softBackdrop = false,
  bool control = false,
}) {
  final tint = dark ? _smoke : _milk;
  final opacity =
      tintOpacity ?? (dark && softBackdrop ? subtleDarkGlassOpacity : null);
  return BoxDecoration(
    borderRadius: borderRadius,
    border: Border.all(
      color: dark
          ? const Color(0x29ffffff)
          : control
          ? const Color(0x37959eaa)
          : const Color(0x9effffff),
    ),
    color: opacity == null ? tint : tint.withValues(alpha: opacity),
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
            child: FrostedGlass.control(child: SizedBox.expand()),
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
