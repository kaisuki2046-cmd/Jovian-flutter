import 'dart:async';

import 'package:jovian_destiny/jovian_destiny.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/minimal_form.dart';
import '../../../ui/reading_theme.dart';
import '../../destiny/destiny.dart';
import '../control/synastry_invitation_controller.dart';
import '../control/synastry_page_controller.dart';
import '../model/synastry_invitation.dart';
import '../model/synastry_relationship.dart';
import 'synastry_report_page.dart';

class SynastryInvitationsPage extends StatefulWidget {
  const SynastryInvitationsPage({
    super.key,
    required this.bindings,
    required this.loadPlaces,
    this.calculate,
    this.channel,
    this.link,
    this.openingRecord = false,
  });

  final SynastryInviteBindings bindings;
  final Future<List<BirthPlace>> Function() loadPlaces;
  final SynastryChartReader? calculate;
  final SynastryInviteChannel? channel;
  final SynastryInviteLink? link;
  // Saved external results use record IDs. The service still checks the session.
  final bool openingRecord;

  @override
  State<SynastryInvitationsPage> createState() =>
      _SynastryInvitationsPageState();
}

class _SynastryInvitationsPageState extends State<SynastryInvitationsPage> {
  SynastryInviteLink? _onboardingLink;

  Future<void> _enter(Future<void> Function(BuildContext) open) async {
    // Track actual entry from this page rather than an account restoring on launch.
    _onboardingLink = widget.link;
    await open(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.bindings.sessionChanges,
    builder: (context, _) {
      final bindings = widget.bindings;
      final link = widget.link;
      final channel = widget.channel;
      if (!supportsSynastryInvitations) {
        return Scaffold(
          appBar: AppBar(title: const UiText('合盘邀请')),
          body: const _InviteContent(children: [Text('请在手机版木星环打开邀请。')]),
        );
      }
      final identity = bindings.currentIdentity();
      final external = link?.external == true;
      final compose = channel != null;
      if (identity == null ||
          (identity.guest &&
              (compose ||
                  (link?.external == false && !widget.openingRecord)))) {
        return PopScope<void>(
          canPop: !external,
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: !external,
              title: const UiText('合盘邀请'),
            ),
            body: _InviteContent(
              children: [
                Text(external ? '登录或以游客身份继续本次邀请。' : '请登录并完成账号设置后继续。'),
                if (external && bindings.openGuest != null)
                  FilledButton(
                    onPressed: () => _enter(bindings.openGuest!),
                    child: const UiText('以游客身份参与'),
                  ),
                if (bindings.openSignIn case final open?)
                  OutlinedButton(
                    onPressed: () => _enter(open),
                    child: const UiText('前往登录'),
                  ),
                if (!compose && link == null)
                  TextButton(
                    onPressed: () async {
                      final target = await showDialog<SynastryInviteLink>(
                        barrierColor: popupBarrierColor,
                        context: context,
                        builder: (_) =>
                            _PasteInvite(origin: bindings.externalOrigin),
                      );
                      if (!context.mounted || target == null) return;
                      Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => SynastryInvitationsPage(
                            bindings: bindings,
                            loadPlaces: widget.loadPlaces,
                            calculate: widget.calculate,
                            link: target,
                          ),
                        ),
                      );
                    },
                    child: const UiText('粘贴邀请链接'),
                  ),
              ],
            ),
          ),
        );
      }
      return _SignedInInvitations(
        key: ValueKey((identity, link?.external, link?.value, channel)),
        bindings: bindings,
        identity: identity,
        link: link,
        channel: channel,
        calculate: widget.calculate,
        loadPlaces: widget.loadPlaces,
        onboarding: external && _onboardingLink == link,
      );
    },
  );
}

class _SignedInInvitations extends StatefulWidget {
  const _SignedInInvitations({
    super.key,
    required this.bindings,
    required this.identity,
    required this.link,
    required this.channel,
    required this.calculate,
    required this.loadPlaces,
    required this.onboarding,
  });

