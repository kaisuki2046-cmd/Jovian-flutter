import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/popup_close_button.dart';
import '../../../ui/glass_popup.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/reading_theme.dart';
import '../control/synastry_object_vision.dart';
import '../control/local_capture.dart';
import '../control/local_doodle.dart';
import '../model/local_art.dart';
import '../model/synastry_object.dart';
import 'local_photo_preview.dart';

Future<SynastryTarget?> editSynastryTarget(
  BuildContext context, {
  SynastryTarget? initial,
  PhotoReader pick = pickObjectPhoto,
  Future<LocalCapture> Function(Uint8List)? capture,
}) => showGlassSheet<SynastryTarget>(
  context: context,
  contentPadding: popupHeaderInsets,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: false,
  constraints: const BoxConstraints(maxWidth: jovianPageWidth),
  builder: (_) =>
      ObjectDetailsEditor(initial: initial, pick: pick, capture: capture),
);

class ObjectDetailsEditor extends StatefulWidget {
  const ObjectDetailsEditor({
    super.key,
    this.initial,
    this.pick = pickObjectPhoto,
    this.identify = identifyObject,
    this.capture,
  });
  final SynastryTarget? initial;
  final PhotoReader pick;
  final Future<ObjectGuess> Function(Uint8List bytes) identify;
  final Future<LocalCapture> Function(Uint8List bytes)? capture;
  @override
  State<ObjectDetailsEditor> createState() => _ObjectDetailsEditorState();
}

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
  LocalDoodle? _previousCrop;
  late bool _details = widget.initial != null;
  late String? _suggestedName = _item?.recognizedName;
  String? _notice;
  bool _reading = false;
  bool _picking = false;
  int _job = 0;
  bool get _camera =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    if (_item?.awaitingRecognition == true) {
      _reading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _reading) unawaited(_recognize(_photo!));
      });
    } else if (kIsWeb && !_details && widget.pick == pickObjectPhoto) {
      unawaited(prepareLocalDoodle());
    }
  }

  @override
  void dispose() {
    for (final field in [_name, _color, _material, _brand]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    if (_picking || _reading) return;
    _picking = true;
    try {
      final bytes = await widget.pick(source);
      if (bytes == null ||
          !mounted ||
          ModalRoute.of(context)?.isCurrent != true)
        return;
      Navigator.pop(context, SynastryObject.pending(bytes));
    } catch (_) {
      if (mounted) setState(() => _notice = '无法打开这张照片，请重新选择。');
    } finally {
      _picking = false;
    }
  }

  // The chooser only stages the original image. Recognition begins in the
  // second sheet, opened by the explicit start action on the main page.
  Future<void> _recognize(Uint8List bytes) async {
    final job = ++_job;
    try {
      final result =
          await (widget.capture?.call(bytes) ??
              captureObject(bytes, identify: widget.identify));
      if (!mounted || job != _job) return;
      setState(() {
        _details = true;
        _photo = bytes;
        _previousCrop = null;
        _drawing = result.drawing;
        _suggestedName = result.name.trim().isEmpty
            ? '神秘搭子'
            : result.name.trim();
        _color.text = result.color;
      });
    } catch (error) {
      if (mounted && job == _job) {
        setState(() {
          _photo = null;
          _notice = error is FormatException && error.message.startsWith('转绘资源')
              ? error.message
              : '没能完成转绘，可以重试或手动填写。';
        });
      }
    } finally {
      if (mounted && job == _job) {
        if (_reading) setState(() => _reading = false);
      }
    }
  }

  Future<void> _toggleFrame() async {
    final photo = _photo;
    if (photo == null || _reading) return;
    if (_previousCrop != null) {
      setState(() {
        _drawing = _previousCrop;
        _previousCrop = null;
        _notice = '已恢复主体图。';
      });
      return;
    }
    final job = ++_job;
    setState(() {
      _reading = true;
      _notice = null;
    });
    try {
      final result = await drawLocalDoodle(photo, keepFrame: true);
      if (!mounted || job != _job) return;
      setState(() {
        _previousCrop = _drawing;
        _drawing = result;
        _notice = '已保留原照中的全部内容。';
      });
    } catch (_) {
      if (mounted && job == _job) setState(() => _notice = '全图转绘失败，已保留原来的手绘。');
    } finally {
      if (mounted && job == _job) setState(() => _reading = false);
    }
  }

  void _save() {
    final typed = _name.text.trim();
    final name = typed.isNotEmpty ? typed : _suggestedName ?? '';
    if (name.isEmpty || _reading) return;
    Navigator.pop(
      context,
      SynastryObject(
        name: name,
        acquired: _when,
        color: _color.text.trim(),
        material: _material.text.trim(),
        brand: _brand.text.trim(),
        drawing: _drawing,
        recognizedName: _suggestedName,
        photo: _photo,
      ),
    );
  }

  Future<void> _date() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      barrierColor: popupBarrierColor,
      builder: glassPicker,
      switchToInputEntryModeIcon: const Icon(
        Icons.edit_rounded,
        color: Color(0xff8970c8),
      ),
      switchToCalendarEntryModeIcon: const Icon(
        Icons.calendar_month_outlined,
        color: const Color(0xff4979d7),
      ),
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
      barrierColor: popupBarrierColor,
      builder: glassPicker,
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
      floatingLabelBehavior: name && _suggestedName != null
          ? FloatingLabelBehavior.always
          : FloatingLabelBehavior.auto,
      hintText: name ? _suggestedName : null,
      hintStyle: TextStyle(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .48),
      ),
      counterText: '',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final when = _when;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final close = PopupCloseButton(
      tooltip: context.uiLabel('关闭'),
      onPressed: () => Navigator.pop(context),
    );
    final camera = ListTile(
      leading: const PopupIcon(
        Icons.photo_camera_rounded,
        tone: PopupTone.blue,
      ),
      title: const UiText('拍照识别'),
      onTap: () => _pick(ImageSource.camera),
    );
    final gallery = ListTile(
      leading: const PopupIcon(
        Icons.photo_library_rounded,
        tone: PopupTone.pink,
      ),
      title: const UiText('从相册选择'),
      onTap: () => _pick(ImageSource.gallery),
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  if (_details)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 52),
                      child: UiText(
                        _photo != null ? '识别信息' : '手动填写',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  Align(alignment: Alignment.topRight, child: close),
                ],
              ),
              if (_details) const SizedBox(height: popupButtonGap),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_reading) ...[
                      const DrawingProgress(),
                      const SizedBox(height: popupButtonGap),
                      TextButton(
                        onPressed: () => setState(() {
                          _job++;
                          _reading = false;
                          if (_drawing == null) _photo = null;
                          _details = true;
                        }),
                        child: const UiText('手动填写'),
                      ),
                    ] else ...[
                      if (_notice case final message?)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Semantics(
                            liveRegion: true,
                            child: UiText(message),
                          ),
                        ),
                      if (!_details) ...[
                        if (_camera) camera,
                        gallery,
                        ListTile(
                          leading: const PopupIcon(
                            Icons.edit_rounded,
                            tone: PopupTone.violet,
                          ),
                          title: const UiText('手动填写'),
                          onTap: () => setState(() {
                            _notice = null;
                            _details = true;
                          }),
                        ),
                      ] else ...[
                        if (_drawing case final drawing?)
                          LocalPhotoPreview(
                            drawing: drawing,
                            onToggleFrame:
                                _photo != null &&
                                    (drawing.segmented || _previousCrop != null)
                                ? _toggleFrame
                                : null,
                            retake: _camera
                                ? () => _pick(ImageSource.camera)
                                : null,
                            replace: () => _pick(ImageSource.gallery),
                            remove: () => setState(() {
                              _drawing = null;
                              _suggestedName = null;
                              _photo = null;
                              _previousCrop = null;
                              _notice = null;
                              _color.clear();
                            }),
                          )
                        else
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: popupButtonGap,
                            runSpacing: popupButtonGap,
                            children: [
                              if (_camera)
                                TextButton.icon(
                                  icon: const JovianIcon(
                                    Icons.photo_camera_outlined,
                                  ),
                                  onPressed: () => _pick(ImageSource.camera),
                                  label: const UiText('拍照识别'),
                                ),
                              TextButton.icon(
                                icon: const JovianIcon(
                                  Icons.photo_library_outlined,
                                ),
                                onPressed: () => _pick(ImageSource.gallery),
                                label: const UiText('从相册选择'),
                              ),
                            ],
                          ),
                        const SizedBox(height: 12),
                        _field(
                          _name,
                          _drawing == null ? '给它起个名字' : '给它起个名字（选填）',
                          name: true,
                        ),
                        if (_drawing == null) ...[
                          const SizedBox(height: 16),
                          UiText('获取时间（选填）', style: theme.textTheme.labelLarge),
                          const SizedBox(height: popupButtonGap),
                          Wrap(
                            spacing: popupButtonGap,
                            runSpacing: popupButtonGap,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              TextButton.icon(
                                icon: const JovianIcon(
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
                                  child: Text(
                                    when.toIso8601String().substring(11, 16),
                                  ),
                                ),
                                IconButton(
                                  tooltip: context.uiLabel('清除时间'),
                                  icon: const JovianIcon(Icons.close_rounded),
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
                            onPressed:
                                _reading ||
                                    (value.text.trim().isEmpty &&
                                        _suggestedName == null)
                                ? null
                                : _save,
                            child: UiText(_drawing == null ? '确认物品' : '生成趣味合盘'),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
