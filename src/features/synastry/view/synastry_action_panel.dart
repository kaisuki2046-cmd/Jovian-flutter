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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Match the history icon's 32px disc while keeping a full toolbar hit area.
    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned.fill(
          top: 8,
          bottom: 8,
          child: FrostedGlass.control(
            hasShadow: true,
            child: SizedBox.expand(),
          ),
        ),
        TextButton.icon(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 48),
            visualDensity: VisualDensity.standard,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            foregroundColor: theme.colorScheme.onSurface,
            backgroundColor: Colors.transparent,
            shape: const StadiumBorder(),
          ).copyWith(backgroundBuilder: useParentGlass),
          iconAlignment: IconAlignment.end,
          icon: JovianIcon(synastryShareIcon(context), size: 16),
          label: const UiText(
            '邀请好友合盘',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}
