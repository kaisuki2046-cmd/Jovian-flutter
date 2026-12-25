import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/glyph_style.dart';
import '../../../ui/interpretation_notice.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../../../ui/tab_destinations.dart';
import '../../../ui/tab_dock.dart';
import '../../../ui/tab_glyph.dart';
import 'hexagram_card.dart';
import 'liuyao_form.dart';
import 'meihua_page.dart';
import 'reading_journal.dart';
import 'reading_report.dart';
import 'reading_text_panel.dart';
import 'reading_typography.dart';
import 'ritual/tarot_deck.dart' show TarotCardShape, tarotAspectRatio;
import 'ritual/tarot_ritual.dart' show tarotPositionLabels;
import 'tarot_cards.dart';

part 'meihua_report.dart';
part 'report_terms.dart';
part 'tarot_imagery.dart';

final _reportBackdrop = ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18);

DialogRoute<void> readingReportRoute(
  BuildContext context,
  OnlineReading reading, {
  Offset? Function()? archiveTarget,
  ValueChanged<double>? onArchiveHighlight,
  GuideHistoryEntry? history,
  bool revealTarotOnOpen = false,
  bool localDraw = false,
  ValueChanged<int>? onCardRevealed,
}) => _ReadingReportRoute(
  context,
  reading,
  archiveTarget,
  onArchiveHighlight,
  history,
  revealTarotOnOpen,
  localDraw,
  onCardRevealed,
);

class _ReadingReportRoute extends DialogRoute<void> {
  _ReadingReportRoute(
    BuildContext context,
    OnlineReading reading,
    this.archiveTarget,
    this.onArchiveHighlight,
    GuideHistoryEntry? history,
    bool revealTarotOnOpen,
    bool localDraw,
    ValueChanged<int>? onCardRevealed,
  ) : reducedMotion = MediaQuery.disableAnimationsOf(context),
      super(
        context: context,
        barrierLabel: context.uiLabel('关闭报告'),
        barrierColor: Theme.of(
          context,
        ).colorScheme.scrim.withValues(alpha: .42),
        builder: (_) => ReadingReportDialog(
          reading: reading,
          history: history,
          localDraw: localDraw,
          onCardRevealed: onCardRevealed,
          revealTarotOnOpen: revealTarotOnOpen,
        ),
      );

  final bool reducedMotion;
  final Offset? Function()? archiveTarget;
  final ValueChanged<double>? onArchiveHighlight;
  double _openAtDismissal = 1;

  @override
  Duration get transitionDuration =>
      reducedMotion ? Duration.zero : const Duration(milliseconds: 460);

  @override
  Duration get reverseTransitionDuration {
    if (reducedMotion) return Duration.zero;
    return archiveTarget == null
        ? const Duration(milliseconds: 280)
        : const Duration(milliseconds: 1900);
  }

  @override
  Curve get barrierCurve => Curves.easeInQuad;

  @override
  bool didPop(void result) {
    _openAtDismissal = animation?.value ?? 1;
    final popped = super.didPop(result);
    if (popped && !reducedMotion && onArchiveHighlight != null) {
      animation?.addListener(_updateArchiveHighlight);
    }
    return popped;
  }

  double _dismissalProgress(double value) => _openAtDismissal > 0
      ? (1 - value / _openAtDismissal).clamp(0.0, 1.0)
      : 0.0;

  void _updateArchiveHighlight() {
    final progress = _dismissalProgress(animation!.value);
    final light = const Interval(
      .85,
      .925,
      curve: Curves.easeOutSine,
    ).transform(progress);
    final fade = const Interval(
      .925,
      1,
      curve: Curves.easeInOutSine,
    ).transform(progress);
    onArchiveHighlight?.call(light * (1 - fade));
  }

