import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../../../../ui/jovian_icon.dart';
import 'coin_cast_ritual.dart';

class CoinCastDialog extends StatelessWidget {
  const CoinCastDialog({
    super.key,
    required this.tosses,
    required this.onToss,
    required this.onSettled,
    required this.onClose,
    this.closeLabel = '关闭',
    this.notices = const [],
    this.pending = false,
    this.active = true,
    this.showFirstTossHint = true,
    this.motionSeed,
  });

  final List<List<int>>? tosses;
  final VoidCallback onToss, onClose;
  final ValueChanged<int> onSettled;
  final String closeLabel;
  final List<Widget> notices;
  final bool pending, active, showFirstTossHint;
  final int? motionSeed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final lines = tosses;
    final castPanel = lines == null
        ? null
        : CoinCastRitual(
            tosses: lines,
            pending: pending,
            active: active,
            reducedMotion: MediaQuery.disableAnimationsOf(context),
            showFirstTossHint: showFirstTossHint,
            motionSeed: motionSeed,
            stageHeightLimit: math.max(144, viewportHeight * .37),
            stageHeadroom: math.min(96.0, viewportHeight * .09),
            onToss: onToss,
            onSettled: onSettled,
          );
    return SafeArea(
      child: Dialog(
        key: const ValueKey('guide-ritual-dialog'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 900),
        child: Column(
          key: const ValueKey('guide-ritual-surface'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
              child: Row(
                children: [
                  const SizedBox(width: 48),
                  Expanded(
                    child: Semantics(
                      container: true,
                      header: true,
                      child: UiText(
                        castPanel != null ? '投掷铜钱' : '选择三张塔罗牌',
                        style: theme.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: IconButton(
                      tooltip: context.uiLabel(closeLabel),
                      style: IconButton.styleFrom(
                        overlayColor: Colors.transparent,
                      ),
                      icon: const JovianIcon(Icons.close),
                      onPressed: onClose,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: castPanel == null
                  ? SingleChildScrollView(
                      key: const ValueKey('cards'),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [...notices, const UiText('这次算事的进度暂时无法读取。')],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...notices,
                          Expanded(child: castPanel),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