  final SynastryInviteBindings bindings;
  final SynastryInviteIdentity identity;
  final SynastryInviteLink? link;
  final SynastryInviteChannel? channel;
  final SynastryChartReader? calculate;
  final Future<List<BirthPlace>> Function() loadPlaces;
  final bool onboarding;

  @override
  State<_SignedInInvitations> createState() => _SignedInInvitationsState();
}

class _SignedInInvitationsState extends State<_SignedInInvitations>
    with WidgetsBindingObserver {
  late final _controller = SynastryInvitationController(
    widget.bindings,
    identity: widget.identity,
    calculate: widget.calculate,
    screen: widget.link != null
        ? InviteScreen.detail
        : widget.channel != null
        ? InviteScreen.compose
        : InviteScreen.records,
    link: widget.link,
  );
  late final Timer _timer;
  SynastryInviteContact? _recipient;
  Map<String, Object?>? _chart;
  String? _chartLabel;
  bool get _external => widget.channel == SynastryInviteChannel.external;
  bool _consent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_controller.init(channel: widget.channel));
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_controller.screen == InviteScreen.detail) {
        unawaited(_controller.refresh());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _controller.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _confirm(String title, String text, String label) async =>
      await showDialog<bool>(
        barrierColor: popupBarrierColor,
        context: context,
        builder: (context) => GlassAlert(
          icon: Icons.favorite_rounded,
          tone: PopupTone.pink,
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const UiText('返回'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: UiText(label),
            ),
          ],
        ),
      ) ??
      false;

  bool get _sameIdentity =>
      mounted && widget.bindings.currentIdentity() == widget.identity;

  Future<Map<String, Object?>?> _readManualChart({bool nickname = false}) =>
      Navigator.of(context).push<Map<String, Object?>>(
        MaterialPageRoute(
          builder: (_) => _InviteBirthForm(
            bindings: widget.bindings,
            identity: widget.identity,
            loadPlaces: widget.loadPlaces,
            calculate: _controller.calculateChart,
            captureNickname: nickname,
          ),
        ),
      );

  Future<void> _applyAsGuest() async {
    final chart = await _readManualChart(nickname: true);
    if (!_sameIdentity || chart == null) return;
    if (await _confirm(
          '确认本次命盘用途',
          '我确认此命盘属于我，并同意在本次合盘中使用盘面数据。发起方会看到本次填写的昵称。',
          '确认并提交申请',
        ) &&
        _sameIdentity) {
      final nickname = chart.remove('nickname');
      await _controller.act(SynastryInviteAction.claim, {
        'nickname': nickname,
        'chart': {...chart, 'consent': true},
      });
    }
  }

  Future<void> _submitSharedChart() async {
    final guest = widget.identity.guest;
    final chart = await _readManualChart(nickname: guest);
    if (!_sameIdentity || chart == null) return;
    final confirmed = await _confirm(
      '确认本次合盘和 AI 授权',
      '我确认此命盘属于我，并同意在本次合盘中使用盘面，由 AI 根据匹配依据生成报告。你和发起人都可以查看本次报告和依据。'
          '${guest ? '\n\n发起人也会看到你填写的昵称。游客会话结束后，发起人仍可查看已完成的结果。' : ''}',
      '确认并生成报告',
    );
    if (!_sameIdentity || !confirmed) return;
    final nickname = chart.remove('nickname');
    await _controller.act(SynastryInviteAction.claim, {
      'chart': {...chart, 'consent': true},
      'aiConsent': true,
      if (guest) ...{'nickname': nickname, 'retainForOwner': true},
    });
  }

  Future<void> _chooseChart({required bool forDetail}) async {
    if (widget.identity.guest) {
      final chart = await _readManualChart();
      if (!_sameIdentity || chart == null) return;
      if (await _confirm('确认本次命盘用途', '我确认此命盘属于我，并同意在本次合盘中使用盘面数据。', '确认使用') &&
          _sameIdentity) {
        await _controller.act(SynastryInviteAction.chart, {
          ...chart,
          'consent': true,
        });
      }
      return;
    }
    await _controller.loadArchives();
    if (!_sameIdentity) return;
    final archives = _controller.archives;
    final archive = await showGlassSheet<SynastryInviteArchive?>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .72,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                leading: PopupIcon(
                  Icons.auto_awesome_rounded,
                  tone: PopupTone.violet,
                ),
                title: Text('选择本次使用的命盘'),
              ),
              if (archives == null) const ListTile(title: Text('暂时无法读取命盘归档。')),
              if (archives != null && archives.isEmpty)
                const ListTile(title: Text('没有可用的完整命盘归档。')),
              if (widget.calculate != null)
                ListTile(
                  leading: const PopupIcon(
                    Icons.edit_rounded,
                    tone: PopupTone.mint,
                  ),
                  title: const UiText('直接填写出生资料'),
                  onTap: () => Navigator.pop(
                    context,
                    const SynastryInviteArchive(
                      archiveId: '',
                      snapshotId: '',
                      label: '手填命盘',
                    ),
                  ),
                ),
              for (final item in archives ?? const <SynastryInviteArchive>[])
                ListTile(
                  leading: const PopupIcon(
                    Icons.folder_rounded,
                    tone: PopupTone.gold,
                  ),
                  title: Text(item.label),
                  onTap: () => Navigator.pop(context, item),
                ),
            ],
          ),
        ),
      ),
    );
    if (!_sameIdentity || archive == null) return;
    final Map<String, Object?>? chart;
    if (archive.archiveId.isEmpty) {
      chart = await _readManualChart();
    } else {
      chart = {
        'type': 'archive',
        'archiveId': archive.archiveId,
        'snapshotId': archive.snapshotId,
      };
    }
    if (!_sameIdentity || chart == null) return;
    if (forDetail) {
      if (await _confirm('确认本次命盘用途', '我确认此命盘属于我，并同意在本次合盘中使用盘面数据。', '确认使用') &&
          mounted) {
        await _controller.act(SynastryInviteAction.chart, {
          ...chart,
          'consent': true,
        });
      }
    } else {
      setState(() {
        _chart = chart;
        _chartLabel = archive.label;
        _consent = false;
      });
    }
  }

  Future<void> _paste() async {
    final pasted = await showDialog<SynastryInviteLink>(
      barrierColor: popupBarrierColor,
      context: context,
      builder: (context) =>
          _PasteInvite(origin: widget.bindings.externalOrigin),
    );
    if (mounted && pasted != null) await _controller.open(pasted);
  }

  bool get _holdInvitation {
    if (!widget.onboarding) return false;
    final item = _controller.detail;
    if (item == null) return _controller.error == null;
    // Terminal and unrecognized links leave the back action available.
    return (item.shareLink &&
            item.role == SynastryInviteRole.visitor &&
            item.state == SynastryInviteState.pending) ||
        (item.sharedPair &&
            item.role == SynastryInviteRole.recipient &&
            (item.state == SynastryInviteState.active ||
                item.state == SynastryInviteState.generating));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final labels = switch (_controller.screen) {
        InviteScreen.records => ('邀请记录', _recordWidgets()),
        InviteScreen.compose => (
          _external ? '发送到第三方平台邀请' : '邀请好友合盘',
          _composeWidgets(),
        ),
        InviteScreen.detail => ('合盘邀请', _detailWidgets()),
      };
      final holdInvitation = _holdInvitation;
      return PopScope<void>(
        canPop: !holdInvitation,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !holdInvitation,
            title: UiText(labels.$1),
            actions: [
              if (_controller.screen != InviteScreen.compose)
                IconButton(
                  tooltip: '刷新',
                  onPressed: _controller.busy
                      ? null
                      : _controller.screen == InviteScreen.detail
                      ? _controller.refresh
                      : _controller.loadRecords,
                  icon: const JovianIcon(Icons.refresh),
                ),
            ],
          ),
          body: _InviteContent(
            children: [
              if (_controller.busy) const LinearProgressIndicator(),
              if (_controller.error case final error?)
                Semantics(liveRegion: true, child: UiText(error)),
              if (_controller.notice case final notice?)
                Semantics(liveRegion: true, child: UiText(notice)),
              ...labels.$2,
            ],
          ),
        ),
      );
    },
  );

  List<Widget> _recordWidgets() => [
    OutlinedButton.icon(
      onPressed: _controller.busy ? null : _paste,
      icon: const JovianIcon(Icons.link),
      label: const UiText('粘贴邀请链接'),
    ),
    if (_controller.records.isEmpty &&
        !_controller.busy &&
        _controller.error == null)
      const UiText('暂无邀请记录。'),
    for (final item in _controller.records)
      Card(
        child: ListTile(
          title: Text(switch (item.role) {
            SynastryInviteRole.owner when item.shareLink => '我分享的链接',
            SynastryInviteRole.owner when item.sharedPair =>
              '与 ${item.counterpart ?? '木星环用户'} 的合盘',
            SynastryInviteRole.recipient when item.sharedPair => '我的分享合盘报告',
            SynastryInviteRole.owner => '我发起的邀请',
            SynastryInviteRole.recipient => '我收到的邀请',
            _ => '我申请的邀请',
          }),
          subtitle: Text(
            '${item.external ? '站外' : '单聊'} · ${item.state.label}',
          ),
          trailing: const JovianIcon(Icons.chevron_right),
          onTap: _controller.busy
              ? null
              : () => Navigator.of(context)
                    .push(
                      MaterialPageRoute<void>(
                        builder: (_) => SynastryInvitationsPage(
                          bindings: widget.bindings,
                          loadPlaces: widget.loadPlaces,
                          calculate: widget.calculate,
                          link: SynastryInviteLink.direct(item.id!),
                          openingRecord: true,
                        ),
                      ),
                    )
                    .then((_) {
                      if (mounted) unawaited(_controller.loadRecords());
                    }),
        ),
      ),
    if (_controller.recordsCursor != null)
      OutlinedButton(
        onPressed: _controller.busy
            ? null
            : () => _controller.loadRecords(more: true),
        child: const UiText('加载更多邀请'),
      ),
  ];

  List<Widget> _composeWidgets() {
    if (_external && !widget.bindings.canShareExternal) {
      return [const UiText('站外分享暂未开放。')];
    }
    return [
      if (!_external) ...[
        UiText('选择一位互相关注的好友', style: Theme.of(context).textTheme.titleMedium),
        if (_controller.following.isEmpty && !_controller.busy)
          UiText(_controller.error == null ? '当前列表中没有互相关注的好友。' : '暂时无法读取关注列表。'),
        if (_controller.following.isEmpty && _controller.error != null)
          TextButton(
            onPressed: _controller.busy ? null : _controller.loadFollowing,
            child: const UiText('重试关注列表'),
          ),
        for (final contact in _controller.following)
          ListTile(
            title: Text(contact.name),
            selected: _recipient?.id == contact.id,
            trailing: JovianIcon(
              _recipient?.id == contact.id
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
            ),
            onTap: _controller.busy
                ? null
                : () => setState(() => _recipient = contact),
          ),
        if (_controller.followingCursor != null)
          OutlinedButton(
            onPressed: _controller.busy
                ? null
                : () => _controller.loadFollowing(more: true),
            child: const UiText('加载更多关注'),
          ),
      ],
      OutlinedButton.icon(
        onPressed: _controller.busy
            ? null
            : () => _chooseChart(forDetail: false),
        icon: const JovianIcon(Icons.auto_awesome_outlined),
        label: Text(_chartLabel ?? '选择命盘或填写出生资料'),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _consent,
        onChanged: _chart == null || _controller.busy
            ? null
            : (checked) => setState(() => _consent = checked == true),
        title: Text(
          _external
              ? '我确认此命盘属于我，同意在使用本链接的合盘中使用，并授权 AI 根据匹配依据生成报告'
              : '我确认此命盘属于我，并同意用于本次合盘',
        ),
      ),
      if (_external && _controller.needsAiPermission) ..._aiSettingsWidgets(),
      FilledButton(
        onPressed:
            _controller.busy || !_consent || (!_external && _recipient == null)
            ? null
            : _preview,
        child: const UiText('预览邀请'),
      ),
    ];
  }

  Future<void> _preview() async {
    final recipient = _external ? null : _recipient;
    if (await _confirm(
          '预览邀请',
          recipient == null
              ? '创建后会打开系统分享面板。链接在 24 小时内可供多人使用，对方填写资料并授权后即可生成各自的报告。你可以在「邀请记录」中回看。'
              : '发送给 ${recipient.name}\n\n$synastryInviteMessageLead\n\n只有对方账号可以接受。邀请有效期为 24 小时。',
          recipient == null ? '创建并分享' : '创建并发送',
        ) &&
        _sameIdentity) {
      await _controller.create(recipient: recipient, chart: _chart!);
      final link = _controller.detail?.link;
      if (recipient == null && _sameIdentity && link != null)
        await _share(link);
    }
  }

  List<Widget> _detailWidgets() {
    final item = _controller.detail;
    if (item == null) {
      return [if (_controller.error == null) const LinearProgressIndicator()];
    }
    final owner = item.role == SynastryInviteRole.owner;
    final recipient = item.role == SynastryInviteRole.recipient;
    final applicant = item.role == SynastryInviteRole.applicant;
    final pending = item.state == SynastryInviteState.pending;
    final active = item.state == SynastryInviteState.active;
    final generating = item.state == SynastryInviteState.generating;
    final ready = item.state == SynastryInviteState.ready;
    final expiry = item.expiresAt?.toLocal();
    final date = expiry == null ? null : MaterialLocalizations.of(context);
    return [
      Text(
        pending && item.shareLink
            ? (owner ? '分享链接可用' : '填写资料，开始合盘')
            : pending && applicant
            ? '已提交申请，等待发起方确认'
            : item.state.label,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      if (item.counterpart case final name?) Text('对方 · $name'),
      if (date != null && expiry != null && (pending || active || generating))
        Text(
          '有效至 ${date.formatMediumDate(expiry)} ${date.formatTimeOfDay(TimeOfDay.fromDateTime(expiry))}',
        ),
      if (pending && recipient && !item.external) ...[
        _button('同意邀请', SynastryInviteAction.accept, primary: true),
        _button('拒绝邀请', SynastryInviteAction.decline),
      ],
      if (pending && item.external && item.role == SynastryInviteRole.visitor)
        if (item.shareLink) ...[
          const UiText('发起人已选好命盘。提交并授权后，你和发起人都可以查看本次报告。'),
          if (!item.aiAvailable || _controller.needsAiPermission)
            ..._aiSettingsWidgets()
          else if (widget.calculate != null)
            FilledButton(
              onPressed: _controller.busy ? null : _submitSharedChart,
              child: Text(widget.identity.guest ? '填写昵称和出生资料' : '填写我的出生资料'),
            )
          else
            const UiText('当前环境暂时无法排盘，请稍后重试。'),
        ] else if (widget.identity.guest)
          if (widget.calculate != null)
            FilledButton(
              onPressed: _controller.busy ? null : _applyAsGuest,
              child: const UiText('填写昵称和出生资料'),
            )
          else
            const UiText('当前环境暂时无法排盘，请稍后重试。')
        else
          _button('提交接受申请', SynastryInviteAction.claim, primary: true),
      if (pending && applicant) _button('撤回申请', SynastryInviteAction.decline),
      if (pending && owner) ...[
        if (item.directRecipient != null)
          OutlinedButton(
            onPressed: _controller.busy ? null : _controller.resend,
            child: const UiText('发送或重发邀请私信'),
          ),
        if (item.link case final link?) ...[
          if (widget.bindings.canShareExternal)
            OutlinedButton.icon(
              onPressed: _controller.busy ? null : () => _share(link),
              icon: const JovianIcon(Icons.share_outlined),
              label: const UiText('分享邀请'),
            ),
          if (!item.shareLink && item.applicants.isEmpty)
            const UiText('暂无接受申请。'),
        ],
        for (final person in item.applicants)
          ListTile(
            title: Text(person.name),
            subtitle: const UiText('申请接受邀请'),
            trailing: TextButton(
              onPressed: _controller.busy ? null : () => _approve(person),
              child: const UiText('确认'),
            ),
          ),
      ],
      if (!item.sharedPair &&
          !item.shareLink &&
          (active || (pending && owner))) ...[
        Text(item.ownChart ? '你已确认命盘用途。' : '请选择本次使用的命盘。'),
        if (!widget.identity.guest || widget.calculate != null)
          OutlinedButton(
            onPressed: _controller.busy
                ? null
                : () => _chooseChart(forDetail: true),
            child: Text(item.ownChart ? '更换本次命盘' : '选择命盘或填写出生资料'),
          ),
        if (item.ownAi)
          const UiText('你已同意本次合盘 AI 处理。')
        else if (item.aiAvailable)
          OutlinedButton(
            onPressed: _controller.busy ? null : _authorize,
            child: const UiText('确认本次合盘 AI 授权'),
          )
        else
          ..._aiSettingsWidgets(),
      ],
      if (active && item.sharedPair && item.generationFailed) ...[
        if (item.generationBusy)
          Text(recipient ? '生成繁忙，资料已保存。请稍后刷新并重试。' : '生成繁忙，接收者可以稍后重试。')
        else
          Text(recipient ? '报告生成未完成，可以从这里重试。' : '报告生成未完成，接收者可以重试。'),
        if (recipient)
          _button(
            item.generationBusy ? '刷新并重试' : '重试生成报告',
            SynastryInviteAction.generate,
            primary: true,
          ),
      ],
      if (active && !item.sharedPair) ...[
        Text(item.otherChart ? '对方已确认命盘。' : '等待对方确认命盘。'),
        Text(item.otherAi ? '对方已确认 AI 授权。' : '等待对方确认 AI 授权。'),
        if (item.generationBusy)
          const UiText('生成繁忙，资料已保存。发起方可以稍后重试。')
        else if (item.generationFailed)
          const UiText('报告生成未完成。发起方可以重新开始。'),
        if (owner)
          FilledButton(
            onPressed:
                !_controller.busy &&
                    item.ownChart &&
                    item.otherChart &&
                    item.ownAi &&
                    item.otherAi
                ? () => _controller.act(SynastryInviteAction.generate)
                : null,
            child: Text(item.generationBusy ? '刷新并重试' : '开始合盘'),
          ),
      ],
      if (generating) const LinearProgressIndicator(),
      if (ready && item.report != null) ...[
        SynastryReadingPaper(
          key: ValueKey(item.id),
          body: [
            for (final category in SynastryRelationship.values)
              '## ${category.label}\n\n${item.report![category.name] ?? ''}',
          ].join('\n\n'),
          edition: SynastryEdition.kinship,
          savedAt: null,
          fromArchive: false,
          statusLabel: 'AI 生成的邀请报告',
        ),
        for (final category in SynastryRelationship.values)
          if (item.basis[category.name] case final List entries
              when entries.isNotEmpty)
            _reportBasis(category, entries),
      ],
      if (owner && !item.sharedPair && (pending || active || generating))
        _button(item.shareLink ? '停止分享' : '取消邀请', SynastryInviteAction.cancel),
      if (!item.shareLink &&
          (owner || recipient) &&
          (active || generating || ready || (pending && owner)))
        _button('撤回本次授权', SynastryInviteAction.revoke),
    ];
  }

  List<Widget> _aiSettingsWidgets() => [
    const UiText('请先开启个人设置中的合盘 AI 授权。'),
    if (widget.bindings.openAiSettings case final open?)
      OutlinedButton(
        onPressed: _controller.busy
            ? null
            : () async {
                await open(context);
                if (!_sameIdentity) return;
                _controller.needsAiPermission = false;
                if (_controller.screen == InviteScreen.detail) {
                  await _controller.refresh();
                } else {
                  setState(() => _controller.error = null);
                }
              },
        child: const UiText('打开 AI 授权设置'),
      ),
  ];

  Widget _reportBasis(SynastryRelationship category, List entries) =>
      ExpansionTile(
        trailing: const JovianExpansionIcon(),
        title: Text(
          '${context.uiLabel(category.label)} · ${context.uiLabel('查看解读依据')}',
        ),
        children: [
          for (final entry in entries.whereType<Map>())
            ListTile(
              title: Text(entry['interpretation'] as String? ?? ''),
              subtitle: Text(_basisSource(entry)),
            ),
        ],
      );

  String _basisSource(Map entry) {
    final source = entry['source'] as Map? ?? const {};
    return [
      if (source['book'] case final String book) book,
      if (source['locator'] case final String locator) locator,
      '依据条目 ${entry['id']}',
    ].join(' · ');
  }

  Widget _button(
    String label,
    SynastryInviteAction action, {
    bool primary = false,
  }) {
    Future<void> handle() async {
      final prompt = switch (action) {
        SynastryInviteAction.revoke => '撤回后双方都无法再查看报告正文和依据。',
        SynastryInviteAction.cancel
            when _controller.detail?.shareLink == true =>
          '停止后，链接不再接受新提交。已经提交的合盘仍可生成和查看。',
        SynastryInviteAction.cancel => '取消后对方无法再接受或继续合盘。',
        _ => null,
      };
      if (prompt != null && !await _confirm(label, prompt, label)) return;
      if (mounted) await _controller.act(action);
    }

    return primary
        ? FilledButton(
            onPressed: _controller.busy ? null : handle,
            child: Text(label),
          )
        : OutlinedButton(
            onPressed: _controller.busy ? null : handle,
            child: Text(label),
          );
  }

  Future<void> _approve(SynastryInviteContact person) async {
    if (await _confirm(
          '确认参与者',
          '与 ${person.name} 进行本次合盘。确认后这位参与者将固定，其他申请失效。',
          '确认参与者',
        ) &&
        mounted) {
      await _controller.act(SynastryInviteAction.approve, {
        'candidate': person.id,
      });
    }
  }

  Future<void> _authorize() async {
    final guest = widget.identity.guest;
    if (await _confirm(
          '本次合盘 AI 授权',
          guest
              ? '同意把本次盘面的匹配依据交由 AI 生成合盘报告。你只能在当前游客会话内查看和撤回。会话结束后，发起方仍可查看已完成的报告和依据。'
              : '同意把本次盘面的匹配依据交由 AI 生成合盘报告。报告和解读依据仅向本次参与者开放，你可以撤回本次授权。',
          '同意本次 AI 处理',
        ) &&
        mounted) {
      await _controller.act(SynastryInviteAction.authorize, {
        'consent': true,
        if (guest) 'retainForOwner': true,
      });
    }
  }

  Future<void> _share(Uri uri) async {
    final bindings = widget.bindings;
    final share = bindings.shareExternal;
    if (!_sameIdentity || share == null) return;
    if (SynastryInviteLink.parse(
          uri.toString(),
          externalOrigin: bindings.externalOrigin,
        )?.external !=
        true) {
      _message('邀请链接暂不可用。');
      return;
    }
    try {
      await share(SynastryInviteLink.externalMessage(uri));
    } catch (_) {
      if (mounted) _message('暂时无法分享邀请，请稍后重试。');
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _InviteContent extends StatelessWidget {
  const _InviteContent({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: jovianPageWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            for (final child in children)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: child),
          ],
        ),
      ),
    ),
  );
}

