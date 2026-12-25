import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';

import '../../../ui/theme.dart';
import '../../../ui/uid_copy_button.dart';
import '../../account/view/account_entry_card.dart';
import '../../account/view/permission_style.dart';
import '../../../ui/jovian_icon.dart';
import '../control/social_controller.dart';
import '../model/social.dart';

typedef _Privacy = ({bool discoverable, List<BlockedMember> blocks});

class SocialPrivacyPage extends StatefulWidget {
  const SocialPrivacyPage({super.key, required this.controller});
  final SocialController controller;

  @override
  State<SocialPrivacyPage> createState() => _SocialPrivacyPageState();
}

class _SocialPrivacyPageState extends State<SocialPrivacyPage> {
  late Future<_Privacy> _privacy = widget.controller.privacy();
  bool _saving = false;
  String? _notice;

  Future<void> _change(Future<_Privacy> Function() action) async {
    if (_saving || !widget.controller.isCurrentMember) return;
    setState(() {
      _saving = true;
      _notice = null;
    });
    try {
      final result = await action();
      if (mounted && widget.controller.isCurrentMember)
        setState(() => _privacy = Future.value(result));
    } catch (error) {
      if (mounted)
        setState(() => _notice = describeSocialError(error, '未能保存社交隐私设置，请重试。'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: accountToolbar(context, '社交隐私'),
    body: SafeArea(
      top: false,
      bottom: false,
      child: ListenableBuilder(
        listenable: widget.controller.sessionChanges,
        builder: (context, _) {
          if (!widget.controller.isCurrentMember)
            return const Padding(
              padding: jovianPagePadding,
              child: UiText('当前会话已变更。'),
            );
          return FutureBuilder<_Privacy>(
            future: _privacy,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done)
                return const LinearProgressIndicator();
              final state = snapshot.data;
              if (state == null)
                return ListView(
                  padding: jovianScrollPadding(
                    context,
                    permissionInsets(context),
                  ),
                  children: [
                    const SizedBox(height: 16),
                    const Center(child: UiText('暂时无法加载社交隐私设置。')),
                    const SizedBox(height: 12),
                    TextButton(
                      style: permissionAction(context),
                      onPressed: () => setState(
                        () => _privacy = widget.controller.privacy(),
                      ),
                      child: const UiText('重新加载'),
                    ),
                  ],
                );
              return ListView(
                padding: jovianScrollPadding(
                  context,
                  permissionInsets(context),
                ),
                children: [
                  AccountPanel(
                    child: PermissionSwitch(
                      icon: Icons.person_search_outlined,
                      color: permissionBlue,
                      title: const UiText('允许其他用户找到我'),
                      description: '开启后，其他登录用户可按 UID 找到你。昵称设为公开时，也可按昵称搜索。',

                      value: state.discoverable,
                      onChanged: _saving
                          ? null
                          : (value) => _change(
                              () async => (
                                discoverable: await widget.controller
                                    .setDiscoverability(value),
                                blocks: state.blocks,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AccountPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(17, 16, 17, 13),
                          child: PermissionHeading(
                            '已拉黑用户',
                            Icons.person_off_outlined,
                            permissionRose,
                            count: state.blocks.length,
                          ),
                        ),
                        if (state.blocks.isEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(61, 4, 17, 22),
                            child: UiText(
                              '暂无拉黑用户。',
                              style: permissionHint(context),
                            ),
                          ),
                        for (final (index, item) in state.blocks.indexed) ...[
                          const Divider(
                            indent: 61,
                            endIndent: 17,
                            height: 1,
                            thickness: .7,
                          ),
                          _BlockedRow(
                            index: index,
                            title: item.uid == null
                                ? const UiText('已拉黑用户')
                                : UidCopyButton(uid: item.uid!),
                            trailing: TextButton(
                              style: permissionAction(context),
                              onPressed: _saving
                                  ? null
                                  : () => _change(() async {
                                      await widget.controller.unblock(item.id);
                                      return (
                                        discoverable: state.discoverable,
                                        blocks: state.blocks
                                            .where(
                                              (entry) => entry.id != item.id,
                                            )
                                            .toList(),
                                      );
                                    }),
                              child: const UiText('解除拉黑'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_notice case final message?)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Semantics(
                        liveRegion: true,
                        child: UiText(message),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    ),
  );
}

class _BlockedRow extends StatelessWidget {
  const _BlockedRow({
    required this.index,
    required this.title,
    required this.trailing,
  });
  final int index;
  final Widget title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    const tones = [
      permissionBlue,
      permissionMint,
      permissionGold,
      permissionViolet,
    ];
    final tone = tones[index % tones.length];
    final small = MediaQuery.sizeOf(context).width < 360;
    final stacked =
        MediaQuery.textScalerOf(context).scale(14) > 18 ||
        MediaQuery.sizeOf(context).width < 325;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: small ? 13 : 17, vertical: 9),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: tone.withValues(alpha: .13),
            child: JovianIcon(
              Icons.person_rounded,
              size: 19,
              color: tone,
              outlineColor: tone,
            ),
          ),
          SizedBox(width: small ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Theme(
                  data: theme.copyWith(
                    textTheme: theme.textTheme.copyWith(
                      bodySmall: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: small ? 13 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  child: title,
                ),
                if (stacked) trailing,
              ],
            ),
          ),
          if (!stacked) ...[const SizedBox(width: 5), trailing],
        ],
      ),
    );
  }
}
