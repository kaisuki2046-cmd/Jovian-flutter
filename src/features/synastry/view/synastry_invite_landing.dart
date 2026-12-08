import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Public HTTPS fallback. The integration host maps the verified invite URL here.
class SynastryInviteLanding extends StatefulWidget {
  const SynastryInviteLanding({
    super.key,
    required this.invite,
    required this.openApp,
    this.install,
    this.iosInstall,
    this.openInstall,
  });

  final Uri invite;
  final Future<void> Function(Uri invite) openApp;
  final Uri? install;
  final Uri? iosInstall;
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
  Widget build(BuildContext context) {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final android = defaultTargetPlatform == TargetPlatform.android;
    final installLinks = [
      if (widget.install case final url? when !ios)
        (url, android ? '下载木星环' : '下载 Android 版'),
      if (widget.iosInstall case final url? when !android) (url, '安装 iOS 版'),
    ];
    return Scaffold(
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
                Text(
                  ios
                      ? '如果链接停在网页，可以用 Safari 打开，或复制后在木星环的邀请记录中粘贴。'
                      : '请用手机版木星环打开邀请。若微信或 QQ 内无法打开，可以从右上角菜单用系统浏览器打开。',
                ),
                const SizedBox(height: 16),
                // Safari can keep a link to this same page in the browser.
                if (!ios)
                  FilledButton(onPressed: _open, child: const Text('打开木星环')),
                if (ios && widget.iosInstall == null)
                  const Text('iOS 安装入口暂未开放。'),
                if (widget.openInstall case final open?)
                  for (final (url, label) in installLinks)
                    OutlinedButton(
                      onPressed: () async {
                        try {
                          await open(url);
                        } catch (_) {
                          if (mounted) setState(() => _status = '暂时无法打开安装入口。');
                        }
                      },
                      child: Text(label),
                    ),
                TextButton(onPressed: _copy, child: const Text('复制邀请链接')),
                if (!ios) const Text('安装后可重新打开此链接，或在木星环的合盘邀请记录中粘贴。'),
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
}
