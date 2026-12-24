import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../../account/account.dart';
import '../control/message_workspace_controller.dart';
import '../control/social_controller.dart';
import '../model/social.dart';
import 'message_components.dart';
import 'message_design.dart';
import 'social_profile.dart';

class MessageContactsDrawer extends StatefulWidget {
  const MessageContactsDrawer({
    super.key,
    required this.workspace,
    required this.controller,
    required this.chatEnabled,
    required this.onFind,
    required this.onChat,
  });

  final MessageWorkspaceController workspace;
  final SocialController? controller;
  final bool chatEnabled;
  final VoidCallback onFind;
  final ValueChanged<MessageConversation> onChat;

  @override
  State<MessageContactsDrawer> createState() => _MessageContactsDrawerState();
}

class _MessageContactsDrawerState extends State<MessageContactsDrawer> {
  final _search = TextEditingController();
  late final _people = widget.controller?.list(SocialList.following);
  String _query = '';
  String? _opening;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _matches(SocialProfile person) =>
      person.name.toLowerCase().contains(_query) ||
      (person.uid != null && 'uid ${person.uid}'.contains(_query));

  bool get _needsMore =>
      _query.isNotEmpty &&
      _people?.error == null &&
      _people?.page?.next != null &&
      !_people!.page!.items.any(_matches);

  // Search only the member's following list. Continue past pages without
  // matches, stopping if the drawer closes or the server repeats a cursor.
  Future<void> _load({bool more = false}) async {
    final people = _people;
    if (people == null || people.loading) return;
    final seen = <String?>{};
    do {
      if (!seen.add(more ? people.page?.next : null)) return;
      await people.load(more: more);
      more = true;
    } while (mounted && _needsMore);
  }

  void _filter(String value) {
    setState(() {
      _query = value.trim().toLowerCase();
      _error = null;
    });
    if (_needsMore) _load(more: true);
  }

  @override
  void dispose() {
    _search.dispose();
    _people?.dispose();
    super.dispose();
  }

  void _leave(VoidCallback action) {
    FocusScope.of(context).unfocus();
    Scaffold.of(context).closeDrawer();
    action();
  }

  Future<void> _contact(SocialProfile person) async {
    final controller = widget.controller;
    if (_opening != null || controller == null || !controller.isCurrentMember)
      return;
    if (!widget.chatEnabled) {
      _leave(
        () => AccountSectionLinks.openPage(
          context,
          AccountSection.socialProfile,
          () => SocialProfilePage(controller: controller, id: person.id),
          profileId: person.id,
        ),
      );
      return;
    }
    setState(() {
      _opening = person.id;
      _error = null;
    });
    try {
      final thread = await controller.openDirectChat(person);
      if (mounted &&
          controller.isCurrentMember &&
          Scaffold.of(context).isDrawerOpen) {
        _leave(() => widget.onChat(thread));
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = describeSocialError(error, '暂时无法发起会话，请重试。'));
      }
    } finally {
      if (mounted) setState(() => _opening = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Drawer(
      width: MessageLayout.of(context).px(459),
      backgroundColor: theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: Column(
          children: [
            MessageSectionHeading(
              '通讯录',
              color: colors.onSurface,
              padding: const EdgeInsets.fromLTRB(20, 12, 10, 8),
              action: IconButton(
                tooltip: context.uiLabel('找用户'),
                onPressed: () => _leave(widget.onFind),
                icon: const JovianIcon(Icons.person_add_alt_1_outlined),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onChanged: _filter,
                decoration: InputDecoration(
                  hintText: context.uiLabel('搜索昵称或 UID'),
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  prefixIcon: const JovianIcon(Icons.search_rounded, size: 20),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: context.uiLabel('清空搜索'),
                          onPressed: () {
                            _search.clear();
                            _filter('');
                          },
                          icon: const JovianIcon(Icons.clear_rounded, size: 18),
                        ),
                  filled: true,
                  fillColor: colors.onSurface.withValues(alpha: .055),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([_people, widget.workspace]),
                builder: (context, _) => _list(colors),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(ColorScheme colors) {
    final people = _people;
    final friends =
        widget.workspace
            .conversations()
            .where(
              (t) =>
                  t.kind == ConversationKind.direct &&
                  widget.workspace.isFriend(t.id) &&
                  (t.title ?? '').toLowerCase().contains(_query),
            )
            .toList()
          ..sort((a, b) => (a.title ?? '').compareTo(b.title ?? ''));
    final contacts = (people?.page?.items ?? const <SocialProfile>[]).where(
      _matches,
    );
    final hasMore = people?.page?.next != null;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        if (_error case final error?) MessageStatus(error),
        for (final person in contacts)
          _row(
            person.id,
            person.displayName?.isNotEmpty == true
                ? person.name
                : context.uiLabel('木星环用户'),
            () => _contact(person),
            uid: person.uid,
            chat: widget.chatEnabled,
          ),
        if (people != null)
          if (people.loading)
            const LinearProgressIndicator(minHeight: 2)
          else if (people.error case final failure?)
            MessageStatus(
              describeSocialError(failure, '暂时无法加载通讯录。'),
              action: TextButton(
                onPressed: () => _load(more: people.retryMore),
                child: const UiText('重试'),
              ),
            )
          else if (hasMore)
            TextButton(
              onPressed: () => _load(more: true),
              child: const UiText('加载更多'),
            )
          else if (_query.isEmpty && contacts.isEmpty)
            const MessageStatus('暂无关注。'),
        if (friends.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
            child: UiText(
              '演示好友',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ),
          for (final thread in friends)
            _row(
              thread.id,
              thread.title ?? '',
              () => _leave(() => widget.onChat(thread)),
              asset: messageDemoAvatar(thread.id),
            ),
        ],
        if (_query.isNotEmpty &&
            contacts.isEmpty &&
            friends.isEmpty &&
            !hasMore &&
            people?.error == null &&
            people?.loading != true)
          const MessageStatus('没有匹配的联系人。'),
      ],
    );
  }

  Widget _row(
    String id,
    String name,
    VoidCallback open, {
    String? uid,
    String? asset,
    bool chat = true,
  }) {
    return ListTile(
      key: ValueKey('contact-$id'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: MessageAvatar(name: name, asset: asset, size: 42),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: uid == null
          ? null
          : Text('UID $uid', maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: _opening == id
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : JovianIcon(
              chat ? Icons.chat_bubble_outline : Icons.chevron_right_rounded,
              semanticLabel: context.uiLabel(chat ? '发私信' : '查看主页'),
              size: 19,
            ),
      onTap: _opening == null ? open : null,
    );
  }
}
