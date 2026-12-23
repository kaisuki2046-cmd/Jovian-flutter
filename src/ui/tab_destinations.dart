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
    NavigationDestination(
      key: ValueKey(tab),
      label: context.uiLanguage == InterfaceLanguage.english
          ? tab.englishCaption
          : tab.label,
      tooltip: context.uiLabel(tab.label),
      icon: _dockGlyph(tab),
      selectedIcon: _dockGlyph(tab, selected: true),
    ),
];

// The moving selection also fills the resting glyph as it crosses a tab.
TabGlyph _dockGlyph(JovianTab tab, {bool selected = false}) => TabGlyph(
  tab.glyph,
  selected: selected,
  flat: true,
  selectedColor: JovianPastels.dockBlue,
);
