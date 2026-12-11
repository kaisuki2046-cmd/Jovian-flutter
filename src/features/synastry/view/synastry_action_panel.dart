import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart';
import '../../../ui/interface_language.dart';

class SynastryFingerprintButton extends StatelessWidget {
  const SynastryFingerprintButton({
    super.key,
    required this.onPressed,
    required this.compact,
  });

  final VoidCallback? onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final startLabel = context.uiLabel('开始合盘');
    return SizedBox(
      width: compact ? 96 : 112,
      height: compact ? 90 : 104,
      child: Semantics(
        label: startLabel,
        child: Tooltip(
          message: startLabel,
          excludeFromSemantics: true,
          child: TextButton(
            key: const ValueKey('synastry-fingerprint-start'),
            onPressed: onPressed,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: const StadiumBorder(),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class SynastryInviteButton extends StatelessWidget {
  const SynastryInviteButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FrostedGlass(
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      tintOpacity: theme.brightness == Brightness.dark ? .48 : .58,
      hasShadow: true,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          foregroundColor: theme.colorScheme.onSurface,
          backgroundColor: Colors.transparent,
          shape: const StadiumBorder(),
        ),
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.ios_share_rounded, size: 16),
        label: const UiText(
          '邀请好友合盘',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
