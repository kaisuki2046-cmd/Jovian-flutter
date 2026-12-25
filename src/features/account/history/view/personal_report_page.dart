import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:jovian_destiny/jovian_destiny.dart'
    show Pillar, baziAnnualPillar, detailsFromKnownBaZiPillars;
import 'package:material_ui/material_ui.dart';

import '../../../../ui/popup_close_button.dart';
import '../../../../ui/interface_language.dart';
import '../../../../ui/jovian_icon.dart' show JovianIcon;
import '../../../../ui/liquid_glass.dart' show LiquidSegments;
import '../../../../ui/reading_glass.dart' show FrostedGlass;
import '../../../../ui/report_glass_surface.dart';
import '../../../../ui/swipe_back.dart';
import '../../../../ui/theme.dart';
import '../../../destiny/view/destiny_report_text.dart';
import '../../auth/control/account_controller.dart';
import '../../auth/model/session.dart';
import '../control/personal_report_loader.dart';
import '../control/shensha_pack_sound.dart'
    if (dart.library.js_interop) '../control/shensha_pack_sound_web.dart';
import '../model/personal_report_data.dart';
import 'report_motion.dart';
import 'zodiac_emblem.dart';

part 'personal_report_bottle.dart';
part 'personal_report_water.dart';
part 'personal_report_chapters.dart';
part 'personal_report_chapter_copy.dart';
part 'personal_report_elements.dart';
part 'personal_report_orbit.dart';
part 'personal_report_relationship_radar.dart';
part 'personal_report_shensha.dart';
part 'personal_report_shensha_cards.dart';
part 'personal_report_shensha_album.dart';
part 'personal_report_shensha_pack.dart';
part 'personal_report_shensha_orbit.dart';
part 'personal_report_topics.dart';
part 'personal_report_topic_graphics.dart';
part 'personal_report_topic_copy.dart';
part 'personal_report_timeline.dart';
part 'personal_report_zodiac.dart';
part 'personal_report_zodiac_card.dart';
part 'personal_report_zodiac_copy.dart';

PageRoute<void> personalReportRoute(
  BuildContext context,
  Widget child, {
  RouteSettings? settings,
}) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final reduced = MediaQuery.disableAnimationsOf(context);
  return PageRouteBuilder<void>(
    settings: settings,
    opaque: false,
    barrierDismissible: true,
    barrierColor: dark ? const Color(0x7d000000) : const Color(0x421a1917),
    barrierLabel: context.uiLabel('关闭报告'),
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 360),
    reverseTransitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 240),
    pageBuilder: (_, _, _) => child,
    transitionsBuilder: (_, animation, _, child) => SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(
          parent: animation,
          curve: const Cubic(.21, .77, .28, 1),
        ),
      ),
      child: child,
    ),
  );
}

const _sheetHeaderHeight = 54.0;

enum _ReportView {
  elements,
  zodiac,
  tenGods,
  shenSha,
  chapter;

  String get navigationTitle => this == shenSha ? '神煞' : '我的报告';
}

String personalReportHeadline(BuildContext context, PersonalReportData data) {
  final sun = data.zodiacSigns['Sun'];
  final dayMaster = data.dayMaster;
  return [
    if (sun != null) '${context.uiLabel('太阳')} ${context.uiLabel(sun)}',
    if (dayMaster != null)
      '${context.uiLabel('日主')} ${_dayMasterText(context, dayMaster)}',
  ].join('  ·  ');
}

class PersonalReportPage extends StatelessWidget {
  const PersonalReportPage({
    super.key,
    required this.account,
    this.embedded = false,
    this.onPrepareChart,
    this.onOpenSavedReading,
  });

  final AccountController? account;
  final bool embedded;
  final VoidCallback? onPrepareChart;
  final VoidCallback? onOpenSavedReading;

  @override
  Widget build(BuildContext context) {
    final current = account;
    Widget report(BuildContext context, Widget? child) {
      final owner = current?.sessionChanging == false
          ? current?.authorizedSession
          : null;
      return ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: _PersonalReportSheet(
          key: ValueKey((account, owner?.scope)),
          account: account,
          owner: owner,
          embedded: embedded,
          onPrepareChart: onPrepareChart,
          onOpenSavedReading: onOpenSavedReading,
        ),
      );
    }

    return current == null
        ? report(context, null)
        : ListenableBuilder(listenable: current, builder: report);
  }
}

class _PersonalReportSheet extends StatefulWidget {
  const _PersonalReportSheet({
    super.key,
    required this.account,
    required this.owner,
    required this.embedded,
    this.onPrepareChart,
    this.onOpenSavedReading,
  });

