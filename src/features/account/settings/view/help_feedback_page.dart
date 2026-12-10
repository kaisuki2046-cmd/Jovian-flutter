import 'package:material_ui/material_ui.dart';

import '../../../../shared/http/json_client.dart';
import '../../../../ui/interface_language.dart';
import '../../auth/control/account_controller.dart';
import '../model/support_feedback.dart';

class HelpFeedbackPage extends StatelessWidget {
  const HelpFeedbackPage({super.key, required this.account});

  final AccountController account;

  static const _questions = [
    (
      '忘记密码怎么办？',
      '在登录页选择「忘记密码」，使用已绑定手机号或已验证的注册邮箱找回。免码注册的邮箱目前仅用于密码登录。免码注册的手机号完成短信绑定后可用于找回。',
    ),
    (
      '在哪里看以前的报告？',
      '在个人中心的「我的报告」查看已存档的命理、运势和合盘报告。游客可在支持的结果页选择「注册并保留」，勾选要带入账号的报告。',
    ),
    (
      '怎么管理 AI 数据授权？',
      '打开「设置 → 隐私设置」，按功能调整 AI 数据共享授权。撤回后，该用途的新云端请求会停止，已保存的报告仍可查看。',
    ),
    (
      '怎么举报社交用户或 AI 内容？',
      '遇到社交问题，可在对方主页的菜单提交举报。发现 AI 内容问题，可在下方选择「AI 内容投诉」，注明涉及的功能、生成时间和有问题的段落。',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const UiText('帮助与反馈')),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          UiText('常见问题', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (question, answer) in _questions)
                  ExpansionTile(
                    title: UiText(question),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedAlignment: AlignmentDirectional.centerStart,
                    children: [UiText(answer)],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          UiText('提交反馈', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: account,
            builder: (context, _) {
              final scope = account.authorizedSession?.scope;
              if (scope == null || account.sessionChanging) {
                return const UiText('登录或进入游客体验后可提交反馈。');
              }
              // Key the draft by identity so it cannot follow an account switch.
              return _FeedbackForm(
                key: ValueKey(scope),
                submit: (kind, detail) =>
                    account.sendFeedback(scope, kind, detail),
              );
            },
          ),
        ],
      ),
    ),
  );
}

class _FeedbackForm extends StatefulWidget {
  const _FeedbackForm({super.key, required this.submit});

  final Future<String> Function(SupportFeedbackKind, String) submit;

  @override
  State<_FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<_FeedbackForm> {
  final _form = GlobalKey<FormState>();
  final _detail = TextEditingController();
  var _kind = SupportFeedbackKind.problem;
  var _sending = false;
  String? _notice;
  String? _receipt;

  Future<void> _send() async {
    if (_sending || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _notice = null;
      _receipt = null;
    });
    try {
      final receipt = await widget.submit(_kind, _detail.text.trim());
      if (!mounted) return;
      _detail.clear();
      setState(() => _receipt = receipt);
    } on JsonRequestError catch (error) {
      if (!mounted) return;
      setState(
        () => _notice = switch (error.status) {
          401 || 428 => '请重新登录或确认协议后重试。',
          429 => '反馈提交过于频繁，请稍后再试。',
          _ => '暂时无法提交反馈，请重试。',
        },
      );
    } catch (_) {
      if (mounted) setState(() => _notice = '暂时无法提交反馈，请重试。');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<SupportFeedbackKind>(
              initialValue: _kind,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.uiLabel('反馈类型')),
              items: [
                for (final kind in SupportFeedbackKind.values)
                  DropdownMenuItem(value: kind, child: UiText(kind.label)),
              ],
              onChanged: _sending ? null : (kind) => _kind = kind!,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _detail,
              readOnly: _sending,
              minLines: 4,
              maxLines: 7,
              maxLength: supportFeedbackMaxLength,
              decoration: InputDecoration(
                labelText: context.uiLabel('问题或建议'),
                hintText: context.uiLabel('请描述发生了什么，可附上复现步骤。'),
              ),
              validator: (value) {
                final detail = value?.trim() ?? '';
                if (detail.isEmpty) return context.uiLabel('请输入反馈内容。');
                if (detail.runes.length > supportFeedbackMaxLength) {
                  return context.uiLabel('反馈内容最多 600 字。');
                }
                return null;
              },
            ),
            const UiText('请勿填写密码、验证码、证件号码或他人隐私。'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _sending ? null : _send,
              child: UiText(_sending ? '正在提交…' : '提交反馈'),
            ),
            if (_notice case final notice?)
              Semantics(liveRegion: true, child: UiText(notice)),
            if (_receipt case final receipt?)
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const UiText('反馈已提交，回执编号如下。'),
                    SelectableText(receipt),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }
}
