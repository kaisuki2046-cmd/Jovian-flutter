import 'package:material_ui/material_ui.dart';

import '../../../../ui/frosted_glass.dart';

import '../../../../ui/interface_language.dart';
import '../../../../ui/liquid_thumb.dart';
import '../../../../ui/tab_destinations.dart';
import '../../../../ui/tab_dock.dart';
import '../../../../ui/tab_dock_appearance.dart';

class TabDockAppearancePanel extends StatefulWidget {
  const TabDockAppearancePanel({super.key, required this.controller});

  final TabDockAppearanceController controller;

  @override
  State<TabDockAppearancePanel> createState() => _TabDockAppearancePanelState();
}

class _TabDockAppearancePanelState extends State<TabDockAppearancePanel> {
  static const _presets = [
    ('默认', null),
    ('冷灰', Color(0xff8d939c)),
    ('雾蓝', Color(0xff839cbb)),
    ('淡紫', Color(0xffa799c1)),
    ('豆绿', Color(0xff8da99c)),
  ];
  int _selected = JovianTab.divination.index;

  void _chooseColor(Color? color) {
    final controller = widget.controller;
    controller.preview(
      TabDockAppearance(opacity: controller.value.opacity, color: color),
    );
    controller.save();
  }

  Future<void> _editColor(Brightness brightness) async {
    final color = widget.controller.value.fillFor(brightness);
    var code = (color.toARGB32() & 0xffffff)
        .toRadixString(16)
        .padLeft(6, '0')
        .toUpperCase();
    final form = GlobalKey<FormState>();
    final hexPattern = RegExp(r'^#?[0-9a-fA-F]{6}$');
    final picked = await showDialog<Color>(
      context: context,
      builder: (dialogContext) {
        void apply() {
          if (form.currentState?.validate() != true) return;
          final rgb = int.parse(code.replaceFirst('#', ''), radix: 16);
          Navigator.pop(dialogContext, Color(0xff000000 | rgb));
        }

        return AlertDialog(
          title: const UiText('自定义颜色'),
          content: Form(
            key: form,
            child: TextFormField(
              autofocus: true,
              initialValue: code,
              decoration: InputDecoration(
                labelText: dialogContext.uiLabel('十六进制色值'),
                prefixText: '#',
              ),
              textInputAction: TextInputAction.done,
              onChanged: (value) => code = value.trim(),
              onFieldSubmitted: (_) => apply(),
              validator: (_) => hexPattern.hasMatch(code)
                  ? null
                  : dialogContext.uiLabel('请输入六位十六进制色值'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const UiText('取消'),
            ),
            FilledButton(onPressed: apply, child: const UiText('应用')),
          ],
        );
      },
    );
    if (mounted && picked != null) _chooseColor(picked);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, style, _) {
        return Card(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: UiText(
                        '底部导航选中框',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        controller.preview(const TabDockAppearance());
                        controller.save();
                      },
                      child: const UiText('恢复默认'),
                    ),
                  ],
                ),
              ),
              JovianTabDock(
                selected: _selected,
                destinations: jovianTabDestinations(context),
                select: (index) => setState(() => _selected = index),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const UiText('选中底色不透明度'),
                        Text('${style.opacity}%'),
                      ],
                    ),
                    SlidingThumb(
                      child: Slider(
                        value: style.opacity.toDouble(),
                        max: 100,
                        divisions: 100,
                        label: '${style.opacity}%',
                        semanticFormatterCallback: (value) =>
                            '${context.uiLabel('选中底色不透明度')} ${value.round()}%',
                        onChanged: (value) => controller.preview(
                          TabDockAppearance(
                            opacity: value.round(),
                            color: controller.value.color,
                          ),
                        ),
                        onChangeEnd: (_) => controller.save(),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final (label, tint) in _presets)
                          FrostedChip(
                            child: ChoiceChip(
                              avatar: CircleAvatar(
                                backgroundColor:
                                    tint ??
                                    const TabDockAppearance()
                                        .fillFor(theme.brightness)
                                        .withValues(alpha: 1),
                              ),
                              label: UiText(label),
                              selected: style.color == tint,
                              showCheckmark: false,
                              onSelected: (_) => _chooseColor(tint),
                            ),
                          ),
                        FrostedChip(
                          child: ActionChip(
                            label: const UiText('自定义颜色'),
                            onPressed: () => _editColor(theme.brightness),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