  final AccountController? account;
  final AccountSession? owner;
  final bool embedded;
  final VoidCallback? onPrepareChart;
  final VoidCallback? onOpenSavedReading;

  @override
  State<_PersonalReportSheet> createState() => _PersonalReportSheetState();
}

class _PersonalReportSheetState extends State<_PersonalReportSheet> {
  final _closed = Completer<void>();
  late final _reading = switch ((widget.account, widget.owner)) {
    (final account?, final owner?) => loadPersonalReport(
      account,
      owner,
      _closed.future,
    ),
    _ => null,
  };
  _ReportView? _detail;
  _ReportChapterTarget? _chapter;
  int _zodiacIndex = 0;
  double _drag = 0;
  bool _dragging = false;
  bool _collected = false;

  @override
  void dispose() {
    _closed.complete();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  void _open(_ReportView view) => setState(() {
    _detail = view;
    _collected = false;
  });

  void _openChapter(_ReportChapterTarget chapter) => setState(() {
    _chapter = chapter;
    _detail = _ReportView.chapter;
  });

  void _back() => setState(() {
    _chapter = null;
    _detail = null;
  });

  void _finishDrag({double velocity = 0}) {
    final dismiss = _drag >= 110 || (_drag >= 46 && velocity >= 650);
    if (dismiss) {
      _close();
    } else {
      setState(() {
        _drag = 0;
        _dragging = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<PersonalReportData?>(
    future: _reading,
    builder: (context, snapshot) =>
        _buildReport(context, snapshot.data ?? PersonalReportData.sample),
  );

  Widget _buildReport(BuildContext context, PersonalReportData data) {
    final overview = _ReportOverview(
      data: data,
      name: data.example ? '一束' : widget.owner?.displayName,
      embedded: widget.embedded,
      onPrepareChart: widget.onPrepareChart,
      onOpenSavedReading: widget.onOpenSavedReading,
      onOpen: widget.embedded
          ? (view) => _openEmbeddedDetail(data, view)
          : _open,
      onOpenChapter: widget.embedded
          ? (chapter) =>
                _openEmbeddedDetail(data, _ReportView.chapter, chapter: chapter)
          : _openChapter,
    );
    final colors = Theme.of(context).colorScheme;
    if (widget.embedded) {
      return ColoredBox(color: reportBackground(colors), child: overview);
    }
    final reduced = MediaQuery.disableAnimationsOf(context);
    final current = _detail;
    final opening =
        current == _ReportView.shenSha &&
        data.shenSha.isNotEmpty &&
        !_collected;
    return PopScope<void>(
      canPop: current == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _detail != null) _back();
      },
      child: SafeArea(
        minimum: const EdgeInsets.all(10),
        child: LayoutBuilder(
          builder: (context, bounds) {
            return Align(
              child: AnimatedSlide(
                duration: reduced || _dragging
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                offset: Offset(0, _drag / math.max(1, bounds.maxHeight)),
                child: SizedBox(
                  key: const ValueKey('personal-report-sheet'),
                  width: math.min(bounds.maxWidth, jovianPageWidth),
                  height: bounds.maxHeight,
                  child: Material(
                    color: reportBackground(colors),
                    elevation: 12,
                    borderRadius: const BorderRadius.all(Radius.circular(25)),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            top: _sheetHeaderHeight,
                          ),
                          child: Offstage(
                            offstage: current != null,
                            child: TickerMode(
                              enabled: current == null,
                              child: ExcludeFocus(
                                excluding: current != null,
                                child: overview,
                              ),
                            ),
                          ),
                        ),
                        if (current != null)
                          MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                              padding: const EdgeInsets.only(
                                top: _sheetHeaderHeight,
                              ),
                            ),
                            child: _PersonalReportDetail(
                              key: ValueKey(current),
                              view: current,
                              onCollect: opening
                                  ? () => setState(() => _collected = true)
                                  : null,
                              data: data,
                              chapter: _chapter,
                              zodiacIndex: _zodiacIndex,
                              onZodiacChanged: (index) => _zodiacIndex = index,
                            ),
                          ),
                        Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            height: _sheetHeaderHeight,
                            child: Stack(
                              children: [
                                if (!opening)
                                  Positioned.fill(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onVerticalDragStart: (_) =>
                                          setState(() => _dragging = true),
                                      onVerticalDragUpdate: (details) =>
                                          setState(() {
                                            _drag = math.max(
                                              0,
                                              _drag + details.delta.dy,
                                            );
                                          }),
                                      onVerticalDragEnd: (details) =>
                                          _finishDrag(
                                            velocity:
                                                details.primaryVelocity ?? 0,
                                          ),
                                      onVerticalDragCancel: _finishDrag,
                                      child: Column(
                                        children: [
                                          const SizedBox(height: 6),
                                          DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: colors.outline,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                            child: const SizedBox(
                                              width: 28,
                                              height: 4,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Semantics(
                                            header: true,
                                            child: UiText(
                                              current?.navigationTitle ??
                                                  '我的报告',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (current != null)
                                  PositionedDirectional(
                                    start: 8,
                                    top: 3,
                                    child: _ReportSheetAction(
                                      label: '返回上一级报告',
                                      icon: Icons.arrow_back_rounded,
                                      onPressed: _back,
                                    ),
                                  ),
                                PositionedDirectional(
                                  end: 8,
                                  top: 3,
                                  child: PopupCloseButton(
                                    tooltip: context.uiLabel('关闭报告'),
                                    onPressed: _close,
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
        ),
      ),
    );
  }

  void _openEmbeddedDetail(
    PersonalReportData data,
    _ReportView view, {
    _ReportChapterTarget? chapter,
  }) {
    var opening = view == _ReportView.shenSha && data.shenSha.isNotEmpty;
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (context) => StatefulBuilder(
            builder: (context, update) {
              final overview = chapter?.topic == _ReportTopic.overview;
              final colors = Theme.of(context).colorScheme;
              final detail = _PersonalReportDetail(
                view: view,
                onCollect: opening ? () => update(() => opening = false) : null,
                data: data,
                chapter: chapter,
                zodiacIndex: _zodiacIndex,
                onZodiacChanged: (index) => _zodiacIndex = index,
              );
              return Scaffold(
                extendBodyBehindAppBar: true,
                backgroundColor: overview ? reportBackground(colors) : null,
                appBar: jovianTabToolbar(
                  context,
                  label: opening ? '' : view.navigationTitle,
                  automaticallyImplyLeading: true,
                ),
                body: overview
                    ? DecoratedBox(
                        decoration: reportIntroDecoration(
                          colors,
                          stops: const [0, .14],
                        ),
                        child: detail,
                      )
                    : detail,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReportSheetAction extends StatelessWidget {
  const _ReportSheetAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: context.uiLabel(label),
      onPressed: onPressed,
      icon: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.onSurface.withValues(alpha: .095),
        ),
        child: SizedBox(width: 24, height: 24, child: Icon(icon, size: 15)),
      ),
    );
  }
}

double _reportInset(double width) => width < 350 ? 12.0 : 18.0;

class _ReportOverview extends StatefulWidget {
  const _ReportOverview({
    required this.data,
    required this.name,
    required this.onOpen,
    required this.onOpenChapter,
    required this.embedded,
    this.onPrepareChart,
    this.onOpenSavedReading,
  });

  final PersonalReportData data;
  final String? name;
  final ValueChanged<_ReportView> onOpen;
  final ValueChanged<_ReportChapterTarget> onOpenChapter;
  final bool embedded;
  final VoidCallback? onPrepareChart;
  final VoidCallback? onOpenSavedReading;

  @override
  State<_ReportOverview> createState() => _ReportOverviewState();
}

class _ReportOverviewState extends State<_ReportOverview>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController(keepScrollOffset: false);
  final _introKey = GlobalKey();
  late final _topicPosition = AnimationController.unbounded(vsync: this);
  _ReportTopic _topic = _ReportTopic.overview;
  double? _introHeightAtTransition;

  @override
  void dispose() {
    _topicPosition.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _moveTopics(double position) {
    _introHeightAtTransition = _introKey.currentContext?.size?.height;
    _topicPosition.value = position.clamp(
      0.0,
      _ReportTopic.values.length - 1.0,
    );
  }

  void _choose(_ReportTopic topic) {
    _introHeightAtTransition = _introKey.currentContext?.size?.height;
    final index = topic.index.toDouble();
    final distance = (_topicPosition.value - index).abs();
    if (MediaQuery.disableAnimationsOf(context) || distance < .001) {
      _topicPosition.value = index;
      _commitTopic(topic);
      return;
    }
    _topicPosition
        .animateTo(
          index,
          duration: Duration(
            milliseconds: 180 + (distance * 55).clamp(0, 170).round(),
          ),
          curve: Curves.easeOutCubic,
        )
        .then((_) {
          if (mounted) _commitTopic(topic);
        });
  }

  double _topicScrollOffset() {
    final introHeight = _introHeightAtTransition;
    final scroll = _activeScroll;
    return scroll != null && introHeight != null
        ? math.max(0, scroll.offset - introHeight)
        : 0;
  }

  ScrollController? get _activeScroll {
    final controller = widget.embedded
        ? PrimaryScrollController.maybeOf(context)
        : _scroll;
    return controller?.positions.length == 1 ? controller : null;
  }

  void _commitTopic(_ReportTopic topic) {
    if (topic == _topic) return;
    final introHeight = _introKey.currentContext?.size?.height;
    final scroll = _activeScroll;
    if (introHeight != null && scroll != null && scroll.offset > introHeight) {
      // Keep the strip pinned while revealing the first card of the new topic.
      scroll.jumpTo(introHeight);
    }
    setState(() => _topic = topic);
  }

  void _step(int direction) {
    final index = (_topicPosition.value.round() + direction).clamp(
      0,
      _ReportTopic.values.length - 1,
    );
    _choose(_ReportTopic.values[index]);
  }

  Widget _reportHeading(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final muted = colors.onSurfaceVariant;
    final identityStyle = TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.normal,
      color: Color.lerp(muted, colors.onSurface, .22),
    );
    final data = widget.data;
    final name = widget.name;
    final headline = personalReportHeadline(context, data);
    final source = switch (data.origin) {
      PersonalReportOrigin.example => null,
      PersonalReportOrigin.archive => '基于最近一次保存的命盘',
      PersonalReportOrigin.birthProfile => '基于你的出生资料',
    };
    final editInk = colors.brightness == Brightness.dark
        ? colors.onSurface
        : ReportSwitchStyle(colors).selectedInk;
    return Column(
      children: [
        if (widget.embedded) ...[
          TextButton(
            onPressed: widget.onPrepareChart,
            style: TextButton.styleFrom(
              foregroundColor: editInk,
              backgroundColor: editInk.withValues(alpha: .06),
              side: BorderSide(color: editInk.withValues(alpha: .18)),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              minimumSize: const Size(0, 34),
              shape: const StadiumBorder(),
            ),
            child: const UiText('修改信息'),
          ),
          const SizedBox(height: 5),
        ],
        Text(
          name?.trim().isNotEmpty == true ? name! : context.uiLabel('访客'),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: identityStyle.copyWith(
            fontSize: 34,
            height: 1.2,
            letterSpacing: -1.4,
          ),
        ),
        if (headline.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(headline, textAlign: TextAlign.center, style: identityStyle),
        ],
        if (source != null) ...[
          const SizedBox(height: 10),
          UiText(
            source,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: muted),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final data = widget.data;
    final placements = _reportPlacements(data);
    final sun = placements.first.art;
    final symbolTextWidth = _ZodiacSummary.lineWidth(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = _reportInset(constraints.maxWidth);
        final stripHeight = _ReportTopicStrip.heightOf(context);
        final stripPadding = EdgeInsets.fromLTRB(inset, 6, inset, 9);
        final bottomInset = widget.embedded
            ? MediaQuery.paddingOf(context).bottom
            : 0.0;
        final pagePadding = EdgeInsets.fromLTRB(
          inset,
          7,
          inset,
          widget.onOpenSavedReading == null ? 24 + bottomInset : 10,
        );
        return CustomScrollView(
          key: const ValueKey('personal-report-overview'),
          controller: widget.embedded ? null : _scroll,
          primary: widget.embedded ? true : null,
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                key: _introKey,
                decoration: widget.embedded
                    ? reportIntroDecoration(colors)
                    : null,
                padding: EdgeInsets.fromLTRB(
                  inset,
                  widget.embedded ? 0 : 16,
                  inset,
                  reportModuleGap - stripPadding.top,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: reportModuleGap,
                  children: [
                    _reportHeading(context),
                    _SymbolCover(
                      title: '星座',
                      icon: Icons.star_border_rounded,
                      onTap: () => widget.onOpen(_ReportView.zodiac),
                      minTextWidth: symbolTextWidth,
                      trailing: FittedBox(
                        key: const ValueKey('personal-report-sun-symbol'),
                        fit: sun == null ? BoxFit.scaleDown : BoxFit.contain,
                        child: sun == null
                            ? _ZodiacSymbol(
                                placements.first.glyph,
                                size: 80,
                                color: colors.onSurface,
                              )
                            : ZodiacEmblem(sun),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 182),
                        child: _ZodiacSummary(placements: placements),
                      ),
                    ),
                    _ElementPanel(
                      elements: data.elements,
                      onOpen: () => widget.onOpen(_ReportView.elements),
                    ),
                    _SymbolCover(
                      title: '十神',
                      icon: Icons.science_outlined,
                      onTap: () => widget.onOpen(_ReportView.tenGods),
                      leading: _TenGodBottle(gods: data.gods),
                      child: _TenGodSummary(gods: data.gods),
                    ),
                    _SymbolCover(
                      title: '神煞',
                      icon: Icons.auto_awesome_outlined,
                      onTap: () => widget.onOpen(_ReportView.shenSha),
                      minTextWidth: symbolTextWidth,
                      trailing: const FractionallySizedBox(
                        widthFactor: .875,
                        heightFactor: .875,
                        child: _ShenShaOrbit(),
                      ),
                      child: _ShenShaSummary(names: data.featuredShenSha),
                    ),
                  ],
                ),
              ),
            ),
            PinnedHeaderSliver(
              child: ColoredBox(
                color: reportBackground(colors),
                child: Padding(
                  padding: stripPadding,
                  child: _ReportTopicStrip(
                    height: stripHeight,
                    selected: _topic,
                    position: _topicPosition,
                    onMove: _moveTopics,
                    onChoose: _choose,
                    onStep: _step,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _ReportTopicPages(
                selected: _topic,
                position: _topicPosition,
                scrollPastStrip: _topicScrollOffset,
                onMove: _moveTopics,
                onChoose: _choose,
                padding: pagePadding,
                minimumHeight: math.max(
                  0.0,
                  constraints.maxHeight -
                      stripHeight -
                      stripPadding.vertical -
                      pagePadding.vertical,
                ),
                data: data,
                onOpen: widget.onOpenChapter,
              ),
            ),
            if (widget.onOpenSavedReading case final open?)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 24 + bottomInset),
                  child: Center(
                    child: TextButton(
                      onPressed: open,
                      child: const UiText('查看已存解读'),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ReportGlass extends StatelessWidget {
  const _ReportGlass({
    required this.child,
    this.translucent = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.onTap,
  });

  final Widget child;
  final bool translucent;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ReportGlassSurface(
    translucent: translucent,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class _ReportLabel extends StatelessWidget {
  const _ReportLabel(this.label, this.icon, {this.heading = false});

  final String label;
  final IconData icon;
  final bool heading;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Icon(icon, size: heading ? 20 : 15, color: ink),
        Flexible(
          child: UiText(
            label,
            maxLines: heading ? null : 1,
            overflow: heading ? null : TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: heading ? 16 : 11,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _PersonalReportDetail extends StatelessWidget {
  const _PersonalReportDetail({
    super.key,
    required this.view,
    required this.data,
    required this.chapter,
    required this.zodiacIndex,
    required this.onZodiacChanged,
    required this.onCollect,
  });

  final VoidCallback? onCollect;
  final _ReportView view;
  final PersonalReportData data;
  final _ReportChapterTarget? chapter;
  final int zodiacIndex;
  final ValueChanged<int> onZodiacChanged;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final hasPack = view == _ReportView.shenSha && data.shenSha.isNotEmpty;
    final top = padding.top + 8;
    final bottom = 18.0 + (hasPack ? 0.0 : padding.bottom);
    return LayoutBuilder(
      builder: (context, bounds) {
        final body = switch (view) {
          _ReportView.zodiac => _ZodiacExplorer(
            placements: _reportPlacements(data),
            initialIndex: zodiacIndex,
            onChanged: onZodiacChanged,
            availableHeight: bounds.maxHeight - top - bottom,
          ),
          _ReportView.elements => _ElementPanel(elements: data.elements),
          _ReportView.tenGods => _TenGodDetail(data: data),
          _ReportView.shenSha => _ShenShaDetail(hits: data.shenSha),
          _ReportView.chapter => _ReportChapterReader(
            data: data,
            target: chapter!,
          ),
        };
        final inset = chapter?.topic == _ReportTopic.overview
            ? _reportInset(bounds.maxWidth)
            : view == _ReportView.zodiac
            ? 12.0
            : 22.0;
        final reading = Padding(
          padding: EdgeInsets.only(top: padding.top),
          child: ListView(
            padding: EdgeInsets.fromLTRB(inset, 8, inset, bottom),
            children: [body],
          ),
        );
        if (!hasPack) return reading;
        final cards = _chartCards(data.rankedShenSha);
        return _ShenCollection(
          key: ValueKey(cards.map((c) => c.name).join('|')),
          cards: cards,
          onCollect: onCollect,
          hits: data.shenSha,
          reading: reading,
        );
      },
    );
  }
}
