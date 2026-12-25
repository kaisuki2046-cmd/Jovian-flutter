import 'package:flutter/services.dart';
import 'glass_popup.dart';
import 'package:material_ui/material_ui.dart';

import 'interface_language.dart';

const _feedbackAddress = 'info@jovianring.com';

Future<void> showContentFeedback(BuildContext context) {
  final english = context.uiLanguage == InterfaceLanguage.english;
  return showDialog<void>(
    barrierColor: popupBarrierColor,
    context: context,
    builder: (dialog) => GlassAlert(
      icon: Icons.feedback_rounded,
      tone: PopupTone.violet,
      scrollable: true,
      title: Text(english ? 'Feedback and reports' : '反馈与举报'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            english
                ? 'Email us the feature, approximate time and issue. Hide names, birth details and private conversations in screenshots.'
                : '请发邮件说明功能名称、出现时间和问题。如附截图，请遮住姓名、出生资料和私人对话。',
          ),
          const SizedBox(height: 12),
          const SelectableText(_feedbackAddress),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: Text(english ? 'Close' : '关闭'),
        ),
        TextButton(
          onPressed: () async {
            try {
              await Clipboard.setData(
                const ClipboardData(text: _feedbackAddress),
              );
            } on PlatformException {
              if (dialog.mounted) {
                ScaffoldMessenger.maybeOf(dialog)?.showSnackBar(
                  SnackBar(
                    content: Text(
                      english
                          ? 'Select the address to copy it.'
                          : '请选中邮箱地址手动复制。',
                    ),
                  ),
                );
              }
              return;
            }
            if (!dialog.mounted) return;
            Navigator.pop(dialog);
            if (context.mounted) {
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                SnackBar(
                  content: Text(english ? 'Email address copied' : '已复制邮箱地址'),
                ),
              );
            }
          },
          child: Text(english ? 'Copy email address' : '复制邮箱地址'),
        ),
      ],
    ),
  );
}

/// Only place this alongside online interpretations, never a local chart.
class InterpretationNotice extends StatelessWidget {
  const InterpretationNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final english = context.uiLanguage == InterfaceLanguage.english;
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          english ? 'May include AI-generated text' : '在线解读可能含 AI 生成内容',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton(
          onPressed: () => showContentFeedback(context),
          child: Text(english ? 'Feedback and reports' : '反馈与举报'),
        ),
      ],
    );
  }
}
