import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../requests/object_doodle.dart';

class ObjectDoodlePanel extends StatefulWidget {
  const ObjectDoodlePanel({
    super.key,
    required this.photo,
    required this.session,
  });
  final Uint8List photo;
  final DoodleSession session;
  @override
  State<ObjectDoodlePanel> createState() => _DoodlePanelState();
}

class _DoodlePanelState extends State<ObjectDoodlePanel> {
  late Future<ObjectDoodle> drawing = widget.session.load(widget.photo);
  @override
  void didUpdateWidget(ObjectDoodlePanel old) {
    super.didUpdateWidget(old);
    if (!identical(old.photo, widget.photo) || old.session != widget.session)
      drawing = widget.session.load(widget.photo);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<ObjectDoodle>(
      future: drawing,
      builder: (context, result) {
        if (result.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(),
                SizedBox(height: 12),
                UiText('正在把这件好物画成手绘，画好后会自动显示。'),
              ],
            ),
          );
        }
        final art = result.data;
        if (art == null) {
          final error = result.error;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UiText(
                error is DoodleFailure ? error.message : '暂时无法连接手绘服务，请稍后重试。',
              ),
              TextButton.icon(
                onPressed: () => setState(
                  () =>
                      drawing = widget.session.load(widget.photo, retry: true),
                ),
                icon: const JovianIcon(Icons.refresh_rounded),
                label: const UiText('重新生成手绘'),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(art.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ColoredBox(
                color: Colors.white,
                child: Image.memory(
                  art.image,
                  key: const ValueKey('object-doodle'),
                  height: 220,
                  fit: BoxFit.contain,
                  semanticLabel: art.title,
                  errorBuilder: (_, error, stack) => const Padding(
                    padding: EdgeInsets.all(16),
                    child: UiText('手绘暂时无法显示。'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${art.setup}\n${art.punch}',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
          ],
        );
      },
    );
  }
}
