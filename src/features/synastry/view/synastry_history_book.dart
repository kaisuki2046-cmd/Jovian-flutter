import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../account/history/model/report_history.dart';
import '../control/synastry_book_photo.dart';
import '../model/synastry_book_art.dart';
import '../model/synastry_relationship.dart';
import 'synastry_notebook.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;
import 'synastry_report_transition.dart';

enum _BookAction { style, photo, clearStyle, restore, delete }

class SynastryHistoryBook extends StatefulWidget {
  const SynastryHistoryBook({
    super.key,
    required this.entry,
    required this.edition,
    required this.scope,
    required this.isCurrent,
    required this.hidden,
    required this.onRead,
    required this.onDelete,
    this.firstPortrait,
    this.secondPortrait,
  });

  final ReportEntry entry;
  final SynastryEdition? edition;
  final String scope;
  final bool Function() isCurrent;
  final bool hidden;
  final ValueChanged<SynastryArchiveCardFlight?> onRead;
  final Future<void> Function() onDelete;
  final ImageProvider? firstPortrait;
  final ImageProvider? secondPortrait;

  @override
  State<SynastryHistoryBook> createState() => _SynastryHistoryBookState();
}

class _SynastryHistoryBookState extends State<SynastryHistoryBook> {
  late NotebookStyle _defaultStyle = NotebookStyle.defaultFor(widget.entry.id);
  late var _photos = _readPhotos();
  var _editing = false;

  Future<({Map<SynastryBookArt, Uint8List?> photos, NotebookStyle? style})>
  _readPhotos() async {
    final store = SynastryBookArtStore(widget.scope);
    final id = widget.entry.id;
    final results = await Future.wait([
      for (final part in SynastryBookArt.values)
        store.read(id, part).onError((_, _) => null),
    ]);
    final choice = await store.style(id).onError((_, _) => null);
    return (
      photos: Map<SynastryBookArt, Uint8List?>.fromIterables(
        SynastryBookArt.values,
        results,
      ),
      style: NotebookStyle.values
          .where((style) => style.name == choice)
          .firstOrNull,
    );
  }

