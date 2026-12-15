import 'dart:async';
import 'dart:typed_data';

import 'package:jovian_destiny/jovian_destiny.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/theme.dart';
import '../../account/account.dart';
import '../../destiny/destiny.dart';
import '../control/synastry_page_controller.dart';
import '../model/synastry_invitation.dart';
import '../model/synastry_relationship.dart';
import '../model/synastry_sample_archive.dart';
import 'synastry_action_panel.dart';
import 'synastry_birth_time_picker.dart';
import 'synastry_ornament_frame.dart';
import 'synastry_history_page.dart';
import 'synastry_invite_dialog.dart';
import 'synastry_invitations_page.dart';
import 'synastry_orb_field.dart';
import 'synastry_pair_header.dart';
import 'synastry_relationship_picker.dart';
import 'synastry_report_page.dart';

const _systems = {'bazi': '八字', 'ziwei': '紫微斗数', 'western': '西方星盘'};

enum _PersonAction {
  add,
  edit,
  own,
  destiny,
  inviteFriend,
  shareInvite,
  invites,
}

class SynastryPage extends StatefulWidget {
  const SynastryPage({
    super.key,
    required this.loadPlaces,
    this.account,
    this.calculate,
    this.compare,
    this.summarize,
    this.openAccount,
    this.inviteBindings,
    this.openDestiny,
    this.active = true,
    this.returnFromHistory,
    this.useSampleProfiles = false,
  });

  final Future<List<BirthPlace>> Function() loadPlaces;
  final AccountController? account;
  final SynastryChartReader? calculate;
  final SynastryComparisonReader? compare;
  final SynastrySummaryReader? summarize;
  final VoidCallback? openAccount;
  final SynastryInviteBindings? inviteBindings;
  final VoidCallback? openDestiny;
  final bool active;
  final VoidCallback? returnFromHistory;
  final bool useSampleProfiles;

  @override
  State<SynastryPage> createState() => _SynastryPageState();
}

