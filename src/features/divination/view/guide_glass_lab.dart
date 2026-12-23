import 'package:material_ui/material_ui.dart';

import '../../../ui/liquid_glass_lab.dart';

export '../../../ui/liquid_glass_lab.dart';

const compactGuideGlass = GlassTuning({
  GlassDial.bevel: 6,
  GlassDial.thickness: 25,
  GlassDial.slope: 2.72,
  GlassDial.shade: .04,
  GlassDial.edgeWidth: 4.3,
  GlassDial.highlight: 1.18,
  GlassDial.blur: .40,
  GlassDial.dispersion: 1.73,
  GlassDial.direction: -140,
  GlassDial.refraction: 1.50,
  GlassDial.transmission: 100,
});

class GuideGlassLab extends StatelessWidget {
  const GuideGlassLab({super.key, required this.builder});
  final Widget Function(LiquidGlassLabState) builder;

  @override
  Widget build(BuildContext context) => LiquidGlassLab(
    initiallyOpen: false,
    initial: compactGuideGlass,
    storageKey: 'jovian.preview.guide-glass.v3',
    legacyKey: 'jovian.preview.guide-glass.v2',
    target: '算事输入框',
    presets: const {'恢复默认': compactGuideGlass},
    footnote: '弧边最多为短边的一半减 1 px，单行时约 24 px。',
    builder: builder,
  );
}
