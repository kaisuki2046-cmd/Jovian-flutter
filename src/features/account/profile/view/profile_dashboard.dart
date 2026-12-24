import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../../../../ui/jovian_icon.dart';
import '../../../../ui/tab_glyph.dart';
import '../../../../ui/theme.dart';
import '../../../../ui/uid_copy_button.dart';

import '../../auth/control/account_controller.dart';
import '../../auth/model/session.dart';
import '../../history/view/archived_charts_page.dart';
import '../../history/view/personal_report_page.dart';
import '../../model/account_section.dart';
import '../../view/account_entry_card.dart';
import '../../view/account_section_links.dart';
import '../model/profile_details.dart';
import 'profile_avatar.dart';
import 'profile_editor_page.dart';
import 'profile_local_details.dart';
import 'profile_report_card.dart';

class ProfileDashboard extends StatelessWidget {
  const ProfileDashboard({
    super.key,
    required this.account,
    required this.openSettings,
    this.openSynastryHistory,
    this.openDivinationHistory,
    this.onUpgrade,
  });

  final AccountController account;
  final VoidCallback openSettings;
  final VoidCallback? openSynastryHistory;
  final VoidCallback? openDivinationHistory;
  final VoidCallback? onUpgrade;

  static AppBar toolbar(BuildContext context, VoidCallback openSettings) {
    final actions = jovianTabToolbarActionMetrics(context);
    return jovianTabToolbar(
      context,
      label: '个人中心',
      backgroundColor: Colors.transparent,
      actions: [
        SizedBox(
          width: actions.width,
          child: IconButton(
            tooltip: context.uiLabel('设置'),
            onPressed: openSettings,
            icon: const JovianIcon(Icons.settings_outlined),
            iconSize: actions.iconSize,
          ),
        ),
        SizedBox(width: actions.edge),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: account,
    builder: (context, _) {
      final owner = account.sessionChanging ? null : account.authorizedSession;
      final scope = owner?.scope;
      final auth = account.session;
      final waiting =
          account.sessionChanging || (!account.restored && account.busy);
      final needsAgreement =
          !waiting &&
          auth != null &&
          account.agreementState?.requiredAccepted == false;
      final guest = owner?.kind == AccountKind.guest;
      final member = account.socialMemberId == null ? null : owner;
      final colors = Theme.of(context).colorScheme;
      void open(AccountSection section, Widget Function() page) =>
          AccountSectionLinks.openPage(context, section, page);
      final editProfile = member == null
          ? null
          : () => open(
              AccountSection.profile,
              () => ProfileEditorPage(account: account, member: member),
            );
      final entries = [
        if (editProfile != null)
          AccountEntryCard(
            icon: Icons.person_outline,
            color: const Color(0xff7094d1),
            title: '基础个人资料',
            onTap: editProfile,
          ),
        AccountEntryCard.glyph(
          icon: TabGlyphShape.chart,
          color: const Color(0xff558bec),
          title: '命理档案',
          subtitle: '查看已保存的命盘数据',
          onTap: () => open(
            AccountSection.charts,
            () => ArchivedChartsPage(account: account),
          ),
        ),
        if (openSynastryHistory case final openHistory?)
          AccountEntryCard.glyph(
            icon: TabGlyphShape.match,
            color: const Color(0xffe881a3),
            title: '合盘记录',
            subtitle: '查看已保存的合盘报告',
            onTap: openHistory,
          ),
        if (openDivinationHistory case final openHistory?)
          AccountEntryCard.glyph(
            icon: TabGlyphShape.oracle,
            color: const Color(0xff9271e1),
            title: '算事记录',
            subtitle: '查看过往对话与解读',
            onTap: openHistory,
          ),
      ];
      final size = MediaQuery.sizeOf(context);
      final small = size.width < 360;
      final short = size.height < 780;
      final compact = size.height < 680;
      return Padding(
        padding: EdgeInsets.fromLTRB(
          accountPageInset(context),
          compact ? 8 : (short ? 15 : 23),
          accountPageInset(context),
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ProfileLocalDetails(
                key: ValueKey((account, scope)),
                account: account,
                scope: scope,
                builder: (context, details, edit) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: compact ? 3 : 11,
                  children: [
                    _Identity(
                      avatar: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: SweepGradient(
                            colors: [
                              Color(0xff36b79a),
                              Color(0xff538de1),
                              Color(0xff9269d9),
                              Color(0xffdb80a2),
                              Color(0xffdeaf62),
                              Color(0xff36b79a),
                            ],
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.brightness == Brightness.dark
                                ? colors.surfaceContainerHigh
                                : Colors.white,
                          ),
                          child: ProfileAvatar(
                            account: account,
                            scope: scope,
                            diameter: small ? 69 : 77,
                          ),
                        ),
                      ),
                      name: guest
                          ? context.uiLabel('访客')
                          : owner?.displayName ??
                                context.uiLabel(
                                  waiting || auth != null ? '账号与隐私' : '个人中心',
                                ),
                      uid: owner?.uid,
                      status: waiting
                          ? '正在确认当前账号…'
                          : needsAgreement
                          ? '请先确认最新协议。'
                          : owner == null && auth != null
                          ? '暂时无法确认账号与协议。'
                          : owner == null
                          ? '登录后可查看个人资料。'
                          : guest
                          ? 'UID · 登录后显示'
                          : owner.uid == null
                          ? 'UID 暂不可用'
                          : null,
                      signature: details?.signature,
                      editSignature: edit == null
                          ? null
                          : () => edit(ProfileDetailsTab.signature),
                      openAccount: guest ? onUpgrade : null,
                    ),
                    if (details != null && edit != null)
                      _ProfileTags(
                        details: details,
                        onEdit: () => edit(ProfileDetailsTab.tags),
                      ),
                  ],
                ),
              ),
            ),
            if (needsAgreement)
              FilledButton.tonal(
                onPressed: openSettings,
                child: const UiText('前往设置确认协议'),
              ),
            if (owner != null) ...[
              SizedBox(height: compact ? 10 : (short ? 14 : 19)),
              ProfileReportCard(
                key: ValueKey((account, owner.scope, account.birthRevision)),
                account: account,
                owner: owner,
                onTap: () => open(
                  AccountSection.reports,
                  () => PersonalReportPage(account: account),
                ),
              ),
              SizedBox(height: compact ? 14 : (short ? 19 : 25)),
              AccountEntryGroup(title: '账户与资料', children: entries),
            ],
          ],
        ),
      );
    },
  );
}