class _PasteInvite extends StatefulWidget {
  const _PasteInvite({required this.origin});
  final Uri? origin;

  @override
  State<_PasteInvite> createState() => _PasteInviteState();
}

class _PasteInviteState extends State<_PasteInvite> {
  String? _text;
  bool _invalid = false;

  void _open() {
    final link = SynastryInviteLink.fromPastedText(
      _text ?? '',
      externalOrigin: widget.origin,
    );
    if (link != null) {
      Navigator.pop(context, link);
    } else {
      setState(() => _invalid = true);
    }
  }

  @override
  Widget build(BuildContext context) => GlassAlert(
    icon: Icons.link_rounded,
    title: const UiText('粘贴邀请链接'),
    content: TextField(
      autofocus: true,
      keyboardType: TextInputType.url,
      decoration: InputDecoration(
        labelText: '邀请链接',
        errorText: _invalid ? '请输入有效的木星环邀请链接' : null,
      ),
      onChanged: (value) => setState(() {
        _text = value;
        _invalid = false;
      }),
      onSubmitted: (_) => _open(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const UiText('取消'),
      ),
      FilledButton(onPressed: _open, child: const UiText('打开邀请')),
    ],
  );
}

class _InviteBirthForm extends StatefulWidget {
  const _InviteBirthForm({
    required this.bindings,
    required this.identity,
    required this.loadPlaces,
    required this.calculate,
    this.captureNickname = false,
  });

