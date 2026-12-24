import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/tab_glyph.dart';
import '../../../ui/theme.dart';

double accountPageInset(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360 ? 14 : 19;

AppBar accountToolbar(BuildContext context, String title) =>
    jovianTabToolbar(context, label: title, automaticallyImplyLeading: true);

Color accountSecondaryColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xffacacac)
    : Theme.of(context).colorScheme.onSurfaceVariant;

class AccountPanel extends StatelessWidget {
  const AccountPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final corners = BorderRadius.circular(23);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: [
          BoxShadow(
            color: dark ? const Color(0x29000000) : const Color(0x0a322b21),
            offset: const Offset(0, 4),
            blurRadius: 16,
          ),
        ],
      ),
      child: Material(
        color: dark ? const Color(0xff232323) : const Color(0xfaffffff),
        shape: RoundedRectangleBorder(
          borderRadius: corners,
          side: BorderSide(
            color: dark ? const Color(0x20ffffff) : const Color(0x10504940),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class AccountEntryGroup extends StatelessWidget {
  const AccountEntryGroup({
    super.key,
    this.title,
    this.dividerIndent = 61,
    required this.children,
  });

  final String? title;
  final double dividerIndent;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final panel = AccountPanel(
      child: Column(
        children: [
          for (final (index, entry) in children.indexed) ...[
            if (index != 0)
              Divider(
                indent: dividerIndent,
                endIndent: 17,
                height: 1,
                thickness: .7,
                color: theme.brightness == Brightness.dark
                    ? const Color(0x22ffffff)
                    : const Color(0x1e504940),
              ),
            entry,
          ],
        ],
      ),
    );
    if (title == null) return panel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 10),
          child: Semantics(
            header: true,
            child: UiText(
              title!,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: accountSecondaryColor(context),
              ),
            ),
          ),
        ),
        panel,
      ],
    );
  }
}

class AccountEntryCard extends StatelessWidget {
  AccountEntryCard({
    super.key,
    required this.title,
    this.subtitle,
    required IconData icon,
    required Color color,
    required this.onTap,
  }) : leading = JovianIcon(icon, size: 25, color: color, outlineColor: color);

  AccountEntryCard.glyph({
    super.key,
    required this.title,
    this.subtitle,
    required TabGlyphShape icon,
    required Color color,
    required this.onTap,
  }) : leading = TabGlyph(
         icon,
         size: 25,
         selected: true,
         flat: true,
         selectedColor: color,
       );

  final Widget leading;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.sizeOf(context).height;
    final short = height < 800;
    return ListTile(
      minTileHeight: short
          ? (height < 700 ? 54 : 60)
          : (subtitle == null ? 62 : 75),
      visualDensity: short
          ? const VisualDensity(vertical: -2)
          : VisualDensity.standard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 17),
      minLeadingWidth: 32,
      horizontalTitleGap: 12,
      leading: SizedBox(width: 32, child: Center(child: leading)),
      title: UiText(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.32,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : UiText(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                height: 1.32,
                color: accountSecondaryColor(context),
              ),
            ),
      trailing: JovianIcon(
        Icons.chevron_right,
        size: 20,
        color: accountSecondaryColor(context),
      ),
      onTap: onTap,
    );
  }
}