  @override
  void dispose() {
    animation?.removeListener(_updateArchiveHighlight);
    super.dispose();
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: animation,
        child: RepaintBoundary(child: child),
        builder: (context, child) {
          final size = constraints.biggest;
          final origin = size.center(Offset.zero);
          final reversing = animation.status == AnimationStatus.reverse;
          final closing = reversing && !reducedMotion && archiveTarget != null;
          final open = closing ? _openAtDismissal : animation.value;
          final entered = Curves.easeOutCubic.transform(open);
          final closingProgress = closing
              ? _dismissalProgress(animation.value)
              : 0.0;
          double stage(
            double start,
            double end, [
            Curve curve = Curves.easeInOutSine,
          ]) => Interval(start, end, curve: curve).transform(closingProgress);

          final fold = stage(0, .24, Curves.easeOutCubic);
          final softening = stage(.04, .24);
          final dissolve = stage(.06, .25);
          final condensation = stage(0, .26, Curves.easeOutCubic);
          final flight = stage(.23, .83, Curves.easeOutCubic);
          final intake = stage(.72, .90, Curves.easeInQuad);
          final sourceOffset = Offset(0, size.height * .95 * (1 - entered));
          final start = origin + sourceOffset;
          final target = closing ? _archivePosition(context, size) : start;
          final flightEnd = Offset.lerp(target, start, .04)!;
          final lift = Offset(
            start.dx - (target.dx - start.dx).sign * size.shortestSide * .09,
            ui.lerpDouble(start.dy, target.dy, .32)!,
          );
          final approach = Offset.lerp(target, start, .22)!;
          final remaining = 1 - flight;
          final flightPosition =
              start * (remaining * remaining * remaining) +
              lift * (3 * flight * remaining * remaining) +
              approach * (3 * flight * flight * remaining) +
              flightEnd * (flight * flight * flight);
          final position = Offset.lerp(flightPosition, target, intake)!;
          final reportOpacity =
              const Interval(0, .70).transform(open) * (1 - dissolve);
          final blurOpacity = open * (1 - stage(.02, .32));
          final orbOpacity = stage(.05, .24) * (1 - stage(.81, .91));
          final diameter = ui.lerpDouble(
            ui.lerpDouble(
              ui.lerpDouble(size.shortestSide * .66, 66, condensation)!,
              28,
              flight,
            )!,
            2,
            intake,
          )!;
          final stretch = 4 * intake * (1 - intake);
          final reportScale = .80 + .20 * entered;

          return IgnorePointer(
            ignoring: reversing,
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: Opacity(
                    opacity: blurOpacity,
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: _reportBackdrop,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                if (reportOpacity > 0)
                  Opacity(
                    opacity: reportOpacity,
                    child: Transform.translate(
                      offset: sourceOffset + position - start,
                      child: Transform.scale(
                        scaleX: reportScale * (1 - .85 * fold),
                        scaleY: reportScale * (1 - .93 * fold),
                        child: ImageFiltered(
                          enabled: softening > .01,
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: softening * 13,
                            sigmaY: softening * 18,
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                if (orbOpacity > 0)
                  Positioned(
                    key: const ValueKey('guide-report-archive-orb'),
                    left: position.dx - diameter / 2,
                    top: position.dy - diameter / 2,
                    width: diameter,
                    height: diameter,
                    child: Opacity(
                      opacity: orbOpacity,
                      child: Transform.rotate(
                        angle: (target - position).direction,
                        child: Transform.scale(
                          scaleX: 1 + .36 * stretch,
                          scaleY: 1 - .18 * stretch,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Color(0xfffffbf5),
                                  Color(0xfbf3c2da),
                                  Color(0xa8ccaaf3),
                                  Color(0x428cbbea),
                                  Color(0x008cbbea),
                                ],
                                stops: [0, .18, .44, .72, 1],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Offset _archivePosition(BuildContext context, Size size) {
    final overlay = navigator?.overlay?.context.findRenderObject();
    final anchor = archiveTarget?.call();
    if (anchor != null && overlay is RenderBox) {
      return overlay.globalToLocal(anchor);
    }
    final padding = MediaQuery.paddingOf(context);
    return Offset(size.width - padding.right - 28, padding.top + 24);
  }
}

// Older snapshots can also contain a Meihua section. Keep it in storage only.
const _reportMethods = [ReadingReportMethod.tarot, ReadingReportMethod.liuyao];

NavigationDestination _methodTab(
  BuildContext context,
  ReadingReportMethod method,
) {
  final (shape, color) = switch (method) {
    ReadingReportMethod.tarot => (TabGlyphShape.oracle, JovianPastels.lilac),
    ReadingReportMethod.liuyao => (
      TabGlyphShape.liuyao,
      const Color(0xffedb622),
    ),
    ReadingReportMethod.meihua => (
      TabGlyphShape.meihua,
      JovianPastels.dockBlue,
    ),
  };
  return dockDestination(
    shape,
    label: context.uiLabel(method.label),
    outlineColor: color,
    selectedColor: color,
  );
}

class ReadingReportEntry extends StatelessWidget {
  const ReadingReportEntry({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surfaceContainerLow.withValues(alpha: .92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onPressed,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: const JovianIcon(Icons.auto_stories_outlined, size: 20),
        ),
        title: UiText(label, style: theme.textTheme.titleMedium),
        subtitle: Text(
          [
            for (final method in _reportMethods) context.uiLabel(method.label),
          ].join(' · '),
        ),
        trailing: const JovianIcon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class ReadingReportDialog extends StatefulWidget {
  const ReadingReportDialog({
    super.key,
    required this.reading,
    this.history,
    this.revealTarotOnOpen = false,
    this.localDraw = false,
    this.onCardRevealed,
  });

  final OnlineReading reading;
  final GuideHistoryEntry? history;
  final bool localDraw;
  final ValueChanged<int>? onCardRevealed;
  final bool revealTarotOnOpen;

  @override
  State<ReadingReportDialog> createState() => _ReadingReportDialogState();
}

class _ReadingReportDialogState extends State<ReadingReportDialog> {
  final _text = ReadingTextController();
  final _pages = PageController(keepPage: false);
  final _position = ValueNotifier<double?>(null);
  late final _physics = DockPagePhysics(() => _previewing);
  int _selected = 0;
  bool _previewing = false;
  bool _bodySwipe = false;

  static JournalTypeface _reportTypeface(ReadingReportMethod method) =>
      switch (method) {
        ReadingReportMethod.tarot => JournalTypeface.tarot,
        ReadingReportMethod.liuyao => JournalTypeface.liuyao,
        ReadingReportMethod.meihua => JournalTypeface.hand,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final snapshot = widget.reading.snapshot;
    final report = widget.reading.report;
    final tarotOnly = widget.history?.tarotOnly == true;
    final methods = tarotOnly
        ? const [ReadingReportMethod.tarot]
        : _reportMethods;
    final typeface = _reportTypeface(
      tarotOnly ? methods.single : methods[_selected],
    );
    final title = tarotOnly
        ? '塔罗解读'
        : report == null && !widget.localDraw
        ? '两套盘面'
        : '解读报告';
    final date = snapshot.castStartedAt ?? snapshot.chart?.castStartedAt;
    return Dialog(
      key: const ValueKey('reading-report-dialog'),
      insetPadding: const EdgeInsets.all(10),
      constraints: const BoxConstraints(maxWidth: 620, maxHeight: 900),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      backgroundColor: JournalPaper.background(theme.brightness),
      surfaceTintColor: Colors.transparent,
      child: JournalPaper.page(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 7, 6, 1),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: UiText(
                        title,
                        style: typeface.caption.copyWith(fontSize: 26),
                      ),
                    ),
                  ),
                ),
                if (date != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: JournalDate(date, typeface: typeface),
                    ),
                  ),
                ] else
                  const Spacer(),
                ReadingTextButton(controller: _text, typeface: typeface),
                IconButton(
                  tooltip: context.uiLabel('关闭报告'),
                  style: ButtonStyle(
                    backgroundBuilder: (_, _, child) => child!,
                  ),
                  icon: const JovianIcon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          if (!tarotOnly && snapshot.question.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 7),
              child: Text(
                snapshot.question,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: typeface.caption.copyWith(
                  fontSize: 16,
                  height: 1.42,
                  color: colors.onSurface,
                ),
              ),
            ),
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: ReadingTextScope(
                notifier: _text,
                child: _methodPages([
                  for (final method in methods)
                    _ReportPage(
                      typeface: _reportTypeface(method),
                      method: method,
                      report: report,
                      snapshot: snapshot,
                      localDraw: widget.localDraw || tarotOnly,
                      initialSlots: widget.onCardRevealed == null
                          ? null
                          : widget.history?.revealedTarotSlots,
                      onCardRevealed: widget.onCardRevealed,
                      revealTarotOnOpen: widget.revealTarotOnOpen,
                      historyNotes: method == ReadingReportMethod.tarot
                          ? _historyNotes()
                          : null,
                    ),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _historyNotes() {
    final reading = widget.reading;
    final followUps = reading.followUps;
    final notes =
        widget.history?.localAttachments ?? const <GuideReadingAttachment>[];
    if (followUps.isEmpty && notes.isEmpty) return null;
    return ExpansionTile(
      trailing: const JovianExpansionIcon(),
      title: const UiText('历史追问'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index <= followUps.length; index++) ...[
          for (final note in notes.where((note) => note.after == index))
            for (final name in note.names) Text(name),
          if (index < followUps.length) ...[
            const Divider(),
            Text(followUps[index].question),
            for (final name
                in widget.history?.followUpAttachmentNames[index] ??
                    const <String>[])
              Text(name),
            const SizedBox(height: 8),
            GuideFollowUpReply(
              followUp: followUps[index],
              evidence: reading.evidence,
              flat: true,
            ),
          ],
        ],
      ],
    );
  }

  @override
  void dispose() {
    _text.dispose();
    _pages.dispose();
    _position.dispose();
    super.dispose();
  }

  void _preview(double? page) {
    if (!_pages.hasClients) return;
    if (page == null) {
      // A normal release already called _select. A cancellation restores the
      // original method, including its scroll position and revealed cards.
      if (_previewing) _select(_selected);
      return;
    }
    _previewing = true;
    _pages.jumpTo(page * _pages.position.viewportDimension);
  }

  void _select(int index) {
    _previewing = false;
    if (!_pages.hasClients) return;
    setState(() {
      _bodySwipe = false;
      _selected = index;
    });
    final gap = ((_pages.page ?? index) - index).abs();
    if (gap < .005 ||
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _pages.jumpToPage(index);
      _position.value = null;
      return;
    }
    _position.value = _pages.page;
    _pages.animateToPage(
      index,
      duration: tabDockSnapDuration,
      curve: Curves.easeOutCubic,
    );
  }

  bool _trackPages(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 || metrics is! PageMetrics) return false;
    if (notification is ScrollUpdateNotification) {
      _position.value = metrics.page;
    } else if (notification is ScrollEndNotification && !_previewing) {
      _position.value = null;
      final page = metrics.page;
      if (page != null && page.round() != _selected) {
        setState(() {
          _selected = page.round();
          _bodySwipe = true;
        });
      }
    }
    return false;
  }

  // Scope each page separately so the two typefaces stay in place during a swipe.
  Widget _methodPage(_ReportPage page) {
    if (page.typeface == JournalTypeface.hand) return page;
    final theme = Theme.of(context);
    final face = page.typeface.face;
    final tarot = page.method == ReadingReportMethod.tarot;
    final text = theme.textTheme.apply(
      bodyColor: JournalPaper.ink(theme.brightness),
      fontFamily: face.fontFamily,
      fontFamilyFallback: face.fontFamilyFallback,
    );
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          onSurface: JournalPaper.ink(theme.brightness),
          onSurfaceVariant: JournalPaper.secondary(theme.brightness),
        ),
        textTheme: text.copyWith(
          labelSmall: text.labelSmall?.copyWith(
            fontSize: 13,
            letterSpacing: .5,
          ),
          bodyMedium: text.bodyMedium?.copyWith(
            fontFeatures: face.fontFeatures,
            fontWeight: FontWeight.w500,
            fontSize: page.typeface.basisSize,
            letterSpacing: page.typeface.tracking,
          ),
        ),
      ),
      child: tarot ? page : DefaultTextStyle.merge(style: face, child: page),
    );
  }

  Widget _methodPages(List<_ReportPage> pages) {
    if (pages.length == 1) {
      return SelectionArea(child: _methodPage(pages.single));
    }
    final behavior = ScrollConfiguration.of(context);
    final nav = NavigationBarTheme.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selected = pages[_selected];
    final liuyao = selected.method == ReadingReportMethod.liuyao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 9),
          child: NavigationBarTheme(
            data: nav.copyWith(
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final style =
                    nav.labelTextStyle?.resolve(states) ??
                    Theme.of(context).textTheme.labelMedium!;
                return style
                    .merge(selected.typeface.face)
                    .copyWith(
                      fontSize: liuyao ? 13 : style.fontSize,
                      fontWeight: states.contains(WidgetState.selected)
                          ? FontWeight.w500
                          : FontWeight.w400,
                    );
              }),
            ),
            child: JovianTabDock(
              key: const ValueKey('reading-report-methods'),
              lensKey: const ValueKey('reading-report-method-lens'),
              inline: true,
              trayColor: dark
                  ? const Color(0x14ffffff)
                  : const Color(0x0f4b5267),
              lensColor: dark
                  ? const Color(0x487f85aa)
                  : const Color(0x30848aaa),
              selected: _selected,
              selectionFromBodySwipe: _bodySwipe,
              bodyPage: _position,
              previewPage: _preview,
              select: _select,
              destinations: [
                for (final page in pages) _methodTab(context, page.method),
              ],
            ),
          ),
        ),
        Expanded(
          child: SelectionArea(
            child: NotificationListener<ScrollNotification>(
              onNotification: _trackPages,
              child: PageView(
                key: const ValueKey('reading-report-pager'),
                controller: _pages,
                pageSnapping: false,
                physics: _physics,
                scrollBehavior: behavior.copyWith(
                  dragDevices: {
                    ...behavior.dragDevices,
                    PointerDeviceKind.mouse,
                  },
                ),
                children: [
                  for (final (index, page) in pages.indexed)
                    TickerMode(
                      enabled: index == _selected,
                      child: _methodPage(page),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportPage extends StatefulWidget {
  const _ReportPage({
    required this.typeface,
    required this.method,
    required this.report,
    required this.snapshot,
    required this.revealTarotOnOpen,
    required this.localDraw,
    this.initialSlots,
    this.onCardRevealed,
    this.historyNotes,
  });

  final JournalTypeface typeface;
  final ReadingReportMethod method;
  final ProReport? report;
  final GuideRitualSnapshot snapshot;
  GuideChart? get chart => snapshot.chart;
  final bool revealTarotOnOpen;
  final Widget? historyNotes;
  final bool localDraw;
  final Set<int>? initialSlots;
  final ValueChanged<int>? onCardRevealed;

  @override
  State<_ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<_ReportPage>
    with
        AutomaticKeepAliveClientMixin<_ReportPage>,
        SingleTickerProviderStateMixin<_ReportPage> {
  final _revealed = <int>{};
  AnimationController? _tarotCue;
  bool _motionOff = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (widget.method == ReadingReportMethod.tarot) {
      final cards = widget.chart?.tarot.cards;
      if (cards != null && widget.initialSlots != null) {
        for (final (index, card) in cards.indexed) {
          if (widget.initialSlots!.contains(card.slot)) _revealed.add(index);
        }
      }
      _tarotCue = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 3600),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.method != ReadingReportMethod.tarot) return;
    _motionOff =
        !TickerMode.valuesOf(context).enabled ||
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _syncTarotCue();
  }

  @override
  void didUpdateWidget(covariant _ReportPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.method == ReadingReportMethod.tarot) _syncTarotCue();
  }

  void _syncTarotCue() {
    final cardCount = widget.chart?.tarot.cards.length ?? 0;
    if (widget.revealTarotOnOpen ||
        _motionOff ||
        _revealed.length >= cardCount) {
      _tarotCue?.stop();
      return;
    }
    final cue = _tarotCue;
    if (cue != null && !cue.isAnimating) cue.repeat();
  }

  void _revealCard(int index) {
    setState(() => _revealed.add(index));
    widget.onCardRevealed?.call(widget.chart!.tarot.cards[index].slot);
    _syncTarotCue();
  }

  @override
  void dispose() {
    _tarotCue?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final method = widget.method;
    final chart = widget.chart;
    final theme = Theme.of(context);
    final current = widget.report;
    final structured = current is ProParagraphReport ? current : null;
    final meihua = method == ReadingReportMethod.meihua && chart != null;
    final tarot = method == ReadingReportMethod.tarot;
    final cards = tarot ? chart?.tarot.cards.length ?? 0 : 0;
    final count = structured != null
        ? structured.sections[method.name]!.length - 1
        : meihua && current != null
        ? 1
        : cards;
    final showHint = !widget.revealTarotOnOpen && _revealed.length < cards;
    return SingleChildScrollView(
      key: PageStorageKey(('report-page', method)),
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (current != null && !widget.localDraw)
            const InterpretationNotice(),
          if (meihua) ...[
            const SizedBox(height: 7),
            LayoutBuilder(
              builder: (context, size) => Center(
                child: _MeihuaDial(
                  diameter: math.min(268, size.maxWidth * .91),
                  primary: chart.meihua.primary,
                  moving: chart.meihua.moving,
                  time:
                      _firstTarotPickTime(widget.snapshot.cardEvents) ??
                      chart.castStartedAt.toLocal(),
                ),
              ),
            ),
            const SizedBox(height: 23),
          ],
          if (showHint)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: UiText(
                '轻触牌面翻开牌',
                textAlign: TextAlign.center,
                style: widget.typeface
                    .heading(context)
                    .copyWith(
                      fontSize: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          if (count > 0) _sections(context, structured, chart, count),
          if (!tarot && chart != null) ...[
            const SizedBox(height: 12),
            _ReportDetailsDisclosure(
              key: PageStorageKey(('report-details', method)),
              hexagrams: true,
              child: _ReportFigure(
                method: method,
                chart: chart,
                typeface: widget.typeface,
              ),
            ),
          ],
          if (structured != null) ...[
            if (!tarot) const SizedBox(height: 10),
            JournalMemo(
              typeface: widget.typeface,
              key: ValueKey(('report-memo', method)),
              child: ReadingReportSection(
                report: structured,
                method: method,
                paragraphIndex: structured.sections[method.name]!.length - 1,
              ),
            ),
          ] else if (current != null && !meihua) ...[
            const SizedBox(height: 12),
            JournalMemo(
              typeface: widget.typeface,
              child: ReadingReportSection(report: current, method: method),
            ),
          ],
          if (widget.historyNotes case final notes?) ...[
            const SizedBox(height: 18),
            notes,
          ],
        ],
      ),
    );
  }

  Widget _sections(
    BuildContext context,
    ProParagraphReport? report,
    GuideChart? chart,
    int count,
  ) {
    final method = widget.method;
    final motionOff = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final artWidth = (constraints.maxWidth * .31).clamp(55.0, 132.0);
        return JournalWriting(
          figureWidth: artWidth + JournalEntry.figureGap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < count; index++)
                if (method == ReadingReportMethod.meihua && chart != null)
                  _meihuaEntry(
                    chart.meihua,
                    widget.report!,
                    index,
                    count,
                    artWidth,
                  )
                else
                  _entry(context, report, chart, index, artWidth, motionOff),
            ],
          ),
        );
      },
    );
  }

  Widget _entry(
    BuildContext context,
    ProParagraphReport? report,
    GuideChart? chart,
    int index,
    double artWidth,
    bool motionOff,
  ) {
    final method = widget.method;
    final paragraph = report?.sections[method.name]?[index];
    final tarot = method == ReadingReportMethod.tarot;
    final card = tarot ? chart?.tarot.cards[index] : null;
    final revealed =
        !tarot || widget.revealTarotOnOpen || _revealed.contains(index);
    final basis = paragraph == null || tarot
        ? null
        : _hexagramBasis(paragraph.text);
    final label = tarot
        ? tarotPositionLabels[index]
        : basis ?? '${context.uiLabel('解读')} ${index + 1}';
    final figure = chart == null || method != ReadingReportMethod.liuyao
        ? null
        : _liuyaoFigure(chart, basis ?? '本卦');
    final Widget art;
    if (card != null) {
      art = AspectRatio(
        aspectRatio: tarotAspectRatio,
        child: _ReportTarotCue(
          index: index,
          motion: _motionOff || revealed ? null : _tarotCue,
          child: RepaintBoundary(
            child: TarotTurningCard(
              cool: true,
              card: card,
              revealed: revealed,
              reducedMotion: motionOff,
            ),
          ),
        ),
      );
    } else if (figure != null) {
      art = BrushHexagram(
        figure: figure,
        index: index,
        phase: switch (figure.label) {
          '变卦' => HexagramPhase.changed,
          '动爻' || '动爻与变卦' => HexagramPhase.transition,
          final line when _positions.contains(line) => HexagramPhase.transition,
          _ => HexagramPhase.original,
        },
        style: HexagramStyle.liuyao,
        maxWidth: double.infinity,
      );
    } else {
      art = const SizedBox.shrink();
    }
    return JournalEntry(
      typeface: widget.typeface,
      width: artWidth,
      title: label,
      index: index,
      open: revealed,
      figure: Column(
        children: [
          SizedBox(
            key: ValueKey(('report-reading-entry', method, index)),
            width: artWidth,
            child: card != null && !widget.revealTarotOnOpen
                ? Semantics(
                    label: context.uiLabel(label),
                    expanded: revealed,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: revealed ? null : () => _revealCard(index),
                      child: art,
                    ),
                  )
                : art,
          ),
          if (card != null && revealed) ...[
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                card.face.card.name,
                style: widget.typeface.entryLabel(context, 17),
              ),
            ),
            UiText(
              card.face.orientation == TarotOrientation.reversed ? '逆位' : '正位',
              style: widget.typeface.entryLabel(context, 14),
            ),
          ],
          if (figure != null) ...[
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                figure.hexagram.name,
                style: widget.typeface.entryLabel(context, 17),
              ),
            ),
          ],
        ],
      ),
      writing: [
        if (widget.localDraw && revealed && card != null)
          Text(
            card.face.plainMeaning,
            style: readingBodyStyle(
              context,
            ).merge(ReadingTextScope.of(context).proseStyle(context)),
          ),
        if (revealed && report != null)
          ReadingReportSection(
            report: report,
            method: method,
            paragraphIndex: index,
          ),
        if (revealed && chart != null)
          _ReportDetailsDisclosure(
            key: PageStorageKey(('report-reading-detail', method, index)),
            child: ReadingReportDetails(
              facts: card != null
                  ? _tarotTerms(card.face)
                  : _liuyaoTerms(chart.liuyao, paragraph!.text),
            ),
          ),
      ],
    );
  }
}

class _ReportTarotCue extends StatelessWidget {
  const _ReportTarotCue({
    required this.index,
    required this.motion,
    required this.child,
  });

