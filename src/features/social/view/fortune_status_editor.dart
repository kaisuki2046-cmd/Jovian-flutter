import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/reading_glass.dart';
import '../../account/account.dart' show AccountController;
import '../../fortune/model/fortune_daily_note_archive.dart';
import '../../fortune/model/fortune_note_content.dart';
import '../control/fortune_status_controller.dart';
import '../model/fortune_status.dart';

Future<void> showFortuneStatusEditor(
  BuildContext context,
  FortuneDailyNote note,
  AccountController? account,
) async {
  final controller = FortuneStatusController(account);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black26,
    elevation: 0,
    showDragHandle: false,
    constraints: const BoxConstraints(maxWidth: 500),
    builder: (_) => _StatusEditor(controller: controller, day: note.date),
  );
}

class _StatusEditor extends StatefulWidget {
  const _StatusEditor({required this.controller, required this.day});
  final FortuneStatusController controller;
  final DateTime day;

  @override
  State<_StatusEditor> createState() => _StatusEditorState();
}

class _StatusEditorState extends State<_StatusEditor> {
  final _selected = <FortuneNoteTopic>{};
  bool _loading = true, _failed = false, _existing = false, _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final saved = await widget.controller.load();
      if (!mounted) return;
      if (!widget.controller.current) return Navigator.pop(context);
      _existing = saved != null;
      _selected.addAll(saved?.topics ?? FortuneNoteTopic.values);
      _failed = false;
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save({bool clear = false}) async {
    final value = clear ? null : FortuneStatus.forDay(widget.day, _selected);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.controller.save(value);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted)
        setState(() {
          _saving = false;
          _error = value?.active == false ? '状态已结束' : '状态未保存，请重试。';
        });
    }
  }

  Widget _option(FortuneNoteTopic topic) {
    final selected = _selected.contains(topic);
    final colors = Theme.of(context).colorScheme;
    final ink = selected ? topic.tone.noteInk : colors.onSurface;
    final icon = switch (topic) {
      FortuneNoteTopic.daily => Icons.directions_walk_rounded,
      FortuneNoteTopic.outfit => Icons.palette_outlined,
      FortuneNoteTopic.wealth => Icons.savings_outlined,
      FortuneNoteTopic.romance => Icons.favorite_border_rounded,
    };
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected
              ? topic.tone.notePaper
              : colors.onSurface.withValues(alpha: .06),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected
                  ? Colors.white
                  : colors.onSurface.withValues(alpha: .18),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('status-${topic.name}'),
            onTap: _saving
                ? null
                : () => setState(() {
                    if (!_selected.remove(topic)) _selected.add(topic);
                  }),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(3, 10, 3, 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Icon(icon, color: ink, size: 22),
                      UiText(
                        topic.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          letterSpacing: 0,
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 5,
                  right: 4,
                  child: Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 14,
                    color: selected ? topic.tone.accent : ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(10, 0, 10, 12),
    child: FrostedGlass(
      borderRadius: BorderRadius.circular(24),
      tintOpacity: .42,
      hasShadow: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_failed)
              TextButton(
                onPressed: () {
                  setState(() => _loading = true);
                  _load();
                },
                child: const UiText('加载失败，请点此重试'),
              )
            else ...[
              UiText(
                widget.controller.preview
                    ? '可多选。访客状态仅在本机可见，今晚到期。'
                    : '可多选。你关注的私聊对象可见，状态今晚到期。',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    for (final topic in FortuneNoteTopic.values) _option(topic),
                  ],
                ),
              ),
              if (_error case final message?)
                UiText(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 16),
              _confirm(context),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _header(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Align(
            alignment: Alignment.centerLeft,
            child: _existing
                ? TextButton(
                    onPressed: _saving ? null : () => _save(clear: true),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.error,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ).copyWith(backgroundBuilder: useParentGlass),
                    child: const UiText('结束状态'),
                  )
                : null,
          ),
        ),
        Expanded(
          flex: 4,
          child: UiText(
            '设为状态',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: context.uiLabel('关闭'),
              onPressed: _saving ? null : () => Navigator.pop(context),
              icon: Icon(
                Icons.close_rounded,
                color: colors.onSurface,
                size: 21,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _confirm(BuildContext context) {
    final ready = !_saving && _selected.isNotEmpty;
    final colors = Theme.of(context).colorScheme;
    const ink = Color(0xff1d2026);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: ready
            ? const [BoxShadow(color: ink, offset: Offset(1, 2))]
            : null,
      ),
      child: FilledButton(
        key: const ValueKey('save-fortune-status'),
        onPressed: ready ? () => _save() : null,
        style: FilledButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: const Color(0xffffe777),
          disabledForegroundColor: colors.onSurface.withValues(alpha: .55),
          disabledBackgroundColor: colors.onSurface.withValues(alpha: .10),
          side: ready
              ? const BorderSide(color: ink, width: 1.5)
              : BorderSide.none,
          shape: const StadiumBorder(),
          minimumSize: const Size(0, 48),
        ).copyWith(backgroundBuilder: useParentGlass),
        child: _saving
            ? SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.onSurface,
                ),
              )
            : const UiText(
                '确定',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
