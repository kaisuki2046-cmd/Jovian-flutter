import 'dart:async';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../bootstrap/fortune.dart' show loadFortuneDisplay;
import '../../../ui/glyph_style.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/tab_glyph.dart';
import '../../../ui/theme.dart';
import '../../fortune/fortune.dart';
import '../../fortune/model/fortune_daily_note_archive.dart';
import '../../fortune/model/fortune_note_content.dart';
import '../../fortune/view/fortune_note_sheet.dart';

part 'destiny_dashboard_glyph.dart';
part 'destiny_note_deck.dart';

const _forecasts = [
  (
    period: FortunePeriod.day,
    label: '每日运势',
    icon: _DestinyGlyphIcon(_DestinyGlyph.day),
    tone: FortunePaperTone.peach,
  ),
  (
    period: FortunePeriod.week,
    label: '每周运势',
    icon: _DestinyGlyphIcon(_DestinyGlyph.week),
    tone: FortunePaperTone.sage,
  ),
  (
    period: FortunePeriod.month,
    label: '每月运势',
    icon: _DestinyGlyphIcon(_DestinyGlyph.month),
    tone: FortunePaperTone.blue,
  ),
  (
    period: FortunePeriod.year,
    label: '每年运势',
    icon: _DestinyGlyphIcon(_DestinyGlyph.year),
    tone: FortunePaperTone.lilac,
  ),
];

typedef _Note = ({
  DateTime today,
  FortunePeriod period,
  FortunePeriodSample example,
  List<FortuneLuckyColor> luckyColors,
  FortunePaperTone tone,
  VoidCallback open,
});

const _dailySlips = [
  '从一件做得到的小事开始。',
  '把想说的话说清楚，再听听对方的想法。',
  '给今天留一点空白，慢一点也可以。',
  '回头看看已经走了多远，再决定下一步。',
  '把力气留给今天真正重要的事。',
  '遇事先问一句，再做决定。',
  '给自己一段不赶时间的路。',
];

class DestinyDashboard extends StatefulWidget {
  const DestinyDashboard({
    super.key,
    required this.motion,
    required this.onOpenChart,
    required this.onEditBirthDetails,
    required this.onOpenPeriod,
  });

  final bool motion;
  final VoidCallback? onOpenChart;
  final VoidCallback? onEditBirthDetails;
  final ValueChanged<FortunePeriod>? onOpenPeriod;

  @override
  State<DestinyDashboard> createState() => _DestinyDashboardState();
}

class _DestinyDashboardState extends State<DestinyDashboard>
    with WidgetsBindingObserver {
  FortuneDailyNote _dailyNote = FortuneDailyNote.forDate(DateTime.now());
  DateTime get _today => _dailyNote.date;
  DateTime? _lastRecordedDate;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshDate();
  }

  void _refreshDate() {
    _midnight?.cancel();
    final now = DateTime.now();
    final date = DateUtils.dateOnly(now);
    if (_today != date) {
      setState(() => _dailyNote = FortuneDailyNote.forDate(date));
    }
    if (widget.motion && date != _lastRecordedDate) {
      _lastRecordedDate = date;
      unawaited(const FortuneDailyNoteArchive().remember(_dailyNote));
    }
    final tomorrow = DateUtils.addDaysToDate(date, 1);
    _midnight = Timer(tomorrow.difference(now), _refreshDate);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDate();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _openDailySlip() {
    final calendar = MaterialLocalizations.of(context);
    final date = _today;
    unawaited(
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const UiText('每日一签'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Text(
                calendar.formatMediumDate(date),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              UiText(_dailySlips[fortuneDayOrdinal(date) % _dailySlips.length]),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const UiText('关闭'),
            ),
          ],
        ),
      ),
    );
  }

  void _openFortuneDetails(FortunePeriod period) {
    if (widget.onOpenPeriod case final open?) {
      open(period);
      return;
    }
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => FortunePage(
            loadDisplay: loadFortuneDisplay,
            restoredPeriod: period,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    final dates = {
      for (final forecast in _forecasts)
        forecast.period: _periodDate(context, today, forecast.period),
    };
    final notes = <_Note>[
      for (final forecast in _forecasts)
        (
          today: today,
          period: forecast.period,
          example: forecast.period == FortunePeriod.day
              ? _dailyNote.sample
              : fortunePeriodSamples[forecast.period]!,
          luckyColors: forecast.period == FortunePeriod.day
              ? _dailyNote.luckyColors
              : const [],
          tone: forecast.tone,
          open: () => _openFortuneDetails(forecast.period),
        ),
    ];

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: jovianPageWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _NoteDeck(notes: notes, motion: widget.motion),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Center(
                child: FilledButton.tonalIcon(
                  onPressed: widget.onEditBirthDetails,
                  icon: Builder(
                    builder: (context) => SizedBox.square(
                      dimension: 18,
                      child: TabGlyph(
                        TabGlyphShape.profile,
                        color: IconTheme.of(context).color,
                      ),
                    ),
                  ),
                  label: const UiText('修改个人信息'),
                ),
              ),
            ),
            _DestinyShortcuts(
              dates: dates,
              onOpenForecast: _openFortuneDetails,
              onOpenDailySlip: _openDailySlip,
              onOpenChart: widget.onOpenChart,
            ),
          ],
        ),
      ),
    );
  }

  String _periodDate(
    BuildContext context,
    DateTime today,
    FortunePeriod period,
  ) {
    final format = MaterialLocalizations.of(context);
    final monday = fortuneMondayOf(today);
    String numericDay(DateTime date) => '${date.month}.${date.day}';
    return switch (period) {
      FortunePeriod.day => numericDay(today),
      FortunePeriod.week =>
        '${numericDay(monday)}–${numericDay(DateUtils.addDaysToDate(monday, 6))}',
      FortunePeriod.month => format.formatMonthYear(today),
      FortunePeriod.year => format.formatYear(today),
    };
  }
}

