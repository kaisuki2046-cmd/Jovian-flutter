import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Public HTTPS fallback. The integration host maps the verified invite URL here.
class SynastryInviteLanding extends StatefulWidget {
  const SynastryInviteLanding({
    super.key,
    required this.invite,
    required this.openApp,
    this.install,
    this.openInstall,
  });

  final Uri invite;
  final Future<void> Function(Uri invite) openApp;
  final Uri? install;
  final Future<void> Function(Uri install)? openInstall;

  @override
  State<SynastryInviteLanding> createState() => _SynastryInviteLandingState();
}

class _SynastryInviteLandingState extends State<SynastryInviteLanding> {
  String? _status;

  Future<void> _open() async {
    try {
      await widget.openApp(widget.invite);
    } catch (_) {
      if (mounted) setState(() => _status = '可从浏览器菜单选择在系统浏览器中打开。');
    }
  }

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.invite.toString()));
      if (mounted) setState(() => _status = '已复制邀请链接。');
    } catch (_) {
      if (mounted) setState(() => _status = '请选择页面上的链接并复制。');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('木星环 · 合盘邀请')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Text(
                '你收到一份合盘邀请',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              const Text(
                '请用 Android 版木星环打开邀请。还没安装时可以先下载。若微信或 QQ 内无法打开，请从右上角菜单用系统浏览器打开。',
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _open, child: const Text('打开木星环')),
              if (widget.install case final install?)
                if (widget.openInstall case final open?)
                  OutlinedButton(
                    onPressed: () async {
                      try {
                        await open(install);
                      } catch (_) {
                        if (mounted) setState(() => _status = '暂时无法打开安装入口。');
                      }
                    },
                    child: const Text('下载木星环'),
                  ),
              TextButton(onPressed: _copy, child: const Text('复制邀请链接')),
              const Text('安装后可重新打开此链接，或在木星环的合盘邀请记录中粘贴。'),
              const SizedBox(height: 8),
              SelectableText(widget.invite.toString()),
              if (_status case final status?)
                Semantics(liveRegion: true, child: Text(status)),
            ],
          ),
        ),
      ),
    ),
  );
}
