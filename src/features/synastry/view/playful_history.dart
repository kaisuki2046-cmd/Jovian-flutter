import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/reading_glass.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/reading_theme.dart';
import '../model/playful_archive.dart';
import '../model/playful_sample.dart';
import 'playful_result.dart';

class PlayfulHistory extends StatefulWidget {
  const PlayfulHistory({
    super.key,
    required this.archive,
    required this.terms,
    required this.confirmDelete,
  });
  final PlayfulArchive archive;
  final List<String> terms;
  final Future<bool?> Function() confirmDelete;
  @override
  State<PlayfulHistory> createState() => _PlayfulHistoryState();
}

class _PlayfulHistoryState extends State<PlayfulHistory> {
  late Future<List<PlayfulEntry>> _records = widget.archive.read();
  bool _opening = false;

  Future<void> _delete(PlayfulEntry entry) async {
    if (await widget.confirmDelete() != true || !mounted) return;
    try {
      await widget.archive.remove(entry.id);
      if (mounted)
        setState(() {
          _records = widget.archive.read();
        });
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: UiText('暂时无法删除合盘记录，请重试。')));
    }
  }

  Future<void> _open(PlayfulEntry entry) async {
    if (_opening) return;
    _opening = true;
    try {
      final png = entry.seed == null
          ? null
          : await widget.archive.image(entry.id);
      if (!mounted) return;
      await Navigator.of(context).push(
        playfulResultRoute(
          context,
          entry,
          fromHistory: true,
          report: entry.score == null ? entry.fullReport(png) : null,
        ),
      );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: UiText('暂时无法读取这份趣味合盘。')));
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<PlayfulEntry>>(
    future: _records,
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return Center(
          child: TextButton(
            onPressed: () => setState(() {
              _records = widget.archive.read();
            }),
            child: const UiText('读取失败，点击重试'),
          ),
        );
      if (!snapshot.hasData)
        return const Center(child: CircularProgressIndicator());
      final entries = snapshot.requireData.where((entry) {
        if (entry.sample != null) return false;
        final text = '${entry.person} ${entry.name} ${entry.title}'
            .toLowerCase();
        return widget.terms.every(text.contains);
      }).toList();
      if (entries.isEmpty)
        return Padding(
          padding: jovianPagePadding,
          child: UiText(widget.terms.isEmpty ? '暂无趣味合盘记录。' : '没有找到匹配的合盘记录。'),
        );
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final entry = entries[i];
          final date = entry.created
              .toLocal()
              .toIso8601String()
              .substring(0, 16)
              .replaceFirst('T', ' ');
          final theme = Theme.of(context);
          return FrostedGlass(
            borderRadius: BorderRadius.circular(22),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _open(entry),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 4, 14),
                  child: Row(
                    children: [
                      _Artwork(
                        key: ValueKey(entry.id),
                        entry: entry,
                        archive: widget.archive,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.name,
                              style: theme.textTheme.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              entry.title,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(date, style: theme.textTheme.bodySmall),
                            if (widget.archive.temporary(entry.id))
                              const UiText('仅本次可查看'),
                          ],
                        ),
                      ),
                      IconButton(
                        style: bareIconStyle,
                        tooltip: context.uiLabel('删除合盘记录'),
                        icon: const JovianIcon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                        onPressed: () => _delete(entry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

// Only decode thumbnails for the visible rows.
class _Artwork extends StatefulWidget {
  const _Artwork({super.key, required this.entry, required this.archive});
  final PlayfulArchive archive;
  final PlayfulEntry entry;
  @override
  State<_Artwork> createState() => _ArtworkState();
}

class _ArtworkState extends State<_Artwork> {
  late final _png = widget.archive.image(widget.entry.id);

  @override
  Widget build(BuildContext context) {
    const fallback = JovianIcon(
      Icons.auto_awesome_rounded,
      color: Color(0xffcb9451),
    );
    final entry = widget.entry;
    return SizedBox.square(
      dimension: 60,
      child: entry.sample != null
          ? Image.asset(playfulSamples[entry.sample!].asset, cacheWidth: 160)
          : entry.seed == null
          ? fallback
          : FutureBuilder<Uint8List>(
              future: _png,
              builder: (_, snap) => snap.hasData
                  ? Image.memory(
                      snap.requireData,
                      cacheWidth: 160,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => fallback,
                    )
                  : fallback,
            ),
    );
  }
}
