import 'dart:convert';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'liquid_glass_lens.dart';

const glassLabEnabled = bool.fromEnvironment('JOVIAN_GLASS_LAB');

enum GlassDial {
  bevel('弧边宽度', 1, 50, 31, 1, ' px'),
  thickness('厚度', 0, 100, 59, 1, ' px'),
  slope('折射斜率', .2, 4, 2.45, .01, ''),
  shade('暗边', 0, 2, .58, .01, ''),
  edgeWidth('边光宽度', .5, 24, 8.5, .1, ' px'),
  highlight('高光', 0, 4, 1.22, .01, ''),
  blur('模糊', 0, 8, 1, .05, ' px'),
  dispersion('色散', 0, 5, 1.9, .01, ' px'),
  direction('光照角度', -180, 180, -140, 1, '°'),
  refraction('折射率', 1, 2.5, 1.5, .01, ''),
  transmission('通透度', 0, 100, 100, 1, '%');

  const GlassDial(
    this.label,
    this.min,
    this.max,
    this.initial,
    this.step,
    this.unit,
  );
  final String label, unit;
  final double min, max, initial, step;

  String format(double value) =>
      '${value.toStringAsFixed(step < .1
          ? 2
          : step < 1
          ? 1
          : 0)}$unit';
}

class GlassTuning {
  const GlassTuning([this._values = const {}]);
  factory GlassTuning.fromOptics(LiquidGlassOptics values) => GlassTuning({
    GlassDial.bevel: values.bevel,
    GlassDial.thickness: values.thickness,
    GlassDial.slope: values.slope,
    GlassDial.shade: values.shade,
    GlassDial.edgeWidth: values.edgeWidth,
    GlassDial.highlight: values.highlight,
    GlassDial.blur: values.blur,
    GlassDial.dispersion: values.dispersion,
    GlassDial.direction: values.direction,
    GlassDial.refraction: values.refraction,
    GlassDial.transmission: values.transmission,
  });
  LiquidGlassOptics get optics => (
    bevel: this[GlassDial.bevel],
    thickness: this[GlassDial.thickness],
    slope: this[GlassDial.slope],
    shade: this[GlassDial.shade],
    edgeWidth: this[GlassDial.edgeWidth],
    highlight: this[GlassDial.highlight],
    blur: this[GlassDial.blur],
    dispersion: this[GlassDial.dispersion],
    direction: this[GlassDial.direction],
    refraction: this[GlassDial.refraction],
    transmission: this[GlassDial.transmission],
  );
  final Map<GlassDial, double> _values;

  double operator [](GlassDial dial) => _values[dial] ?? dial.initial;
  GlassTuning change(GlassDial dial, double value) =>
      GlassTuning({..._values, dial: value});

  static GlassTuning? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_TuningScope>()
      ?.notifier
      ?.value;
}

class _TuningScope extends InheritedNotifier<ValueNotifier<GlassTuning>> {
  const _TuningScope({required super.notifier, required super.child});
}

/// A separate instance per preview surface keeps live changes and saves local.
class LiquidGlassLab extends StatefulWidget {
  const LiquidGlassLab({
    super.key,
    required this.builder,
    required this.storageKey,
    required this.target,
    required this.presets,
    required this.footnote,
    this.title = '液态玻璃',
    this.initial = const GlassTuning(),
    this.initiallyOpen = true,
    this.allowEnlargement = false,
    this.legacyKey,
  });
  final String storageKey, target, footnote, title;
  final String? legacyKey;
  final Map<String, GlassTuning> presets;
  final GlassTuning initial;
  final bool initiallyOpen, allowEnlargement;
  final Widget Function(LiquidGlassLabState) builder;

  @override
  State<LiquidGlassLab> createState() => LiquidGlassLabState();
}

