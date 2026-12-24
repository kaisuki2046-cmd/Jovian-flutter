import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

SystemUiOverlayStyle jovianStatusBarStyle(Brightness background) =>
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemStatusBarContrastEnforced: false,
      statusBarBrightness: background,
      statusBarIconBrightness: background == Brightness.light
          ? Brightness.dark
          : Brightness.light,
    );

// Reserve the floating dock after the last item, never outside the viewport.
EdgeInsets jovianScrollPadding(BuildContext context, EdgeInsets padding) =>
    padding.copyWith(
      bottom: padding.bottom + MediaQuery.paddingOf(context).bottom,
    );
