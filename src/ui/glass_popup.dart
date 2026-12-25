import 'package:material_ui/material_ui.dart';

import 'frosted_glass.dart';

// Keep the inset outside scrolling content so the glass always frames it.
const popupVerticalInset = 20.0;
const popupSheetInsets = EdgeInsets.symmetric(vertical: popupVerticalInset);
const popupHeaderInsets = EdgeInsets.only(top: 4, bottom: popupVerticalInset);
const popupButtonGap = 10.0;
const popupRadius = BorderRadius.all(Radius.circular(24));
const popupShape = RoundedRectangleBorder(borderRadius: popupRadius);
const popupBarrierColor = Color(0x300c1015);
const _opacity = .75;

enum PopupTone {
  blue(0xff4979d7),
  pink(0xffe1849a),
  mint(0xff42957f),
  violet(0xff8970c8),
  gold(0xffbc8128),
  red(0xffcf5259);

  const PopupTone(this.value);
  final int value;
  Color color(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(Color(value), Colors.white, .29)!
      : Color(value);
}

class PopupIcon extends StatelessWidget {
  const PopupIcon(
    this.icon, {
    super.key,
    this.tone = PopupTone.blue,
    this.size = 30,
  });
  final IconData icon;
  final PopupTone tone;
  final double size;
  @override
  Widget build(BuildContext context) {
    final tint = tone.color(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .34),
        color: tint.withValues(alpha: .135),
      ),
      child: Icon(icon, color: tint, size: size * .6),
    );
  }
}

class PopupHeading extends StatelessWidget {
  const PopupHeading(
    this.icon,
    this.title, {
    super.key,
    this.tone = PopupTone.blue,
  });
  final IconData icon;
  final Widget title;
  final PopupTone tone;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      PopupIcon(icon, tone: tone, size: 32),
      const SizedBox(width: 10),
      Flexible(child: title),
    ],
  );
}

Color _fill(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xff272727)
    : Colors.white;

ThemeData _popupTheme(BuildContext context, {bool danger = false}) {
  final theme = Theme.of(context);
  final ink = theme.colorScheme.onSurface;
  final accent = danger ? const Color(0xffba3541) : const Color(0xff426ac4);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: ink.withValues(alpha: .13)),
  );
  return theme.copyWith(
    colorScheme: theme.colorScheme.copyWith(
      surface: _fill(context).withValues(alpha: .40),
      primaryContainer: PopupTone.blue.color(context).withValues(alpha: .15),
      onPrimaryContainer: ink,
    ),
    iconButtonTheme: const IconButtonThemeData(),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(48, 46),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(48, 46),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        backgroundColor: ink.withValues(alpha: .066),
        foregroundColor: ink,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 46),
        shape: const StadiumBorder(),
        side: BorderSide(color: ink.withValues(alpha: .15)),
        foregroundColor: ink,
      ),
    ),
    inputDecorationTheme: theme.inputDecorationTheme.copyWith(
      filled: true,
      fillColor: _fill(context).withValues(alpha: .55),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(
          color: PopupTone.blue.color(context),
          width: 1.4,
        ),
      ),
    ),
    chipTheme: theme.chipTheme.copyWith(
      selectedColor: PopupTone.blue.color(context).withValues(alpha: .18),
      backgroundColor: ink.withValues(alpha: .05),
      side: BorderSide.none,
    ),
  );
}

/// The inbox '+' retains its own .55 tint. Other popups share one frosted pane.
class PopupSurface extends StatelessWidget {
  const PopupSurface({
    super.key,
    required this.child,
    this.danger = false,
    this.tintOpacity = _opacity,
  });
  final double tintOpacity;
  final Widget child;
  final bool danger;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: popupRadius,
      border: Border.all(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .12),
      ),
    ),
    child: FrostedGlass(
      borderRadius: popupRadius,
      tintOpacity: tintOpacity,
      child: Theme(
        data: _popupTheme(context, danger: danger),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
  );
}

