part of 'playful_report.dart';

const _sealSizeKey = 'jovian.ui.playful-seal-percent.v1';
const _sealSide = 80.0;
const _minSealPercent = 50;
const _maxSealPercent = 150;
const _maxSealSide = _sealSide * _maxSealPercent / 100;

// The seal straddles the blue slip and grid, with its bottom third on the print.
Rect _sealBounds(double side) => Rect.fromLTWH(
  _blueSlipBounds.right + 14 - side / 2,
  _printOrigin.dy - side * 2 / 3,
  side,
  side,
);

Future<int> _readSealPercent() async {
  try {
    final saved = int.tryParse(
      await readProfileDetailsDevice(_sealSizeKey) ?? '',
    );
    if (saved != null && saved >= _minSealPercent && saved <= _maxSealPercent) {
      return saved;
    }
  } catch (_) {
    // Reports remain usable without local storage.
  }
  return 100;
}

class _SealControls extends StatelessWidget {
  const _SealControls(this.percent);
  final ValueNotifier<int> percent;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: percent,
    builder: (context, value, _) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Text('印章大小', style: _type(16, weight: FontWeight.w800)),
                    const SizedBox(width: 8),
                    Text('$value%', style: _type(15)),
                  ],
                ),
              ),
            ),
            TextButton(
              onPressed: value == 100 ? null : () => percent.value = 100,
              child: const Text('重置'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(backgroundColor: _ink),
              child: Text('完成', style: _type(14, color: _white)),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              tooltip: '缩小印章',
              onPressed: value > _minSealPercent ? () => percent.value-- : null,
              icon: const JovianIcon(Icons.remove_rounded),
            ),
            Expanded(
              child: Slider(
                key: const ValueKey('playful-seal-slider'),
                value: value.toDouble(),
                min: _minSealPercent.toDouble(),
                max: _maxSealPercent.toDouble(),
                divisions: _maxSealPercent - _minSealPercent,
                activeColor: _ink,
                inactiveColor: const Color(0xffe4e3ec),
                semanticFormatterCallback: (n) => '印章大小 ${n.round()}%',
                onChanged: (n) => percent.value = n.round(),
              ),
            ),
            IconButton(
              tooltip: '放大印章',
              onPressed: value < _maxSealPercent ? () => percent.value++ : null,
              icon: const JovianIcon(Icons.add_rounded),
            ),
          ],
        ),
      ],
    ),
  );
}

// The wax relief, metallic lettering and contact shadow are baked together so
// the small on-screen seal and the high-resolution share poster match.
extension _WaxSeal on PlayfulRarity {
  AssetImage get seal =>
      AssetImage('src/features/synastry/assets/wax-$name.png');
}

class _RarityStamp extends StatelessWidget {
  const _RarityStamp(this.rank);
  final PlayfulRarity rank;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: '手绘稀有度 ${rank.label} · ${rank.description}',
    triggerMode: TooltipTriggerMode.tap,
    child: DecoratedBox(
      key: const ValueKey('playful-rarity-stamp'),
      decoration: BoxDecoration(
        image: DecorationImage(image: rank.seal, fit: BoxFit.contain),
      ),
    ),
  );
}
