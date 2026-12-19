import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../ui/jovian_icon.dart';

const _shellAsset =
    'src/features/divination/assets/ritual/tortoise-shell-side.png';
// Match the shell's warm midtones to the Qianlong coin rim (#B0875B).
const _coinBrass = ColorFilter.matrix(<double>[
  1.04, 0, 0, 0, -15, // Red
  .30, .70, 0, 0, -3, // Green
  .20, 0, .70, 0, 2, // Blue
  0, 0, 0, 1, 0, // Alpha
]);
const _shakeX = [0.0, -5.0, 5.0, -5.0, 4.0, -4.0, 3.0, -3.0, 2.0, -1.0, 0.0];
const _shakeY = [
  0.0,
  -2.0,
  -4.0,
  -2.0,
  -4.0,
  -2.0,
  -3.0,
  -1.0,
  -2.0,
  -1.0,
  0.0,
];
const _shakeAngle = [
  0.0,
  -9.0,
  9.0,
  -8.0,
  8.0,
  -6.0,
  6.0,
  -4.0,
  3.0,
  -1.0,
  0.0,
];

class CoinTossButton extends StatelessWidget {
  const CoinTossButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.shake,
    required this.shakeDirection,
    required this.hint,
    required this.tossing,
    required this.faceAspect,
    this.emphasizeLabel = false,
    this.shellHeight = 106,
  });

  final String label;
  final VoidCallback? onPressed;
  final Animation<double> shake;
  final double shakeDirection;
  final Animation<double> hint;
  final bool tossing;
  final bool emphasizeLabel;
  final double shellHeight;
  final double faceAspect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final enabled = onPressed != null;
    final dark = theme.brightness == Brightness.dark;
    final shellWidth = math.min(156.0, shellHeight * 1.65);
    // Match the engraved disc to the coins without moving the button or pivot.
    const assetHeightPerWidth = 1041 / 1510;
    const engravedDiscAspect = .77;
    final imageHeight =
        shellWidth * assetHeightPerWidth * faceAspect / engravedDiscAspect;
    final inset = (shellHeight - imageHeight) / 2;
    final shadowInset = shellWidth * .14;
    const radius = BorderRadius.all(Radius.circular(21));

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('coin-ritual-toss-button'),
          onTap: onPressed,
          borderRadius: radius,
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused) ||
                states.contains(WidgetState.pressed)) {
              return colors.primary.withValues(alpha: 0.17);
            }
            return Colors.transparent;
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: Listenable.merge([shake, hint]),
                  child: Stack(
                    children: [
                      Positioned(
                        left: shadowInset,
                        right: shadowInset,
                        bottom: inset + imageHeight * .05,
                        height: imageHeight * .14,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(
                              Radius.elliptical(68, 6),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: colors.shadow.withValues(
                                  alpha: dark ? .62 : .28,
                                ),
                                blurRadius: shellHeight * .09,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: inset),
                        child: ColorFiltered(
                          colorFilter: _coinBrass,
                          child: Image.asset(
                            _shellAsset,
                            fit: BoxFit.fill,
                            width: shellWidth,
                            height: imageHeight,
                            excludeFromSemantics: true,
                            errorBuilder: (_, _, _) => SizedBox(
                              width: shellWidth,
                              height: imageHeight,
                              child: JovianIcon(
                                Icons.toll_outlined,
                                size: shellHeight * .55,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  builder: (context, shell) {
                    final phase = hint.value * math.pi;
                    final sway = hint.value < 1
                        ? math.sin(phase * 5) * math.sin(phase)
                        : 0.0;
                    return Transform.translate(
                      offset: Offset(
                        _frame(_shakeX, shake.value) * shakeDirection +
                            shellWidth * .065 * sway,
                        _frame(_shakeY, shake.value) * shakeDirection.abs() -
                            5 * sway * sway,
                      ),
                      child: Transform.rotate(
                        angle:
                            (_frame(_shakeAngle, shake.value) * shakeDirection +
                                13 * sway) *
                            math.pi /
                            180,
                        child: enabled || tossing
                            ? shell
                            : Opacity(opacity: 0.55, child: shell),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: enabled ? colors.primary : colors.onSurfaceVariant,
                    fontWeight: emphasizeLabel ? FontWeight.w700 : null,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

double _frame(List<double> frames, double progress) {
  final position = progress * (frames.length - 1);
  final start = position.floor();
  final end = math.min(start + 1, frames.length - 1);
  return frames[start] + (frames[end] - frames[start]) * (position - start);
}