class GlassAlert extends StatelessWidget {
  const GlassAlert({
    super.key,
    required this.icon,
    this.tone = PopupTone.blue,
    this.title,
    this.content,
    this.actions = const [],
    this.scrollable = false,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 24,
    ),
    this.constraints = const BoxConstraints(maxWidth: 460),
    this.danger = false,
    this.tintOpacity = _opacity,
    this.wide = false,
    this.bottom = false,
  });
  final IconData icon;
  final PopupTone tone;
  final Widget? title, content;
  final List<Widget> actions;
  final double tintOpacity;
  final bool scrollable, danger, wide, bottom;
  final EdgeInsets insetPadding;
  final BoxConstraints constraints;
  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).height -
                MediaQuery.viewInsetsOf(context).bottom <
            490 ||
        MediaQuery.textScalerOf(context).scale(16) > 20;
    final header = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!compact && !bottom) ...[
          PopupIcon(icon, tone: tone, size: 54),
          const SizedBox(height: 12),
        ],
        if (title != null)
          Semantics(
            header: true,
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              child: compact || bottom
                  ? PopupHeading(icon, title!, tone: tone)
                  : title!,
            ),
          ),
      ],
    );
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (content != null) ...[const SizedBox(height: 12), content!],
      ],
    );
    final controls = _AlertActions(actions);
    // Keep the framework dialog for route semantics, focus and keyboard insets.
    // Only its content paints glass, leaving the dismissible barrier untouched.
    return AlertDialog(
      alignment: bottom ? Alignment.bottomCenter : null,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: popupShape,
      insetPadding: insetPadding,
      constraints: constraints,
      contentPadding: EdgeInsets.zero,
      content: SizedBox(
        width: wide
            ? 460
            : bottom
            ? 360
            : 334,
        child: PopupSurface(
          danger: danger,
          tintOpacity: tintOpacity,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 20,
              vertical: popupVerticalInset,
            ),
            child: compact
                ? SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [body, controls],
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (scrollable)
                        Flexible(child: SingleChildScrollView(child: body))
                      else ...[
                        header,
                        if (content != null) ...[
                          const SizedBox(height: 12),
                          Flexible(child: content!),
                        ],
                      ],
                      controls,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _AlertActions extends StatelessWidget {
  const _AlertActions(this.actions);
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: LayoutBuilder(
        builder: (context, box) {
          final stack =
              actions.length != 2 ||
              box.maxWidth < 228 ||
              MediaQuery.textScalerOf(context).scale(16) > 20;
          if (stack)
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: popupButtonGap,
              children: actions,
            );
          return Row(
            spacing: popupButtonGap,
            children: [
              Expanded(flex: 4, child: actions.first),
              Expanded(flex: 6, child: actions.last),
            ],
          );
        },
      ),
    );
  }
}

class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.child,
    this.insetPadding,
    this.constraints,
    this.alignment,
    this.contentPadding = popupSheetInsets,
  });
  final EdgeInsets contentPadding;
  final Widget child;
  final EdgeInsets? insetPadding;
  final BoxConstraints? constraints;
  final AlignmentGeometry? alignment;
  @override
  Widget build(BuildContext context) => Dialog(
    elevation: 0,
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    shape: popupShape,
    insetPadding: insetPadding,
    constraints: constraints,
    alignment: alignment,
    child: PopupSurface(
      child: Padding(padding: contentPadding, child: child),
    ),
  );
}

