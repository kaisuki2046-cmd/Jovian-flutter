import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../account/account.dart';
import '../../social/control/social_controller.dart';
import '../../social/model/social.dart';

Future<void> showSynastryInvite(
  BuildContext context, {
  required AccountController? account,
  VoidCallback? openAccount,
}) async {
  final memberId = account?.socialMemberId;
  if (account == null || memberId == null) {
    final login = await showDialog<bool>(
      barrierColor: popupBarrierColor,
      context: context,
      builder: (context) => GlassAlert(
        icon: Icons.favorite_rounded,
        tone: PopupTone.pink,
        title: const UiText('邀请好友合盘'),
        content: const UiText('登录后可向互相关注的好友发送合盘邀请。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const UiText('关闭'),
          ),
          if (openAccount != null)
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const UiText('登录'),
            ),
        ],
      ),
    );
    if (context.mounted && login == true) openAccount?.call();
    return;
  }
  final sent = await showDialog<bool>(
    barrierColor: popupBarrierColor,
    context: context,
    barrierDismissible: false,
    builder: (context) => _SynastryInviteDialog(
      controller: SocialController.forMember(account, memberId),
    ),
  );
  if (context.mounted && sent == true) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: UiText('合盘邀请已发送')));
  }
}

class _SynastryInviteDialog extends StatefulWidget {
  const _SynastryInviteDialog({required this.controller});

  final SocialController controller;

  @override
  State<_SynastryInviteDialog> createState() => _SynastryInviteDialogState();
}

class _SynastryInviteDialogState extends State<_SynastryInviteDialog> {
  late final _people = widget.controller.list(SocialList.following);
  final _nonces = <String, String>{};
  SocialProfile? _recipient;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_people.load());
  }

  @override
  void dispose() {
    _people.dispose();
    super.dispose();
  }

  Future<void> _send(SocialProfile recipient) async {
    final controller = widget.controller;
    if (_sending || !controller.isCurrentMember) return;
    final body = context.uiLabel('邀请你一起合盘。打开木星环的「合盘」页即可开始。');
    final nonce = _nonces.putIfAbsent(recipient.id, newMessageNonce);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final thread = await controller.openDirectChat(recipient);
      if (!mounted || !controller.isCurrentMember) return;
      await controller.sendMessage(thread.id, body: body, nonce: nonce);
      if (mounted && controller.isCurrentMember) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() => _error = describeSocialError(error, '邀请发送失败，请重试。'));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_people, widget.controller.sessionChanges]),
    builder: (context, _) {
      final active = widget.controller.isCurrentMember;
      final friends = [
        for (final person in _people.page?.items ?? <SocialProfile>[])
          if (person.relation.follows && person.relation.followedBy) person,
      ];
      final recipient = friends
          .where((person) => person.id == _recipient?.id)
          .firstOrNull;
      return PopScope(
        canPop: !_sending,
        child: GlassAlert(
          icon: Icons.favorite_rounded,
          tone: PopupTone.pink,
          scrollable: true,
          title: const UiText('邀请好友合盘'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: popupButtonGap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!active)
                const UiText('账号已退出或会话已过期，请重新登录。')
              else ...[
                if (friends.isEmpty && _people.page != null)
                  const UiText('当前列表中没有互相关注的好友。'),
                for (final friend in friends)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const JovianIcon(Icons.person_outline),
                    title: Text(friend.displayName ?? context.uiLabel('木星环用户')),
                    subtitle: friend.uid == null
                        ? null
                        : Text('UID ${friend.uid}'),
                    selected: recipient?.id == friend.id,
                    trailing: recipient?.id == friend.id
                        ? const JovianIcon(Icons.check_rounded)
                        : null,
                    onTap: _sending
                        ? null
                        : () => setState(() {
                            _recipient = friend;
                            _error = null;
                          }),
                  ),
                if (_people.error != null)
                  TextButton(
                    onPressed: () => _people.load(more: _people.retryMore),
                    child: const UiText('加载失败，请点此重试'),
                  )
                else if (_people.page?.next != null)
                  TextButton(
                    onPressed: _people.loading
                        ? null
                        : () => _people.load(more: true),
                    child: const UiText('加载更多'),
                  ),
                if (_people.loading || _sending)
                  const LinearProgressIndicator(),
                if (_error case final message?)
                  Semantics(liveRegion: true, child: UiText(message)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: _sending ? null : () => Navigator.pop(context),
              child: const UiText('取消'),
            ),
            FilledButton(
              onPressed: active && !_sending && recipient != null
                  ? () => _send(recipient)
                  : null,
              child: const UiText('发送邀请'),
            ),
          ],
        ),
      );
    },
  );
}
