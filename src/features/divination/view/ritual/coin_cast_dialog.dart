import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../reading_background.dart';
import 'coin_cast_ritual.dart';
import 'ritual_dialog.dart';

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
    this.claimCoinGuide,
    this.motionSeed,
  });

  final List<List<int>>? tosses;
  final VoidCallback onToss, onClose;
  final ValueChanged<int> onSettled;
  final String closeLabel;
  final List<Widget> notices;
  final bool pending, active;
  final Future<bool> Function()? claimCoinGuide;
  final int? motionSeed;

  // Test builds replay the gesture without consuming the member's receipt.
  static const _repeatGuide = bool.fromEnvironment('JOVIAN_REPEAT_COIN_GUIDE');
  static Future<bool> _showGuide() async => true;

  @override
  Widget build(BuildContext context) {
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final lines = tosses;
    final castPanel = lines == null
        ? null
        : CoinCastRitual(
            tosses: lines,
            pending: pending,
            active: active,
            reducedMotion: MediaQuery.disableAnimationsOf(context),
            claimCoinGuide: _repeatGuide ? _showGuide : claimCoinGuide,
            motionSeed: motionSeed,
            stageHeightLimit: math.max(144, viewportHeight * .37),
            stageHeadroom: math.min(96.0, viewportHeight * .09),
            onToss: onToss,
            onSettled: onSettled,
          );
    return RitualDialog(
      title: castPanel != null ? '投掷铜钱' : '选择三张塔罗牌',
      closeLabel: closeLabel,
      onClose: onClose,
      background: const ReadingBackground(
        key: ValueKey('coin-ritual-background'),
        stage: ReadingStage.cast,
      ),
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
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...notices,
                  Expanded(child: castPanel),
                ],
              ),
            ),
    );
  }
}
