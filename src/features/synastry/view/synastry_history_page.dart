import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/glyph_style.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/reading_glass.dart';
import '../../../ui/reading_theme.dart';
import '../../../ui/swipe_back.dart';
import '../../../ui/tab_dock.dart' show tabDockSnapDuration;
import '../../../ui/tab_glyph.dart';
import '../../../ui/theme.dart'
    show jovianTabToolbarActionMetrics, jovianTabToolbarHeight;
import '../../account/history/control/report_history_controller.dart';
import '../../account/history/model/report_history.dart';
import '../control/synastry_page_controller.dart';
import '../model/synastry_relationship.dart';
import '../model/synastry_sample_archive.dart';
import 'playful_history.dart';
import 'synastry_connection_paint.dart' show synastryConnectionColors;
import 'synastry_history_book.dart';
import 'synastry_orb_field.dart' show synastryReduceMotion;
import 'synastry_report_page.dart';
import 'synastry_report_transition.dart';

class SynastryHistoryPage extends StatefulWidget {
  const SynastryHistoryPage({
    super.key,
    required this.controller,
    required this.comparison,
    this.openAccount,
    this.initialPlayful = false,
  });

  final SynastryPageController controller;
  final Widget Function(BuildContext, Map<String, Object?>) comparison;
  final VoidCallback? openAccount;
  final bool initialPlayful;

  @override
  State<SynastryHistoryPage> createState() => _SynastryHistoryPageState();
}

enum _ShelfFilter {
  all(TabGlyphShape.collection),
  romance(TabGlyphShape.romance, SynastryRelationship.romance),
  friendship(TabGlyphShape.friendship, SynastryRelationship.friendship),
  family(TabGlyphShape.family, SynastryRelationship.family),
  collaboration(
    TabGlyphShape.collaboration,
    SynastryRelationship.collaboration,
  );

  const _ShelfFilter(this.shape, [this.relationship]);

  final TabGlyphShape shape;
  final SynastryRelationship? relationship;
  String get label => relationship?.label ?? '全部';

  Widget glyph(BuildContext context, bool selected) {
    final theme = Theme.of(context);
    final (ink, glow) = this == all
        ? (
            JovianPastels.outline(theme.brightness, JovianPastels.violet),
            JovianPastels.lilac,
          )
        : synastryConnectionColors(theme, relationship);
    return AnimatedScale(
      scale: selected ? 1.09 : 1,
      duration: synastryReduceMotion(context)
          ? Duration.zero
          : tabDockSnapDuration,
      curve: Curves.easeOutBack,
      child: TabGlyph(
        shape,
        flat: true,
        selected: selected,
        color: ink,
        selectedColor: theme.brightness == Brightness.dark
            ? glow
            : Color.lerp(ink, glow, .62),
      ),
    );
  }
}

class _SynastryHistoryPageState extends State<SynastryHistoryPage> {
  late bool _playful = widget.initialPlayful;
  final _pages = PageController();
  final _searchInput = TextEditingController();
  final _searchScroll = ScrollController(keepScrollOffset: false);
  final _searchedCursors = <String>{};
  String? _searchScope;
  List<String> _terms = const [];
  final _filterKeys = List.generate(
    _ShelfFilter.values.length,
    (_) => GlobalKey(),
  );
  int _filterIndex = 0;
  String? _openCard;
  bool _reading = false;

  @override
  void dispose() {
    _pages.dispose();
    _searchInput.dispose();
    _searchScroll.dispose();
    super.dispose();
  }

  void _setSearchScope(String? scope) {
    _searchInput.clear();
    _searchedCursors.clear();
    setState(() {
      _searchScope = scope;
      _terms = const [];
    });
  }

  void _changeSearch(String text) {
    final query = text.trim().toLowerCase();
    setState(
      () => _terms = query.isEmpty ? const [] : query.split(RegExp(r'\s+')),
    );
    if (_searchScroll.hasClients) _searchScroll.jumpTo(0);
  }

