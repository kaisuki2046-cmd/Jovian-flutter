import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../bootstrap/fortune.dart' show loadFortuneDisplay;
import '../../../ui/glyph_style.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/jovian_artwork.dart';
import '../../../ui/reading_glass.dart';
import '../../../ui/reading_theme.dart' show jovianToolbarTitle;
import '../../../ui/report_glass_surface.dart';
import '../../../ui/theme.dart';
import '../../account/account.dart' show AccountController;
import '../../fortune/fortune.dart';
import '../../fortune/model/fortune_daily_note_archive.dart';
import '../../fortune/model/fortune_note_content.dart';
import '../../fortune/view/fortune_note_sheet.dart';
import 'destiny_widget_setup.dart';

part 'destiny_note_deck.dart';

Widget embeddedDestinyFortune(AccountController? account) => FortunePage(
  embedded: true,
  account: account,
  loadDisplay: loadFortuneDisplay,
);

class DestinyDashboard extends StatefulWidget {
  const DestinyDashboard({
    super.key,
    required this.motion,
    this.account,
    this.coveredByPage = false,
    required this.report,
    required this.fortune,
    required this.onOpenPeriod,
  });

  final bool motion;
  final AccountController? account;
  final bool coveredByPage;
  final Widget report;
  final Widget fortune;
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
  _DestinySection _section = _DestinySection.chart;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshDate();
    if (kIsWeb &&
        widget.motion &&
        const {'localhost', '127.0.0.1'}.contains(Uri.base.host) &&
        Uri.base.queryParameters['noteWidget'] == '1') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.motion && !widget.coveredByPage) {
          unawaited(showFortuneWidgetSetup(context, _dailyNote));
        }
      });
    }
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

  void _openTodaysFortune() {
    if (widget.onOpenPeriod case final open?) {
      open(FortunePeriod.day);
      return;
    }
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => FortunePage(
            loadDisplay: loadFortuneDisplay,
            restoredPeriod: FortunePeriod.day,
          ),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant DestinyDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motion && !oldWidget.motion) _refreshDate();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: Container(
      constraints: const BoxConstraints(maxWidth: jovianPageWidth),
      color: Theme.of(context).colorScheme.surface,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _NoteDeck(
                      key: ValueKey(widget.motion),
                      note: _dailyNote,
                      onOpen: _openTodaysFortune,
                      motion: widget.motion,
                      coveredByPage: widget.coveredByPage,
                    ),
                    DestinyWidgetButton(
                      note: _dailyNote,
                      account: widget.account,
                    ),
                    const SizedBox(height: reportModuleGap),
                    _DestinySections(
                      selected: _section,
                      onSelect: (section) => setState(() => _section = section),
                    ),
                    const SizedBox(height: reportModuleGap),
                  ],
                ),
              ),
            ),
          ],
          body: _section == _DestinySection.chart
              ? widget.report
              : DecoratedBox(
                  decoration: reportIntroDecoration(
                    Theme.of(context).colorScheme,
                  ),
                  child: widget.fortune,
                ),
        ),
      ),
    ),
  );
}

enum _DestinySection {
  chart('命理'),
  fortune('运势');

  const _DestinySection(this.label);

  final String label;
}

class _DestinySections extends StatelessWidget {
  const _DestinySections({required this.selected, required this.onSelect});

  final _DestinySection selected;
  final ValueChanged<_DestinySection> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final style = ReportSwitchStyle(colors);
    return Semantics(
      key: const ValueKey('destiny-shortcut-switcher'),
      container: true,
      label: context.uiLabel('命理入口'),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark
              ? colors.secondaryContainer
              : ReportGlassSurface.translucentFill,
          border: dark
              ? null
              : Border.all(color: ReportGlassSurface.lightBorder),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              for (final group in _DestinySection.values)
                Expanded(
                  child: Semantics(
                    selected: selected == group,
                    inMutuallyExclusiveGroup: true,
                    child: Tooltip(
                      message: context.uiLabel(group.label),
                      child: FilledButton(
                        onPressed: () => onSelect(group),
                        style: FilledButton.styleFrom(
                          backgroundColor: selected == group
                              ? style.selectedFill
                              : Colors.transparent,
                          foregroundColor: selected == group
                              ? style.selectedInk
                              : style.idleInk,
                          side: selected == group
                              ? style.selectedSide
                              : BorderSide.none,
                          elevation: 0,
                          minimumSize: const Size(0, 48),
                          visualDensity: VisualDensity.standard,
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 3,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: const StadiumBorder(),
                          textStyle: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                            fontWeight: selected == group
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        child: UiText(
                          group.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
