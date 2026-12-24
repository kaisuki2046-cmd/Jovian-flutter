import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart';
import '../../../ui/glyph_style.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/theme.dart';
import '../control/message_workspace_controller.dart';
import '../control/social_controller.dart';
import '../model/message_experience.dart';
import '../model/social.dart';
import 'message_activities.dart';
import 'message_code_page.dart';
import 'message_components.dart';
import 'message_contacts_drawer.dart';
import 'message_customization_page.dart';
import 'message_design.dart';
import 'message_discovery_page.dart';
import 'message_notices.dart';
import 'message_service_views.dart';
import 'message_thread_page.dart';

class MessageInboxPage extends StatefulWidget {
  const MessageInboxPage({
    super.key,
    required this.scope,
    this.controller,
    this.chatEnabled = true,
    this.uid,
    this.followerUnread = 0,
    this.loadingNotifications = false,
    this.notificationError,
    required this.openFollowers,
    required this.openReports,
    required this.openFindUser,
    required this.openStatus,
    required this.refreshNotifications,
    this.openAccount,
    this.openModeration,
    this.invitationAction,
  });

  final String scope;
  final SocialController? controller;
  final bool chatEnabled;
  SocialController? get chat => chatEnabled ? controller : null;
  final String? uid;
  final int followerUnread;
  final bool loadingNotifications;
  final Object? notificationError;
  final VoidCallback openFollowers;
  final VoidCallback openReports;
  final VoidCallback openFindUser;
  final VoidCallback openStatus;
  final VoidCallback refreshNotifications;
  final VoidCallback? openAccount;
  final VoidCallback? openModeration;
  final MessageInvitationAction? invitationAction;

  @override
  State<MessageInboxPage> createState() => _MessageInboxPageState();
}

class _MessageInboxPageState extends State<MessageInboxPage> {
  final _scaffold = GlobalKey<ScaffoldState>();
  late final _workspace = MessageWorkspaceController(widget.scope);
  SocialPaginator<MessageConversation>? _inbox;
  Timer? _poll;
  bool _visible = false;
  bool _unreadOnly = false;
  bool _opening = false;
  bool _viewingMore = false;

  @override
  void initState() {
    super.initState();
    _bindInbox();
  }