  @override
  void didUpdateWidget(covariant SynastryHistoryBook oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.scope, oldWidget.entry.id) !=
        (widget.scope, widget.entry.id)) {
      _defaultStyle = NotebookStyle.defaultFor(widget.entry.id);
      _photos = _readPhotos();
    }
  }

  Future<void> _edit(_BookAction action, NotebookStyle? selected) async {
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
      if (action == _BookAction.delete) {
        await widget.onDelete();
        return;
      }
      final store = SynastryBookArtStore(scope);
      if (action == _BookAction.style) {
        final choice = await selectNotebookStyle(
          context,
          selected,
          defaultStyle: _defaultStyle,
        );
        if (choice == null || !current()) return;
        await store.setStyle(id, choice.name, current);
        if (current()) setState(() => _photos = _readPhotos());
        return;
      }
      if (action == _BookAction.clearStyle) {
        await store.setStyle(id, null, current);
        if (current()) setState(() => _photos = _readPhotos());
        return;
      }
      final photo = action == _BookAction.restore
          ? null
          : await pickSynastryBookPhoto(fullCover: true);
      if (photo == null && action != _BookAction.restore) return;
      final saved = await store.save(
        id,
        SynastryBookArt.cover,
        photo,
        isCurrent: current,
      );
      if (saved && current()) {
        await store.setStyle(id, null, current);
        if (current()) setState(() => _photos = _readPhotos());
      }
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
    key: ValueKey((widget.scope, widget.entry.id)),
    future: _photos,
    builder: (context, snapshot) {
      final art = widget.isCurrent() ? snapshot.data : null;
      final cover = art?.style == null
          ? art?.photos[SynastryBookArt.cover]
          : null;
      ImageProvider? portrait(SynastryBookArt part, ImageProvider? fallback) {
        final photo = art?.photos[part];
        return photo == null ? fallback : MemoryImage(photo);
      }

      final style = art?.style ?? _defaultStyle;
      final paper = NotebookBinding(style);
      final actionsEnabled = !_editing && widget.isCurrent();
      final plain = cover == null && style.isSolid;
      final actionIcon = DecoratedBox(
        decoration: BoxDecoration(
          color: plain ? const Color(0x42ffffff) : const Color(0x99202636),
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: JovianIcon(
            Icons.more_horiz_rounded,
            color: plain ? style.ink : Colors.white,
            size: 19,
          ),
        ),
      );

      final face = _BookFace(
        title: widget.entry.title,
        edition: widget.edition,
        style: style,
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
                                binding: style.spine,
                                cover: CustomPaint(painter: paper, child: face),
                              ),
                      );
                    },
                    child: face,
                  ),
                  PositionedDirectional(
                    top: 1,
                    end: 2,
                    child: SizedBox.square(
                      dimension: 44,
                      child: GlassMenuButton<_BookAction>(
                        enabled: actionsEnabled,
                        tooltip: context.uiLabel('合盘记录选项'),

                        padding: EdgeInsets.zero,
                        icon: actionIcon,
                        onSelected: (action) =>
                            _edit(action, cover == null ? style : null),
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: _BookAction.style,
                            child: PopupHeading(
                              Icons.palette_rounded,
                              UiText('封面样式'),
                              tone: PopupTone.pink,
                            ),
                          ),
                          const PopupMenuItem(
                            value: _BookAction.photo,
                            child: PopupHeading(
                              Icons.photo_library_rounded,
                              UiText('选择封面照片'),
                              tone: PopupTone.blue,
                            ),
                          ),
                          if (art?.style != null &&
                              art?.photos[SynastryBookArt.cover] != null)
                            const PopupMenuItem(
                              value: _BookAction.clearStyle,
                              child: PopupHeading(
                                Icons.photo_rounded,
                                UiText('使用原封面照片'),
                                tone: PopupTone.mint,
                              ),
                            ),
                          if (cover != null || art?.style != null)
                            PopupMenuItem(
                              value: art?.photos[SynastryBookArt.cover] == null
                                  ? _BookAction.clearStyle
                                  : _BookAction.restore,
                              child: const PopupHeading(
                                Icons.restore_rounded,
                                UiText('恢复默认封面'),
                                tone: PopupTone.violet,
                              ),
                            ),
                          const PopupMenuItem(
                            value: _BookAction.delete,
                            child: PopupHeading(
                              Icons.delete_rounded,
                              UiText('删除合盘记录'),
                              tone: PopupTone.red,
                            ),
                          ),
                        ],
                      ),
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
    required this.style,
    required this.cover,
    required this.first,
    required this.second,
  });

  final String title;
  final SynastryEdition? edition;
  final NotebookStyle style;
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
    // Portrait placeholders sit on ivory paper even on a dark book.
    final portraitInk = style == NotebookStyle.midnight
        ? style.spine
        : style.ink;
    final titleText = _bookTitle(name, theme, style.ink);
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 31, 7, 23),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            fit: style.isSolid ? FlexFit.loose : FlexFit.tight,
            child: LayoutBuilder(
              builder: (context, bounds) {
                final diameter = ((bounds.maxWidth - 6) / 2).clamp(
                  0.0,
                  bounds.maxHeight.clamp(0.0, 60.0),
                );
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    _BookPortrait(
                      ink: portraitInk,
                      diameter: diameter,
                      name: a,
                      photo: first,
                    ),
                    _BookPortrait(
                      ink: portraitInk,
                      diameter: diameter,
                      name: b,
                      photo: second,
                    ),
                  ],
                );
              },
            ),
          ),
          SizedBox(height: style.isSolid ? 18 : 10),
          if (style.isSolid)
            titleText
          else
            BookLabel(
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 7,
                  ),
                  child: titleText,
                ),
              ),
            ),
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
    fontSize: 12,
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
          color: const Color(0xfffffbef),
          boxShadow: const [
            BoxShadow(
              color: Color(0x48000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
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
                        : JovianIcon(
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
