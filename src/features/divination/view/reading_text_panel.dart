import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import 'reading_journal.dart';
import 'reading_typography.dart';

class ReadingTextButton extends StatelessWidget {
  const ReadingTextButton({
    super.key,
    required this.controller,
    required this.typeface,
  });

  final ReadingTextController controller;
  final JournalTypeface typeface;

  @override
  Widget build(BuildContext context) {
    final paper = JournalPaper.background(Theme.of(context).brightness);
    return IconButton(
      key: const ValueKey('report-text-settings'),
      tooltip: context.uiLabel('文字调节'),
      style: ButtonStyle(backgroundBuilder: (_, _, child) => child!),
      icon: const Text(
        'Aa',
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
      ),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: paper,
        barrierColor: Colors.black.withValues(alpha: .25),
        constraints: const BoxConstraints(maxWidth: 500),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) =>
            _ReadingTextPanel(controller: controller, typeface: typeface),
      ),
    );
  }
}

class _ReadingTextPanel extends StatefulWidget {
  const _ReadingTextPanel({required this.controller, required this.typeface});

  final ReadingTextController controller;
  final JournalTypeface typeface;

  @override
  State<_ReadingTextPanel> createState() => _ReadingTextPanelState();
}

class _ReadingTextPanelState extends State<_ReadingTextPanel> {
  ReadingTextPart _part = ReadingTextPart.basis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final face = widget.typeface;
    final tarot = face == JournalTypeface.tarot;
    final controller = widget.controller;
    final ink = JournalPaper.ink(theme.brightness);
    final tint = ReadingInk.blue.color(theme.brightness);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: UiText('文字调节', style: theme.textTheme.titleMedium),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => controller.preview(
                        _part,
                        defaultReadingText.forPart(_part),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: JournalPaper.secondary(
                          theme.brightness,
                        ),
                      ),
                      child: const UiText('恢复默认', textAlign: TextAlign.center),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(foregroundColor: tint),
                  child: const UiText('完成'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            DecoratedBox(
              decoration: BoxDecoration(
                color: ink.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Row(
                  children: [
                    for (final (part, label) in [
                      (ReadingTextPart.basis, tarot ? '牌面依据' : '卦象依据'),
                      (ReadingTextPart.prose, '白话解读'),
                      (ReadingTextPart.labels, '标题与标注'),
                    ])
                      Expanded(
                        child: Semantics(
                          selected: part == _part,
                          child: TextButton(
                            key: ValueKey('reading-${part.name}'),
                            onPressed: () => setState(() => _part = part),
                            style:
                                TextButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  backgroundColor: part == _part
                                      ? (theme.brightness == Brightness.dark
                                            ? const Color(0xff424650)
                                            : Colors.white)
                                      : Colors.transparent,
                                  foregroundColor: part == _part ? tint : ink,
                                ).copyWith(
                                  backgroundBuilder: (_, _, child) => child!,
                                ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: UiText(label, textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, settings, _) {
                final basis = settings.basis;
                final prose = settings.prose;
                final selected = settings.forPart(_part);
                final tone = selected.tone(theme.brightness);
                final solid = tone.toColor();
                String percent(int n) => '$n%';
                final basisSize = basis.size.toDouble();
                final proseSize = prose.size.toDouble();
                void update(ReadingLettering choice) =>
                    controller.preview(_part, choice);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 16, 4, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UiText(
                            _part == ReadingTextPart.labels
                                ? (tarot ? '字号以牌名为准' : '字号以卦名为准')
                                : '正文示例',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: JournalPaper.secondary(theme.brightness),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text.rich(
                            key: const ValueKey('reading-type-preview'),
                            TextSpan(
                              children: _part == ReadingTextPart.labels
                                  ? [
                                      TextSpan(
                                        text: tarot ? '现状   ' : '本卦   ',
                                        style: settings.labelStyle(context, 19),
                                      ),
                                      TextSpan(
                                        text: tarot ? '宝剑王牌  ' : '雷天大壮  ',
                                        style: settings.labelStyle(context, 17),
                                      ),
                                      TextSpan(
                                        text: tarot ? '正位' : '上震 · 下乾',
                                        style: settings.labelStyle(context, 14),
                                      ),
                                    ]
                                  : [
                                      TextSpan(
                                        text: tarot ? '现状 · 星币二逆位。' : '本卦雷天大壮。',
                                        style: basis.style(
                                          context,
                                          fontSize: basisSize,
                                        ),
                                      ),
                                      TextSpan(
                                        text: tarot
                                            ? '事情有点多，可以先挑一件最要紧的来做。'
                                            : '眼下有推进的机会，先确认彼此的节奏。',
                                        style: settings.proseStyle(
                                          context,
                                          fontSize: proseSize,
                                        ),
                                      ),
                                    ],
                            ),
                            style:
                                (_part == ReadingTextPart.labels
                                        ? face.caption
                                        : face.face)
                                    .copyWith(
                                      height: 1.72,
                                      letterSpacing: face.tracking,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: journalRule(context)),
                    const SizedBox(height: 6),
                    _Adjustment(
                      label: '字号',
                      value: selected.size,
                      min: ReadingLettering.minSize,
                      max: ReadingLettering.maxSize,
                      caption: (n) => '$n',
                      change: (n) => update(selected.copyWith(size: n)),
                    ),
                    _Adjustment(
                      label: '粗细',
                      value: selected.weight,
                      max: ReadingLettering.weights.length - 1,
                      caption: (n) =>
                          context.uiLabel(ReadingLettering.weights[n]),
                      change: (n) => update(selected.copyWith(weight: n)),
                    ),
                    _Adjustment(
                      label: '颜色',
                      value: selected.ink.index,
                      max: ReadingInk.values.length - 1,
                      caption: (n) => context.uiLabel(
                        selected.hasCustomTone
                            ? '自定义'
                            : ReadingInk.values[n].label,
                      ),
                      palette: [
                        for (final color in ReadingInk.values)
                          color.color(theme.brightness),
                      ],
                      change: (n) =>
                          update(selected.copyWith(ink: ReadingInk.values[n])),
                    ),
                    _Adjustment(
                      label: '色相',
                      value: tone.hue.round() % 360,
                      max: 359,
                      caption: (n) => '$n°',
                      gradient: [
                        for (var h = 0; h <= 360; h += 60)
                          HSLColor.fromAHSL(1, h.toDouble(), .8, .56).toColor(),
                      ],
                      thumb: HSLColor.fromAHSL(1, tone.hue, .8, .56).toColor(),
                      change: (n) => update(selected.copyWith(hue: n)),
                    ),
                    _Adjustment(
                      label: '饱和度',
                      value: (tone.saturation * 100).round(),
                      max: 100,
                      caption: percent,
                      gradient: [
                        tone.withSaturation(0).toColor(),
                        tone.withSaturation(1).toColor(),
                      ],
                      thumb: solid,
                      change: (n) => update(selected.copyWith(saturation: n)),
                    ),
                    _Adjustment(
                      label: '明度',
                      value: (tone.lightness * 100).round(),
                      max: 100,
                      caption: percent,
                      gradient: [
                        Colors.black,
                        tone.withLightness(.5).toColor(),
                        Colors.white,
                      ],
                      thumb: solid,
                      change: (n) => update(
                        selected.copyWith(
                          lightness: ReadingLettering.mirrorLightness(
                            theme.brightness,
                            n,
                          ),
                        ),
                      ),
                    ),
                    _Adjustment(
                      label: '透明度',
                      value: selected.transparency,
                      max: 100,
                      caption: percent,
                      gradient: [solid, solid.withValues(alpha: 0)],
                      checkerboard: true,
                      thumb: solid,
                      change: (n) => update(selected.copyWith(transparency: n)),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Adjustment extends StatelessWidget {
  const _Adjustment({
    required this.label,
    required this.value,
    this.min = 0,
    required this.max,
    required this.caption,
    required this.change,
    this.palette,
    this.gradient,
    this.thumb,
    this.checkerboard = false,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final String Function(int) caption;
  final ValueChanged<int> change;
  final List<Color>? palette;
  final List<Color>? gradient;
  final Color? thumb;
  final bool checkerboard;

  @override
  Widget build(BuildContext context) {
    final mode = Theme.of(context).brightness;
    final tint = palette?[value] ?? ReadingInk.blue.color(mode);
    final customTrack = palette != null || gradient != null;
    return Row(
      children: [
        SizedBox(
          width: context.uiLanguage == InterfaceLanguage.chinese ? 48 : 91,
          child: UiText(label),
        ),
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (palette case final swatches?)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 17),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final color in swatches)
                        Flexible(
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              if (gradient case final stops?)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CustomPaint(
                      painter: checkerboard ? const _TransparencyGrid() : null,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: stops),
                        ),
                      ),
                    ),
                  ),
                ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 24,
                  ),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 9,
                  ),
                  trackHeight: 4,
                  trackGap: 0,
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                  showValueIndicator: ShowValueIndicator.never,
                  overlayColor: tint.withValues(alpha: .09),
                  activeTrackColor: customTrack ? Colors.transparent : tint,
                  inactiveTrackColor: customTrack
                      ? Colors.transparent
                      : journalRule(context),
                  thumbColor: thumb ?? tint,
                ),
                child: Slider(
                  key: ValueKey('reading-slider-$label'),
                  value: value.toDouble(),
                  min: min.toDouble(),
                  max: max.toDouble(),
                  divisions: max - min,
                  semanticFormatterCallback: (v) =>
                      '${context.uiLabel(label)} ${caption(v.round())}',
                  onChanged: (v) => change(v.round()),
                  // Re-tapping the original swatch also clears a custom mix.
                  onChangeEnd: palette == null
                      ? null
                      : (v) => change(v.round()),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: context.uiLanguage == InterfaceLanguage.chinese ? 44 : 68,
          child: Text(
            caption(value),
            textAlign: TextAlign.end,
            style: TextStyle(color: tint),
          ),
        ),
      ],
    );
  }
}

class _TransparencyGrid extends CustomPainter {
  const _TransparencyGrid();

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.height / 2;
    canvas.drawColor(const Color(0xfff9f9f9), BlendMode.srcOver);
    final paint = Paint()..color = const Color(0xffbec2c9);
    for (var x = 0.0; x < size.width; x += side * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, side, side), paint);
      canvas.drawRect(Rect.fromLTWH(x + side, side, side, side), paint);
    }
  }

  @override
  bool shouldRepaint(_TransparencyGrid oldDelegate) => false;
}
