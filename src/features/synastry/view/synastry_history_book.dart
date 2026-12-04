import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../account/history/model/report_history.dart';
import '../control/synastry_book_photo.dart';
import '../model/synastry_book_art.dart';
import '../model/synastry_relationship.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;
import 'synastry_report_transition.dart';

enum _BookAction { photo, restore, favorite, delete }

class SynastryHistoryBook extends StatefulWidget {
  const SynastryHistoryBook({
    super.key,
    required this.entry,
    required this.edition,
    required this.position,
    required this.scope,
    required this.isCurrent,
    required this.hidden,
    required this.onRead,
    required this.favorite,
    required this.onFavorite,
    required this.onDelete,
    this.firstPortrait,
    this.secondPortrait,
  });

  final ReportEntry entry;
  final SynastryEdition? edition;
  final int position;
  final String scope;
  final bool Function() isCurrent;
  final bool hidden;
  final ValueChanged<SynastryArchiveCardFlight?> onRead;
  final bool favorite;
  final Future<void> Function() onFavorite;
  final Future<void> Function() onDelete;
  final ImageProvider? firstPortrait;
  final ImageProvider? secondPortrait;

  @override
  State<SynastryHistoryBook> createState() => _SynastryHistoryBookState();
}

class _SynastryHistoryBookState extends State<SynastryHistoryBook> {
  late Future<Map<SynastryBookArt, Uint8List?>> _photos = _readPhotos();
  var _editing = false;

  Future<Map<SynastryBookArt, Uint8List?>> _readPhotos() async {
    final store = SynastryBookArtStore(widget.scope);
    final id = widget.entry.id;
    final results = await Future.wait([
      for (final part in SynastryBookArt.values)
        store.read(id, part).onError((_, _) => null),
    ]);
    return Map.fromIterables(SynastryBookArt.values, results);
  }