  final int index;
  final Animation<double>? motion;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: motion ?? const AlwaysStoppedAnimation(1.0),
    child: child,
    builder: (context, child) {
      final phase = ((motion?.value ?? 0) - index * .085) * 2 * math.pi;
      final tilt = motion == null ? 0.0 : math.sin(2 * phase) * .68;
      final strength = motion == null ? 0.0 : .10 + .38 * (1 - math.cos(phase));
      return Transform(
        key: ValueKey(('report-tarot-cue', index)),
        alignment: Alignment.center,
        transformHitTests: false,
        transform: Matrix4.identity()
          ..setEntry(3, 2, .0016)
          ..rotateZ(tilt * .033)
          ..rotateY(tilt * .16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child!,
            if (strength > .01)
              IgnorePointer(
                child: ClipPath(
                  clipper: const ShapeBorderClipper(shape: TarotCardShape()),
                  child: DecoratedBox(
                    key: ValueKey(('report-tarot-reflection', index)),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-1.65 + tilt, -1),
                        end: Alignment(.35 + tilt, 1),
                        stops: const [0, .33, .46, .57, .70, 1],
                        colors: [
                          Colors.transparent,
                          const Color(
                            0xffe2dcff,
                          ).withValues(alpha: .11 * strength),
                          const Color(
                            0xfff4f6ff,
                          ).withValues(alpha: .43 * strength),
                          const Color(
                            0xffd6e8ff,
                          ).withValues(alpha: .34 * strength),
                          const Color(
                            0xffe5d8fa,
                          ).withValues(alpha: .12 * strength),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _ReportDetailsDisclosure extends StatefulWidget {
  const _ReportDetailsDisclosure({
    super.key,
    required this.child,
    this.hexagrams = false,
  });

  final Widget child;
  final bool hexagrams;

  @override
  State<_ReportDetailsDisclosure> createState() =>
      _ReportDetailsDisclosureState();
}

class _ReportDetailsDisclosureState extends State<_ReportDetailsDisclosure> {
  final _controller = ExpansibleController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expansible(
      controller: _controller,
      animationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      headerBuilder: (context, animation) => Align(
        alignment: widget.hexagrams
            ? Alignment.center
            : AlignmentDirectional.centerEnd,
        child: Semantics(
          expanded: _controller.isExpanded,
          child: TextButton.icon(
            onPressed: _controller.isExpanded
                ? _controller.collapse
                : _controller.expand,
            iconAlignment: IconAlignment.end,
            icon: RotationTransition(
              turns: Tween<double>(begin: 0, end: .5).animate(animation),
              child: const JovianIcon(Icons.expand_more_rounded),
            ),
            label: UiText(
              widget.hexagrams
                  ? '卦象'
                  : _controller.isExpanded
                  ? '收起'
                  : '更多',
            ),
            style: TextButton.styleFrom(
              textStyle: theme.textTheme.labelSmall,
              iconSize: 14,
              overlayColor: Colors.transparent,
              foregroundColor: theme.colorScheme.onSurfaceVariant,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: const Size(0, 30),
            ).copyWith(backgroundBuilder: (_, _, child) => child!),
          ),
        ),
      ),
      bodyBuilder: (context, _) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: widget.child,
      ),
    );
  }
}

final _figureBasis = RegExp(
  r'本卦(?:与体用)?|互卦|变卦|体用|世应|世爻|应爻|动爻(?:与变卦)?|[初二三四五上]爻',
);

String? _hexagramBasis(String paragraph) {
  final opening = paragraph.split(RegExp(r'[。！？\n]')).first;
  return _figureBasis.firstMatch(opening)?.group(0);
}

HexagramFigure? _liuyaoFigure(GuideChart chart, String basis) {
  final base = chart.liuyao.base;
  if (basis == '互卦' || basis.contains('体用')) return null;
  final changed = basis == '变卦';
  return (
    label: basis,
    hexagram: changed ? base.changed : base.primary,
    moving: base.moving,
  );
}

class _ReportFigure extends StatelessWidget {
  const _ReportFigure({
    required this.method,
    required this.chart,
    required this.typeface,
  });

  final JournalTypeface typeface;

  final ReadingReportMethod method;
  final GuideChart chart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return method == ReadingReportMethod.liuyao
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              JingfangResult(
                reading: chart.liuyao,
                compact: true,
                typeface: typeface,
              ),
              const SizedBox(height: 10),
              DefaultTextStyle.merge(
                style: typeface.entryLabel(context, typeface.basisSize),
                child: JingfangChart(reading: chart.liuyao, showCoins: false),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MeihuaResult(reading: chart.meihua, compact: true),
              const SizedBox(height: 8),
              UiText(
                chart.meihuaInputSource == MeihuaInputSource.tarotClick
                    ? '梅花取数来自三次抽牌的点击时刻。'
                    : '梅花取数来自三枚自动生成的数。',
                textAlign: TextAlign.start,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          );
  }
}
