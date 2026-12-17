import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../model/local_art.dart';

class LocalPhotoPreview extends StatelessWidget {
  const LocalPhotoPreview({
    super.key,
    required this.photo,
    required this.drawing,
  });
  final Uint8List photo;
  final LocalDoodle drawing;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xffdbdbe7)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              photo,
              height: 132,
              fit: BoxFit.contain,
              semanticLabel: '原图',
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 9),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 20,
            color: Color(0xff605a69),
          ),
        ),
        Expanded(
          child: Image.memory(
            drawing.png,
            height: 144,
            fit: BoxFit.contain,
            semanticLabel: '本机手绘预览',
          ),
        ),
      ],
    ),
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
      Text('正在本机识别物品、画轮廓…', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 6),
      Text('照片留在这台设备上，断网也能画。', style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