class LiquidGlassLabState extends State<LiquidGlassLab> {
  static const _store = FlutterSecureStorage();
  late final _tuning = ValueNotifier(widget.initial);
  bool enlargeSelection = false;
  GlassTuning? _previous;
  late bool open = widget.initiallyOpen;
  bool _grid = false;
  bool _changed = false;
  bool get showGrid => open && _grid;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final raw = await _store.read(key: widget.storageKey);
      final old = widget.legacyKey == null
          ? null
          : await _store.read(key: widget.legacyKey!);
      if (mounted && old != null) {
        final values = jsonDecode(old) as Map<String, dynamic>;
        setState(
          () => _previous = GlassTuning({
            for (final dial in GlassDial.values)
              if (values[dial.name] case final num v)
                dial: v.toDouble().clamp(dial.min, dial.max),
          }),
        );
      }
      if (!mounted || _changed || raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      if (widget.allowEnlargement && data['enlargeSelection'] == true) {
        setState(() => enlargeSelection = true);
      }
      _tuning.value = GlassTuning({
        for (final dial in GlassDial.values)
          if (data[dial.name] case final num value)
            dial: value.toDouble().clamp(dial.min, dial.max),
      });
    } catch (_) {
      // A preview without browser storage still works in memory.
    }
  }

  Future<void> _save() async {
    try {
      await _store.write(
        key: widget.storageKey,
        value: jsonEncode({
          if (widget.allowEnlargement) 'enlargeSelection': enlargeSelection,
          for (final dial in GlassDial.values) dial.name: _tuning.value[dial],
        }),
      );
    } catch (_) {
      _notify('当前环境无法保存，可以复制参数留存');
    }
  }

  void _notify(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _copy() async {
    final text = [
      widget.target,
      if (widget.allowEnlargement) enlargeSelection ? '选中放大 15%' : '选中不放大',
      for (final dial in GlassDial.values)
        '${dial.label} ${dial.format(_tuning.value[dial])}',
    ].join(' · ');
    try {
      await Clipboard.setData(ClipboardData(text: text));
      _notify('已复制玻璃参数');
    } catch (_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('玻璃参数'),
          content: SelectableText(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('关闭'),
            ),
          ],
        ),
      );
    }
  }

  void _apply(GlassTuning preset) {
    _changed = true;
    if (enlargeSelection) setState(() => enlargeSelection = false);
    _tuning.value = preset;
    _save();
  }

  void setOpen(bool value) => setState(() => open = value);

  @override
  void dispose() {
    _tuning.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _TuningScope(notifier: _tuning, child: widget.builder(this));

  Widget panel() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? const Color(0xffb2cbff) : const Color(0xff405caa);
    final ink = dark ? const Color(0xffeef3ff) : const Color(0xff202d4b);
    final surface = dark ? const Color(0xf51d263d) : const Color(0xf5fafbff);
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: Material(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: Colors.white.withValues(alpha: dark ? .16 : .88),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.water_drop_outlined, size: 20, color: accent),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text('对照条纹', style: TextStyle(color: ink, fontSize: 13)),
                  const SizedBox(width: 4),
                  Semantics(
                    label: '显示折射对照条纹',
                    child: StatefulBuilder(
                      builder: (_, refresh) => Switch(
                        activeTrackColor: accent,
                        value: _grid,
                        onChanged: (value) {
                          setState(() => _grid = value);
                          refresh(() {});
                        },
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    for (final preset in widget.presets.entries)
                      TextButton(
                        onPressed: () => _apply(preset.value),
                        child: Text(preset.key),
                      ),
                    if (widget.allowEnlargement)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '选中放大 15%',
                            style: TextStyle(color: ink, fontSize: 13),
                          ),
                          const SizedBox(width: 4),
                          Semantics(
                            label: '选中放大 15%',
                            child: Switch(
                              activeTrackColor: accent,
                              value: enlargeSelection,
                              onChanged: (value) {
                                _changed = true;
                                setState(() => enlargeSelection = value);
                                _save();
                              },
                            ),
                          ),
                        ],
                      ),
                    if (_previous case final previous?)
                      TextButton(
                        onPressed: () => _apply(previous),
                        child: const Text('上版数值'),
                      ),
                    IconButton(
                      icon: Icon(Icons.copy_rounded, size: 19, color: accent),
                      tooltip: '复制参数',
                      onPressed: _copy,
                    ),
                  ],
                ),
              ),
              Divider(height: 10, color: ink.withValues(alpha: .1)),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: accent,
                  inactiveTrackColor: accent.withValues(alpha: .16),
                  thumbColor: accent,
                  overlayColor: accent.withValues(alpha: .1),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 7,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 16,
                  ),
                  showValueIndicator: ShowValueIndicator.never,
                ),
                child: ValueListenableBuilder(
                  valueListenable: _tuning,
                  builder: (_, values, _) => Column(
                    children: [
                      for (final dial in GlassDial.values)
                        Row(
                          children: [
                            SizedBox(
                              width: 60,
                              child: Text(
                                dial.label,
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Semantics(
                                label: dial.label,
                                child: Slider(
                                  min: dial.min,
                                  max: dial.max,
                                  value: values[dial],
                                  semanticFormatterCallback: dial.format,
                                  onChanged: (v) {
                                    _changed = true;
                                    final value =
                                        dial.min +
                                        ((v - dial.min) / dial.step).round() *
                                            dial.step;
                                    _tuning.value = values.change(
                                      dial,
                                      value.clamp(dial.min, dial.max),
                                    );
                                  },
                                  onChangeEnd: (_) => _save(),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 62,
                              child: Text(
                                dial.format(values[dial]),
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              Text(
                widget.footnote,
                style: TextStyle(
                  fontSize: 12,
                  color: ink.withValues(alpha: .68),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
