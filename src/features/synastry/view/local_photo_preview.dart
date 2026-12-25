import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/reading_glass.dart';
import '../../../ui/interface_language.dart';
import '../model/local_art.dart';

class LocalPhotoPreview extends StatelessWidget {
  const LocalPhotoPreview({
    super.key,
    required this.drawing,
    required this.retake,
    required this.replace,
    required this.remove,
    this.onToggleFrame,
  });
  final LocalDoodle drawing;
  final VoidCallback? retake;
  final VoidCallback replace;
  final VoidCallback remove;
  final VoidCallback? onToggleFrame;

  Widget _action(String label, VoidCallback onTap) =>
      TextButton(style: bareIconStyle, onPressed: onTap, child: UiText(label));

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        width: double.infinity,
        height: (MediaQuery.sizeOf(context).height * .32).clamp(150.0, 278.0),
        child: InteractiveViewer(
          maxScale: 3,
          child: Image.memory(
            drawing.color,
            key: const ValueKey('playful-color-preview'),
            semanticLabel: context.uiLabel('手绘预览'),
            fit: BoxFit.contain,
          ),
        ),
      ),
      const SizedBox(height: popupButtonGap),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: popupButtonGap,
        runSpacing: popupButtonGap,
        children: [
          if (retake != null) _action('重拍', retake!),
          _action('换张照片', replace),
          if (onToggleFrame != null)
            _action(drawing.segmented ? '保留全图' : '恢复主体', onToggleFrame!),
          _action('移除照片', remove),
        ],
      ),
    ],
  );
}

class DrawingProgress extends StatelessWidget {
  const DrawingProgress({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const LinearProgressIndicator(),
      const SizedBox(height: 14),
      Text('正在识别主体、描边和上色…', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 6),
      Text('照片只在本机处理。', style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
