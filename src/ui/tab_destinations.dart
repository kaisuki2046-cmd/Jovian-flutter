import 'package:material_ui/material_ui.dart';

import 'glyph_style.dart';
import 'interface_language.dart';
import 'tab_glyph.dart';

enum JovianTab {
  destiny('命理', 'Chart', TabGlyphShape.chart, '/'),
  synastry('合盘', 'Match', TabGlyphShape.match, '/synastry'),
  divination('算事', 'Reading', TabGlyphShape.oracle, '/divination'),
  messages('消息', 'Messages', TabGlyphShape.message, '/messages'),
  account('个人中心', 'Profile', TabGlyphShape.profile, '/account');

  const JovianTab(this.label, this.englishCaption, this.glyph, this.path);

  final String label;
  final String englishCaption;
  final TabGlyphShape glyph;
  final String path;
}

List<NavigationDestination> jovianTabDestinations(BuildContext context) => [
  for (final tab in JovianTab.values)
    dockDestination(
      tab.glyph,
      key: ValueKey(tab),
      label: context.uiLanguage == InterfaceLanguage.english
          ? tab.englishCaption
          : tab.label,
      tooltip: context.uiLabel(tab.label),
    ),
];

NavigationDestination dockDestination(
  TabGlyphShape shape, {
  Key? key,
  required String label,
  String? tooltip,
  Color? outlineColor,
  Color selectedColor = JovianPastels.dockBlue,
}) {
  // The sliding lens fills the resting icon before the selection settles.
  TabGlyph glyph({bool selected = false}) => TabGlyph(
    shape,
    flat: true,
    selected: selected,
    color: outlineColor,
    selectedColor: selectedColor,
  );
  return NavigationDestination(
    key: key,
    label: label,
    tooltip: tooltip,
    icon: glyph(),
    selectedIcon: glyph(selected: true),
  );
}
