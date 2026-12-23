import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/reading_glass.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/theme.dart' show jovianTabToolbarHeight;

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
    icon: Icons.chevron_left_rounded,
    iconAlignment: IconAlignment.start,
  );
}

class _SynastryPill extends StatelessWidget {
  const _SynastryPill({
    required this.onPressed,
    required this.label,
    required this.icon,
    this.buttonKey,
    this.iconAlignment = IconAlignment.end,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData icon;
  final Key? buttonKey;
  final IconAlignment iconAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isModeSwitch = buttonKey != null;
    return TextButton.icon(
      key: buttonKey,
      onPressed: onPressed,
      style:
          TextButton.styleFrom(
            minimumSize: Size(
              0,
              isModeSwitch ? jovianTabToolbarHeight(context) : 48,
            ),
            visualDensity: VisualDensity.standard,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            overlayColor: Colors.transparent,
            foregroundColor: theme.colorScheme.onSurface,
            backgroundColor: Colors.transparent,
            shape: const StadiumBorder(),
          ).copyWith(
            backgroundBuilder: (context, states, child) =>
                FrostedButton.toolbarPill.clearToolbarLayer(
                  context,
                  states,
                  child,
                  // Unlike the toolbar, the invite sits over a plain surface.
                  hasShadow: !isModeSwitch,
                ),
          ),
      iconAlignment: iconAlignment,
      icon: JovianIcon(
        icon,
        size: isModeSwitch ? 18 : 16,
        color: isModeSwitch ? theme.colorScheme.onSurfaceVariant : null,
      ),
      label: UiText(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: isModeSwitch ? 17 : 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    );
  }
}