  void _loadSearchPage(ReportHistoryController? history, String scope) {
    final cursor = history?.page?.nextCursor;
    if (history?.page == null) _searchedCursors.clear();
    if (history == null ||
        history.loading ||
        history.locked ||
        history.listError != null ||
        _terms.isEmpty)
      return;
    if (cursor == null || !_searchedCursors.add(cursor)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          _searchScope != scope ||
          widget.controller.archiveScope != scope ||
          !identical(widget.controller.history, history) ||
          history.loading ||
          history.locked ||
          history.listError != null ||
          _terms.isEmpty ||
          history.page?.nextCursor != cursor) {
        _searchedCursors.remove(cursor);
        return;
      }
      unawaited(history.more());
    });
  }

  Future<bool?> _confirmDelete() => showDialog<bool>(
    barrierColor: popupBarrierColor,
    context: context,
    builder: (context) => GlassAlert(
      icon: Icons.delete_rounded,
      tone: PopupTone.red,
      danger: true,
      title: const UiText('删除合盘记录'),
      content: const UiText('删除后无法恢复。'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const UiText('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            overlayColor: Colors.transparent,
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const UiText('删除'),
        ),
      ],
    ),
  );
  Future<void> _delete(String scope, ReportEntry entry) async {
    final controller = widget.controller;
    final confirmed = await _confirmDelete();
    if (confirmed != true || !mounted || controller.archiveScope != scope)
      return;
    try {
      await controller.deleteArchive(scope, entry.id);
    } catch (_) {
      if (mounted && controller.archiveScope == scope) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: UiText('暂时无法删除合盘记录，请重试。')));
      }
    }
  }

  void _selectFilter(int index) {
    if (!_pages.hasClients) return;
    if ((index - _filterIndex).abs() > 1 || synastryReduceMotion(context)) {
      _pages.jumpToPage(index);
    } else {
      unawaited(
        _pages.animateToPage(
          index,
          duration: const Duration(milliseconds: 230),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _filterChanged(int index) {
    if (_filterIndex == index) return;
    setState(() => _filterIndex = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _filterKeys[index].currentContext;
      if (!mounted || _filterIndex != index || chip == null) return;
      unawaited(
        Scrollable.ensureVisible(
          chip,
          alignment: .5,
          duration: synastryReduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  Future<void> _read(
    BuildContext context,
    ReportHistoryController? history,
    String scope,
    ReportEntry entry,
    SynastryArchiveCardFlight? cardFlight,
  ) async {
    if (_reading || history?.selected != null) return;
    final controller = widget.controller;
    final sample = controller.sampleArchives
        .where((record) => record.entry.id == entry.id)
        .firstOrNull;
    final recent = controller.recentArchives
        .where((record) => record.entry.id == entry.id)
        .firstOrNull;
    final remote = sample == null && recent == null ? history : null;
    if (sample == null && recent == null && remote == null) return;
    bool current() =>
        mounted &&
        controller.archiveScope == scope &&
        (sample != null ||
            (identical(controller.history, history) &&
                history?.locked != true));
    ArchivedReport? report() => current() ? recent ?? remote?.report : null;
    final edition = SynastryEdition.fromArchiveTitle(entry.title);
    final updates = Listenable.merge([controller, controller.account, history]);
    final route = synastryReportRoute(
      context,
      account: controller.account,
      sharePreviewAvailable: () =>
          current() &&
          (sample != null || report()?.body.trim().isNotEmpty == true),
      sharePair: () => edition.pairFromArchiveTitle(entry.title),
      shareChanges: updates,
      archiveCard: cardFlight,
      content: ListenableBuilder(
        listenable: updates,
        builder: (context, _) {
          if (!current()) {
            return const UiText('合盘报告暂不可用。');
          }
          if (sample != null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                const UiText('当前使用测试资料，展示本机计算结果。'),
                widget.comparison(context, sample.comparison),
              ],
            );
          }
          if (report() case final saved?) {
            return SynastryReadingPaper(
              body: saved.body,
              edition: edition,
              savedAt: saved.entry.savedAt,
              fromArchive: true,
            );
          }
          if (remote?.detailError case final error?) {
            return Column(
              children: [
                UiText(error),
                TextButton(
                  onPressed: () => remote!.select(entry.id),
                  child: const UiText('重试读取'),
                ),
              ],
            );
          }
          return const LinearProgressIndicator();
        },
      ),
    );
    _reading = true;
    if (cardFlight != null) setState(() => _openCard = entry.id);
    if (remote != null) unawaited(remote.select(entry.id));
    try {
      await Navigator.of(context).push(route);
      await route.completed;
    } finally {
      _reading = false;
      if (remote != null && !remote.disposed) remote.closeDetail();
      if (mounted && cardFlight != null) setState(() => _openCard = null);
    }
  }

  @override
  Widget build(BuildContext context) => SwipeBack(
    onBack: () => Navigator.of(context).maybePop(),
    child: ListenableBuilder(
      listenable: Listenable.merge([
        widget.controller,
        widget.controller.account,
      ]),
      builder: (context, _) {
        final history = widget.controller.history;
        return history == null
            ? _layout(context, null)
            : ListenableBuilder(
                listenable: history,
                builder: (context, _) => _layout(context, history),
              );
      },
    ),
  );

  Widget _layout(BuildContext context, ReportHistoryController? history) {
    final theme = Theme.of(context);
    final scope = widget.controller.archiveScope;
    final archive = widget.controller.playfulArchive;
    final actions = jovianTabToolbarActionMetrics(context);
    final searchKey = _playful ? archive.scope : scope;
    final searching = searchKey != null && _searchScope == searchKey;
    if (searching && !_playful && scope != null)
      _loadSearchPage(history, scope);
    return PopScope(
      canPop: !searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && searching) _setSearchScope(null);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: jovianPageWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: actions.edge),
                    child: Row(
                      children: [
                        SizedBox(
                          width: actions.width,
                          height: jovianTabToolbarHeight(context),
                          child: searching
                              ? BackButton(
                                  onPressed: () => _setSearchScope(null),
                                )
                              : const BackButton(),
                        ),
                        Expanded(
                          child: searching
                              ? _searchField(context)
                              : Semantics(
                                  header: true,
                                  child: UiText(
                                    '合盘记录',
                                    style: jovianToolbarTitle(theme),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                        ),
                        if (!searching)
                          SizedBox(
                            width: actions.width,
                            child: searchKey == null
                                ? null
                                : IconButton(
                                    tooltip: context.uiLabel('搜索合盘记录'),
                                    onPressed: () => _setSearchScope(searchKey),
                                    icon: JovianIcon(
                                      Icons.search_rounded,
                                      size: actions.iconSize,
                                    ),
                                  ),
                          ),
                      ],
                    ),
                  ),
                  if (!searching)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Row(
                        children: [
                          for (final fun in [false, true])
                            Expanded(
                              child: Semantics(
                                selected: _playful == fun,
                                child: TextButton(
                                  style: bareIconStyle,
                                  onPressed: () =>
                                      setState(() => _playful = fun),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      UiText(
                                        fun ? '趣味合盘' : '双人合盘',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: _playful == fun
                                                  ? FontWeight.w700
                                                  : FontWeight.w400,
                                              color: _playful == fun
                                                  ? theme.colorScheme.onSurface
                                                  : theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 5),
                                      Container(
                                        width: 22,
                                        height: 2,
                                        color: _playful == fun
                                            ? theme.colorScheme.onSurface
                                            : Colors.transparent,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (!_playful && scope != null && !searching) _filters(theme),
                  Expanded(
                    child: _playful
                        ? PlayfulHistory(
                            key: ObjectKey(archive),
                            archive: archive,
                            terms: searching ? _terms : const [],
                            confirmDelete: _confirmDelete,
                          )
                        : scope == null
                        ? _signInPrompt(context)
                        : _recordPages(history, scope, searching: searching),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchField(BuildContext context) => TextField(
    controller: _searchInput,
    autofocus: true,
    autocorrect: false,
    textInputAction: TextInputAction.search,
    onChanged: _changeSearch,
    decoration: InputDecoration(
      prefixIcon: const JovianIcon(Icons.search_rounded),
      hintText: context.uiLabel(_playful ? '搜索名字或报告标题' : '搜索姓名、报告标题或关系'),
      suffixIcon: _searchInput.text.isEmpty
          ? null
          : IconButton(
              tooltip: context.uiLabel('清空搜索'),
              onPressed: () {
                _searchInput.clear();
                _changeSearch('');
              },
              icon: const JovianIcon(Icons.clear_rounded),
            ),
    ),
  );

  Widget _filters(ThemeData theme) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(
      scrollbars: false,
      dragDevices: {
        ...ScrollConfiguration.of(context).dragDevices,
        PointerDeviceKind.mouse,
      },
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        const padding = EdgeInsets.fromLTRB(16, 0, 16, 8);
        return SingleChildScrollView(
          key: const PageStorageKey('synastry-history-filters'),
          scrollDirection: Axis.horizontal,
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.deflate(padding).maxWidth,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 4,
              children: [
                for (final (index, filter) in _ShelfFilter.values.indexed)
                  _filterChip(theme, filter, index),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _filterChip(ThemeData theme, _ShelfFilter filter, int index) {
    final selected = _filterIndex == index;
    return FrostedChip(
      child: ChoiceChip(
        key: _filterKeys[index],
        selected: selected,
        showCheckmark: false,
        shape: const StadiumBorder(),
        side: BorderSide.none,
        avatar: filter.glyph(context, selected),
        label: UiText(filter.label),
        labelPadding: const EdgeInsetsDirectional.only(start: 4),
        labelStyle: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        onSelected: (_) => _selectFilter(index),
      ),
    );
  }

  Widget _signInPrompt(BuildContext context) => Center(
    child: Padding(
      padding: jovianPagePadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const UiText('登录或恢复游客会话后，可以查看报告。'),
          if (widget.openAccount case final openAccount?)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAccount();
              },
              child: const UiText('登录'),
            ),
        ],
      ),
    ),
  );

  Widget _recordPages(
    ReportHistoryController? history,
    String scope, {
    required bool searching,
  }) {
    final behavior = ScrollConfiguration.of(context);
    return ScrollConfiguration(
      behavior: behavior.copyWith(
        scrollbars: false,
        dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
      ),
      child: searching
          ? _records(history, scope, _ShelfFilter.all, search: _terms)
          : PageView.builder(
              key: const PageStorageKey('synastry-history-categories'),
              controller: _pages,
              onPageChanged: _filterChanged,
              itemCount: _ShelfFilter.values.length,
              itemBuilder: (_, index) =>
                  _records(history, scope, _ShelfFilter.values[index]),
            ),
    );
  }

  Widget _records(
    ReportHistoryController? history,
    String scope,
    _ShelfFilter filter, {
    List<String>? search,
  }) {
    final controller = widget.controller;
    final samples = {
      for (final item in controller.sampleArchives) item.entry.id: item,
    };
    final entries =
        {
          for (final item in history?.page?.entries ?? const <ReportEntry>[])
            item.id: item,
          for (final item in controller.recentArchives)
            if (history?.locked != true) item.entry.id: item.entry,
          for (final item in samples.values) item.entry.id: item.entry,
        }.values.indexed.toList()..sort((a, b) {
          final newest = b.$2.savedAt.compareTo(a.$2.savedAt);
          return newest == 0 ? a.$1.compareTo(b.$1) : newest;
        });
    final records =
        [
          for (final (_, entry) in entries)
            (
              entry: entry,
              edition: SynastryEdition.matchArchiveTitle(entry.title),
            ),
        ].where((item) {
          final relationship = item.edition?.relationship;
          if (filter.relationship != null &&
              relationship != filter.relationship) {
            return false;
          }
          if (search == null || search.isEmpty) return true;
          final text = [
            item.entry.title,
            if (relationship != null) relationship.label,
            if (relationship != null) context.uiLabel(relationship.label),
          ].join(' ').toLowerCase();
          return search.every(text.contains);
        }).toList();
    final hasMore = history?.page?.nextCursor != null;
    final hasQuery = search?.isNotEmpty ?? false;
    return LayoutBuilder(
      builder: (context, constraints) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final width = ((constraints.maxWidth - 68) / 2).clamp(56.0, 165.0);
        final height = width * 1.33 + 40 * (textScale - 1);
        bool current() =>
            mounted &&
            identical(controller.history, history) &&
            controller.archiveScope == scope;
        return CustomScrollView(
          key: PageStorageKey((scope, filter, search != null)),
          controller: search == null ? null : _searchScroll,
          slivers: [
            if (history?.loading == true)
              const SliverToBoxAdapter(child: LinearProgressIndicator()),
            if (history?.listError case final error?)
              SliverToBoxAdapter(
                child: Padding(
                  padding: jovianPagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UiText(error),
                      if (history?.page == null)
                        TextButton(
                          onPressed: history!.refresh,
                          child: const UiText('重试读取'),
                        ),
                    ],
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
              sliver: SliverList.builder(
                itemCount: (records.length + 1) ~/ 2,
                itemBuilder: (context, row) {
                  final start = row * 2;
                  final rowItems = records.skip(start).take(2).toList();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            for (final item in rowItems)
                              Expanded(
                                child: Center(
                                  child: SizedBox(
                                    width: width,
                                    height: height,
                                    child: SynastryHistoryBook(
                                      key: ValueKey(item.entry.id),
                                      entry: item.entry,
                                      edition: item.edition,
                                      scope: scope,
                                      firstPortrait:
                                          samples[item.entry.id]?.firstSample ==
                                              true
                                          ? const AssetImage(
                                              synastrySamplePortraitA,
                                            )
                                          : null,
                                      secondPortrait:
                                          samples[item.entry.id]
                                                  ?.secondSample ==
                                              true
                                          ? const AssetImage(
                                              synastrySamplePortraitB,
                                            )
                                          : null,
                                      isCurrent: current,
                                      hidden: _openCard == item.entry.id,
                                      onDelete: () =>
                                          _delete(scope, item.entry),
                                      onRead: (flight) => _read(
                                        context,
                                        history,
                                        scope,
                                        item.entry,
                                        flight,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (rowItems.length == 1) const Spacer(),
                          ],
                        ),
                        const _ShelfLedge(),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (final item in rowItems)
                              Expanded(
                                child: Text(
                                  MaterialLocalizations.of(
                                    context,
                                  ).formatMediumDate(
                                    item.entry.savedAt.toLocal(),
                                  ),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            if (rowItems.length == 1) const Spacer(),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (history?.loading != true &&
                history?.listError == null &&
                records.isEmpty &&
                !(hasQuery && hasMore))
              SliverToBoxAdapter(
                child: Padding(
                  padding: jovianPagePadding,
                  child: UiText(switch (filter) {
                    _ when hasQuery => '没有找到匹配的合盘记录。',
                    _ShelfFilter.all => '暂无合盘报告。',
                    _ when hasMore => '已加载的记录中暂无此类报告。',
                    _ => '暂无此类合盘报告。',
                  }, textAlign: TextAlign.start),
                ),
              ),
            if (hasMore &&
                history != null &&
                (!hasQuery || history.listError != null))
              SliverToBoxAdapter(
                child: Center(
                  child: TextButton(
                    onPressed: history.loading ? null : history.more,
                    child: const UiText('加载更多'),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 12 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ShelfLedge extends StatelessWidget {
  const _ShelfLedge();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final top = dark ? const Color(0xff72645b) : const Color(0xfff2e4ce);
    final lip = dark ? const Color(0xff51443d) : const Color(0xffd4b996);
    final edge = dark ? const Color(0xff362d28) : const Color(0xffb29475);
    return Container(
      height: 13,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [lip, top, top, lip, edge],
          stops: const [0, .25, .34, .39, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: dark ? .48 : .22),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: colors.shadow.withValues(alpha: dark ? .32 : .14),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}
