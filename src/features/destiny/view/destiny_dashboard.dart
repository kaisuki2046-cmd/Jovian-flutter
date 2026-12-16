import 'dart:async';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/liquid_glass.dart';

import '../../../bootstrap/fortune.dart' show loadFortuneDisplay;
import '../../../ui/frosted_glass.dart';
import '../../../ui/glyph_style.dart';
import '../../../ui/jovian_artwork.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/macaron_palette.dart';
import '../../../ui/theme.dart';
import '../../account/account.dart' show AccountController;
import '../../fortune/fortune.dart';
import '../../fortune/model/fortune_daily_note_archive.dart';
import '../../fortune/model/fortune_note_content.dart';
import '../../fortune/view/fortune_note_sheet.dart';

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
    this.coveredByPage = false,
    this.initiallyShowReport = false,
    required this.report,
    required this.fortune,
    required this.onOpenPeriod,
  });

  final bool motion;
  final bool coveredByPage;
  final bool initiallyShowReport;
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
  late _DestinySection _section = widget.initiallyShowReport
      ? _DestinySection.chart
      : _DestinySection.fortune;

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
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: jovianPageWidth),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: jovianPageGutter,
                ),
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
                    _DestinySections(
                      selected: _section,
                      onSelect: (section) => setState(() => _section = section),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ],
          body: _section == _DestinySection.chart
              ? widget.report
              : widget.fortune,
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

class _DestinySections extends StatefulWidget {
  const _DestinySections({required this.selected, required this.onSelect});

  final _DestinySection selected;
  final ValueChanged<_DestinySection> onSelect;

  @override
  State<_DestinySections> createState() => _DestinySectionsState();
}

class _DestinySectionsState extends State<_DestinySections> {
  double? _drag;
  void _follow(double x, double width) {
    setState(() => _drag = (x * 2 / width - .5).clamp(0.0, 1.0));
  }

  void _finish(bool commit) {
    final value = _drag;
    setState(() => _drag = null);
    if (commit && value != null)
      widget.onSelect(_DestinySection.values[value.round()]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final ink = JovianMacaron.lilac.ink(brightness);
    final selected = widget.selected;
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return Semantics(
      key: const ValueKey('destiny-shortcut-switcher'),
      container: true,
      label: context.uiLabel('命理入口'),
      child: FrostedGlass.control(
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: LayoutBuilder(
            builder: (context, bounds) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              dragStartBehavior: DragStartBehavior.down,
              onHorizontalDragStart: (d) =>
                  _follow(d.localPosition.dx, bounds.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _follow(d.localPosition.dx, bounds.maxWidth),
              onHorizontalDragCancel: () => _finish(false),
              onHorizontalDragEnd: (_) => _finish(true),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _drag ?? selected.index.toDouble()),
                duration: _drag != null || reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 245),
                curve: Curves.easeOutCubic,
                builder: (context, position, labels) => LiquidSegments(
                  thumbKey: const ValueKey('destiny-section-thumb'),
                  position: position,
                  count: 2,
                  tint: ink,
                  restingColor: ink.withValues(alpha: .14),
                  child: labels!,
                ),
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
                              onPressed: () => widget.onSelect(group),
                              style:
                                  FilledButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: selected == group
                                        ? ink
                                        : Color.lerp(
                                            theme.colorScheme.onSurfaceVariant,
                                            theme.colorScheme.onSurface,
                                            .5,
                                          ),
                                    elevation: 0,
                                    minimumSize: const Size(0, 48),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 3,
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    textStyle: jovianSegmentLabel(
                                      theme,
                                      selected: selected == group,
                                    ),
                                  ).copyWith(
                                    overlayColor: glassFocusOverlay,
                                    backgroundBuilder: useParentGlass,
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
          ),
        ),
      ),
    );
  }
}
