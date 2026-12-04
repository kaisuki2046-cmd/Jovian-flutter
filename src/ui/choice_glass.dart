import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'frosted_glass.dart';

class ChoiceGlass extends StatelessWidget {
  const ChoiceGlass({
    super.key,
    required this.child,
    this.elevation = panelElevation,
  }) : _dockGlass = false;

  const ChoiceGlass.frosted({super.key, required this.child})
    : elevation = 0,
      _dockGlass = true;

  static const panelRadius = 18.0;
  static const panelElevation = 10.0;
  static final _blur = ImageFilter.blur(sigmaX: 12, sigmaY: 12);

  final Widget child;
  final double elevation;
  final bool _dockGlass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    const corners = BorderRadius.all(Radius.circular(panelRadius));
    if (_dockGlass) {
      return ClipRRect(
        borderRadius: corners,
        child: BackdropFilter(
          filter: frostedGlassBlur,
          child: DecoratedBox(
            decoration: frostedGlassDecoration(
              dark: dark,
              borderRadius: corners,
            ),
            child: child,
          ),
        ),
      );
    }
    return Material(
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: elevation,
      borderRadius: corners,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: BackdropFilter(
                filter: _blur,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: corners,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: dark ? .14 : .82),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, .46, .78, 1],
                      colors: [
                        surface.withValues(alpha: .99),
                        surface.withValues(alpha: .97),
                        surface.withValues(alpha: dark ? .75 : .78),
                        surface.withValues(alpha: dark ? .64 : .67),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

TextStyle? choiceLabelStyle(
  BuildContext context, {
  double emphasis = 1,
  bool selected = false,
}) {
  final theme = Theme.of(context);
  return theme.textTheme.bodyMedium?.copyWith(
    fontSize: 14,
    height: 22 / 14,
    color: theme.colorScheme.onSurface.withValues(alpha: emphasis),
    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
  );
}
