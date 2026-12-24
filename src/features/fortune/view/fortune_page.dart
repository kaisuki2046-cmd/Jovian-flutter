import 'package:jovian_fortune/jovian_fortune.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interpretation_notice.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/macaron_palette.dart';
import '../../../ui/report_body.dart';
import '../../../ui/report_glass_surface.dart';
import '../../../ui/reading_theme.dart' show jovianCardGap, jovianItemGap;
import '../../../ui/theme.dart';
import '../../account/account.dart';
import '../control/fortune_local.dart';
import '../control/fortune_online.dart';
import '../control/fortune_page_controller.dart';
import 'fortune_calendar_page.dart';
import 'fortune_dashboard_card.dart';
import 'fortune_display_labels.dart';
import 'fortune_interpretation.dart';
import 'fortune_month_calendar.dart';
import 'fortune_note_history_page.dart';
import 'fortune_period_overview.dart';
import 'fortune_period_palette.dart';
import 'fortune_period_planning.dart';
import 'fortune_period_pager.dart';
import 'fortune_report_history.dart';

class FortunePage extends StatelessWidget {
  const FortunePage({
    super.key,
    required this.loadDisplay,
    this.readServerTime,
    this.account,
    this.archiveId,
    this.restoredPeriod,
    this.openAiPermissions,
    this.connectOnline,
    this.local = const FortuneLocal(),
    this.embedded = false,
  });

  final Future<FortuneDisplay> Function() loadDisplay;
  final Future<DateTime> Function()? readServerTime;
  final AccountController? account;
  final String? archiveId;
  final FortunePeriod? restoredPeriod;
  final ValueChanged<FortunePeriod>? openAiPermissions;
  final FortuneOnline? Function()? connectOnline;
  final FortuneLocal local;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final accounts = account;
    if (accounts == null) return _session(null, null);
    return ListenableBuilder(
      listenable: accounts,
      builder: (context, _) {
        final owner = accounts.sessionChanging
            ? null
            : accounts.authorizedSession;
        return _session(owner?.id, owner?.scope);
      },
    );
  }

  Widget _session(String? owner, String? scope) => _FortuneSession(
    key: ValueKey((scope, archiveId)),
    loadDisplay: loadDisplay,
    readServerTime: readServerTime,
    account: account,
    ownerId: owner,
    scope: scope,
    archiveId: archiveId,
    restoredPeriod: restoredPeriod,
    openAiPermissions: openAiPermissions,
    connectOnline: connectOnline,
    local: local,
    embedded: embedded,
  );
}

class _FortuneSession extends StatefulWidget {
  const _FortuneSession({
    super.key,
    required this.loadDisplay,
    required this.readServerTime,
    required this.account,
    required this.ownerId,
    required this.scope,
    required this.archiveId,
    required this.restoredPeriod,
    required this.openAiPermissions,
    required this.connectOnline,
    required this.local,
    required this.embedded,
  });

  final Future<FortuneDisplay> Function() loadDisplay;
  final Future<DateTime> Function()? readServerTime;
  final AccountController? account;
  final String? ownerId;
  final String? scope;
  final String? archiveId;
  final FortunePeriod? restoredPeriod;
  final ValueChanged<FortunePeriod>? openAiPermissions;
  final FortuneOnline? Function()? connectOnline;
  final FortuneLocal local;
  final bool embedded;

  @override
  State<_FortuneSession> createState() => _FortuneSessionState();
}

class _FortuneSessionState extends State<_FortuneSession> {
  late final FortunePageController _fortune;
  final _scroll = ScrollController();
  double get _moduleGap => widget.embedded ? reportModuleGap : jovianCardGap;

  @override
  void initState() {
    super.initState();
    _fortune = FortunePageController(
      loadDisplay: widget.loadDisplay,
      readServerTime: widget.readServerTime,
      account: widget.account,
      ownerId: widget.ownerId,
      archiveId: widget.archiveId,
      initialPeriod: widget.restoredPeriod,
      online: widget.connectOnline?.call(),
      local: widget.local,
    )..initialize();
  }

