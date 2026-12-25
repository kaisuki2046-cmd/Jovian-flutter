import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import 'account_entry_card.dart';

const permissionBlue = Color(0xff5389e3);
const permissionMint = Color(0xff32ac97);
const permissionRose = Color(0xffd87589);
const permissionViolet = Color(0xff9271e1);
const permissionGold = Color(0xffc48656);

EdgeInsets permissionInsets(BuildContext context) {
  final x = accountPageInset(context);
  return EdgeInsets.fromLTRB(x, 18, x, 28);
}

TextStyle? permissionHint(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall?.copyWith(
      fontSize: 13,
      height: 1.64,
      color: accountSecondaryColor(context),
    );

ButtonStyle permissionAction(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return TextButton.styleFrom(
    backgroundColor: dark ? const Color(0xff29374e) : const Color(0xfff0f4fd),
    foregroundColor: dark ? const Color(0xffb0cdff) : const Color(0xff4169b0),
    minimumSize: const Size(44, 34),
    tapTargetSize: MaterialTapTargetSize.padded,
    padding: EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width < 360 ? 10 : 14,
      vertical: 7,
    ),
    textStyle: Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
    shape: const StadiumBorder(),
  );
}

final permissionSave = FilledButton.styleFrom(
  backgroundColor: const Color(0xff416bc5),
  foregroundColor: Colors.white,
  minimumSize: const Size(0, 48),
  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  shape: const StadiumBorder(),
);

Widget _mark(IconData icon, Color color) => SizedBox(
  width: 32,
  height: 32,
  child: Center(
    child: JovianIcon(icon, size: 25, color: color, outlineColor: color),
  ),
);

TextStyle? _title(BuildContext context) =>
    Theme.of(context).textTheme.titleMedium?.copyWith(
      fontSize: MediaQuery.sizeOf(context).width < 360 ? 15 : 16,
      fontWeight: FontWeight.w600,
      height: 1.32,
    );

class PermissionHeading extends StatelessWidget {
  const PermissionHeading(
    this.label,
    this.icon,
    this.color, {
    super.key,
    this.count,
  });
  final String label;
  final IconData icon;
  final Color color;
  final int? count;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Row(
      children: [
        _mark(icon, color),
        const SizedBox(width: 12),
        Flexible(child: UiText(label, style: _title(context))),
        if (count != null) ...[
          const SizedBox(width: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: .05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: permissionHint(context)?.copyWith(fontSize: 12),
            ),
          ),
        ],
      ],
    ),
  );
}

class PermissionSwitch extends StatelessWidget {
  const PermissionSwitch({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.value,
    required this.onChanged,
    this.description,
  });
  final Widget title;
  final IconData icon;
  final Color color;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).width < 360;
    final side = small ? 13.0 : 17.0;
    final gap = small ? 8.0 : 12.0;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onChanged != null;
    final tile = SwitchListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: side),
      horizontalTitleGap: gap,
      minLeadingWidth: 32,
      minTileHeight: 60,
      secondary: _mark(icon, color),
      title: DefaultTextStyle.merge(
        style: _title(context)?.copyWith(
          color: enabled
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).disabledColor,
        ),
        child: title,
      ),
      value: value,
      onChanged: onChanged,
      activeTrackColor: enabled ? const Color(0xff4775c9) : null,
      activeThumbColor: enabled ? Colors.white : null,
      inactiveTrackColor: enabled
          ? (dark ? const Color(0xff565d67) : const Color(0xffd6dae1))
          : null,
      inactiveThumbColor: enabled ? Colors.white : null,
      trackOutlineColor: enabled
          ? const WidgetStatePropertyAll(Colors.transparent)
          : null,
    );
    if (description == null) return tile;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tile,
          InkWell(
            excludeFromSemantics: true,
            canRequestFocus: false,
            onTap: enabled ? () => onChanged!(!value) : null,
            child: Padding(
              padding: EdgeInsets.fromLTRB(side + 32 + gap, 0, side, 20),
              child: UiText(description!, style: permissionHint(context)),
            ),
          ),
        ],
      ),
    );
  }
}