class _DestinyShortcuts extends StatefulWidget {
  const _DestinyShortcuts({
    required this.dates,
    required this.onOpenForecast,
    required this.onOpenDailySlip,
    required this.onOpenChart,
  });

  final Map<FortunePeriod, String> dates;
  final ValueChanged<FortunePeriod> onOpenForecast;
  final VoidCallback onOpenDailySlip;
  final VoidCallback? onOpenChart;

  @override
  State<_DestinyShortcuts> createState() => _DestinyShortcutsState();
}

enum _DestinyShortcutGroup {
  chart('命理'),
  fortune('运势');

  const _DestinyShortcutGroup(this.label);

  final String label;
}

class _DestinyShortcutsState extends State<_DestinyShortcuts> {
  _DestinyShortcutGroup _selected = _DestinyShortcutGroup.fortune;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final panel = dark ? colors.surfaceContainerLow : const Color(0xfffdfefe);
    final shortcuts = _selected == _DestinyShortcutGroup.chart
        ? [
            const _DestinyShortcutRow(
              label: '我的报告',
              icon: TabGlyph(TabGlyphShape.oracle),
              tone: FortunePaperTone.blue,
            ),
            _DestinyShortcutRow(
              label: '每日一签',
              icon: const _DestinyGlyphIcon(_DestinyGlyph.slip),
              tone: FortunePaperTone.peach,
              open: widget.onOpenDailySlip,
            ),
            if (widget.onOpenChart case final open?)
              _DestinyShortcutRow(
                label: '查看命盘',
                icon: const TabGlyph(TabGlyphShape.chart),
                tone: FortunePaperTone.sage,
                open: open,
              ),
          ]
        : [
            for (final forecast in _forecasts)
              _DestinyShortcutRow(
                label: forecast.label,
                date: widget.dates[forecast.period]!,
                icon: forecast.icon,
                tone: forecast.tone,
                open: () => widget.onOpenForecast(forecast.period),
              ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          key: const ValueKey('destiny-shortcut-switcher'),
          container: true,
          label: context.uiLabel('命理入口'),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: dark ? const Color(0xff292d2e) : const Color(0xffedf2f2),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  for (final group in _DestinyShortcutGroup.values)
                    Expanded(
                      child: Semantics(
                        selected: _selected == group,
                        child: Tooltip(
                          message: context.uiLabel(group.label),
                          child: Material(
                            color: _selected == group
                                ? dark
                                      ? colors.surfaceContainerHighest
                                      : Colors.white
                                : Colors.transparent,
                            elevation: _selected == group ? 1.6 : 0,
                            shadowColor: Colors.black.withValues(alpha: .2),
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => setState(() => _selected = group),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 40,
                                ),
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 3,
                                    ),
                                    child: UiText(
                                      group.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: _selected == group
                                                ? colors.onSurface
                                                : colors.onSurfaceVariant,
                                            fontWeight: _selected == group
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: panel,
          borderRadius: BorderRadius.circular(15),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, shortcut) in shortcuts.indexed) ...[
                if (index > 0)
                  Divider(
                    height: 1,
                    indent: 62,
                    endIndent: 12,
                    color: colors.outlineVariant.withValues(alpha: .37),
                  ),
                shortcut,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DestinyShortcutRow extends StatelessWidget {
  const _DestinyShortcutRow({
    required this.label,
    this.date,
    required this.icon,
    required this.tone,
    this.open,
  });

  final String label;
  final String? date;
  final Widget icon;
  final FortunePaperTone tone;
  final VoidCallback? open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    return ListTile(
      onTap: open,
      minTileHeight: 62,
      minVerticalPadding: 8,
      horizontalTitleGap: 12,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 0, 13, 0),
      leading: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.alphaBlend(
            tone.paper(dark).withValues(alpha: dark ? .44 : .41),
            colors.surface,
          ),
          border: Border.all(
            color: tone.ink(dark).withValues(alpha: dark ? .16 : .19),
          ),
        ),
        child: SizedBox.square(
          dimension: 37,
          child: Center(child: SizedBox.square(dimension: 21, child: icon)),
        ),
      ),
      title: UiText(label, style: theme.textTheme.titleSmall),
      subtitle: date == null
          ? null
          : Text(
              date!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
      trailing: open == null
          ? null
          : const _DestinyGlyphIcon(_DestinyGlyph.chevron, size: 17),
    );
  }
}
