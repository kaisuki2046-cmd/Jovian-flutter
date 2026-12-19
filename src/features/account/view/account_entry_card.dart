import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';

class AccountEntryCard extends StatelessWidget {
  const AccountEntryCard({
    super.key,
    required this.title,
    this.subtitle,
    this.compact = false,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool compact;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        minTileHeight: compact ? 60 : 69,
        visualDensity: compact ? const VisualDensity(vertical: -2) : null,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          alignment: Alignment.center,
          child: JovianIcon(icon, color: colors.onSurface, size: 21),
        ),
        title: UiText(title, style: theme.textTheme.titleMedium),
        subtitle: subtitle == null ? null : UiText(subtitle!),
        trailing: const JovianIcon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
