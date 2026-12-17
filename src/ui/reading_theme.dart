import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'reading_glass.dart';
import 'interface_language.dart';

/// Keep the glass controls local to the two reading flows.
class ReadingTheme extends StatelessWidget {
  const ReadingTheme({super.key, required this.child});

  final Widget child;
  static final _light = jovianTheme(Brightness.light);
  static final _dark = jovianTheme(Brightness.dark);

  @override
  Widget build(BuildContext context) {
    final host = Theme.of(context);
    final base = host.brightness == Brightness.dark ? _dark : _light;
    return Theme(
      data: base.copyWith(platform: host.platform),
      child: child,
    );
  }
}

const jovianPageWidth = 460.0;
const jovianPageGutter = 16.0;
const jovianItemGap = 8.0;
const jovianCardGap = 12.0;
const jovianSectionGap = 24.0;
const jovianPagePadding = EdgeInsets.fromLTRB(
  jovianPageGutter,
  jovianCardGap,
  jovianPageGutter,
  jovianSectionGap,
);
// Keep text and tap targets independent of the scale used for illustrations.
const jovianToolbarHeight = 48.0;
const jovianToolbarAction = (width: 48.0, iconSize: 22.0, edge: 4.0);
// Descriptive tags share one line box regardless of position.
const jovianTagPadding = EdgeInsets.symmetric(horizontal: 8, vertical: 6);
const jovianTagTextStyle = TextStyle(
  fontSize: 14,
  height: 20 / 14,
  letterSpacing: 0,
  fontWeight: FontWeight.w600,
);
const _fontFamily = 'JovianSansSC';

SystemUiOverlayStyle jovianStatusBarStyle(Brightness background) =>
    SystemUiOverlayStyle(
      statusBarBrightness: background,
      statusBarIconBrightness: background == Brightness.light
          ? Brightness.dark
          : Brightness.light,
    );

double jovianPageScale(BuildContext context) =>
    MediaQuery.sizeOf(context).width.clamp(0, jovianPageWidth) / 576;

TextStyle jovianToolbarTitle(ThemeData theme) =>
    theme.textTheme.titleMedium!.copyWith(
      color: theme.colorScheme.onSurface,
      fontSize: 18,
      height: 24 / 18,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    );

TextStyle jovianSegmentLabel(ThemeData theme, {required bool selected}) =>
    theme.textTheme.labelLarge!.copyWith(
      fontSize: 14,
      height: 20 / 14,
      letterSpacing: 0,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    );

AppBar jovianTabToolbar(
  BuildContext context, {
  required String label,
  bool automaticallyImplyLeading = false,
  Color? backgroundColor,
  double? leadingWidth,
  Widget? leading,
  List<Widget>? actions,
}) {
  final theme = Theme.of(context);
  return AppBar(
    automaticallyImplyLeading: automaticallyImplyLeading,
    centerTitle: true,
    titleSpacing: 4,
    toolbarHeight: jovianToolbarHeight,
    backgroundColor: backgroundColor,
    foregroundColor: theme.colorScheme.onSurface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    leadingWidth: leadingWidth,
    leading: leading,
    actions: actions,
    title: UiText(label, style: jovianToolbarTitle(theme)),
  );
}

ThemeData jovianTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final systemBackground =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
      ? CupertinoColors.systemGroupedBackground
      : CupertinoColors.systemBackground;
  final background = dark ? systemBackground.darkColor : systemBackground.color;
  final surface = dark
      ? CupertinoColors.secondarySystemBackground.darkColor
      : const Color(0xfff3f2ec);
  final canvas = dark ? const Color(0xff111111) : const Color(0xffecebe5);
  final ink = dark ? const Color(0xffd2d2d2) : const Color(0xff292824);
  final muted = dark ? const Color(0xff8c8c8c) : const Color(0xff66645d);
  final line = dark ? const Color(0xff252525) : const Color(0xffdfddd4);
  final accent = dark ? const Color(0xffc4c4c4) : const Color(0xff484640);
  final tint = dark ? const Color(0xff292929) : const Color(0xffeae8df);
  final onAccent = dark ? const Color(0xff111111) : Colors.white;
  final navigationInk = dark
      ? const Color(0xffeeeaf3)
      : const Color(0xff4b4458);
  final navigationMuted = dark
      ? const Color(0xffaeb0b7)
      : const Color(0xff61666c);
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brightness)
      .copyWith(
        primary: accent,
        onPrimary: onAccent,
        primaryContainer: tint,
        onPrimaryContainer: accent,
        secondary: accent,
        onSecondary: onAccent,
        secondaryContainer: tint,
        onSecondaryContainer: accent,
        surface: background,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerLowest: background,
        surfaceContainerLow: surface,
        surfaceContainer: surface,
        surfaceContainerHigh: dark
            ? const Color(0xff262326)
            : const Color(0xffebe9e1),
        surfaceContainerHighest: canvas,
        outlineVariant: line,
        outline: dark ? const Color(0xff858186) : const Color(0xff8e8b82),
        error: dark ? const Color(0xffffadb8) : const Color(0xffa32348),
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: _fontFamily,
    fontFamilyFallback: const [
      'PingFang SC',
      'Microsoft YaHei',
      'Noto Sans CJK SC',
    ],
  );
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  final text = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: background,
    dividerColor: line,
    hoverColor: Colors.transparent,
    tabBarTheme: base.tabBarTheme.copyWith(overlayColor: glassFocusOverlay),
    switchTheme: base.switchTheme.copyWith(overlayColor: glassFocusOverlay),
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium?.copyWith(
        fontSize: 27,
        height: 36 / 27,
        letterSpacing: -0.35,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: text.titleLarge?.copyWith(
        fontSize: 21,
        height: 28 / 21,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: text.titleMedium?.copyWith(
        fontSize: 16,
        height: 22 / 16,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: text.titleSmall?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: text.bodyMedium?.copyWith(
        fontSize: 14,
        height: 22 / 14,
        letterSpacing: 0,
      ),
      bodySmall: text.bodySmall?.copyWith(
        fontSize: 12,
        height: 18 / 12,
        letterSpacing: 0,
      ),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: background,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      toolbarHeight: jovianToolbarHeight,
      titleSpacing: jovianItemGap,
      titleTextStyle: jovianToolbarTitle(base),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: line),
      ),
      margin: const EdgeInsets.symmetric(vertical: 4),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: surface,
      border: border(line),
      enabledBorder: border(line),
      focusedBorder: border(accent, 1.5),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 1.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        backgroundBuilder: FrostedButton.icon.layer,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        backgroundBuilder: FrostedButton.text.layer,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        overlayColor: Colors.transparent,
        foregroundColor: ink,
        disabledBackgroundColor: Colors.transparent,
        elevation: 0,
        minimumSize: const Size(48, 46),
        shape: shape,
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ).copyWith(backgroundBuilder: FrostedButton.filled.layer),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        overlayColor: Colors.transparent,
        minimumSize: const Size(48, 46),
        shape: shape,
        side: BorderSide.none,
      ).copyWith(backgroundBuilder: FrostedButton.outlined.layer),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      indicatorColor: tint,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: _fontFamily,
          fontSize: 11,
          height: 1.2,
          color: states.contains(WidgetState.selected)
              ? navigationInk
              : navigationMuted,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w600,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 23,
          color: states.contains(WidgetState.selected)
              ? navigationInk
              : navigationMuted,
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: accent,
      shape: shape,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
    ),
  );
}
