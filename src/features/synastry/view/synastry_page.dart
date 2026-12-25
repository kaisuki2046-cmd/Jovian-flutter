import 'dart:async';
import 'dart:typed_data';

import 'package:jovian_destiny/jovian_destiny.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/reading_glass.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/minimal_form.dart';
import '../../../ui/reading_theme.dart';
import '../../../ui/tab_dock.dart' show tabDockHeightWithSafeArea;
import '../../../ui/theme.dart'
    show jovianTabToolbarActionMetrics, jovianTabToolbarHeight;
import '../../account/account.dart';
import '../../destiny/destiny.dart';
import '../control/synastry_page_controller.dart';
import '../model/synastry_invitation.dart';
import '../model/synastry_relationship.dart';
import '../model/synastry_sample_archive.dart';
import 'synastry_action_panel.dart';
import 'synastry_birth_time_picker.dart';
import 'synastry_modes.dart';
import 'synastry_night_scene.dart';
import 'synastry_object_page.dart';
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
    this.onNightChanged,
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
  final ValueChanged<bool>? onNightChanged;

  @override
  State<SynastryPage> createState() => _SynastryPageState();
}

class _SynastryPageState extends State<SynastryPage>
    with TickerProviderStateMixin {
  final _night = ValueNotifier(false);
  final _gardenArtwork = GlobalKey();
  bool _targetNight = false;
  late final AnimationController _mode =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 380),
        )
        ..addStatusListener((_) => _syncLight())
        ..addListener(() {
          final night = _mode.value >= .5;
          if (_night.value == night) return;
          _night.value = night;
          widget.onNightChanged?.call(night);
        });

  void _toggleMode() {
    // Reverse from the current position, even before the toolbar changes.
    _targetNight = !_targetNight;
    final target = _targetNight ? 1.0 : 0.0;
    if (synastryReduceMotion(context)) {
      _mode.value = target;
    } else {
      _mode.animateTo(target, curve: Curves.easeInOutSine);
    }
  }

  late final _light = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );
  late final _gardenClock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  void _syncLight() {
    final visible =
        !_mode.isAnimating &&
        widget.active &&
        !_merging &&
        !synastryReduceMotion(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    final animate = visible && _mode.value == 0 && _displayRelationship != null;
    if (animate && !_light.isAnimating) {
      _light.repeat();
    } else if (!animate && _light.isAnimating) {
      _light.stop();
    }
    if (visible && _mode.value == 1) {
      if (!_gardenClock.isAnimating) _gardenClock.repeat();
    } else if (_gardenClock.isAnimating) {
      _gardenClock.stop();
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
  // The playful comparison starts on the owner. Choosing someone else here
  // must not replace either member of the two-person chart.
  late final _objectProfile = SynastryPageController(
    account: widget.account,
    calculate: widget.calculate,
    compare: widget.compare,
  );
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
    if (!widget.active && oldWidget.active) {
      // The tab stays mounted. Reset only its mode, including a pending switch,
      // so swiping back already shows the pair and keeps both profiles intact.
      _targetNight = false;
      _mode.reset();
      _previewRelationship = null;
      if (_merge.isAnimating) {
        _merge.stop();
        _synastry.cancelManualCalculation();
      }
    }
    _syncLight();
    if (oldWidget.returnFromHistory == null) _openProfileHistory();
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
    _mode.dispose();
    _night.dispose();
    _light.dispose();
    _gardenClock.dispose();
    _merge.dispose();
    _objectProfile.dispose();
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
          initialPlayful: _night.value,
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
      barrierColor: popupBarrierColor,
      context: context,
      builder: (context) => GlassAlert(
        icon: Icons.favorite_rounded,
        tone: PopupTone.pink,
        scrollable: true,
        title: const UiText('邀请好友合盘'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: popupButtonGap,
          children: _inviteOptions((action) => Navigator.pop(context, action)),
        ),
        actions: [
          TextButton(
            style: ButtonStyle(
              backgroundBuilder: FrostedButton.text.clearLayer,
            ),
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
        leading: const PopupIcon(
          Icons.people_alt_rounded,
          tone: PopupTone.blue,
        ),
        title: const UiText('邀请互相关注的好友'),
        onTap: () => select(_PersonAction.inviteFriend),
      ),
      ListTile(
        leading: PopupIcon(synastryShareIcon(context), tone: PopupTone.mint),
        title: const UiText('发送到第三方平台邀请'),
        subtitle: unavailable == null ? null : UiText(unavailable),
        enabled: unavailable == null,
        onTap: unavailable == null
            ? () => select(_PersonAction.shareInvite)
            : null,
      ),
      if (widget.inviteBindings != null)
        ListTile(
          leading: const PopupIcon(
            Icons.history_rounded,
            tone: PopupTone.violet,
          ),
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

  Future<void> _selectPerson(
    SynastrySide side, {
    SynastryPageController? source,
  }) async {
    final profiles = source ?? _synastry;
    if (_entryRoute != null || profiles.busy) return;
    final selectingA = side == SynastrySide.a;
    final navigator = Navigator.of(context);
    final route = ModalBottomSheetRoute<_PersonAction>(
      modalBarrierColor: popupBarrierColor,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: popupShape,
      showDragHandle: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: jovianPageWidth),
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * .78,
        ),
        child: GlassSheet(
          child: ListenableBuilder(
            listenable: profiles,
            builder: (context, _) {
              final current = profiles.manualProfile(side);
              final isOwner = selectingA && profiles.aIsOwner;
              final chart = selectingA ? profiles.a : profiles.b;
              final canEdit =
                  (selectingA || profiles.allowed) &&
                  profiles.canCalculate &&
                  !profiles.busy;
              return SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: jovianPageGutter,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    spacing: popupButtonGap,
                    children: [
                      Semantics(
                        header: true,
                        child: PopupHeading(
                          Icons.people_alt_rounded,
                          UiText(
                            selectingA ? '选择 A 方' : '选择 B 方',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          tone: PopupTone.pink,
                        ),
                      ),
                      if (selectingA)
                        _personOption(
                          context,
                          selected: isOwner,
                          title: Text(
                            profiles.ownerName.isEmpty
                                ? context.uiLabel('本人')
                                : profiles.ownerName,
                          ),
                          onTap: isOwner || profiles.busy
                              ? null
                              : () {
                                  profiles.selectOwner();
                                  if (profiles.a != null) navigator.pop();
                                },
                        ),
                      for (final person in profiles.people(side))
                        _personOption(
                          context,
                          selected: identical(person, current),
                          title: Text(
                            _personName(context, side, person, profiles),
                          ),
                          subtitle: _ManualProfileSummary(person),
                          onTap:
                              canEdit ||
                                  (!profiles.busy &&
                                      profiles.isSampleProfile(person))
                              ? () {
                                  profiles.selectPerson(side, person);
                                  navigator.pop();
                                }
                              : null,
                        ),
                      if (!selectingA) ...[
                        const UiText('盘面在本机计算。生成在线解读时，会发送双方的盘面对照结果。'),
                        CheckboxListTile(
                          value: profiles.allowed,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const UiText('我已获准使用 B 方资料进行本次合盘'),
                          onChanged: (value) =>
                              profiles.confirmConsent(value == true),
                        ),
                      ],
                      if (isOwner) ...[
                        if (profiles.member) _ownChartStatus(context, profiles),
                        if (current != null) _ManualProfileSummary(current),
                        if (profiles.member)
                          OutlinedButton(
                            onPressed: profiles.busy
                                ? null
                                : profiles.readOwnChart,
                            child: UiText(
                              profiles.aFromArchive ? '重新读取本人盘面' : '读取本人盘面',
                            ),
                          ),
                        if (profiles.member &&
                            _offersDestiny(profiles) &&
                            widget.openDestiny != null)
                          TextButton(
                            onPressed: () =>
                                navigator.pop(_PersonAction.destiny),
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
              );
            },
          ),
        ),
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
        await _edit(side, action, profiles);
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
    leading: const PopupIcon(Icons.person_rounded, tone: PopupTone.blue),
    title: title,
    subtitle: subtitle,
    trailing: JovianIcon(
      selected ? Icons.check_rounded : Icons.chevron_right_rounded,
    ),
    onTap: onTap,
  );

  String _ownerName(BuildContext context, [SynastryPageController? source]) {
    final profiles = source ?? _synastry;
    final name = profiles.ownerName;
    if (name.isNotEmpty) return name;
    final number = profiles.ownerUnnamedNumber;
    return number == null
        ? context.uiLabel('本人')
        : _unnamedUser(context, number);
  }

  String _personName(
    BuildContext context,
    SynastrySide side,
    BirthProfile profile, [
    SynastryPageController? source,
  ]) {
    final profiles = source ?? _synastry;
    final name = profiles.personName(side, profile);
    if (profiles.isSampleProfile(profile)) return context.uiLabel(name);
    return name.isNotEmpty
        ? name
        : _unnamedUser(context, profiles.unnamedPersonNumber(side, profile)!);
  }

  String _unnamedUser(BuildContext context, int number) =>
      context.uiLabel('未命名用户{number}').replaceFirst('{number}', '$number');

  Future<Uint8List?>? _ownerAvatarPhoto([SynastryPageController? source]) {
    if (!(source ?? _synastry).aIsOwner) return null;
    final account = widget.account;
    final scope = account?.sessionChanging == false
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

  Future<void> _edit(
    SynastrySide side,
    _PersonAction action,
    SynastryPageController profiles,
  ) async {
    final isA = side == SynastrySide.a;
    final owner = action == _PersonAction.own;
    final addPerson = action == _PersonAction.add;
    final current = addPerson ? null : profiles.manualProfile(side);
    final initial = current == null
        ? const BirthProfileDraft()
        : BirthProfileDraft.fromProfile(current);
    var name = current == null ? '' : profiles.personName(side, current);
    var submitted = false;
    late final MaterialPageRoute<void> route;
    route = MaterialPageRoute<void>(
      builder: (context) => ListenableBuilder(
        listenable: profiles,
        builder: (context, _) => Scaffold(
          backgroundColor: formBackground(context),
          appBar: AppBar(
            backgroundColor: formBackground(context),
            title: UiText(isA ? 'A 方出生资料' : 'B 方出生资料'),
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                UiText('资料在本机排盘，用于本次合盘。', style: formNoteStyle(context)),
                if (isA && !owner) const UiText('请确认已获准使用对方资料。'),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: name,
                  maxLength: 24,
                  enabled: !profiles.busy,
                  decoration: formInput(
                    context,
                    context.uiLabel('称呼（选填）'),
                  ).copyWith(counterText: ''),
                  onChanged: (value) => name = value,
                ),
                BirthProfileEditor(
                  loadPlaces: widget.loadPlaces,
                  initialDraft: initial,
                  requireKnownTime: true,
                  countryCode: 'CN',
                  timeLabel: synastryBirthTimeLabel,
                  timePicker: pickSynastryBirthTime,
                  busy: profiles.busy,
                  submitLabel: isA ? '确认A 方资料' : '确认B 方资料',
                  onSubmit: (profile) async {
                    submitted = true;
                    final saved = await profiles.setManual(
                      side,
                      profile,
                      addPerson: addPerson,
                      asOwner: owner,
                      name: name,
                    );
                    if (saved && route.isCurrent) route.navigator?.pop();
                  },
                ),
                if (profiles.busy)
                  LinearProgressIndicator(
                    semanticsLabel: context.uiLabel('正在计算盘面'),
                  ),
                if (profiles.message case final String error when submitted)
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
    if (submitted) profiles.cancelManualCalculation();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      _synastry,
      _objectProfile,
      widget.account,
      ProfileAvatarStore.revision,
    ]),
    builder: (context, _) {
      final base = Theme.of(context);
      return Scaffold(
        backgroundColor: base.scaffoldBackgroundColor,
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(jovianTabToolbarHeight(context)),
          child: ValueListenableBuilder(
            valueListenable: _night,
            builder: (context, night, _) {
              final theme = night ? synastryNightTheme : base;
              return Theme(data: theme, child: _toolbar(context, theme, night));
            },
          ),
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: ReverseAnimation(_mode),
              child: AnimatedBuilder(
                animation: _mode,
                builder: (context, child) =>
                    TickerMode(enabled: _mode.value == 0, child: child!),
                child: SynastryOrbField(
                  key: const ValueKey('synastry-orb-field'),
                  merge: _merge,
                  merging: _merging,
                  active: widget.active,
                  relationships: _relationships,
                ),
              ),
            ),
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _mode,
                // Load the illustration only when entering playful mode.
                builder: (context, child) => _mode.value == 0
                    ? const SizedBox.shrink()
                    : Opacity(opacity: _mode.value, child: child),
                child: RepaintBoundary(
                  child: SynastryPlayfulGarden(
                    key: const ValueKey('synastry-night-sky'),
                    clock: _gardenClock,
                    artwork: _gardenArtwork,
                  ),
                ),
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
            SynastryMoonTargets(artwork: _gardenArtwork),
          ],
        ),
      );
    },
  );

  Widget _toolbar(BuildContext context, ThemeData theme, bool night) {
    final actions = jovianTabToolbarActionMetrics(context);
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: jovianTabToolbarHeight(context),
      forceMaterialTransparency: true,
      backgroundColor: Colors.transparent,
      systemOverlayStyle: jovianStatusBarStyle(theme.brightness),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: (MediaQuery.sizeOf(context).width * .56).clamp(0.0, 200.0),
      leading: Padding(
        padding: EdgeInsets.only(
          left: actions.edge + (actions.width - actions.iconSize - 10) / 2,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FadeTransition(
            opacity: _controlsOpacity,
            child: SynastryModeButton(
              playful: night,
              onPressed: _merging ? null : _toggleMode,
            ),
          ),
        ),
      ),
      actions: [
        SizedBox(
          width: actions.width,
          child: IconButton(
            key: _historyButton,
            style: ButtonStyle(
              backgroundBuilder: FrostedButton.icon.clearToolbarLayer,
            ),
            onPressed: _merging ? null : _openHistory,
            tooltip: context.uiLabel('合盘记录'),
            icon: JovianIcon(Icons.history_rounded, size: actions.iconSize),
          ),
        ),
        SizedBox(width: actions.edge),
      ],
    );
  }

  Widget _controlsViewport(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final top = padding.top;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          6,
          (top - jovianTabToolbarHeight(context)).clamp(4.0, double.infinity),
          6,
          0,
        ),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final width = bounds.maxWidth.clamp(0.0, jovianPageWidth - 16);
            // Very short landscape windows need the full viewport for scrolling.
            if (bounds.maxHeight < 435) {
              return Padding(
                padding: EdgeInsets.only(top: jovianTabToolbarHeight(context)),
                child: _modeControls(width, width),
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
            // The visible border extends into the gap above the dock.
            final hasDock = padding.bottom >= tabDockHeightWithSafeArea(0);
            final ornament = hasDock
                ? Rect.fromLTRB(
                    frame.left,
                    frame.top,
                    frame.right,
                    bounds.maxHeight + 4,
                  )
                : frame;
            return Stack(
              clipBehavior: Clip.none,
              fit: StackFit.expand,
              children: [
                Positioned.fromRect(
                  rect: ornament,
                  child: FadeTransition(
                    opacity: ReverseAnimation(_mode),
                    child: RepaintBoundary(
                      child: SynastryOrnamentFrame(
                        light: _light,
                        merge: _merge,
                        relationship: _displayRelationship,
                      ),
                    ),
                  ),
                ),
                _modeControls(
                  width,
                  frame.height * art.size.aspectRatio,
                  pairArea: SynastryOrnamentFrame.pairArea(ornament),
                  objectTop:
                      frame.top + SynastryOrnamentFrame.topInset(frame.size),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Give each scene its final constraints, including its own scroll extent.
  // Only the outer layers move when switching between the two modes.
  Widget _modeControls(
    double width,
    double pairWidth, {
    Rect? pairArea,
    double objectTop = 0,
  }) => FadeTransition(
    opacity: _controlsOpacity,
    child: SynastryModes(
      progress: _mode,
      people: Padding(
        padding: EdgeInsets.only(top: pairArea?.top ?? 0),
        child: _scrollableControls(
          pairWidth,
          (context, width, height) =>
              _peopleControls(context, width, height, pairArea?.width ?? width),
          contentHeight: pairArea?.height,
        ),
      ),
      objects: Padding(
        padding: EdgeInsets.only(top: objectTop),
        child: Theme(
          data: synastryNightTheme,
          child: _scrollableControls(width, _objectControls, fullWidth: true),
        ),
      ),
    ),
  );

  Widget _scrollableControls(
    double width,
    Widget Function(BuildContext, double, double) content, {
    double? contentHeight,
    bool fullWidth = false,
  }) => LayoutBuilder(
    builder: (context, bounds) {
      final height = (contentHeight ?? bounds.maxHeight - jovianItemGap).clamp(
        0.0,
        double.infinity,
      );
      // Center the controls between the two ornaments, above the dock.
      return SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.only(bottom: jovianItemGap),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints.tightFor(
              // The pond extends outside the control column on wide screens.
              width: fullWidth ? bounds.maxWidth : width,
            ).copyWith(minHeight: height),
            child: content(context, width, height),
          ),
        ),
      );
    },
  );

  Widget _peopleControls(
    BuildContext context,
    double width,
    double areaHeight,
    double frameWidth,
  ) {
    final first = _synastry.manualProfile(SynastrySide.a);
    final second = _synastry.manualProfile(SynastrySide.b);
    final sampleOwner = first != null && _synastry.isSampleProfile(first);
    final person = first != null && !_synastry.aIsOwner
        ? _personName(context, SynastrySide.a, first)
        : _ownerName(context);
    final selectPerson = _synastry.busy
        ? null
        : () => _selectPerson(SynastrySide.a);
    final compact = areaHeight < 475;
    final short = areaHeight < 380;
    final diameter = short
        ? (width * .21).clamp(48.0, 60.0)
        : (width * .27).clamp(57.6, 108.0);
    final gap = (width * .19).clamp(46.0, 82.0);
    final headerGap = compact && !short ? 4.0 : 2.0;
    final labelGap = compact ? 6.0 : 18.0;
    final inviteGap = short
        ? 0.0
        : compact
        ? 2.0
        : 6.0;
    // Reserve room for the crest equally at both ends. Only the dial adapts
    // to the remaining space, so the selected relationship never shifts it.
    final clearance = frameWidth * 34 / SynastryOrnamentFrame.artwork.width + 5;
    final partner = second == null
        ? null
        : _personName(context, SynastrySide.b, second);
    final names = SynastryPairHeader.nameAreaHeight(context, compact: compact);
    final prompt = MediaQuery.textScalerOf(context).scale(12) * 1.4;
    // The last 7 pixels of the 48-pixel invite target are outside the glass.
    final above = diameter + names + headerGap;
    final below = labelGap + prompt + inviteGap + 41;
    final available = areaHeight - 2 * clearance - above - below;
    final dial = (width * .72 + 20).clamp(
      152.0,
      available.clamp(152.0, SynastryRelationshipPicker.maxDiameter),
    );
    final statusWidth = (width * .67).clamp(172.0, 264.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FutureBuilder<Uint8List?>(
          future: _ownerAvatarPhoto(),
          builder: (context, snapshot) {
            final ownerPhoto = snapshot.connectionState == ConnectionState.done
                ? snapshot.data
                : null;
            return SizedBox(
              width: diameter * 2 + gap,
              child: SynastryPairHeader(
                diameter: diameter,
                gap: gap,
                compact: compact,
                relationships: _relationships,
                active: widget.active && !_merging,
                owner: person,
                ownerAvatar: sampleOwner
                    ? const AssetImage(synastrySamplePortraitA)
                    : ownerPhoto == null
                    ? null
                    : MemoryImage(ownerPhoto),
                partner: partner,
                partnerAvatar:
                    second != null && _synastry.isSampleProfile(second)
                    ? const AssetImage(synastrySamplePortraitB)
                    : null,
                onOwnerPressed: selectPerson,
                onPartnerPressed: _synastry.busy
                    ? null
                    : () => _selectPerson(SynastrySide.b),
              ),
            );
          },
        ),
        SizedBox(height: headerGap),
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
        SizedBox(height: labelGap),
        SizedBox(
          width: width * .88,
          child: SynastryRelationshipLabel(
            selected: _relationship,
            canStart: _canStartComparison,
          ),
        ),
        SizedBox(height: inviteGap),
        SynastryInviteButton(onPressed: _merging ? null : _showInviteOptions),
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
    );
  }

  Widget _objectControls(BuildContext context, double width, double height) {
    final profile = _objectProfile.manualProfile(SynastrySide.a);
    final subject = profile != null && !_objectProfile.aIsOwner
        ? _personName(context, SynastrySide.a, profile, _objectProfile)
        : _ownerName(context, _objectProfile);
    final subjectKey = profile == null
        ? (_objectProfile.a?['calculatedAt']?.toString())
        : [
            profile.date.utcMidnight.toIso8601String(),
            profile.time.hour,
            profile.time.minute,
            profile.place.id,
            profile.gender.name,
          ].join('|');
    return FutureBuilder<Uint8List?>(
      future: _ownerAvatarPhoto(_objectProfile),
      builder: (context, snapshot) => SynastryObjectPage(
        archive: _synastry.playfulArchive,
        historyTarget: _historyTarget,
        personAvatar:
            snapshot.connectionState == ConnectionState.done &&
                snapshot.data != null
            ? MemoryImage(snapshot.data!)
            : widget.useSampleProfiles &&
                  _objectProfile.aIsOwner &&
                  widget.account?.authorizedSession == null
            ? const AssetImage(synastrySamplePortraitA)
            : null,
        progress: _mode,
        active: widget.active,
        person: subject,
        profileKey: subjectKey,
        onPersonPressed: _objectProfile.busy
            ? null
            : () => _selectPerson(SynastrySide.a, source: _objectProfile),
        width: width,
        available: height,
      ),
    );
  }

  bool _offersDestiny(SynastryPageController profiles) =>
      switch (profiles.ownChartStatus) {
        OwnSynastryChartStatus.noArchive ||
        OwnSynastryChartStatus.missingSnapshot ||
        OwnSynastryChartStatus.unknownTime => true,
        _ => false,
      };

  Widget _ownChartStatus(
    BuildContext context,
    SynastryPageController profiles,
  ) {
    final dateText = _formattedDate(context, profiles.a?['calculatedAt']);
    final message = switch (profiles.ownChartStatus) {
      OwnSynastryChartStatus.idle =>
        profiles.a == null ? '可读取本人最近一次命理盘面，或手动填写。' : null,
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
      trailing: const JovianExpansionIcon(),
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
