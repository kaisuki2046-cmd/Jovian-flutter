import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ui/interface_language.dart';
import '../model/privacy_inventory.dart';

class PrivacyInventoryPage extends StatelessWidget {
  const PrivacyInventoryPage.collection({super.key})
    : title = personalInformationTitle,
      introduction = '按功能列出木星环在您使用相应服务时处理的信息。可在「设置 → 隐私设置」管理资料可见性和 AI 授权。',
      sections = personalInformationInventory;

  const PrivacyInventoryPage.sharing({super.key})
    : title = thirdPartySharingTitle,
      introduction = '以下列出当前功能可能使用的外部服务。标有按部署启用的渠道，仅在相应配置和触发条件成立时处理信息。',
      sections = thirdPartySharingInventory;

  final String title;
  final String introduction;
  final List<InventorySection> sections;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: UiText(title)),
    body: SafeArea(
      top: false,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: sections.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) => index == 0
            ? Text(introduction)
            : _InventoryCard(section: sections[index - 1]),
      ),
    ),
  );
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({required this.section});

  final InventorySection section;

  Future<void> _copyPolicy(BuildContext context, String url) async {
    // Copying leaves the choice of browser and when to visit with the user.
    String notice;
    try {
      await Clipboard.setData(ClipboardData(text: url));
      notice = '已复制政策链接。';
    } on PlatformException {
      notice = '暂时无法复制，可选中文字后复制。';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: UiText(notice)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(section.title, style: text.titleMedium),
            ),
            for (final (label, value) in section.fields) ...[
              const SizedBox(height: 10),
              Text(label, style: text.labelLarge),
              Text(value),
            ],
            if (section.policyUrl case final String url) ...[
              const SizedBox(height: 10),
              Text('第三方隐私政策', style: text.labelLarge),
              SelectableText(url),
              TextButton.icon(
                onPressed: () => _copyPolicy(context, url),
                icon: const Icon(Icons.copy_outlined, size: 18),
                label: const UiText('复制政策链接'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
