import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/reading_theme.dart';
import '../control/synastry_object_vision.dart';
import '../control/local_capture.dart';
import '../model/local_art.dart';
import '../model/synastry_object.dart';
import 'local_photo_preview.dart';

Future<SynastryTarget?> editSynastryTarget(
  BuildContext context, {
  SynastryTarget? initial,
}) => showModalBottomSheet<SynastryTarget>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: jovianPageWidth),
  builder: (_) => ObjectDetailsEditor(initial: initial),
);

class ObjectDetailsEditor extends StatefulWidget {
  const ObjectDetailsEditor({
    super.key,
    this.initial,
    this.pick = pickObjectPhoto,
    this.identify = identifyObject,
  });
  final SynastryTarget? initial;
  final PhotoReader pick;
  final Future<ObjectGuess> Function(Uint8List bytes) identify;
  @override
  State<ObjectDetailsEditor> createState() => _ObjectDetailsEditorState();
}

enum _Entry { choose, friend, item, details }

class _ObjectDetailsEditorState extends State<ObjectDetailsEditor> {
  late final _item = switch (widget.initial) {
    SynastryObject item => item,
    _ => null,
  };
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _color = TextEditingController(text: _item?.color);
  late final _material = TextEditingController(text: _item?.material);
  late final _brand = TextEditingController(text: _item?.brand);
  late DateTime? _when = _item?.acquired;
  late Uint8List? _photo = widget.initial?.photo;
  late LocalDoodle? _drawing = _item?.drawing;
  late _Entry _step = switch (widget.initial) {
    null => _Entry.choose,
    SynastryFriend() => _Entry.friend,
    SynastryObject() => _Entry.details,
  };
  String? _notice;
  bool _reading = false;
  int _job = 0;
  bool get _camera =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void dispose() {
    for (final field in [_name, _color, _material, _brand]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _read(ImageSource source) async {
    final job = ++_job;
    setState(() {
      _reading = true;
      _notice = null;
    });
    try {
      final bytes = await widget.pick(source);
      if (bytes == null || !mounted || job != _job) return;
      if (_step == _Entry.friend) {
        setState(() => _photo = bytes);
        return;
      }
      final result = await captureObject(bytes, identify: widget.identify);
      if (!mounted || job != _job) return;
      setState(() {
        _photo = bytes;
        _step = _Entry.details;
        _drawing = result.drawing;
        _name.text = result.name;
        _color.text = result.color;
        _notice = result.name == '神秘搭子'
            ? '没猜到它叫什么。给它起个名字，吐槽会更准。'
            : '手绘好啦。名字猜错了可以直接改。';
      });
    } catch (_) {
      if (mounted && job == _job)
        setState(() {
          _notice = '没看清主角。把一件物品放在画面中央，可以重试或手动填写。';
        });
    } finally {
      if (mounted && job == _job) setState(() => _reading = false);
    }
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty || _reading) return;
    if (_step == _Entry.friend) {
      Navigator.pop(context, SynastryFriend(name: name, photo: _photo));
      return;
    }
    Navigator.pop(
      context,
      SynastryObject(
        name: name,
        acquired: _when,
        color: _color.text.trim(),
        material: _material.text.trim(),
        brand: _brand.text.trim(),
        drawing: _drawing,
        photo: _photo,
      ),
    );
  }

  Future<void> _date() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: now,
      initialDate: _when ?? now,
      helpText: context.uiLabel('获取时间'),
      confirmText: context.uiLabel('确定'),
      cancelText: context.uiLabel('取消'),
    );
    if (value == null || !mounted) return;
    setState(
      () => _when = DateTime(
        value.year,
        value.month,
        value.day,
        _when?.hour ?? 0,
        _when?.minute ?? 0,
      ),
    );
  }

  Future<void> _time() async {
    final old = _when!;
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(old),
      helpText: context.uiLabel('获取时间'),
      confirmText: context.uiLabel('确定'),
      cancelText: context.uiLabel('取消'),
    );
    if (value != null && mounted)
      setState(
        () => _when = DateTime(
          old.year,
          old.month,
          old.day,
          value.hour,
          value.minute,
        ),
      );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool name = false,
  }) => TextField(
    controller: controller,
    maxLength: name ? 36 : 30,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(
      labelText: context.uiLabel(label),
      counterText: '',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final when = _when;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final friend = _step == _Entry.friend;
    final camera = ListTile(
      leading: const Icon(Icons.photo_camera_outlined),
      title: const UiText('拍照识别'),
      onTap: () => _read(ImageSource.camera),
    );
    final gallery = ListTile(
      leading: const Icon(Icons.photo_library_outlined),
      title: const UiText('从相册选择'),
      onTap: () => _read(ImageSource.gallery),
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: UiText(switch (_step) {
                      _Entry.choose => '选择搭子',
                      _Entry.friend => '对方的昵称',
                      _Entry.item => '一件物品',
                      _Entry.details => '好物信息',
                    }, style: theme.textTheme.titleLarge),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: context.uiLabel('关闭'),
                  ),
                ],
              ),
              if (_notice case final message?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Semantics(liveRegion: true, child: UiText(message)),
                ),
              if (_step == _Entry.choose) ...[
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: const UiText('一个人'),
                  subtitle: const UiText('填个昵称就能玩'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => setState(() => _step = _Entry.friend),
                ),
                ListTile(
                  leading: const Icon(Icons.card_giftcard_rounded),
                  title: const UiText('一件物品'),
                  subtitle: const UiText('拍照识别或手动填写'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => setState(() => _step = _Entry.item),
                ),
              ] else if (_reading && !friend) ...[
                const SizedBox(height: 16),
                const DrawingProgress(),
                TextButton(
                  onPressed: () => setState(() {
                    _job++;
                    _reading = false;
                    _step = _Entry.details;
                  }),
                  child: const UiText('手动填写'),
                ),
              ] else if (_step == _Entry.item) ...[
                if (_camera) camera,
                gallery,
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const UiText('手动填写'),
                  onTap: () => setState(() {
                    _notice = null;
                    _step = _Entry.details;
                  }),
                ),
              ] else ...[
                const SizedBox(height: 10),
                if (!friend && _drawing != null && _photo != null) ...[
                  LocalPhotoPreview(photo: _photo!, drawing: _drawing!),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (_camera)
                        TextButton(
                          onPressed: () => _read(ImageSource.camera),
                          child: const Text('重拍'),
                        ),
                      TextButton(
                        onPressed: () => _read(ImageSource.gallery),
                        child: const Text('换张照片'),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _photo = null;
                          _drawing = null;
                          _notice = null;
                        }),
                        child: const UiText('移除照片'),
                      ),
                    ],
                  ),
                ] else if (_photo case final bytes?)
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.memory(
                          bytes,
                          width: 68,
                          height: 68,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setState(() {
                          _photo = null;
                          _notice = null;
                        }),
                        child: const UiText('移除照片'),
                      ),
                    ],
                  )
                else
                  Wrap(
                    spacing: 10,
                    children: [
                      if (!friend && _camera)
                        TextButton.icon(
                          icon: const Icon(Icons.photo_camera_outlined),
                          onPressed: () => _read(ImageSource.camera),
                          label: const UiText('拍照识别'),
                        ),
                      TextButton.icon(
                        icon: const Icon(Icons.photo_library_outlined),
                        onPressed: _reading
                            ? null
                            : () => _read(ImageSource.gallery),
                        label: UiText(friend ? '选择照片' : '从相册选择'),
                      ),
                    ],
                  ),

                const SizedBox(height: 16),
                _field(_name, friend ? '昵称' : '物品名称', name: true),
                if (!friend && _drawing == null) ...[
                  const SizedBox(height: 16),
                  UiText('获取时间（选填）', style: theme.textTheme.labelLarge),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton.icon(
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                        ),
                        onPressed: _date,
                        label: Text(
                          when == null
                              ? context.uiLabel('选择日期')
                              : when.toIso8601String().substring(0, 10),
                        ),
                      ),
                      if (when != null) ...[
                        TextButton(
                          onPressed: _time,
                          child: Text(when.toIso8601String().substring(11, 16)),
                        ),
                        IconButton(
                          tooltip: context.uiLabel('清除时间'),
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() => _when = null),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  _field(_color, '颜色（选填）'),
                  const SizedBox(height: 14),
                  _field(_material, '材质（选填）'),
                  const SizedBox(height: 14),
                  _field(_brand, '品牌（选填）'),
                ],
                const SizedBox(height: 18),
                ValueListenableBuilder(
                  valueListenable: _name,
                  builder: (_, value, _) => FilledButton(
                    onPressed: _reading || value.text.trim().isEmpty
                        ? null
                        : _save,
                    child: UiText(
                      friend
                          ? '确认'
                          : _drawing == null
                          ? '确认物品'
                          : '生成趣味合盘',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
