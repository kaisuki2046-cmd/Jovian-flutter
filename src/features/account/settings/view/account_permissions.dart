import 'package:material_ui/material_ui.dart';

import '../../../../ui/glass_popup.dart';
import '../../../../ui/interface_language.dart';

import '../../auth/control/account_controller.dart';
import '../../view/account_entry_card.dart';
import '../../view/permission_style.dart';
import '../model/agreements.dart';
import 'agreement_document_page.dart';

class AccountPermissions extends StatelessWidget {
  const AccountPermissions({super.key, required this.account});

  final AccountController account;

  @override
  Widget build(BuildContext context) {
    final catalog = account.catalog;
    final state = account.agreementState;
    if (catalog == null || state == null) return const SizedBox.shrink();
    final scope = account.session?.scope;
    bool isCurrent() =>
        context.mounted &&
        scope != null &&
        !account.sessionChanging &&
        account.session?.scope == scope &&
        identical(account.catalog, catalog);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(17, 16, 17, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PermissionHeading(
                  '隐私与授权',
                  Icons.shield_outlined,
                  permissionMint,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    AgreementLink(document: catalog.terms, compact: true),
                    AgreementLink(document: catalog.privacy, compact: true),
                    AgreementLink(document: catalog.ai, compact: true),
                  ],
                ),
                if (!state.requiredAccepted || !state.allAiGranted)
                  const SizedBox(height: 6),
                if (!state.requiredAccepted)
                  TextButton(
                    style: permissionAction(context),
                    onPressed: account.busy
                        ? null
                        : () async {
                            if (await confirmAccountAgreements(
                                  context,
                                  catalog,
                                ) &&
                                isCurrent()) {
                              await account.acceptRequired(catalog);
                            }
                          },
                    child: const UiText('确认新版登录协议'),
                  ),
                if (state.requiredAccepted && !state.allAiGranted)
                  TextButton(
                    style: permissionAction(context),
                    onPressed: account.busy
                        ? null
                        : () async {
                            if (await _confirmAi(
                                  context,
                                  catalog.ai,
                                  '全部 AI 在线解读',
                                ) &&
                                isCurrent()) {
                              await account.grantAll(catalog.ai);
                            }
                          },
                    child: const UiText('查看告知并授权全部'),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        AccountEntryGroup(
          children: [
            for (final MapEntry(:key, :value) in aiPurposes.entries)
              PermissionSwitch(
                icon: _purposeIcon(key).$1,
                color: _purposeIcon(key).$2,
                title: UiText(value),

                value: state.permissions[key] == true,
                onChanged:
                    account.busy ||
                        (!state.requiredAccepted &&
                            state.permissions[key] != true)
                    ? null
                    : (agreed) async {
                        if (agreed &&
                            !await _confirmAi(context, catalog.ai, value)) {
                          return;
                        }
                        if (isCurrent())
                          await account.choose(catalog.ai, key, agreed);
                      },
              ),
          ],
        ),
      ],
    );
  }

  (IconData, Color) _purposeIcon(String key) => switch (key) {
    'destiny.cloud_interpretation' => (
      Icons.auto_awesome_outlined,
      permissionViolet,
    ),
    'fortune.cloud_interpretation' => (Icons.wb_sunny_outlined, permissionGold),
    'synastry.cloud_interpretation' => (Icons.favorite_outline, permissionRose),
    _ => (Icons.explore_outlined, permissionBlue),
  };
  Future<bool> _confirmAi(
    BuildContext context,
    AgreementDocument document,
    String purpose,
  ) async {
    final purposeLabel = context.uiLabel(purpose);
    return await showDialog<bool>(
          barrierColor: popupBarrierColor,
          context: context,
          builder: (context) => GlassAlert(
            icon: Icons.verified_user_rounded,
            tone: PopupTone.violet,
            scrollable: true,
            title: const UiText('确认 AI 授权'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: popupButtonGap,
              children: [
                Text(
                  context.uiLanguage == InterfaceLanguage.english
                      ? 'Allow $purposeLabel to process the required data. You can revoke this permission at any time.'
                      : '开启后，可为「$purpose」处理所需资料。授权可随时撤回。',
                ),
                AgreementLink(document: document),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const UiText('取消'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const UiText('同意授权'),
              ),
            ],
          ),
        ) ==
        true;
  }
}
