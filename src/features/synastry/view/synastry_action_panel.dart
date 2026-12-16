import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';

IconData synastryShareIcon(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.android
    ? Icons.share_rounded
    : Icons.ios_share_rounded;

class SynastryInviteButton extends StatelessWidget {
  const SynastryInviteButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _SynastryPill(
    onPressed: onPressed,
    label: '邀请好友合盘',
    icon: synastryShareIcon(context),
  );
}

class SynastryModeButton extends StatelessWidget {
  const SynastryModeButton({
    super.key,
    required this.playful,
    required this.onPressed,
  });

  final bool playful;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _SynastryPill(
    buttonKey: ValueKey(playful ? 'synastry-people' : 'synastry-items'),
    onPressed: onPressed,
    label: playful ? '双人合盘' : '趣味合盘',
    icon: playful ? Icons.people_outline_rounded : Icons.auto_awesome_rounded,
    iconColor: playful ? const Color(0xffffd98e) : const Color(0xff9277b1),
  );
}

class _SynastryPill extends StatelessWidget {
  const _SynastryPill({
    required this.onPressed,
    required this.label,
    required this.icon,
    this.buttonKey,
    this.iconColor,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData icon;
  final Key? buttonKey;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Match the history icon's 32px disc while keeping a full toolbar hit area.
    return TextButton.icon(
      key: buttonKey,
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        overlayColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        backgroundColor: Colors.transparent,
        shape: const StadiumBorder(),
      ).copyWith(backgroundBuilder: FrostedButton.toolbarPill.clearLayer),
      iconAlignment: IconAlignment.end,
      icon: JovianIcon(icon, size: 16, color: iconColor),
      label: UiText(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    );
  }
}