class GlassSheet extends StatelessWidget {
  const GlassSheet({
    super.key,
    required this.child,
    this.contentPadding = popupSheetInsets,
  });
  final EdgeInsets contentPadding;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
    child: PopupSurface(
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        minimum: contentPadding,
        child: child,
      ),
    ),
  );
}

Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  EdgeInsets contentPadding = popupSheetInsets,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  bool? showDragHandle,
  BoxConstraints? constraints,
  String? barrierLabel,
  Color? barrierColor,
  AnimationStyle? sheetAnimationStyle,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: isScrollControlled,
  scrollControlDisabledMaxHeightRatio: .78,
  useSafeArea: useSafeArea,
  constraints: constraints,
  barrierLabel: barrierLabel,
  barrierColor: barrierColor ?? popupBarrierColor,
  sheetAnimationStyle: sheetAnimationStyle,
  showDragHandle: showDragHandle,
  backgroundColor: Colors.transparent,
  shape: popupShape,
  elevation: 0,
  builder: (_) => GlassSheet(
    contentPadding: contentPadding,
    child: Builder(builder: builder),
  ),
);

/// Keep all entries inside one blur region, including dividers.
class GlassMenuButton<T> extends StatelessWidget {
  const GlassMenuButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onSelected,
    required this.itemBuilder,
    this.enabled = true,
    this.padding = const EdgeInsets.all(8),
  });
  final String tooltip;
  final Widget icon;
  final PopupMenuItemSelected<T> onSelected;
  final PopupMenuItemBuilder<T> itemBuilder;
  final bool enabled;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    tooltip: tooltip,
    enabled: enabled,
    padding: padding,
    icon: icon,
    onSelected: onSelected,
    position: PopupMenuPosition.under,
    offset: const Offset(0, 4),
    elevation: 0,
    color: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
    shape: popupShape,
    menuPadding: EdgeInsets.zero,
    itemBuilder: (context) => [_MenuGroup<T>(itemBuilder(context))],
  );
}

// A 32px icon already has 8px clearance in a 48px menu row.
const _menuInsets = EdgeInsets.symmetric(vertical: 12);

class _MenuGroup<T> extends PopupMenuEntry<T> {
  const _MenuGroup(this.items);
  final List<PopupMenuEntry<T>> items;
  @override
  double get height => items.fold(_menuInsets.vertical, (h, e) => h + e.height);
  @override
  bool represents(T? value) => items.any((e) => e.represents(value));
  @override
  State<_MenuGroup<T>> createState() => _MenuGroupState<T>();
}

class _MenuGroupState<T> extends State<_MenuGroup<T>> {
  @override
  Widget build(BuildContext context) => PopupSurface(
    child: Padding(
      padding: _menuInsets,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: widget.items,
      ),
    ),
  );
}

/// Retain the built-in picker controls, locale, input modes and validation.
Widget glassPicker(BuildContext context, Widget? child) {
  final theme = _popupTheme(context);
  final pane = _fill(context).withValues(alpha: _opacity);
  final shape = popupShape.copyWith(
    side: BorderSide(color: theme.colorScheme.onSurface.withValues(alpha: .12)),
  );
  final accent = PopupTone.blue.color(context);
  // Native pickers reserve a fixed action row. Keep the hit target padded
  // while leaving space between the painted button and the rounded edge.
  final pickerButton = TextButton.styleFrom(
    minimumSize: const Size(48, 34),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
    tapTargetSize: MaterialTapTargetSize.padded,
  );
  return ClipRect(
    child: BackdropFilter(
      filter: frostedGlassBlur,
      child: Theme(
        data: theme.copyWith(
          datePickerTheme: theme.datePickerTheme.copyWith(
            cancelButtonStyle: pickerButton,
            confirmButtonStyle: pickerButton,
            backgroundColor: pane,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            shape: shape,
            headerBackgroundColor: Colors.transparent,
            headerForegroundColor: accent,
          ),
          timePickerTheme: theme.timePickerTheme.copyWith(
            cancelButtonStyle: pickerButton,
            confirmButtonStyle: pickerButton,
            backgroundColor: pane,
            elevation: 0,
            shape: shape,
            entryModeIconColor: accent,
          ),
          iconTheme: theme.iconTheme.copyWith(color: accent),
        ),
        child: child!,
      ),
    ),
  );
}

Color popupPickerColor(BuildContext context) =>
    _fill(context).withValues(alpha: _opacity);