  @override
  void didUpdateWidget(covariant SynastryHistoryBook oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.scope, oldWidget.entry.id) !=
        (widget.scope, widget.entry.id)) {
      _photos = _readPhotos();
    }
  }

  Future<void> _edit(_BookAction action) async {
    if (_editing || !widget.isCurrent()) return;
    final scope = widget.scope;
    final id = widget.entry.id;
    final stillCurrent = widget.isCurrent;
    bool current() =>
        mounted &&
        widget.scope == scope &&
        widget.entry.id == id &&
        stillCurrent();
    setState(() => _editing = true);
    try {
      if (action == _BookAction.favorite) {
        await widget.onFavorite();
        return;
      }
      if (action == _BookAction.delete) {
        await widget.onDelete();
        return;
      }
      final photo = action == _BookAction.restore
          ? null
          : await pickSynastryBookPhoto(fullCover: true);
      if (photo == null && action != _BookAction.restore) return;
      final saved = await SynastryBookArtStore(
        scope,
      ).save(id, SynastryBookArt.cover, photo, isCurrent: current);
      if (saved && current()) setState(() => _photos = _readPhotos());
    } catch (_) {
      if (current()) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: UiText('无法更换封面，请试试其他图片。')));
      }
    } finally {
      if (mounted) setState(() => _editing = false);
    }
  }

  Rect? _bounds() {
    final box = mounted ? context.findRenderObject() : null;
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return Rect.fromPoints(
      box.localToGlobal(Offset.zero),
      box.localToGlobal(box.size.bottomRight(Offset.zero)),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _photos,
    builder: (context, snapshot) {
      final dark = Theme.of(context).brightness == Brightness.dark;
      final colors = Theme.of(context).colorScheme;
      final art = widget.isCurrent() ? snapshot.data : null;
      final cover = art?[SynastryBookArt.cover];
      ImageProvider? portrait(SynastryBookArt part, ImageProvider? fallback) {
        final photo = art?[part];
        return photo == null ? fallback : MemoryImage(photo);
      }

      final paper = _BookBinding.forPosition(widget.position, dark);
      final actionsEnabled = !_editing && widget.isCurrent();
      final actionInk = cover == null ? paper.ink : Colors.white;
      final favoriteInk = dark || cover != null
          ? const Color(0xffffd366)
          : const Color(0xffd49b1f);
      final favoriteLabel = widget.favorite ? '取消收藏' : '收藏合盘记录';
      Widget actionIcon(IconData icon, Color color) => DecoratedBox(
        decoration: BoxDecoration(
          color: cover == null ? Colors.transparent : const Color(0x66000000),
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Icon(icon, color: color, size: 19),
        ),
      );

      final face = _BookFace(
        title: widget.entry.title,
        edition: widget.edition,
        ink: paper.ink,
        cover: cover,
        first: portrait(SynastryBookArt.first, widget.firstPortrait),
        second: portrait(SynastryBookArt.second, widget.secondPortrait),
      );
      return ExcludeSemantics(
        excluding: widget.hidden,
        child: Opacity(
          opacity: widget.hidden ? 0 : 1,
          child: CustomPaint(
            painter: paper,
            child: Material(
              type: MaterialType.transparency,
              borderRadius: BorderRadius.circular(7),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  InkWell(
                    onTap: () {
                      final start = synastryReduceMotion(context)
                          ? null
                          : _bounds();
                      widget.onRead(
                        start == null
                            ? null
                            : SynastryArchiveCardFlight(
                                bounds: () => _bounds() ?? start,
                                background: paper,
                                preview: face,
                              ),
                      );
                    },
                    child: face,
                  ),
                  PositionedDirectional(
                    top: 1,
                    start: 2,
                    end: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: SizedBox(
                            width: 36,
                            height: 44,
                            child: IconButton(
                              isSelected: widget.favorite,
                              tooltip: context.uiLabel(favoriteLabel),
                              padding: EdgeInsets.zero,
                              onPressed: actionsEnabled
                                  ? () => _edit(_BookAction.favorite)
                                  : null,
                              icon: actionIcon(
                                widget.favorite
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                widget.favorite ? favoriteInk : actionInk,
                              ),
                            ),
                          ),
                        ),
                        Flexible(
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: PopupMenuButton<_BookAction>(
                              enabled: actionsEnabled,
                              tooltip: context.uiLabel('合盘记录选项'),
                              color: colors.surface,
                              padding: EdgeInsets.zero,
                              icon: actionIcon(
                                Icons.more_horiz_rounded,
                                actionInk,
                              ),
                              onSelected: _edit,
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: _BookAction.photo,
                                  child: UiText('选择封面照片'),
                                ),
                                if (cover != null)
                                  const PopupMenuItem(
                                    value: _BookAction.restore,
                                    child: UiText('恢复默认封面'),
                                  ),
                                PopupMenuItem(
                                  value: _BookAction.favorite,
                                  child: UiText(favoriteLabel),
                                ),
                                const PopupMenuItem(
                                  value: _BookAction.delete,
                                  child: UiText('删除合盘记录'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _BookFace extends StatelessWidget {
  const _BookFace({
    required this.title,
    required this.edition,
    required this.ink,
    required this.cover,
    required this.first,
    required this.second,
  });

  final String title;
  final SynastryEdition? edition;
  final Color ink;
  final Uint8List? cover;
  final ImageProvider? first;
  final ImageProvider? second;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final pair = edition?.pairFromArchiveTitle(title);
    final split = pair?.indexOf(' & ') ?? -1;
    final a = split < 0 ? null : pair!.substring(0, split);
    final b = split < 0 ? null : pair!.substring(split + 3);
    final name =
        pair ?? (edition == null ? title : context.uiLabel(edition!.label));
    if (cover case final image?) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(10, 1, 2, 5),
        child: ClipRRect(
          borderRadius: const BorderRadius.horizontal(
            right: Radius.circular(6),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(
                image,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(6, 18, 6, 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xbf000000)],
                    ),
                  ),
                  child: _bookTitle(name, theme, Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 39, 13, 21),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, bounds) {
                final diameter = ((bounds.maxWidth - 8) / 2).clamp(
                  0.0,
                  bounds.maxHeight.clamp(0.0, 60.0),
                );
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    _BookPortrait(
                      ink: ink,
                      diameter: diameter,
                      name: a,
                      photo: first,
                    ),
                    _BookPortrait(
                      ink: ink,
                      diameter: diameter,
                      name: b,
                      photo: second,
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          _bookTitle(name, theme, ink),
        ],
      ),
    );
  }
}

Widget _bookTitle(String name, TextTheme theme, Color ink) => Text(
  name,
  textAlign: TextAlign.center,
  maxLines: 2,
  overflow: TextOverflow.ellipsis,
  style: theme.titleSmall?.copyWith(
    color: ink,
    fontWeight: FontWeight.w700,
    height: 1.25,
  ),
);

class _BookPortrait extends StatelessWidget {
  const _BookPortrait({
    required this.ink,
    required this.diameter,
    this.name,
    this.photo,
  });

  final Color ink;
  final double diameter;
  final String? name;
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) {
    final name = this.name?.trim();
    final known =
        name != null && name.isNotEmpty && name != 'A 方' && name != 'B 方';
    final image = photo;
    return SizedBox.square(
      dimension: diameter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ink.withValues(alpha: .08),
          border: Border.all(color: ink.withValues(alpha: .20)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: ClipOval(
            child: image != null
                ? Image(
                    image: image,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  )
                : Center(
                    child: known
                        ? Text(
                            name.characters.first,
                            maxLines: 1,
                            style: TextStyle(
                              color: ink,
                              fontSize: diameter * .35,
                            ),
                          )
                        : Icon(
                            Icons.person_rounded,
                            color: ink.withValues(alpha: .56),
                            size: diameter * .55,
                          ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _BookBinding extends CustomPainter {
  const _BookBinding(this.cover, this.ink);

  factory _BookBinding.forPosition(int position, bool dark) {
    const palette = [
      Color(0xffd2dbef),
      Color(0xffecd9c3),
      Color(0xffd8cfe5),
      Color(0xffa6bdb3),
      Color(0xffe9bdba),
      Color(0xff45637b),
    ];
    final tint = palette[position % palette.length];
    return _BookBinding(
      dark ? Color.lerp(tint, const Color(0xff25232b), .62)! : tint,
      dark || tint.computeLuminance() < .23
          ? const Color(0xfffaf2e9)
          : const Color(0xff39333a),
    );
  }

  final Color cover;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const rounding = BorderRadius.horizontal(
      left: Radius.circular(3),
      right: Radius.circular(7),
    );
    final shape = rounding.toRRect(rect.deflate(.5));
    canvas.drawShadow(
      Path()..addRRect(shape),
      const Color(0x5c292023),
      4,
      true,
    );
    final pages = rounding.toRRect(
      Rect.fromLTRB(2, 2, size.width - 1, size.height - 1),
    );
    canvas.drawRRect(
      pages,
      Paint()..color = Color.lerp(cover, const Color(0xfffaf4e8), .80)!,
    );
    final face = rounding.toRRect(
      Rect.fromLTRB(.5, .5, size.width - 1.5, size.height - 5),
    );
    canvas.drawRRect(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(cover, Colors.white, .07)!, cover],
        ).createShader(rect),
    );
    final ridge = Paint()..color = Colors.black.withValues(alpha: .12);
    canvas.drawLine(const Offset(8, 2), Offset(8, size.height - 4), ridge);
    final seam = Paint()..color = Colors.white.withValues(alpha: .27);
    canvas.drawLine(const Offset(9, 2), Offset(9, size.height - 5), seam);
    final edge = Paint()..color = Colors.black.withValues(alpha: .17);
    canvas.drawLine(
      Offset(5, size.height - 2),
      Offset(size.width - 4, size.height - 2),
      edge,
    );
  }

  @override
  bool shouldRepaint(_BookBinding previous) =>
      previous.cover != cover || previous.ink != ink;
}
