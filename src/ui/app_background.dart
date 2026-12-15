import 'package:material_ui/material_ui.dart';

import 'theme.dart' show jovianStatusBarStyle;

class JovianAppBackground extends StatelessWidget {
  const JovianAppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = theme.scaffoldBackgroundColor;
    return ColoredBox(
      color: background,
      child: Theme(
        data: theme.copyWith(
          scaffoldBackgroundColor: Colors.transparent,
          appBarTheme: theme.appBarTheme.copyWith(
            backgroundColor: Colors.transparent,
            systemOverlayStyle: jovianStatusBarStyle(
              theme.brightness,
            ).copyWith(statusBarColor: Colors.transparent),
          ),
          navigationBarTheme: theme.navigationBarTheme.copyWith(
            backgroundColor: background,
          ),
        ),
        child: child,
      ),
    );
  }
}