class _Identity extends StatelessWidget {
  const _Identity({
    required this.name,
    required this.avatar,
    this.uid,
    this.status,
    this.signature,
    this.editSignature,
    this.openAccount,
  });

  final String name;
  final Widget avatar;
  final String? uid;
  final String? status;
  final String? signature;
  final VoidCallback? editSignature;
  final VoidCallback? openAccount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final publicUid = uid;
    final localSignature = signature;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 79),
      child: Row(
        spacing: MediaQuery.sizeOf(context).width < 360 ? 12 : 17,
        children: [
          avatar,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    name.isEmpty ? context.uiLabel('木星环用户') : name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 24,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (publicUid != null) UidCopyButton(uid: publicUid),
                if (status case final text?)
                  UiText(
                    text,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accountSecondaryColor(context),
                    ),
                  ),
                if (localSignature != null && editSignature != null)
                  Tooltip(
                    message: context.uiLabel('编辑个性签名'),
                    child: InkWell(
                      onTap: editSignature,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4,
                          children: [
                            Flexible(
                              child: Text(
                                localSignature.isEmpty
                                    ? context.uiLabel('添加个性签名')
                                    : localSignature,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize:
                                      MediaQuery.sizeOf(context).width < 360
                                      ? 12.5
                                      : 14,
                                  height: 1.35,
                                  color: accountSecondaryColor(context),
                                ),
                              ),
                            ),
                            JovianIcon(
                              Icons.edit_outlined,
                              size: 14,
                              color: accountSecondaryColor(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (openAccount != null)
            Tooltip(
              message: context.uiLabel('登录或注册账号'),
              child: TextButton(
                onPressed: openAccount,
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  backgroundColor: colors.brightness == Brightness.dark
                      ? colors.surfaceContainerHigh
                      : Colors.white,
                  side: BorderSide(
                    color: colors.brightness == Brightness.dark
                        ? const Color(0x22ffffff)
                        : const Color(0x1c504940),
                  ),
                  shape: const StadiumBorder(),
                  foregroundColor: colors.onSurface,
                ),
                child: const UiText('登录'),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileTags extends StatelessWidget {
  const _ProfileTags({required this.details, required this.onEdit});

  final LocalProfileDetails details;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final tags = ProfileTag.values.where(
      (tag) => details.tags[tag]?.isNotEmpty == true,
    );
    final style = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      minimumSize: const Size(30, 29),
      backgroundColor: dark ? const Color(0xff2b2b2b) : Colors.white,
      foregroundColor: theme.colorScheme.onSurface,
      side: BorderSide(
        color: dark ? const Color(0x22ffffff) : const Color(0x1c504940),
      ),
      textStyle: theme.textTheme.bodySmall?.copyWith(
        fontSize: 13,
        height: 1.32,
        fontWeight: FontWeight.w500,
      ),
      shape: const StadiumBorder(),
    );
    return Wrap(
      spacing: 8,
      runSpacing: 3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final tag in tags)
          Tooltip(
            message: context
                .uiLabel('编辑{tag}标签')
                .replaceFirst('{tag}', context.uiLabel(tag.label)),
            child: TextButton.icon(
              onPressed: onEdit,
              style: style,
              icon: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: switch (tag) {
                    ProfileTag.zodiac => const Color(0xffe881a3),
                    ProfileTag.personality => const Color(0xff9271e1),
                    ProfileTag.interests => const Color(0xff40b7a1),
                  },
                ),
                child: const SizedBox.square(dimension: 6),
              ),
              label: Text(
                details.tags[tag]!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        if (tags.isEmpty)
          TextButton.icon(
            onPressed: onEdit,
            style: style,
            icon: const JovianIcon(Icons.add, size: 15),
            label: const UiText('添加标签'),
          )
        else
          Tooltip(
            message: context.uiLabel('添加标签'),
            child: TextButton(
              onPressed: onEdit,
              style: style.copyWith(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
              ),
              child: const JovianIcon(Icons.add_rounded, size: 17),
            ),
          ),
      ],
    );
  }
}
