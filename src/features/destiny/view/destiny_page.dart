import 'dart:async';
import 'dart:math' as math;

import 'package:jovian_destiny/jovian_destiny.dart';
import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/minimal_form.dart';

import '../../../ui/theme.dart';
import '../../../ui/tab_glyph.dart';
import '../../account/account.dart';
import '../../account/history/view/personal_report_page.dart'
    show PersonalReportPage;
import '../frontend/control/destiny_birth_controller.dart';
import '../frontend/control/destiny_page_controller.dart';
import '../model/birth_profile_draft.dart';
import '../model/destiny_reading.dart';
import 'birth_display_labels.dart';
import 'birth_profile_confirmation.dart';
import 'birth_profile_editor.dart';
import 'destiny_chart_dialog.dart';
import 'destiny_dashboard.dart';
import 'destiny_report_text.dart';
import 'destiny_star_visual.dart';

class DestinyPage extends StatefulWidget {
  const DestinyPage({
    super.key,
    required this.loadPlaces,
    required this.calculateReading,
    this.onBirthChart,
    this.requestReport,
    this.openFortune,
    this.openFortunePeriod,
    this.embeddedFortune,
    this.account,
    this.active = true,
    this.coveredByPage = false,
  });

  final Future<List<BirthPlace>> Function() loadPlaces;
  final ValueChanged<Object?>? onBirthChart;
  final Future<DestinyReading> Function(
    BirthProfile,
    Future<void>,
    void Function(String),
  )
  calculateReading;
  final Future<String> Function(Map<String, Object?>, Future<void>)?
  requestReport;
  final void Function(String? archiveId)? openFortune;
  final ValueChanged<FortunePeriod>? openFortunePeriod;
  final Widget Function()? embeddedFortune;
  final AccountController? account;
  final bool active;
  final bool coveredByPage;

  @override
  State<DestinyPage> createState() => _DestinyPageState();
}

