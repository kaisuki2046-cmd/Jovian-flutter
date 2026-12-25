import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/popup_close_button.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/reading_glass.dart';
import '../../../ui/report_glass_surface.dart';
import '../../account/account.dart' show AccountController;
import '../../fortune/model/fortune_daily_note_archive.dart';
import '../../fortune/model/fortune_note_content.dart';
import '../../fortune/view/fortune_widget_deck.dart';
import '../../social/social.dart' show showFortuneStatusEditor;

part 'destiny_widget_preview.dart';

class DestinyWidgetButton extends StatelessWidget {
  const DestinyWidgetButton({super.key, required this.note, this.account});

  final AccountController? account;

  final FortuneDailyNote note;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final colors = Theme.of(context).colorScheme;
      final compact = bounds.maxWidth < 330;
      final fontSize = compact ? 13.0 : (bounds.maxWidth < 354 ? 14.0 : 15.0);

      Widget action(Key key, IconData icon, String label, VoidCallback onTap) =>
          Expanded(
            child: ReportGlassSurface(
              key: key,
              translucent: true,
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: onTap,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 54),
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 6 : 8,
                      vertical: 10,
                    ),
                    child: Row(
                      spacing: 2,
                      children: [
                        Icon(
                          icon,
                          size: compact ? 16 : 20,
                          color: colors.onSurface,
                        ),
                        Expanded(
                          child: UiText(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontSize,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: compact ? 16 : 20,
                          color: colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

      return IntrinsicHeight(
        child: Row(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            action(
              const ValueKey('destiny-set-status'),
              Icons.auto_awesome_outlined,
              '设为状态',
              () => showFortuneStatusEditor(context, note, account),
            ),
            action(
              const ValueKey('destiny-widget-setup'),
              Icons.add_to_home_screen_rounded,
              '添加桌面小组件',
              () => showFortuneWidgetSetup(context, note),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showFortuneWidgetSetup(
  BuildContext context,
  FortuneDailyNote note,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 460),
  backgroundColor: Theme.of(context).colorScheme.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (_) => _WidgetSetup(note: note),
);

class _WidgetSetup extends StatefulWidget {
  const _WidgetSetup({required this.note});
  final FortuneDailyNote note;

  @override
  State<_WidgetSetup> createState() => _WidgetSetupState();
}

class _WidgetSetupState extends State<_WidgetSetup>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('jovian/note_widget');
  bool _busy = false;
  bool _requested = false;
  bool _guide = false;
  bool _apple = defaultTargetPlatform == TargetPlatform.iOS;

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  String? _status;

  @override
  void initState() {
    super.initState();
    if (_android) {
      WidgetsBinding.instance.addObserver(this);
      _checkStatus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkStatus();
  }

  Future<void> _checkStatus() async {
    String? status;
    try {
      status = await _channel.invokeMethod<String>('status');
    } on MissingPluginException {
      status = 'unknown';
    } on PlatformException {
      status = 'unknown';
    }
    if (!mounted) return;
    setState(() {
      _status = status;
      if (status == 'added') _requested = false;
    });
  }

  String get _hint => switch (_status) {
    'added' => '已检测到桌面便签，轻点可换一张。',
    'missing' => '系统暂未列出便签。请确认在主空间打开木星环，重启手机后再检查。',
    'manual' => '系统已识别便签，请从桌面的小组件列表添加。',
    'ready' => '系统已识别“木星环 · 每日便签”，可直接请求添加。',
    'unknown' => '暂时无法读取系统组件列表，可尝试手动添加。',
    _ => '轻点便签换一张，四张便签每小时轮换',
  };

  Future<void> _add() async {
    if (_busy) return;
    if (!_android || _status == 'manual') {
      setState(() => _guide = true);
      return;
    }
    setState(() => _busy = true);
    var requested = false;
    try {
      requested = await _channel.invokeMethod<bool>('requestPin') ?? false;
    } on MissingPluginException {
      // The system widget gallery is available even without the pinning API.
    } on PlatformException {
      // Some launchers advertise pinning but reject the request.
    }
    if (!mounted) return;
    setState(() {
      _requested = requested;
      _guide = !requested;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? const Color(0xffafcef5) : const Color(0xff375e8a);
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final previewWidth = math.min(
            constraints.maxWidth - 56,
            ((constraints.maxHeight - 242) / _DesktopPreview.aspect).clamp(
              160.0,
              307.0,
            ),
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 9, 0, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurface.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 34),
                      child: UiText(
                        _guide ? '添加步骤' : '桌面小组件',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: PopupCloseButton(
                        tooltip: context.uiLabel('关闭'),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      if (_guide)
                        _WidgetGuide(
                          apple: _apple,
                          onSelect: (apple) => setState(() => _apple = apple),
                        )
                      else ...[
                        SizedBox(
                          width: previewWidth,
                          child: _DesktopPreview(note: widget.note),
                        ),
                        const SizedBox(height: 16),
                        UiText(
                          _requested ? '请在系统弹窗中确认添加' : _hint,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (_guide && _android) ...[
                        UiText(_hint, textAlign: TextAlign.center),
                        TextButton(
                          onPressed: _checkStatus,
                          child: const UiText('重新检查'),
                        ),
                      ],
                      FilledButton(
                        key: const ValueKey('note-widget-primary'),
                        onPressed: _busy
                            ? null
                            : _guide
                            ? () => setState(() => _guide = false)
                            : _add,
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: dark
                              ? const Color(0xff172836)
                              : Colors.white,
                          shape: const StadiumBorder(),
                          minimumSize: const Size(double.infinity, 48),
                          textStyle: theme.textTheme.labelLarge?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ).copyWith(backgroundBuilder: useParentGlass),
                        child: UiText(
                          _guide
                              ? '返回预览'
                              : _requested
                              ? '再次请求添加'
                              : _status == 'manual'
                              ? '查看手动添加步骤'
                              : _status == 'added'
                              ? '再添加一个'
                              : '添加到桌面',
                        ),
                      ),
                      if (!_guide && _android && _status != 'manual')
                        TextButton(
                          onPressed: () => setState(() => _guide = true),
                          child: UiText(
                            _requested ? '没有弹窗？查看手动添加步骤' : '找不到小组件？查看添加步骤',
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WidgetGuide extends StatelessWidget {
  const _WidgetGuide({required this.apple, required this.onSelect});
  final bool apple;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = apple
        ? const [
            '在 iPhone 主屏幕长按空白处，轻点“编辑”或左上角的加号。',
            '选择“添加小组件”，搜索“木星环”。',
            '选择“每日便签”，轻点“添加小组件”，放到喜欢的位置。',
          ]
        : const [
            '回到手机桌面，长按空白处或双指捏合。',
            '打开“小组件”或“桌面插件”，进入“全部”或“安卓小部件”。',
            '在应用列表找到“木星环（测试）”，长按“木星环 · 每日便签”拖到桌面，留出 2×2 格，可再拉大。',
            '只看到推荐卡片？小米可找“安卓小部件”，华为可在“服务卡片”底部找“窗口小工具”。',
          ];
    return Column(
      children: [
        if (kIsWeb) ...[
          const UiText('当前为桌面模拟。请在手机安装新版木星环后添加。', textAlign: TextAlign.center),
          const SizedBox(height: 14),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: UiText('安卓手机')),
              ButtonSegment(value: true, label: Text('iPhone')),
            ],
            selected: {apple},
            onSelectionChanged: (values) => onSelect(values.single),
            showSelectedIcon: false,
          ),
        ],
        for (final (i, step) in steps.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  foregroundColor: theme.colorScheme.onSecondaryContainer,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: UiText(step, style: theme.textTheme.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}