  @override
  void didUpdateWidget(covariant MessageInboxPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chat?.memberId != widget.chat?.memberId) {
      _bindInbox();
      if (_visible) unawaited(_inbox?.load());
    }
  }

  void _bindInbox() {
    _inbox?.dispose();
    _inbox = widget.chat?.conversations(unreadOnly: _unreadOnly);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    _poll?.cancel();
    if (visible) {
      if (!_viewingMore) unawaited(_inbox?.load());
      _poll = Timer.periodic(const Duration(seconds: 12), (_) {
        if (!_opening &&
            !_viewingMore &&
            widget.chat?.isCurrentMember == true) {
          unawaited(_inbox?.load());
        }
      });
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _inbox?.dispose();
    _workspace.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    _viewingMore = false;
    widget.refreshNotifications();
    await _inbox?.load();
  }

  void _filter(bool unreadOnly) {
    if (_unreadOnly == unreadOnly) return;
    setState(() {
      _unreadOnly = unreadOnly;
      _viewingMore = false;
      _bindInbox();
    });
    unawaited(_inbox?.load());
  }

  Future<void> _showChat(MessageConversation thread) async {
    final MessageHistory? history = _workspace.isDemo(thread.id)
        ? _workspace
        : widget.chat;
    if (history == null || !history.isCurrentMember) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MessageThreadPage(
          controller: history,
          thread: thread,
          workspace: _workspace,
          uid: widget.uid,
          invitationAction: widget.invitationAction,
        ),
      ),
    );
  }

  Future<void> _openChat(MessageConversation thread) =>
      _open(() async => thread);

  Future<void> _open(Future<MessageConversation?> Function() pick) async {
    if (_opening) return;
    _opening = true;
    try {
      final thread = await pick();
      if (mounted && thread != null) await _showChat(thread);
    } finally {
      _opening = false;
      if (mounted) unawaited(_inbox?.load());
    }
  }

  Future<void> _discover(MessageDiscoveryMode mode) => _open(
    () => Navigator.of(context).push<MessageConversation>(
      MaterialPageRoute(
        builder: (_) => MessageDiscoveryPage(
          workspace: _workspace,
          controller: widget.chat,
          mode: mode,
          openAccount: widget.openAccount,
        ),
      ),
    ),
  );

  Future<void> _scan() => _open(
    () => Navigator.of(context).push<MessageConversation>(
      MaterialPageRoute(
        builder: (_) => MessageCodePage(
          workspace: _workspace,
          controller: widget.chat,
          uid: widget.uid,
        ),
      ),
    ),
  );

  Future<void> _notice(MessageNoticeChannel channel) => _open(() {
    _workspace.readNotices(channel);
    return Navigator.of(context).push<MessageConversation>(
      MaterialPageRoute(
        builder: (context) => MessageNoticesPage(
          workspace: _workspace,
          channel: channel,
          followers: widget.openFollowers,
          reports: widget.openReports,
          moderation: widget.openModeration,
          onOrder: () => openMessageCoupons(context, _workspace),
        ),
      ),
    );
  });

  @override
  Widget build(BuildContext context) {
    final inbox = _inbox;
    final (width: actionWidth, :edge, :iconSize) =
        jovianTabToolbarActionMetrics(context);
    return Scaffold(
      key: _scaffold,
      drawer: MessageContactsDrawer(
        workspace: _workspace,
        controller: widget.controller,
        chatEnabled: widget.chatEnabled,
        onFind: widget.openFindUser,
        onChat: _openChat,
      ),
      appBar: jovianTabToolbar(
        context,
        label: '消息',
        leadingWidth: edge + actionWidth * 2,
        leading: Padding(
          padding: EdgeInsetsDirectional.only(start: edge),
          child: Row(
            children: [
              SizedBox(
                width: actionWidth,
                child: IconButton(
                  tooltip: context.uiLabel('通讯录'),
                  onPressed: () => _scaffold.currentState?.openDrawer(),
                  icon: JovianIcon(Icons.people_outline, size: iconSize),
                ),
              ),
              SizedBox(
                width: actionWidth,
                child: IconButton(
                  tooltip: context.uiLabel('消息装扮'),
                  onPressed: () =>
                      openMessageCustomization(context, _workspace),
                  icon: JovianIcon(Icons.palette_outlined, size: iconSize),
                ),
              ),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: actionWidth,
            child: IconButton(
              tooltip: context.uiLabel('搜索消息'),
              onPressed: () => _discover(MessageDiscoveryMode.search),
              icon: JovianIcon(Icons.search_rounded, size: iconSize),
            ),
          ),
          SizedBox(
            width: actionWidth,
            child: PopupMenuButton<VoidCallback>(
              tooltip: context.uiLabel('新建会话'),
              icon: FrostedGlass(
                borderRadius: const BorderRadius.all(Radius.circular(999)),
                child: SizedBox.square(
                  dimension: iconSize + 9,
                  child: Center(
                    child: Container(
                      width: iconSize * .84,
                      height: iconSize * .84,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: jovianGlyphColor(Theme.of(context).brightness),
                          width: iconSize * .075,
                        ),
                        borderRadius: BorderRadius.circular(iconSize * .29),
                      ),
                      child: JovianIcon(
                        Icons.add_rounded,
                        size: iconSize * .68,
                      ),
                    ),
                  ),
                ),
              ),
              padding: EdgeInsets.zero,
              position: PopupMenuPosition.under,
              offset: const Offset(0, 4),
              color: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: _menuRadius,
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: .12),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              shadowColor: Colors.transparent,
              elevation: 0,
              menuPadding: EdgeInsets.zero,
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                _InboxMenuPanel(
                  items: [
                    _menuItem(
                      '发起群聊',
                      Icons.groups_outlined,
                      () => _discover(MessageDiscoveryMode.group),
                    ),
                    _menuItem(
                      '添加好友',
                      Icons.person_add_alt_outlined,
                      () => _discover(MessageDiscoveryMode.friend),
                    ),
                    _menuItem(
                      '发动态',
                      Icons.add_comment_outlined,
                      widget.openStatus,
                    ),
                    _menuItem('扫一扫', Icons.qr_code_scanner_rounded, _scan),
                    _menuItem(
                      '建立星伴关系',
                      Icons.auto_awesome_outlined,
                      () => _discover(MessageDiscoveryMode.companion),
                    ),
                    const PopupMenuDivider(),
                    _menuItem(
                      _unreadOnly ? '全部' : '未读',
                      _unreadOnly
                          ? Icons.inbox_outlined
                          : Icons.mark_chat_unread_outlined,
                      () => _filter(!_unreadOnly),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: edge),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([_workspace, inbox]),
        builder: (context, _) {
          final remote = inbox?.page?.items ?? const <MessageConversation>[];
          final demos = _workspace.conversations(unreadOnly: _unreadOnly);
          final page = inbox?.page;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                bottom: 24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                if (widget.loadingNotifications ||
                    (inbox?.loading == true && page == null))
                  const LinearProgressIndicator(minHeight: 2),
                if (widget.notificationError case final failure?)
                  MessageStatus(
                    describeSocialError(failure, '暂时无法更新未读消息。'),
                    action: TextButton(
                      onPressed: widget.refreshNotifications,
                      child: const UiText('重试'),
                    ),
                  ),
                if (!_unreadOnly ||
                    _workspace.hasNotice(MessageNoticeChannel.activity) ||
                    widget.followerUnread > 0)
                  _noticeRow(
                    MessageNoticeChannel.activity,
                    count: widget.followerUnread,
                  ),
                for (final thread in remote) _conversation(thread),
                if (inbox?.error case final failure?)
                  MessageStatus(
                    describeSocialError(failure, '暂时无法更新会话。'),
                    action: TextButton(
                      onPressed: () => inbox!.load(more: inbox.retryMore),
                      child: const UiText('重试'),
                    ),
                  ),
                if (page?.next != null && inbox?.error == null)
                  TextButton(
                    onPressed: inbox!.loading
                        ? null
                        : () {
                            _viewingMore = true;
                            unawaited(inbox.load(more: true));
                          },
                    child: const UiText('加载更多'),
                  ),
                for (final thread in demos) _conversation(thread),
                if (!_unreadOnly ||
                    _workspace.hasNotice(MessageNoticeChannel.orders))
                  _noticeRow(MessageNoticeChannel.orders),
                if (!_unreadOnly ||
                    _workspace.hasNotice(MessageNoticeChannel.events))
                  _noticeRow(MessageNoticeChannel.events),
                if (_unreadOnly &&
                    remote.isEmpty &&
                    demos.isEmpty &&
                    MessageNoticeChannel.values.every(
                      (c) => !_workspace.hasNotice(c),
                    ) &&
                    widget.followerUnread == 0)
                  const MessageStatus('暂无未读会话。'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _conversation(MessageConversation thread) => MessageConversationRow(
    thread: thread,
    onTap: () => _openChat(thread),
    streak: _workspace.streak(thread.id),
    status: thread.fortuneStatus ?? _workspace.demoStatus(thread.id),
  );

  Widget _noticeRow(MessageNoticeChannel channel, {int count = 0}) {
    final first = _workspace.notices(channel).first;
    final title = messageNoticeTitle(channel);
    final unread = _workspace.hasNotice(channel);
    final colors = Theme.of(context).colorScheme;
    final layout = MessageLayout.of(context);
    final subtitle = count > 0
        ? context.uiLanguage == InterfaceLanguage.english
              ? '$count unread'
              : '$count 条未读'
        : context.uiLabel(first.title);
    return InkWell(
      onTap: () => _notice(channel),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: layout.px(24),
          vertical: (layout.listRowHeight - layout.listAvatar) / 2,
        ),
        child: Row(
          children: [
            MessageAvatar(
              name: title,
              icon: messageNoticeIcon(channel),
              tone: channel.index,
              size: layout.listAvatar,
            ),
            SizedBox(width: layout.px(20)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UiText(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: layout.px(24),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: layout.px(4)),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: layout.px(20),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: layout.px(18)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                UiText(
                  first.time,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: layout.px(16),
                  ),
                ),
                if (count > 0 || unread) ...[
                  const SizedBox(height: 3),
                  Badge.count(
                    count: count > 0 ? count : 1,
                    largeSize: layout.px(26),
                    backgroundColor: colors.primary,
                    textColor: colors.onPrimary,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<VoidCallback> _menuItem(
    String label,
    IconData icon,
    VoidCallback action,
  ) => PopupMenuItem(
    value: action,
    child: Row(
      children: [
        JovianIcon(icon, size: 20),
        const SizedBox(width: 10),
        Flexible(child: UiText(label)),
      ],
    ),
  );
}

const _menuRadius = BorderRadius.all(Radius.circular(24));

class _InboxMenuPanel extends PopupMenuEntry<VoidCallback> {
  const _InboxMenuPanel({required this.items});

  final List<PopupMenuEntry<VoidCallback>> items;

  @override
  double get height => items.fold(16.0, (height, item) => height + item.height);

  @override
  bool represents(VoidCallback? value) =>
      items.any((item) => item.represents(value));

  @override
  State<_InboxMenuPanel> createState() => _InboxMenuPanelState();
}

class _InboxMenuPanelState extends State<_InboxMenuPanel> {
  @override
  Widget build(BuildContext context) => FrostedGlass(
    borderRadius: _menuRadius,
    tintOpacity: .55,
    child: Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.items,
        ),
      ),
    ),
  );
}