class _SynastryPageState extends State<SynastryPage>
    with TickerProviderStateMixin {
  late final _light = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  void _syncLight() {
    final animate =
        _displayRelationship != null &&
        widget.active &&
        !_merging &&
        !synastryReduceMotion(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (animate && !_light.isAnimating) {
      _light.repeat();
    } else if (!animate && _light.isAnimating) {
      _light.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLight();
  }

  late final _merge = AnimationController(
    vsync: this,
    duration: synastryMergeDuration,
  );
  late final _controlsOpacity = _merge.drive(
    Tween(
      begin: 1.0,
      end: 0.0,
    ).chain(CurveTween(curve: const Interval(0, .16, curve: Curves.easeOut))),
  );
  bool _merging = false;
  final _historyButton = GlobalKey();
  SynastryRelationship? _relationship;
  SynastryRelationship? _previewRelationship;
  Route<dynamic>? _entryRoute;
  (String, int)? _ownerAvatarVersion;
  Future<Uint8List?>? _ownerAvatar;
  late final _synastry = SynastryPageController(
    account: widget.account,
    calculate: widget.calculate,
    compare: widget.compare,
    summarize: widget.summarize,
    sampleHistoryEnabled: widget.useSampleProfiles,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
    _openProfileHistory();
  }

  Future<void> _initialize() async {
    if (widget.useSampleProfiles) {
      await _synastry.loadSampleProfiles(widget.loadPlaces);
    }
    if (mounted) await _synastry.restoreLatest();
  }

  @override
  void didUpdateWidget(covariant SynastryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncLight();
    if (oldWidget.returnFromHistory == null) _openProfileHistory();
    if (!widget.active && oldWidget.active) {
      _previewRelationship = null;
      if (_merge.isAnimating) {
        _merge.stop();
        _synastry.cancelManualCalculation();
      }
    }
  }

  void _openProfileHistory() {
    final returnToProfile = widget.returnFromHistory;
    if (returnToProfile == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.active && widget.returnFromHistory != null) {
        unawaited(_openHistory(onPopped: returnToProfile));
      }
    });
  }

  @override
  void dispose() {
    final route = _entryRoute;
    if (route != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
    _light.dispose();
    _merge.dispose();
    _synastry.dispose();
    super.dispose();
  }

  bool get _canStartComparison =>
      _relationship != null && !_merging && _synastry.canCompare;

  SynastryRelationship? get _displayRelationship =>
      _previewRelationship ?? _relationship;

  Set<SynastryRelationship> get _relationships =>
      switch (_displayRelationship) {
        final selected? => {selected},
        null => const {},
      };

  SynastryEdition? get _edition => SynastryEdition.choices
      .where((edition) => edition.relationship == _relationship)
      .firstOrNull;

  void _selectRelationship(SynastryRelationship relationship) {
    setState(() => _relationship = relationship);
    _syncLight();
  }

  void _previewSelection(SynastryRelationship? relationship) {
    setState(() => _previewRelationship = relationship);
    _syncLight();
  }

  Future<void> _startComparison() async {
    final edition = _edition;
    if (_entryRoute != null || !_canStartComparison || edition == null) return;
    setState(() => _merging = true);
    _syncLight();
    final comparison = _synastry.compareCharts(edition: edition);
    try {
      if (synastryReduceMotion(context)) {
        _merge.value = 1;
      } else {
        await _merge.forward(from: 0).orCancel;
      }
      if (!mounted ||
          !widget.active ||
          ModalRoute.isCurrentOf(context) == false) {
        return;
      }
      await _openReport(comparison, edition);
    } on TickerCanceled {
      return;
    } finally {
      if (mounted) {
        _merge.reset();
        setState(() => _merging = false);
        _syncLight();
      }
    }
  }

  Future<void> _openHistory({VoidCallback? onPopped}) async {
    if (_entryRoute != null || _merging) return;
    _synastry.openHistory();
    await _pushEntry(
      PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: synastryReduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => SynastryHistoryPage(
          controller: _synastry,
          openAccount: widget.openAccount,
          comparison: _comparison,
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      onPopped: onPopped,
    );
  }

  Future<void> _openReport(
    Future<void> pendingComparison,
    SynastryEdition edition,
  ) async {
    if (_entryRoute != null) return;
    final links = context.getInheritedWidgetOfExactType<AccountSectionLinks>();
    final navigator = Navigator.of(context);
    late final RawDialogRoute<void> route;

    Future<void> finishComparison(Future<void> pending) async {
      await pending;
      if (mounted &&
          widget.active &&
          route.isCurrent &&
          _synastry.result != null &&
          _synastry.canGenerateSummary) {
        await _synastry.generateSummary(edition: edition);
      }
    }

    final first = _synastry.manualProfile(SynastrySide.a);
    final second = _synastry.manualProfile(SynastrySide.b);
    final firstSample = first != null && _synastry.isSampleProfile(first);
    final secondSample = second != null && _synastry.isSampleProfile(second);
    final reading = SynastryCurrentReading(
      controller: _synastry,
      edition: edition,
      relationships: {edition.relationship},
      first: (
        name: first != null && !_synastry.aIsOwner
            ? _personName(context, SynastrySide.a, first)
            : _ownerName(context),
        image: firstSample ? const AssetImage(synastrySamplePortraitA) : null,
      ),
      second: (
        name: second == null
            ? context.uiLabel('B 方')
            : _personName(context, SynastrySide.b, second),
        image: secondSample ? const AssetImage(synastrySamplePortraitB) : null,
      ),
      ownerPhoto: firstSample ? null : _ownerAvatarPhoto(),
      retryComparison: () =>
          finishComparison(_synastry.compareCharts(edition: edition)),
      openAccount: widget.openAccount == null
          ? null
          : () {
              if (route.isCurrent) navigator.pop();
              widget.openAccount!();
            },
      openPermissions: links == null
          ? null
          : () => unawaited(
              links.open(accountDestination(AccountSection.aiPermissions)),
            ),
    );
    route = synastryReportRoute(
      context,
      content: reading,
      account: _synastry.account,
      sharePreviewAvailable: () => _synastry.sharePreviewAvailable,
      sharePair: () => _synastry.sharePreviewPair,
      shareChanges: _synastry,
      historyTarget: _historyTarget,
    );
    final closed = _pushEntry(route);
    unawaited(finishComparison(pendingComparison));
    await closed;
  }

  Offset? _historyTarget() {
    if (!mounted || !widget.active) return null;
    final button = _historyButton.currentContext?.findRenderObject();
    return button is RenderBox && button.attached && button.hasSize
        ? button.localToGlobal(button.size.center(Offset.zero))
        : null;
  }

  Future<void> _pushEntry(
    TransitionRoute<void> route, {
    VoidCallback? onPopped,
  }) async {
    _entryRoute = route;
    await Navigator.of(context).push<void>(route);
    if (mounted && widget.active) onPopped?.call();
    await route.completed;
    if (mounted) _entryRoute = null;
  }

  Future<void> _showInviteOptions() async {
    final action = await showDialog<_PersonAction>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const UiText('邀请好友合盘'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _inviteOptions((action) => Navigator.pop(context, action)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const UiText('取消'),
          ),
        ],
      ),
    );
    if (mounted && action != null) await _openInvitation(action);
  }

  String? get _externalInviteUnavailable {
    if (!supportsSynastryInvitations) {
      return '请在 Android 或 iOS 版木星环使用站外分享。';
    }
    final bindings = widget.inviteBindings;
    if (bindings == null) return '当前版本未连接合盘邀请服务。';
    if (!bindings.canShareExternal) return '当前版本未配置站外邀请域名。';
    return null;
  }

  List<Widget> _inviteOptions(ValueChanged<_PersonAction> select) {
    final unavailable = _externalInviteUnavailable;
    return [
      ListTile(
        leading: const JovianIcon(Icons.people_outline_rounded),
        title: const UiText('邀请互相关注的好友'),
        onTap: () => select(_PersonAction.inviteFriend),
      ),
      ListTile(
        leading: JovianIcon(synastryShareIcon(context)),
        title: const UiText('发送到第三方平台邀请'),
        subtitle: unavailable == null ? null : UiText(unavailable),
        enabled: unavailable == null,
        onTap: unavailable == null
            ? () => select(_PersonAction.shareInvite)
            : null,
      ),
      if (widget.inviteBindings != null)
        ListTile(
          leading: const JovianIcon(Icons.history_rounded),
          title: const UiText('邀请记录'),
          onTap: () => select(_PersonAction.invites),
        ),
    ];
  }

  Future<void> _openInvitation(_PersonAction action) async {
    if (_entryRoute != null) return;
    final bindings = widget.inviteBindings;
    if (bindings == null) {
      if (action == _PersonAction.inviteFriend) {
        await showSynastryInvite(
          context,
          account: widget.account,
          openAccount: widget.openAccount,
        );
      }
      return;
    }
    await _pushEntry(
      MaterialPageRoute<void>(
        builder: (_) => SynastryInvitationsPage(
          bindings: bindings,
          loadPlaces: widget.loadPlaces,
          calculate: widget.calculate,
          channel: switch (action) {
            _PersonAction.inviteFriend => SynastryInviteChannel.direct,
            _PersonAction.shareInvite => SynastryInviteChannel.external,
            _ => null,
          },
        ),
      ),
    );
  }

  Future<void> _selectPerson(SynastrySide side) async {
    if (_entryRoute != null || _synastry.busy) return;
    final selectingA = side == SynastrySide.a;
    final navigator = Navigator.of(context);
    final route = ModalBottomSheetRoute<_PersonAction>(
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: jovianPageWidth),
      builder: (sheetContext) => ListenableBuilder(
        listenable: _synastry,
        builder: (context, _) {
          final current = _synastry.manualProfile(side);
          final isOwner = selectingA && _synastry.aIsOwner;
          final chart = selectingA ? _synastry.a : _synastry.b;
          final canEdit =
              (selectingA || _synastry.allowed) &&
              _synastry.canCalculate &&
              !_synastry.busy;
          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * .78,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  jovianPageGutter,
                  0,
                  jovianPageGutter,
                  jovianSectionGap,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    Semantics(
                      header: true,
                      child: UiText(
                        selectingA ? '选择 A 方' : '选择 B 方',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (selectingA)
                      _personOption(
                        context,
                        selected: isOwner,
                        title: Text(
                          _synastry.ownerName.isEmpty
                              ? context.uiLabel('本人')
                              : _synastry.ownerName,
                        ),
                        onTap: isOwner || _synastry.busy
                            ? null
                            : () {
                                _synastry.selectOwner();
                                if (_synastry.a != null) navigator.pop();
                              },
                      ),
                    for (final person in _synastry.people(side))
                      _personOption(
                        context,
                        selected: identical(person, current),
                        title: Text(_personName(context, side, person)),
                        subtitle: _ManualProfileSummary(person),
                        onTap:
                            canEdit ||
                                (!_synastry.busy &&
                                    _synastry.isSampleProfile(person))
                            ? () {
                                _synastry.selectPerson(side, person);
                                navigator.pop();
                              }
                            : null,
                      ),
                    if (!selectingA) ...[
                      const UiText('盘面在本机计算。生成在线解读时，会发送双方的盘面对照结果。'),
                      CheckboxListTile(
                        value: _synastry.allowed,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const UiText('我已获准使用 B 方资料进行本次合盘'),
                        onChanged: (value) =>
                            _synastry.confirmConsent(value == true),
                      ),
                    ],
                    if (isOwner) ...[
                      if (_synastry.member) _ownChartStatus(context),
                      if (current != null) _ManualProfileSummary(current),
                      if (_synastry.member)
                        OutlinedButton(
                          onPressed: _synastry.busy
                              ? null
                              : _synastry.readOwnChart,
                          child: UiText(
                            _synastry.aFromArchive ? '重新读取本人盘面' : '读取本人盘面',
                          ),
                        ),
                      if (_synastry.member &&
                          _offersDestiny &&
                          widget.openDestiny != null)
                        TextButton(
                          onPressed: () => navigator.pop(_PersonAction.destiny),
                          child: const UiText('前往命理'),
                        ),
                      OutlinedButton(
                        onPressed: canEdit
                            ? () => navigator.pop(_PersonAction.own)
                            : null,
                        child: UiText(
                          current == null ? '手动填写 A 方资料' : '修改 A 方资料',
                        ),
                      ),
                    ],
                    if (!selectingA && widget.inviteBindings != null)
                      ..._inviteOptions(navigator.pop),
                    if (chart != null) _ChartSummary(chart),
                    FilledButton.icon(
                      onPressed: canEdit
                          ? () => navigator.pop(_PersonAction.add)
                          : null,
                      icon: const JovianIcon(
                        Icons.person_add_alt_1_outlined,
                        size: 18,
                      ),
                      label: UiText(selectingA ? '添加其他人' : '添加对象'),
                    ),
                    if (!isOwner && current != null)
                      TextButton(
                        onPressed: canEdit
                            ? () => navigator.pop(_PersonAction.edit)
                            : null,
                        child: UiText(selectingA ? '修改 A 方资料' : '修改 B 方资料'),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    _entryRoute = route;
    final action = await navigator.push(route);
    if (!mounted) return;
    _entryRoute = null;
    if (action == null) return;
    switch (action) {
      case _PersonAction.destiny:
        widget.openDestiny?.call();
      case _PersonAction.inviteFriend:
      case _PersonAction.shareInvite:
      case _PersonAction.invites:
        await _openInvitation(action);
      case _PersonAction.add:
      case _PersonAction.edit:
      case _PersonAction.own:
        await _edit(side, action);
    }
  }

  Widget _personOption(
    BuildContext context, {
    required bool selected,
    required Widget title,
    Widget? subtitle,
    VoidCallback? onTap,
  }) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    selected: selected,
    selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
    leading: const JovianIcon(Icons.person_outline_rounded),
    title: title,
    subtitle: subtitle,
    trailing: JovianIcon(
      selected ? Icons.check_rounded : Icons.chevron_right_rounded,
    ),
    onTap: onTap,
  );

  String _ownerName(BuildContext context) {
    final name = _synastry.ownerName;
    if (name.isNotEmpty) return name;
    final number = _synastry.ownerUnnamedNumber;
    return number == null
        ? context.uiLabel('本人')
        : _unnamedUser(context, number);
  }

  String _personName(
    BuildContext context,
    SynastrySide side,
    BirthProfile profile,
  ) {
    final name = _synastry.personName(side, profile);
    if (_synastry.isSampleProfile(profile)) return context.uiLabel(name);
    return name.isNotEmpty
        ? name
        : _unnamedUser(context, _synastry.unnamedPersonNumber(side, profile)!);
  }

  String _unnamedUser(BuildContext context, int number) =>
      context.uiLabel('未命名用户{number}').replaceFirst('{number}', '$number');

  Future<Uint8List?>? _ownerAvatarPhoto() {
    final account = widget.account;
    final scope = _synastry.aIsOwner && account?.sessionChanging == false
        ? account?.authorizedSession?.scope
        : null;
    final version = scope == null
        ? null
        : (scope, ProfileAvatarStore.revision.value);
    if (version != _ownerAvatarVersion) {
      _ownerAvatarVersion = version;
      _ownerAvatar = scope == null
          ? null
          : const ProfileAvatarStore().read(scope).onError((_, _) => null);
    }
    return _ownerAvatar;
  }

  Future<void> _edit(SynastrySide side, _PersonAction action) async {
    final isA = side == SynastrySide.a;
    final owner = action == _PersonAction.own;
    final addPerson = action == _PersonAction.add;
    final current = addPerson ? null : _synastry.manualProfile(side);
    final initial = current == null
        ? const BirthProfileDraft()
        : BirthProfileDraft.fromProfile(current);
    var name = current == null ? '' : _synastry.personName(side, current);
    var submitted = false;
    late final MaterialPageRoute<void> route;
    route = MaterialPageRoute<void>(
      builder: (context) => ListenableBuilder(
        listenable: _synastry,
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: UiText(isA ? 'A 方出生资料' : 'B 方出生资料')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: jovianPagePadding,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                const UiText('资料在本机排盘，用于本次合盘。'),
                if (isA && !owner) const UiText('请确认已获准使用对方资料。'),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: name,
                  maxLength: 24,
                  enabled: !_synastry.busy,
                  decoration: InputDecoration(
                    labelText: context.uiLabel('称呼（选填）'),
                    counterText: '',
                  ),
                  onChanged: (value) => name = value,
                ),
                const SizedBox(height: 12),
                BirthProfileEditor(
                  loadPlaces: widget.loadPlaces,
                  initialDraft: initial,
                  requireKnownTime: true,
                  countryCode: 'CN',
                  timeLabel: synastryBirthTimeLabel,
                  timePicker: pickSynastryBirthTime,
                  busy: _synastry.busy,
                  submitLabel: isA ? '确认A 方资料' : '确认B 方资料',
                  onSubmit: (profile) async {
                    submitted = true;
                    final saved = await _synastry.setManual(
                      side,
                      profile,
                      addPerson: addPerson,
                      asOwner: owner,
                      name: name,
                    );
                    if (saved && route.isCurrent) route.navigator?.pop();
                  },
                ),
                if (_synastry.busy)
                  LinearProgressIndicator(
                    semanticsLabel: context.uiLabel('正在计算盘面'),
                  ),
                if (_synastry.message case final String error when submitted)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Semantics(liveRegion: true, child: UiText(error)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    _entryRoute = route;
    await Navigator.of(context).push(route);
    if (!mounted) return;
    _entryRoute = null;
    if (submitted) _synastry.cancelManualCalculation();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      _synastry,
      widget.account,
      ProfileAvatarStore.revision,
    ]),
    builder: (context, _) {
      const actions = jovianToolbarAction;
      final theme = Theme.of(context);
      // Read the system inset before Scaffold adds the toolbar height.
      final statusBarHeight = MediaQuery.paddingOf(context).top;
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: jovianToolbarHeight,
          backgroundColor: Colors.transparent,
          systemOverlayStyle:
              AppBarTheme.of(context).systemOverlayStyle ??
              jovianStatusBarStyle(theme.brightness).copyWith(
                statusBarColor: theme.useMaterial3 ? Colors.transparent : null,
              ),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: (MediaQuery.sizeOf(context).width * .43).clamp(
            0.0,
            200.0,
          ),
          leading: Padding(
            padding: EdgeInsets.only(
              left: actions.edge + (actions.width - actions.iconSize - 10) / 2,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FadeTransition(
                opacity: _controlsOpacity,
                child: SynastryInviteButton(
                  onPressed: _merging ? null : _showInviteOptions,
                ),
              ),
            ),
          ),
          actions: [
            SizedBox(
              width: actions.width,
              child: IconButton(
                key: _historyButton,
                onPressed: _merging ? null : _openHistory,
                tooltip: context.uiLabel('合盘记录'),
                icon: JovianIcon(Icons.history_rounded, size: actions.iconSize),
              ),
            ),
            SizedBox(width: actions.edge),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            SynastryOrbField(
              key: const ValueKey('synastry-orb-field'),
              merge: _merge,
              merging: _merging,
              active: widget.active,
              relationships: _relationships,
            ),
            if (statusBarHeight > 0)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: statusBarHeight,
                child: ColoredBox(
                  key: const ValueKey('synastry-status-bar'),
                  color: theme.brightness == Brightness.dark
                      ? Colors.black
                      : Colors.white,
                ),
              ),
            if (_merging)
              Semantics(label: context.uiLabel('正在处理合盘'), liveRegion: true),
            IgnorePointer(
              ignoring: _merging,
              child: ExcludeFocus(
                excluding: _merging,
                child: ExcludeSemantics(
                  excluding: _merging,
                  child: Builder(builder: _controlsViewport),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _controlsViewport(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          6,
          (top - jovianToolbarHeight).clamp(4.0, double.infinity),
          6,
          0,
        ),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final width = bounds.maxWidth.clamp(0.0, jovianPageWidth - 16);
            // Very short landscape windows need the full viewport for scrolling.
            if (bounds.maxHeight < 435) {
              return Padding(
                padding: const EdgeInsets.only(top: jovianToolbarHeight),
                child: _scrollableControls(width),
              );
            }
            // Keep the controls in their original safe column while the
            // border follows the phone edges. Limit overlap on wide screens.
            final art = SynastryOrnamentFrame.artwork;
            final frameWidth = width.clamp(
              0.0,
              bounds.maxHeight *
                  (bounds.maxWidth > bounds.maxHeight
                      ? art.size.aspectRatio
                      : .66),
            );
            final frameHeight = (frameWidth / art.size.aspectRatio).clamp(
              0.0,
              bounds.maxHeight,
            );
            final frame = Alignment.center.inscribe(
              Size(frameWidth, frameHeight),
              Offset.zero & bounds.biggest,
            );
            // Allow scrolling from either gutter, keeping the artwork fixed.
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fromRect(
                  rect: frame,
                  child: RepaintBoundary(
                    child: SynastryOrnamentFrame(
                      light: _light,
                      merge: _merge,
                      relationship: _displayRelationship,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: frame.top + SynastryOrnamentFrame.topInset(frame.size),
                    bottom:
                        frame.top +
                        SynastryOrnamentFrame.bottomInset(frame.size),
                  ),
                  child: _scrollableControls(
                    frame.height * art.size.aspectRatio,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _scrollableControls(double width) => FadeTransition(
    opacity: _controlsOpacity,
    child: LayoutBuilder(
      builder: (context, bounds) {
        final height = (bounds.maxHeight - jovianItemGap).clamp(
          0.0,
          double.infinity,
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: jovianItemGap),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: _controls(context, width, height),
            ),
          ),
        );
      },
    ),
  );

  Widget _controls(BuildContext context, double width, double height) {
    final first = _synastry.manualProfile(SynastrySide.a);
    final second = _synastry.manualProfile(SynastrySide.b);
    final sampleOwner = first != null && _synastry.isSampleProfile(first);
    // The frame gets narrower on short phones. Let long names and enlarged
    // text increase the scroll extent instead of clipping the controls.
    final compact = height < 440;
    final short = height < 350;
    final diameter = (width * .30).clamp(64.0, 120.0);
    final gap = (width * .19).clamp(46.0, 82.0);
    final dial = (width * .72).clamp(
      152.0,
      (height * .48).clamp(152.0, SynastryRelationshipPicker.maxDiameter),
    );
    final statusWidth = (width * .67).clamp(172.0, 264.0);
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox.shrink(),
          FutureBuilder<Uint8List?>(
            future: _ownerAvatarPhoto(),
            builder: (context, snapshot) {
              final ownerPhoto =
                  snapshot.connectionState == ConnectionState.done
                  ? snapshot.data
                  : null;
              return SizedBox(
                width: diameter * 2 + gap,
                child: SynastryPairHeader(
                  diameter: diameter,
                  gap: gap,
                  relationships: _relationships,
                  active: widget.active && !_merging,
                  owner: first != null && !_synastry.aIsOwner
                      ? _personName(context, SynastrySide.a, first)
                      : _ownerName(context),
                  ownerAvatar: sampleOwner
                      ? const AssetImage(synastrySamplePortraitA)
                      : ownerPhoto == null
                      ? null
                      : MemoryImage(ownerPhoto),
                  partner: second == null
                      ? null
                      : _personName(context, SynastrySide.b, second),
                  partnerAvatar:
                      second != null && _synastry.isSampleProfile(second)
                      ? const AssetImage(synastrySamplePortraitB)
                      : null,
                  onOwnerPressed: _synastry.busy
                      ? null
                      : () => _selectPerson(SynastrySide.a),
                  onPartnerPressed: _synastry.busy
                      ? null
                      : () => _selectPerson(SynastrySide.b),
                ),
              );
            },
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: compact ? 4 : 10),
              SizedBox(
                width: width * .88,
                child: SynastryRelationshipLabel(
                  selected: _relationship,
                ),
              ),
              SizedBox(
                height: short
                    ? 6
                    : compact
                    ? 10
                    : 16,
              ),
              SizedBox.square(
                dimension: dial,
                child: SynastryRelationshipPicker(
                  active: widget.active && !_merging,
                  light: _light,
                  selected: _relationship,
                  onSelected: _synastry.busy ? null : _selectRelationship,
                  onPreview: _previewSelection,
                  onStart: _canStartComparison ? _startComparison : null,
                ),
              ),
            ],
          ),
          SizedBox(
            width: statusWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_synastry.latestRestoreFailed)
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: const UiText('暂时无法读取已存合盘。'),
                      ),
                      TextButton(
                        onPressed: _synastry.busy
                            ? null
                            : _synastry.restoreLatest,
                        child: const UiText('重试读取'),
                      ),
                    ],
                  ),
                if (!_synastry.canCalculate)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: UiText('当前运行环境暂不支持本机合盘。可使用浏览器完成排盘。'),
                  ),
                if (widget.useSampleProfiles && first == null && second == null)
                  if (_synastry.message case final message?)
                    UiText(message, textAlign: TextAlign.start),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool get _offersDestiny => switch (_synastry.ownChartStatus) {
    OwnSynastryChartStatus.noArchive ||
    OwnSynastryChartStatus.missingSnapshot ||
    OwnSynastryChartStatus.unknownTime => true,
    _ => false,
  };

  Widget _ownChartStatus(BuildContext context) {
    final dateText = _formattedDate(context, _synastry.a?['calculatedAt']);
    final message = switch (_synastry.ownChartStatus) {
      OwnSynastryChartStatus.idle =>
        _synastry.a == null ? '可读取本人最近一次命理盘面，或手动填写。' : null,
      OwnSynastryChartStatus.loading => '正在读取本人盘面…',
      OwnSynastryChartStatus.available =>
        dateText == null ? '已读取最近的命理档案。' : '已读取 {date} 的命理档案。',
      OwnSynastryChartStatus.noArchive => '还没有个人命理档案，可以先测算或手动填写。',
      OwnSynastryChartStatus.missingSnapshot => '最近的命理档案没有结构化盘面，请回命理重新测算。',
      OwnSynastryChartStatus.unknownTime => '最近的命理档案缺少出生时间，请回命理补齐。',
      OwnSynastryChartStatus.failed => '暂时无法读取本人盘面，请重试。',
    };
    return message == null
        ? const SizedBox.shrink()
        : Semantics(
            liveRegion: true,
            child: Text(
              context.uiLabel(message).replaceFirst('{date}', dateText ?? ''),
            ),
          );
  }

  Widget _comparison(BuildContext context, Map<String, Object?> result) {
    final comparison = result['comparison'];
    final sections = comparison is Map ? comparison['sections'] : null;
    return _section(context, '双人盘面对照', [
      if (sections is List)
        for (final section in sections)
          if (section case {
            'system': final String system,
            'coverage': final String coverage,
            'evidence': final List evidence,
          } when _systems.containsKey(system))
            _comparisonSection(
              context,
              _systems[system]!,
              coverage,
              section['limitation'],
              evidence,
            ),
    ]);
  }

  Widget _comparisonSection(
    BuildContext context,
    String name,
    String coverage,
    Object? limitation,
    List evidence,
  ) {
    final observations = {
      for (final fact in evidence)
        if (fact case {'observation': final String observation}) observation,
    };
    return ExpansionTile(
      key: PageStorageKey(name),
      tilePadding: EdgeInsets.zero,
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: Text(
        '${context.uiLabel(name)} · ${context.uiLabel(_coverage(coverage))}',
      ),
      children: [
        if (limitation case final String detail) Text(detail),
        for (final observation in observations)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(observation),
          ),
      ],
    );
  }
}

Widget _section(
  BuildContext context,
  String title,
  List<Widget> children, {
  Key? headingKey,
}) => Card(
  margin: EdgeInsets.zero,
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          key: headingKey,
          container: true,
          header: true,
          child: UiText(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ...children,
      ],
    ),
  ),
);

String? _formattedDate(BuildContext context, Object? value) {
  final time = switch (value) {
    final DateTime instant => instant.toLocal(),
    final String text => DateTime.tryParse(text)?.toLocal(),
    _ => null,
  };
  if (time == null) return null;
  final format = MaterialLocalizations.of(context);
  final date = format.formatMediumDate(time);
  final hour = format.formatTimeOfDay(
    TimeOfDay.fromDateTime(time),
    alwaysUse24HourFormat: true,
  );
  return '$date $hour';
}

class _ManualProfileSummary extends StatelessWidget {
  const _ManualProfileSummary(this.profile);

  final BirthProfile profile;

  @override
  Widget build(BuildContext context) {
    final date = profile.date.utcMidnight.toIso8601String().substring(0, 10);
    final time = synastryBirthTimeLabel(context, profile.time);
    return Text(
      '$date $time · ${profile.place.name}',
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}

String _coverage(Object? status) => switch (status) {
  'complete' => '可用',
  'partial' || 'limited' => '部分可用',
  _ => '不可用',
};

class _ChartSummary extends StatelessWidget {
  const _ChartSummary(this.chart);

  final Map<String, Object?> chart;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final MapEntry(:key, :value) in _systems.entries)
        if (chart[key] case {'status': final String status})
          Text(
            '${context.uiLabel(value)} ${context.uiLabel(_coverage(status))}',
          ),
    ],
  );
}