  @override
  void didUpdateWidget(covariant _FortuneSession oldWidget) {
    super.didUpdateWidget(oldWidget);
    final period = widget.restoredPeriod;
    if (period != null &&
        period != oldWidget.restoredPeriod &&
        period != _fortune.period) {
      _fortune.selectPeriod(period);
    }
  }

  Future<void> _openAiPermissions(BuildContext context) async {
    if (widget.openAiPermissions case final open?) {
      open(_fortune.period);
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AccountPrivacyPage(
          account: widget.account!,
          onlyAiPermissions: true,
        ),
      ),
    );
    if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
  }

  double _currentPeriodOffset(BuildContext context) {
    final scroll = widget.embedded
        ? PrimaryScrollController.maybeOf(context)
        : _scroll;
    final position = scroll?.positions.singleOrNull;
    return position != null && position.hasPixels ? position.pixels : 0;
  }

  @override
  void dispose() {
    _scroll.dispose();
    _fortune.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _fortune,
    builder: (context, _) {
      final content = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: jovianPageWidth),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(scrollbars: false),
            child: FortunePeriodPager(
              embedded: widget.embedded,
              period: _fortune.displayedPeriod,
              onSelect: _fortune.selectPeriod,
              content: _periodContent(context),
              preview: (period) => _periodPreview(context, period),
            ),
          ),
        ),
      );
      if (widget.embedded) return content;
      final background = reportBackground(Theme.of(context).colorScheme);
      return Scaffold(
        // The note deck is still painted underneath during push and pop.
        backgroundColor: background,
        appBar: jovianTabToolbar(
          context,
          label: '运势',
          backgroundColor: background,
          automaticallyImplyLeading: true,
          actions: [
            SizedBox(
              width: jovianTabToolbarActionMetrics(context).width,
              child: _calendarAction(context),
            ),
            SizedBox(width: jovianTabToolbarActionMetrics(context).edge),
          ],
        ),
        body: SafeArea(top: false, child: content),
      );
    },
  );

  Widget _calendarAction(BuildContext context) => IconButton(
    tooltip: context.uiLabel('历法查询'),
    onPressed: () {
      final instant = _fortune.referenceTime ?? DateTime.now();
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => FortuneCalendarPage(
            reference: fortuneReferenceFields(instant.millisecondsSinceEpoch),
            local: widget.local,
          ),
        ),
      );
    },
    icon: JovianIcon(
      Icons.calendar_month_outlined,
      size: jovianTabToolbarActionMetrics(context).iconSize,
    ),
  );

  EdgeInsets _periodPadding(BuildContext context) => widget.embedded
      ? jovianPagePadding.copyWith(
          top: reportModuleGap,
          bottom:
              jovianPagePadding.bottom + MediaQuery.paddingOf(context).bottom,
        )
      : jovianPagePadding;

  Widget _periodContent(BuildContext context) {
    final showSample =
        _fortune.published == null && _fortune.savedReport == null;
    final today = _calendarToday();
    final date = switch (_fortune.displayedWindow?.firstDate) {
      final first? when _fortune.displayedPeriod == FortunePeriod.day =>
        DateTime.tryParse(first) ?? today,
      _ => today,
    };
    final monthCalendar = _fortune.displayedPeriod == FortunePeriod.month
        ? FortuneMonthCalendar(
            key: const ValueKey('fortune-month-calendar'),
            today: today,
          )
        : null;
    return SingleChildScrollView(
      key: const PageStorageKey('fortune-current-period-scroll'),
      controller: widget.embedded ? null : _scroll,
      primary: widget.embedded ? true : null,
      padding: _periodPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _dateControls(context),
          if (!widget.embedded &&
              (_fortune.syncingTime || _fortune.loadingPreview))
            const LinearProgressIndicator(),
          if (widget.scope case final scope?) ...[
            _archives(context),
            if (_fortune.hasChart)
              FortuneInterpretation(
                key: ValueKey((
                  FortuneInterpretation,
                  _fortune.displayedWindow?.contextKey,
                )),
                fortune: _fortune,
                moduleGap: _moduleGap,
                date: date,
                openAiPermissions: () => _openAiPermissions(context),
                monthCalendar: monthCalendar,
              ),
            if (_fortune.savedReport case final saved?)
              _savedArchive(context, saved),
            if (_fortune.published == null &&
                _fortune.savedReport != null &&
                _fortune.displayedPeriod != FortunePeriod.day)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _moduleGap,
                  children: [
                    if (monthCalendar != null) monthCalendar,
                    FortunePeriodPlanning(period: _fortune.displayedPeriod),
                  ],
                ),
              ),
            if (_fortune.online != null &&
                _fortune.hasChart &&
                _fortune.displayedPeriod == FortunePeriod.day)
              FortuneAdvice(
                key: ValueKey((
                  FortuneAdvice,
                  _fortune.published?.runId ??
                      _fortune.displayedWindow?.contextKey,
                )),
                onRequest:
                    _fortune.busy ||
                        (!_fortune.canGenerate && _fortune.published == null)
                    ? null
                    : _fortune.getAdvice,
                groups: _fortune.advice,
                loading: _fortune.loadingAdvice,
                error: _fortune.adviceError,
              ),
            FortuneReportHistory(
              account: widget.account!,
              owner: widget.ownerId!,
              scope: scope,
              fortune: _fortune,
            ),
          ] else
            Padding(
              padding: EdgeInsets.only(
                top: widget.embedded ? reportModuleGap : jovianItemGap,
              ),
              child: UiText(
                '登录或进入游客体验后，可以保存并查看运势解读。',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (showSample)
            Padding(
              padding: widget.embedded
                  ? const EdgeInsets.symmetric(vertical: reportModuleGap)
                  : const EdgeInsets.only(top: 16, bottom: 24),
              child: FortunePeriodOverview(
                key: ValueKey(_fortune.displayedPeriod),
                moduleGap: _moduleGap,
                period: _fortune.displayedPeriod,
                date: date,
                monthCalendar: monthCalendar,
              ),
            ),
          if (_fortune.online == null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _moduleGap,
              children: [
                if (_fortune.preview case final preview?)
                  _PreviewCard(
                    preview: preview,
                    clock: _fortune.display!.clock,
                  ),
                if (_fortune.almanac case final day?) _AlmanacCard(day: day),
              ],
            ),
        ],
      ),
    );
  }

  DateTime _calendarToday() {
    final instant = _fortune.referenceTime ?? DateTime.now();
    final wall = _fortune.display?.clock(instant.millisecondsSinceEpoch);
    return DateUtils.dateOnly(wall == null ? instant : _wallDate(wall));
  }

  Widget _periodPreview(BuildContext context, FortunePeriod period) {
    final today = _calendarToday();
    final monday = DateUtils.addDaysToDate(
      today,
      DateTime.monday - today.weekday,
    );
    final (first, last) = switch (period) {
      FortunePeriod.day => (today, today),
      FortunePeriod.week => (monday, DateUtils.addDaysToDate(monday, 6)),
      FortunePeriod.month => (
        DateTime(today.year, today.month),
        DateTime(today.year, today.month + 1, 0),
      ),
      FortunePeriod.year => (
        DateTime(today.year),
        DateTime(today.year, 12, 31),
      ),
    };
    return _FortunePeriodPreview(
      initialOffset: _currentPeriodOffset(context),
      padding: _periodPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _periodHeader(
            context,
            period,
            date: fortuneDateRange(
              context,
              fortuneDateLabel(context, first),
              fortuneDateLabel(context, last),
            ),
            timeZone: _fortune.displayedZone == null
                ? null
                : '${context.uiLabel('日期时区')} ${_fortune.displayedZone}',
          ),
          SizedBox(height: widget.embedded ? reportModuleGap : 16),
          FortunePeriodOverview(
            moduleGap: _moduleGap,
            period: period,
            date: today,
            monthCalendar: period == FortunePeriod.month
                ? FortuneMonthCalendar(today: today)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _dateControls(BuildContext context) {
    final window = _fortune.preview?.window;
    final display = _fortune.display;
    final prepared = _fortune.displayedWindow;
    final dates = prepared != null
        ? (
            DateTime.parse('${prepared.firstDate}T00:00:00Z'),
            DateTime.parse('${prepared.lastDate}T00:00:00Z'),
          )
        : window != null
        ? (
            _wallDate(display!.clock(window.start)),
            _wallDate(display.clock(window.end - 1)),
          )
        : null;
    final timeZone = [
      '${context.uiLabel('日期时区')} ${_fortune.displayedZone}',
      if (_fortune.usingFallbackTime) context.uiLabel('暂用设备时间'),
    ].join(' · ');
    return _periodHeader(
      context,
      _fortune.displayedPeriod,
      date: dates == null
          ? null
          : fortuneDateRange(
              context,
              fortuneDateLabel(context, dates.$1),
              fortuneDateLabel(context, dates.$2),
            ),
      timeZone: display == null ? null : timeZone,
      onRefresh: _fortune.syncingTime || _fortune.loadingPreview
          ? null
          : _fortune.refreshTime,
      calendarAction: widget.embedded ? _calendarAction(context) : null,
      onHistory: () => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => FortuneNoteHistoryPage(today: _calendarToday()),
        ),
      ),
      alerts: [
        if (_fortune.clockError case final error?) UiText(error),
        if (_fortune.previewError case final error?)
          Semantics(liveRegion: true, child: UiText(error)),
      ],
    );
  }

  Widget _periodHeader(
    BuildContext context,
    FortunePeriod period, {
    required String? date,
    required String? timeZone,
    VoidCallback? onRefresh,
    VoidCallback? onHistory,
    Widget? calendarAction,
    List<Widget> alerts = const [],
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final historyColor = JovianMacaron.lilac.ink(theme.brightness);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        if (date != null || calendarAction != null)
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    date ?? '',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (calendarAction != null) calendarAction,
            ],
          ),
        if (timeZone != null)
          Text(
            timeZone,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ...alerts,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: jovianItemGap,
          runSpacing: 4,
          children: [
            if (period == FortunePeriod.day)
              TextButton.icon(
                style: TextButton.styleFrom(
                  overlayColor: Colors.transparent,
                  foregroundColor: historyColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: jovianCardGap,
                  ),
                ),
                onPressed: onHistory,
                icon: const JovianIcon(Icons.sticky_note_2_outlined, size: 17),
                label: const UiText('历史便签'),
              ),
            TextButton.icon(
              onPressed: onRefresh,
              icon: const JovianIcon(Icons.refresh_rounded, size: 16),
              label: const UiText('刷新日期'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _archives(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_fortune.loadingArchive) const UiText('正在读取命理档案…'),
        if (_fortune.archiveError case final error?)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(liveRegion: true, child: UiText(error)),
              if (_fortune.selectedArchiveMissing && Navigator.canPop(context))
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const UiText('返回命理'),
                ),
              if (!_fortune.selectedArchiveMissing)
                TextButton(
                  onPressed: _fortune.readArchive,
                  child: const UiText('重新读取'),
                ),
            ],
          ),
        if (_fortune.loadingReport && !_fortune.hasChart)
          const UiText('正在读取已保存的报告…'),
        if (_fortune.reportError case final error?
            when _fortune.online == null || !_fortune.hasChart)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              UiText(error),
              TextButton(
                onPressed: () => _fortune.readReport(retry: true),
                child: const UiText('重试报告'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _savedArchive(BuildContext context, ArchivedReport saved) {
    final palette = fortunePeriodColors(
      _fortune.displayedPeriod,
      Theme.of(context).brightness,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: FortuneDashboardCard(
        icon: Icons.description_rounded,
        iconColor: palette.ink,
        surfaceColor: palette.lead,
        title: Text(saved.entry.title),
        featured: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            FortuneArchiveDates(
              key: ValueKey(saved.entry.id),
              report: saved,
              fortune: _fortune,
            ),
            const UiText('已存档'),
            const InterpretationNotice(),
            Text(
              ReportBody.excerpt(saved.body),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        details: ReportBody(saved.body),
      ),
    );
  }
}

class _FortunePeriodPreview extends StatefulWidget {
  const _FortunePeriodPreview({
    required this.initialOffset,
    required this.padding,
    required this.child,
  });

  final double initialOffset;
  final EdgeInsets padding;
  final Widget child;

  @override
  State<_FortunePeriodPreview> createState() => _FortunePeriodPreviewState();
}

class _FortunePeriodPreviewState extends State<_FortunePeriodPreview> {
  late final _scroll = ScrollController(
    initialScrollOffset: widget.initialOffset,
    keepScrollOffset: false,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _scroll,
    primary: false,
    physics: const NeverScrollableScrollPhysics(),
    padding: widget.padding,
    child: widget.child,
  );
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.preview, required this.clock});
  final FortunePreview preview;
  final int Function(int) clock;

  @override
  Widget build(BuildContext context) {
    final current = preview.current;
    final brightness = Theme.of(context).brightness;
    return FortuneDashboardCard(
      title: const UiText('参考干支'),
      icon: Icons.account_tree_outlined,
      iconColor: JovianMacaron.lilac.ink(brightness),
      surfaceColor: JovianMacaron.lilac.surface(brightness),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            fortunePillarLabels(
              context,
              current.year,
              current.month,
              current.day,
            ),
          ),
          if (current.tenGod case final god?)
            Text('${context.uiLabel('与本命日干的关系')} $god'),
          ExpansionTile(
            key: const PageStorageKey('fortune-cycle-changes'),
            tilePadding: EdgeInsets.zero,
            title: const UiText('查看周期变化'),
            children: [
              for (final event in preview.events)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(event.reason),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_previewTime(context, _wallDate(clock(event.at)))),
                      Text(
                        fortunePillarLabels(
                          context,
                          event.year,
                          event.month,
                          event.day,
                        ),
                      ),
                      if (event.tenGod case final relation?) Text(relation),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AlmanacCard extends StatelessWidget {
  const _AlmanacCard({required this.day});
  final AlmanacDay day;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final separator = context.uiLanguage == InterfaceLanguage.english
        ? ', '
        : '、';
    return FortuneDashboardCard(
      title: const UiText('黄历'),
      icon: Icons.calendar_today_outlined,
      iconColor: JovianMacaron.peach.ink(brightness),
      surfaceColor: JovianMacaron.peach.surface(brightness),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            [
              '${day.date} ${context.uiLabel('北京时间')}',
              day.lunarDate,
              context.uiLanguage == InterfaceLanguage.chinese
                  ? '${day.dayPillar}日'
                  : '${context.uiLabel('日柱')} ${day.dayPillar}',
            ].join(' · '),
          ),
          Text(
            '${context.uiLabel('值日')} ${day.officer}${day.solarTerm == null ? '' : ' · ${day.solarTerm}'}',
          ),
          if (day.yi.isNotEmpty)
            Text('${context.uiLabel('宜')} ${day.yi.join(separator)}'),
          if (day.ji.isNotEmpty)
            Text('${context.uiLabel('忌')} ${day.ji.join(separator)}'),
        ],
      ),
    );
  }
}

DateTime _wallDate(int wall) =>
    DateTime.fromMillisecondsSinceEpoch(wall, isUtc: true);

String _previewTime(BuildContext context, DateTime wall) {
  final time = MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay.fromDateTime(wall), alwaysUse24HourFormat: true);
  return '${fortuneDateLabel(context, wall)} $time';
}