class _DestinyPageState extends State<DestinyPage> {
  late final DestinyPageController _controller;
  late final DestinyBirthController _birth;
  late final String? _chartScope;
  final _scroll = ScrollController();
  BirthProfile? _draft;
  BirthProfileDraft _prefill = const BirthProfileDraft();
  AccountBirthFields? _baseline;
  DialogRoute<void>? _infoDialog;
  DialogRoute<BirthProfile>? _confirmation;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _chartScope = widget.account?.authorizedSession?.scope;
    _controller = DestinyPageController(
      calculateReading: widget.calculateReading,
      requestReport: widget.requestReport,
      account: widget.account,
    );
    _birth = DestinyBirthController(widget.account, widget.loadPlaces);
    if (widget.active) unawaited(_birth.refresh());
    unawaited(_controller.restoreReport());
  }

  @override
  void didUpdateWidget(covariant DestinyPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      unawaited(_birth.refresh());
      if (!_editing &&
          _infoDialog == null &&
          !_controller.busy &&
          _controller.reading == null) {
        unawaited(_controller.restoreReport());
      }
    }
  }

  @override
  void dispose() {
    for (final route in <Route<dynamic>?>[
      _confirmation,
      _infoDialog,
    ].nonNulls) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
    _birth.dispose();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Listenable.merge([_controller, _birth, widget.account]),
        builder: (context, _) {
          final stage = _controller.saving ? null : _controller.stage;
          final showDashboard =
              stage == null &&
              !_editing &&
              !_viewingSavedReading &&
              _controller.reading == null;
          if (showDashboard) return _dashboard(context);
          final VoidCallback? back = switch ((
            stage,
            _editing,
            _viewingSavedReading,
          )) {
            (null, true, _) => _closeEditor,
            (null, false, true) => _closeSavedReading,
            (null, false, false)
                when !_controller.busy && _controller.reading != null =>
              _controller.returnToArchive,
            _ => null,
          };
          final editing = _editing && stage == null;
          return PopScope<void>(
            canPop: back == null,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back?.call();
            },
            child: Material(
              color: editing ? formBackground(context) : Colors.transparent,
              child: LayoutBuilder(
                builder: (context, box) {
                  final side =
                      ((box.maxWidth - jovianPageWidth) / 2).clamp(
                        0.0,
                        double.infinity,
                      ) +
                      24;
                  return ListView(
                    controller: _scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: editing
                        ? EdgeInsets.fromLTRB(
                            side,
                            10,
                            side,
                            12 + MediaQuery.paddingOf(context).bottom,
                          )
                        : jovianPagePadding.copyWith(
                            bottom:
                                jovianPagePadding.bottom +
                                MediaQuery.paddingOf(context).bottom,
                          ),
                    children: [
                      if (_viewingSavedReading && !_editing && stage == null)
                        TextButton(
                          onPressed: _closeSavedReading,
                          child: const UiText('返回入口'),
                        ),
                      if (editing)
                        _formHeader(context)
                      else if (widget.openFortune case final open?) ...[
                        Card(
                          child: ListTile(
                            onTap: () => open(null),
                            leading: const Icon(Icons.calendar_month_outlined),
                            title: const UiText('周期运势'),
                            subtitle: const UiText('日、周、月、年'),
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      if (_controller.archiveError)
                        TextButton(
                          onPressed: _controller.restoreReport,
                          child: const UiText('已存报告读取失败，点此重试'),
                        ),
                      if (stage != null)
                        _progress(context, stage)
                      else if (_editing)
                        _editor(context, box.maxHeight)
                      else if (_controller.report case final body?)
                        ..._report(context, body)
                      else if (_controller.reading != null) ...[
                        TextButton(
                          onPressed: () =>
                              _showCharts(context, _controller.reading!.charts),
                          child: const UiText('查看命盘'),
                        ),
                        ..._reportActions(context),
                        TextButton(
                          onPressed: _canEdit
                              ? () => _openEditor(useCurrentDraft: true)
                              : null,
                          child: const UiText('修改出生资料'),
                        ),
                        TextButton(
                          onPressed: _controller.returnToArchive,
                          child: const UiText('返回入口'),
                        ),
                      ],
                      if (_birth.isCurrent &&
                          !_editing &&
                          !_controller.busy &&
                          _controller.reading == null)
                        if (_birth.localProfile case final profile?)
                          _localProfileSummary(context, profile),
                      if (_birth.readError case final error?) ...[
                        _status(context, error),
                        TextButton(
                          onPressed: _birth.refresh,
                          child: const UiText('重试读取账户出生资料'),
                        ),
                      ],
                      if (_controller.calculationError case final error?)
                        _status(context, error),
                      if (_controller.calculationError != null &&
                          !_editing &&
                          !_controller.busy)
                        if (_draft case final draft?)
                          FilledButton.tonal(
                            onPressed: () => _controller.submit(draft),
                            child: const UiText('重试测算'),
                          ),
                      if (_controller.reportError case final error?)
                        _status(context, error),
                      if (_controller.needsSave)
                        TextButton(
                          onPressed: _controller.saving
                              ? null
                              : _controller.saveReport,
                          child: UiText(_controller.saving ? '正在存档…' : '重试存档'),
                        ),
                      if (_birth.localNotice case final notice?)
                        Semantics(liveRegion: true, child: UiText(notice)),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    ),
  );

  List<Widget> _reportActions(BuildContext context) {
    if (widget.requestReport == null) {
      return const [UiText('解读服务暂未配置。')];
    }
    if (_controller.needsReportPermission) {
      final links = context
          .getInheritedWidgetOfExactType<AccountSectionLinks>();
      return [
        const UiText('请在个人中心开启命理在线解读授权。'),
        if (links != null)
          OutlinedButton(
            onPressed: () => unawaited(
              links.open(accountDestination(AccountSection.aiPermissions)),
            ),
            child: const UiText('前往 AI 授权'),
          ),
      ];
    }
    return [
      FilledButton(
        onPressed: _controller.generateReport,
        child: UiText(_controller.reportError == null ? '获取命理解读' : '重试命理解读'),
      ),
    ];
  }

  bool _viewingSavedReading = false;

  void _closeEditor() => setState(() => _editing = false);

  void _closeSavedReading() => setState(() => _viewingSavedReading = false);

  Widget _dashboard(BuildContext context) {
    final hasSavedReading =
        _controller.report != null ||
        _controller.archiveError ||
        _birth.localProfile != null;
    return DestinyDashboard(
      account: widget.account,
      motion: widget.active,
      coveredByPage: widget.coveredByPage,
      report: PersonalReportPage(
        account: widget.account,
        embedded: true,
        onPrepareChart: _canEdit ? _openInfoDialog : null,
        onOpenSavedReading: hasSavedReading
            ? () => setState(() => _viewingSavedReading = true)
            : null,
      ),
      fortune:
          widget.embeddedFortune?.call() ??
          embeddedDestinyFortune(widget.account),
      onOpenPeriod: widget.openFortunePeriod,
    );
  }

  Widget _formHeader(BuildContext context) => Row(
    children: [
      const TabGlyph(TabGlyphShape.chart, selected: true, size: 25),
      const SizedBox(width: 6),
      UiText('命理', style: Theme.of(context).textTheme.titleMedium),
      if (widget.openFortune case final open?)
        Expanded(
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: UiText(
              '周期运势',
              textAlign: TextAlign.end,
              style: formNoteStyle(context),
            ),
            trailing: const Icon(Icons.chevron_right_rounded, size: 18),
            onTap: () => open(null),
          ),
        ),
    ],
  );

  Widget _editor(BuildContext context, double height) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 22),
      UiText(
        '填写出生资料',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontSize: 27,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 24),
      BirthProfileEditor(
        loadPlaces: widget.loadPlaces,
        initialDraft: _prefill,
        submitLabel: '核对出生资料',
        showTimeHint: true,
        minimumHeight: (height - 225 - MediaQuery.paddingOf(context).bottom)
            .clamp(0.0, 650.0),
        requireKnownTime: true,
        busy: _controller.busy,
        onSubmit: (profile) => _confirm(context, profile),
      ),
      ..._placeNotice(context),
      const SizedBox(height: 6),
      TextButton(
        onPressed: _closeEditor,
        child: UiText(
          '返回入口',
          style: formNoteStyle(context).copyWith(fontSize: 14),
        ),
      ),
    ],
  );

  bool get _canEdit =>
      !_controller.busy &&
      !_birth.localReading &&
      (!_birth.member || (_birth.current != null && !_birth.loading));

  Iterable<Widget> _placeNotice(BuildContext context) => [
    if (_baseline case final fields?
        when fields.birthPlace.isNotEmpty && _prefill.place == null)
      _status(
        context,
        context
            .uiLabel('账户出生地点「{place}」无法唯一匹配，请重新选择。')
            .replaceFirst('{place}', fields.birthPlace),
      ),
  ];

  void _prepareEditor({required bool useCurrentDraft}) {
    final current = _birth.current;
    final fallback = _birth.localProfile;
    _baseline = current?.fields;
    _prefill = useCurrentDraft && _draft != null
        ? BirthProfileDraft.fromProfile(_draft!)
        : current?.fields.hasData == true
        ? current!.draft
        : fallback == null
        ? const BirthProfileDraft()
        : BirthProfileDraft.fromProfile(fallback);
  }

  void _openEditor({bool useCurrentDraft = false}) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _prepareEditor(useCurrentDraft: useCurrentDraft);
      _editing = true;
    });
  }

  Future<void> _openInfoDialog() async {
    if (_infoDialog != null || !_canEdit || !_birth.isCurrent) return;
    _prepareEditor(useCurrentDraft: true);
    // Keep the draft on the destiny tab when another tab is opened.
    final navigator = Navigator.of(context);
    final route = DialogRoute<void>(
      context: context,
      useSafeArea: false,
      barrierColor: popupBarrierColor,
      builder: (context) => ListenableBuilder(
        listenable: Listenable.merge([_controller, _birth]),
        builder: (context, _) {
          if (!_birth.isCurrent) return const SizedBox.shrink();
          // Mirror the dock inset above the dialog to keep it centered on screen.
          final padding = MediaQuery.paddingOf(context);
          final edge = math.max(24.0, math.max(padding.top, padding.bottom));
          return BirthProfileEditor(
            loadPlaces: widget.loadPlaces,
            initialDraft: _prefill,
            requireKnownTime: true,
            busy: _controller.busy,
            showTimeHint: true,
            submitLabel: '核对出生资料',
            onSubmit: (profile) => _confirm(context, profile),
            dialogBuilder: (fields, submit) => GlassAlert(
              icon: Icons.edit_calendar_rounded,
              tintOpacity: .85,
              insetPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: edge,
              ),
              title: const UiText('修改信息'),
              scrollable: true,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  fields,
                  ..._placeNotice(context),
                  if (widget.openFortune case final open?)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: UiText('周期运势', style: formNoteStyle(context)),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                      ),
                      onTap: () => open(null),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => navigator.pop(),
                  child: const UiText('取消'),
                ),
                submit,
              ],
            ),
          );
        },
      ),
    );
    _infoDialog = route;
    await navigator.push(route);
    _infoDialog = null;
  }

  Widget _localProfileSummary(BuildContext context, BirthProfile profile) {
    final fields = accountFieldsFor(profile);
    final time = birthTimeLabel(context, profile.time);
    final gender = birthGenderLabel(context, fields.gender);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UiText('本机出生资料', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('${fields.birthDate} · $time'),
            Text('${fields.birthPlace} · $gender'),
            const SizedBox(height: 4),
            Wrap(
              children: [
                TextButton(
                  onPressed: _canEdit ? _openEditor : null,
                  child: const UiText('编辑出生资料'),
                ),
                TextButton(
                  onPressed: _birth.localWriting ? null : _confirmLocalDeletion,
                  child: const UiText('删除本机档案'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLocalDeletion() async {
    final accepted = await showDialog<bool>(
      barrierColor: popupBarrierColor,
      context: context,
      builder: (context) => GlassAlert(
        icon: Icons.delete_rounded,
        tone: PopupTone.red,
        danger: true,
        title: const UiText('删除本机出生资料？'),
        content: const UiText('这里只删除此设备上的副本。账户出生资料和已归档报告仍可使用。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const UiText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const UiText('删除'),
          ),
        ],
      ),
    );
    if (mounted && accepted == true) await _birth.storeLocal(null);
  }

  Future<void> _confirm(BuildContext context, BirthProfile profile) async {
    if (_confirmation != null || !_birth.isCurrent) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final entered = accountFieldsFor(profile);
    late final DialogRoute<BirthProfile> route;
    route = DialogRoute<BirthProfile>(
      barrierColor: popupBarrierColor,
      context: context,
      barrierDismissible: false,
      builder: (_) => ListenableBuilder(
        listenable: _birth,
        builder: (context, _) {
          if (!_birth.isCurrent) return const SizedBox.shrink();
          final latest = _birth.conflict;
          final alternative = latest?.draft.completeProfile;
          return BirthProfileConfirmation(
            entered: entered,
            member: _birth.member,
            saving: _birth.saving,
            latest: latest?.fields,
            message: _birth.saveError,
            useLatest: alternative == null
                ? null
                : () => navigator.pop(alternative),
            confirm: () async {
              if (_birth.member) {
                final expected = latest?.fields ?? _baseline;
                if (expected == null ||
                    !await _birth.confirm(profile, expected))
                  return;
              }
              if (mounted && _birth.isCurrent && route.isCurrent)
                navigator.pop(profile);
            },
          );
        },
      ),
    );
    _confirmation = route;
    final confirmed = await navigator.push(route);
    _confirmation = null;
    if (!mounted || !_birth.isCurrent) return;
    _birth.clearConfirmation();
    if (confirmed == null) return;
    if (_infoDialog case final dialog? when dialog.isActive) {
      dialog.navigator?.removeRoute(dialog);
    }
    setState(() {
      _draft = confirmed;
      _editing = false;
    });
    await _controller.submit(confirmed, onChart: widget.onBirthChart);
  }

  Widget _progress(BuildContext context, String stage) {
    final step = switch (stage) {
      'validating' => 1,
      'normalizing' => 2,
      'bazi' => 3,
      'ziwei' => 4,
      'western' => 5,
      _ => 6,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            UiText(
              stage == 'expressing' ? '报告正在成稿' : '星图正在展开',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 150,
              child: DestinyStarVisual(motion: widget.active, step: step),
            ),
            LinearProgressIndicator(value: (step - 1) / 6),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: UiText(switch (stage) {
                'validating' => '核对出生资料',
                'normalizing' => '定位出生地的当地时间',
                'bazi' => '计算八字四柱',
                'ziwei' => '计算紫微斗数',
                'western' => '计算西方星盘',
                _ => '检索解读素材并整理报告',
              }),
            ),
            TextButton(
              onPressed: () {
                _controller.cancelTask();
                unawaited(_controller.returnToArchive());
              },
              child: const UiText('取消测算'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _report(BuildContext context, String body) {
    final entry = _controller.archiveEntry;
    final fresh = _controller.reading != null;
    return [
      _reportCard(
        context,
        body,
        fresh: fresh,
        calculatedAt: entry?.calculatedAt,
      ),
      if (_controller.saving) ...[
        const LinearProgressIndicator(),
        Semantics(liveRegion: true, child: const UiText('正在保存本次解读…')),
      ] else if (_controller.summarySaved)
        const UiText('已保存解读和基础盘面，完整盘面暂未归档。')
      else if (fresh && entry != null)
        Semantics(liveRegion: true, child: const UiText('已保存，下次进入命理页可直接查看。')),
      if ((_controller.fortuneArchiveId, widget.openFortune) case (
        final id?,
        final open?,
      ))
        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: const UiText('查看此盘的周期运势'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(id),
          ),
        ),
      if ((widget.account, entry, _chartScope) case (
        final account?,
        final saved?,
        final scope?,
      ))
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ArchivedChartsPage(
                account: account,
                selectedArchive: (id: saved.id, scope: scope),
              ),
            ),
          ),
          child: const UiText('查看命盘记录'),
        ),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          TextButton(
            onPressed: _canEdit
                ? () => _openEditor(useCurrentDraft: _draft != null)
                : null,
            child: UiText(_draft == null ? '重新测算' : '编辑出生资料'),
          ),
          if (fresh)
            TextButton(
              onPressed: _controller.saving
                  ? null
                  : _controller.returnToArchive,
              child: const UiText('返回入口'),
            ),
        ],
      ),
      if (fresh && _birth.canStoreLocally && _draft != null)
        TextButton(
          onPressed: _birth.localReading || _birth.localWriting
              ? null
              : () => _birth.storeLocal(_draft),
          child: UiText(_birth.localWriting ? '正在保存出生资料…' : '保存出生资料到本机'),
        ),
    ];
  }

  Widget _status(BuildContext context, String error) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: UiText(
        error,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );

  void _showCharts(BuildContext context, DestinyCharts charts) {
    final account = widget.account;
    unawaited(
      showDestinyCharts(
        context,
        charts,
        access: account == null
            ? null
            : (
                listenable: account,
                isCurrent: () =>
                    _chartScope != null &&
                    !account.sessionChanging &&
                    account.authorizedSession?.scope == _chartScope,
              ),
      ),
    );
  }

  Widget _reportCard(
    BuildContext context,
    String body, {
    required bool fresh,
    DateTime? calculatedAt,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UiText(
            fresh ? '人生解读' : '上次解读',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (!fresh && calculatedAt != null) ...[
            Text(_archiveTimeLabel(context, calculatedAt)),
            const SizedBox(height: 8),
          ],
          DestinyReportText(body),
        ],
      ),
    ),
  );

  String _archiveTimeLabel(BuildContext context, DateTime instant) {
    final local = instant.toLocal();
    final format = MaterialLocalizations.of(context);
    final date = format.formatCompactDate(local);
    final time = format.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: true,
    );
    return '$date · $time';
  }
}
