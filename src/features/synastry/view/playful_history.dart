import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/reading_theme.dart';
import '../model/playful_archive.dart';
import '../model/playful_rarity.dart';
import '../model/synastry_object.dart';
import 'playful_report.dart';
import 'playful_result.dart';
import 'synastry_object_stage.dart' show synastryKeepsake;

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
          onIssue: (issue) async {
            await widget.archive.issueBadge(entry.id, issue);
            if (mounted) {
              setState(() {
                _records = widget.archive.read();
              });
            }
          },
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
        if (widget.terms.isEmpty) return true;
        final text =
            '${entry.person} ${entry.name} ${entry.title} ${entry.staffNumber} ${entry.staffRole?.label ?? ''} ${entry.staffDesign.stamp.label} ${entry.staffDesign.palette.label}'
                .toLowerCase();
        return widget.terms.every(text.contains);
      }).toList();
      if (entries.isEmpty)
        return Padding(
          padding: jovianPagePadding,
          child: UiText(widget.terms.isEmpty ? '暂无趣味合盘记录。' : '没有找到匹配的合盘记录。'),
        );
      return ListView.separated(
        padding: jovianScrollPadding(
          context,
          const EdgeInsets.fromLTRB(16, 4, 16, 32),
        ),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: 18),
        itemBuilder: (context, i) {
          final entry = entries[i];
          return _BadgeRecord(
            key: ValueKey(entry.id),
            archive: widget.archive,
            entry: entry,
            onOpen: () => _open(entry),
            onDelete: () => _delete(entry),
          );
        },
      );
    },
  );
}

class _BadgeRecord extends StatelessWidget {
  const _BadgeRecord({
    super.key,
    required this.archive,
    required this.entry,
    required this.onOpen,
    required this.onDelete,
  });

  final PlayfulArchive archive;
  final PlayfulEntry entry;
  final VoidCallback onOpen, onDelete;

  @override
  Widget build(BuildContext context) {
    final role = entry.staffRole;
    final design = entry.staffDesign;
    final date = entry.created
        .toLocal()
        .toIso8601String()
        .substring(0, 16)
        .replaceFirst('T', ' ');
    const ink = Color(0xff594b62);
    const muted = Color(0xff766977);
    return Center(
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Stack(
            children: [
              FittedBox(
                child: MediaQuery.withNoTextScaling(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: PlayfulBadgeBackdrop(palette: design.palette),
                      ),
                      PlayfulStaffBadge(
                        partner: entry.name,
                        portrait: _Artwork(entry: entry, archive: archive),
                        role: role?.label ?? '默契搭子',
                        number: '工号   ${entry.staffNumber}',
                        design: design,
                        footer: role?.footer ?? '默契度 ${entry.score}%',
                      ),
                      // Use the space beside the lanyard, leaving the card face
                      // identical to the issued badge.
                      Positioned(
                        left: 19,
                        top: 13,
                        width: 132,
                        height: 56,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                entry.title,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontFamily: 'JovianSansSC',
                                  fontSize: 18,
                                  height: 1.4,
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                date,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontFamily: 'JovianSansSC',
                                  fontSize: 14,
                                  height: 1.4,
                                  color: muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (archive.temporary(entry.id))
                        const Positioned(
                          left: 215,
                          top: 54,
                          child: UiText(
                            '仅本次可查看',
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: context.uiLabel('删除合盘记录'),
                  icon: const JovianIcon(
                    Icons.delete_outline_rounded,
                    color: muted,
                    size: 19,
                  ),
                  onPressed: onDelete,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Only decode thumbnails for the visible rows.
class _Artwork extends StatefulWidget {
  const _Artwork({required this.entry, required this.archive});
  final PlayfulArchive archive;
  final PlayfulEntry entry;
  @override
  State<_Artwork> createState() => _ArtworkState();
}

class _ArtworkState extends State<_Artwork> {
  late final _png = widget.archive.image(widget.entry.id);
  late final _analysis = _png.then(analyzeDrawing);

  @override
  Widget build(BuildContext context) {
    final fallback = synastryKeepsake(
      SynastryObject(name: widget.entry.name).illustration,
    );
    if (widget.entry.seed == null) return fallback;
    return FutureBuilder<Uint8List>(
      future: _png,
      builder: (_, snap) => snap.hasData
          ? PlayfulBadgePortrait(
              analysis: widget.entry.segmented ? _analysis : null,
              image: Image.memory(
                snap.requireData,
                cacheWidth: 256,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => fallback,
              ),
            )
          : snap.hasError
          ? fallback
          : const SizedBox.shrink(),
    );
  }
}
