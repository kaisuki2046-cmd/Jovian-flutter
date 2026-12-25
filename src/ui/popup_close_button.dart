import 'package:material_ui/material_ui.dart';

import 'jovian_icon.dart';
import 'reading_glass.dart' show bareIconStyle;

/// Keep the full touch target even when the visible cross is small.
class PopupCloseButton extends StatelessWidget {
  const PopupCloseButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  static final style = bareIconStyle.copyWith(
    iconSize: const WidgetStatePropertyAll(18),
    fixedSize: const WidgetStatePropertyAll(Size.square(48)),
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    visualDensity: VisualDensity.standard,
  );

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: style,
    icon: JovianIcon(Icons.close_rounded, color: color),
  );
}