  final SynastryInviteBindings bindings;
  final SynastryInviteIdentity identity;
  final Future<List<BirthPlace>> Function() loadPlaces;
  final Future<Map<String, Object?>> Function(BirthProfile profile) calculate;
  final bool captureNickname;

  @override
  State<_InviteBirthForm> createState() => _InviteBirthFormState();
}

class _InviteBirthFormState extends State<_InviteBirthForm> {
  bool _busy = false;
  String? _error;
  String _nickname = '';

  Future<void> _submit(BirthProfile profile) async {
    final nickname = _nickname.trim();
    if (widget.captureNickname && nickname.isEmpty) {
      setState(() => _error = '请输入本次使用的昵称。');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final chart = await widget.calculate(profile);
      if (mounted && widget.bindings.currentIdentity() == widget.identity) {
        Navigator.pop(context, {
          ...chart,
          if (widget.captureNickname) 'nickname': nickname,
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = inviteError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.bindings.sessionChanges,
    builder: (_, _) => Scaffold(
      backgroundColor: formBackground(context),
      appBar: AppBar(
        backgroundColor: formBackground(context),
        title: Text(widget.captureNickname ? '游客合盘资料' : '填写我的出生资料'),
      ),
      body: _InviteContent(
        children: [
          if (widget.bindings.currentIdentity() == widget.identity) ...[
            if (_error case final error?) Text(error),
            if (widget.captureNickname)
              TextField(
                enabled: !_busy,
                maxLength: 40,
                decoration: formInput(context, '本次昵称'),
                onChanged: (value) => _nickname = value,
              ),
            BirthProfileEditor(
              loadPlaces: widget.loadPlaces,
              submitLabel: '计算本次命盘',
              requireKnownTime: true,
              busy: _busy,
              onSubmit: _submit,
            ),
          ] else
            const UiText('账号已切换，请返回合盘邀请。'),
        ],
      ),
    ),
  );
}
