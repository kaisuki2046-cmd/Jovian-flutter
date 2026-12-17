import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/reading_glass.dart';

import '../../../ui/liquid_glass.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import 'hexagram_card.dart';
import 'liuyao_form.dart';
import 'meihua_page.dart';
import 'reading_report.dart';
import 'ritual/tarot_deck.dart' show TarotCardShape, tarotAspectRatio;
import 'ritual/tarot_ritual.dart' show tarotPositionLabels;
import 'tarot_cards.dart';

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

IconData _methodIcon(ReadingReportMethod method) => switch (method) {
  ReadingReportMethod.tarot => Icons.style_outlined,
  ReadingReportMethod.liuyao => Icons.segment_rounded,
  ReadingReportMethod.meihua => Icons.scatter_plot_outlined,
};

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
            for (final method in ReadingReportMethod.values)
              context.uiLabel(method.label),
          ].join(' · '),
        ),
        trailing: const JovianIcon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class ReadingReportDialog extends StatelessWidget {
  const ReadingReportDialog({
    super.key,
    required this.reading,
    this.history,
    this.revealTarotOnOpen = false,
    this.localDraw = false,
    this.onReshuffle,
    this.onCardRevealed,
  });

  final OnlineReading reading;
  final GuideHistoryEntry? history;
  final bool localDraw;
  final VoidCallback? onReshuffle;
  final ValueChanged<int>? onCardRevealed;
  final bool revealTarotOnOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final snapshot = reading.snapshot;
    final report = reading.report;
    final practice = onReshuffle != null;
    final methods = practice
        ? const [ReadingReportMethod.tarot]
        : ReadingReportMethod.values;
    final title = practice
        ? '本地牌义'
        : report == null && !localDraw
        ? '三套盘面'
        : '解读报告';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final tabHeight = MediaQuery.textScalerOf(
      context,
    ).scale(32).clamp(46.0, 96.0);
    final dark = theme.brightness == Brightness.dark;
    return DefaultTabController(
      length: methods.length,
      animationDuration: reduceMotion ? Duration.zero : null,
      child: Dialog(
        key: const ValueKey('reading-report-dialog'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 900),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        backgroundColor: Colors.transparent,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.surface.withValues(alpha: dark ? .90 : .88),
                colors.surfaceContainerLow.withValues(alpha: .98),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 12, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: UiText(
                          title,
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: context.uiLabel('关闭报告'),
                      icon: const JovianIcon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        overlayColor: Colors.transparent,
                        foregroundColor: colors.onSurface,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              if (!practice && snapshot.question.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                  child: Text(
                    snapshot.question,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              if (!practice)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 9),
                  child: LayoutBuilder(
                    builder: (context, bounds) {
                      final showIcons =
                          bounds.maxWidth >= 330 && tabHeight <= 50;
                      final tabRadius = BorderRadius.circular(16);
                      return FrostedGlass.control(
                        borderRadius: BorderRadius.circular(19),
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: SlidingTabs(
                            builder: (moving) => TabBar(
                              labelColor: colors.onSurface,
                              unselectedLabelColor: colors.onSurfaceVariant,
                              labelStyle: theme.textTheme.titleSmall,
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              indicatorSize: TabBarIndicatorSize.tab,
                              splashBorderRadius: tabRadius,
                              indicator: moving
                                  ? LiquidIndicator(dark)
                                  : BoxDecoration(
                                      color: dark
                                          ? colors.surfaceContainerHigh
                                          : colors.surface,
                                      borderRadius: tabRadius,
                                      border: Border.all(
                                        color: colors.outlineVariant,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: colors.shadow.withValues(
                                            alpha: dark ? .21 : .08,
                                          ),
                                          blurRadius: 7,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                              dividerColor: Colors.transparent,
                              tabs: [
                                for (final method in methods)
                                  Tab(
                                    height: tabHeight,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (showIcons) ...[
                                          Builder(
                                            builder: (context) {
                                              final tabs =
                                                  DefaultTabController.of(
                                                    context,
                                                  );
                                              return ListenableBuilder(
                                                listenable: tabs,
                                                builder: (_, _) => JovianIcon(
                                                  _methodIcon(method),
                                                  selected:
                                                      tabs.index ==
                                                      method.index,
                                                  size: 16,
                                                ),
                                              );
                                            },
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Flexible(
                                          child: UiText(
                                            method.label,
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              Expanded(
                child: SelectionArea(
                  child: TabBarView(
                    children: [
                      for (final method in methods)
                        _ReportPage(
                          method: method,
                          report: report,
                          chart: snapshot.chart,
                          localDraw: localDraw,
                          initialSlots: onCardRevealed == null
                              ? null
                              : history?.revealedTarotSlots,
                          onCardRevealed: onCardRevealed,
                          onReshuffle: onReshuffle,
                          revealTarotOnOpen: revealTarotOnOpen,
                          historyNotes: method == ReadingReportMethod.tarot
                              ? _historyNotes()
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _historyNotes() {
    final followUps = reading.followUps;
    final notes = history?.localAttachments ?? const <GuideReadingAttachment>[];
    if (followUps.isEmpty && notes.isEmpty) return null;
    return ExpansionTile(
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
                in history?.followUpAttachmentNames[index] ?? const <String>[])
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
}

class _ReportPage extends StatefulWidget {
  const _ReportPage({
    required this.method,
    required this.report,
    required this.chart,
    required this.revealTarotOnOpen,
    required this.localDraw,
    this.initialSlots,
    this.onCardRevealed,
    this.onReshuffle,
    this.historyNotes,
  });

  final ReadingReportMethod method;
  final ProReport? report;
  final GuideChart? chart;
  final bool revealTarotOnOpen;
  final Widget? historyNotes;
  final bool localDraw;
  final Set<int>? initialSlots;
  final ValueChanged<int>? onCardRevealed;
  final VoidCallback? onReshuffle;

  @override
  State<_ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<_ReportPage>
    with
        AutomaticKeepAliveClientMixin<_ReportPage>,
        SingleTickerProviderStateMixin<_ReportPage> {
  final _revealed = <int>{};
  AnimationController? _tarotCue;
  TabController? _tabs;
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
    final tabs = DefaultTabController.of(context);
    if (_tabs != tabs) {
      _tabs?.removeListener(_syncTarotCue);
      _tabs = tabs..addListener(_syncTarotCue);
    }
    _motionOff =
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
        _tabs?.index != widget.method.index ||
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
    _tabs?.removeListener(_syncTarotCue);
    _tarotCue?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final method = widget.method;
    final chart = widget.chart;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final outline = BorderSide(color: colors.outlineVariant);
    final current = widget.report;
    final structured = current is ProParagraphReport ? current : null;
    final tarotCardCount = method == ReadingReportMethod.tarot
        ? chart?.tarot.cards.length ?? 0
        : 0;
    final hasTarotCards = tarotCardCount > 0;
    final chartNote = switch (method) {
      ReadingReportMethod.tarot => null,
      ReadingReportMethod.liuyao => chart?.liuyao.base.interpretation,
      ReadingReportMethod.meihua => chart?.meihua.interpretation,
    };
    final details = [
      if (chartNote != null && chartNote.trim().isNotEmpty) chartNote,
    ];
    return SingleChildScrollView(
      key: PageStorageKey(('report-page', method)),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.revealTarotOnOpen &&
              hasTarotCards &&
              _revealed.length < tarotCardCount)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: UiText(
                '轻触牌面翻开牌',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (structured == null && chart != null && !hasTarotCards)
            _ReportFigure(method: method, chart: chart),
          if (current != null || hasTarotCards) ...[
            if (structured == null && chart != null && !hasTarotCards)
              const SizedBox(height: 20),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: .96),
                borderRadius: BorderRadius.circular(22),
                border: Border.fromBorderSide(outline),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: dark ? .19 : .05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(17, 17, 17, 19),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: UiText(
                          '简要解读',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 11),
                      const Divider(height: 1),
                      const SizedBox(height: 13),
                      if (structured != null || hasTarotCards)
                        _sections(context, structured, chart),
                      if (structured == null && current != null) ...[
                        if (hasTarotCards) const SizedBox(height: 16),
                        ReadingReportSection(report: current, method: method),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (structured != null &&
              chart != null &&
              method != ReadingReportMethod.tarot) ...[
            const SizedBox(height: 18),
            _ReportFigure(method: method, chart: chart),
          ],
          if (details.isNotEmpty)
            _ReportDetailsDisclosure(
              key: PageStorageKey(('report-details', method)),
              paragraphs: details,
            ),
          if (widget.onReshuffle case final restart) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: restart, child: const UiText('重新洗牌')),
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
  ) {
    final method = widget.method;
    final paragraphs = report?.sections[method.name];
    final count = paragraphs == null
        ? chart!.tarot.cards.length
        : paragraphs.length - 1;
    final tarot = method == ReadingReportMethod.tarot;
    final motionOff = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final artWidth = tarot
            ? (constraints.maxWidth * .36).clamp(55.0, 132.0)
            : (constraints.maxWidth * .31).clamp(55.0, 108.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            for (var index = 0; index < count; index++)
              _entry(context, report, chart, index, artWidth, motionOff),
            if (report != null) ...[
              const Divider(height: 1),
              ReadingReportSection(
                report: report,
                method: method,
                paragraphIndex: count,
              ),
            ],
          ],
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
    final theme = Theme.of(context);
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
    final figure = chart == null || basis == null
        ? null
        : _hexagramFor(method, chart, basis);
    final art = card != null
        ? AspectRatio(
            aspectRatio: tarotAspectRatio,
            child: _ReportTarotCue(
              index: index,
              motion: _motionOff || revealed ? null : _tarotCue,
              child: RepaintBoundary(
                child: TarotTurningCard(
                  card: card,
                  revealed: revealed,
                  reducedMotion: motionOff,
                ),
              ),
            ),
          )
        : figure != null
        ? HexagramGroup(
            figures: [figure],
            style: method == ReadingReportMethod.liuyao
                ? HexagramStyle.paper
                : HexagramStyle.ripples,
          )
        : SizedBox(
            height: 72,
            child: JovianIcon(_methodIcon(method), size: 24),
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        SizedBox(
          key: ValueKey(('report-reading-entry', method, index)),
          width: artWidth,
          child: tarot && !widget.revealTarotOnOpen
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
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: [
                UiText(label, style: theme.textTheme.labelMedium),
                if (card != null && revealed) ...[
                  Text(card.face.card.name, style: theme.textTheme.titleSmall),
                  UiText(
                    card.face.orientation == TarotOrientation.reversed
                        ? '逆位'
                        : '正位',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (widget.localDraw && revealed && card != null)
                  Text(card.face.plainMeaning),
                if (revealed && report != null) ...[
                  const SizedBox(height: 3),
                  ReadingReportSection(
                    report: report,
                    method: method,
                    paragraphIndex: index,
                  ),
                  if (!tarot)
                    if (paragraph?.detail case final detail?)
                      _ReportDetailsDisclosure(
                        key: PageStorageKey((
                          'report-reading-detail',
                          method,
                          index,
                        )),
                        paragraphs: [detail],
                      ),
                ],
              ],
            ),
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
                            0xffffe3b3,
                          ).withValues(alpha: .11 * strength),
                          const Color(
                            0xfffff5df,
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
  const _ReportDetailsDisclosure({super.key, required this.paragraphs});

  final List<String> paragraphs;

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
        alignment: AlignmentDirectional.centerEnd,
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
            label: const UiText('查看详细解释'),
            style: TextButton.styleFrom(
              textStyle: theme.textTheme.labelSmall,
              iconSize: 14,
              overlayColor: Colors.transparent,
              foregroundColor: theme.colorScheme.onSurfaceVariant,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: const Size(0, 30),
            ),
          ),
        ),
      ),
      bodyBuilder: (context, _) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: ReadingReportDetails(paragraphs: widget.paragraphs),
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

HexagramFigure? _hexagramFor(
  ReadingReportMethod method,
  GuideChart chart,
  String basis,
) {
  if (method == ReadingReportMethod.liuyao) {
    final base = chart.liuyao.base;
    if (basis == '互卦' || basis.contains('体用')) return null;
    final changed = basis == '变卦';
    return (
      label: basis,
      hexagram: changed ? base.changed : base.primary,
      moving: changed ? const [] : base.moving,
    );
  }
  final reading = chart.meihua;
  final hexagram = switch (basis) {
    '变卦' => reading.changed,
    '互卦' => reading.nuclear,
    '本卦' || '本卦与体用' || '体用' || '动爻' || '动爻与变卦' => reading.primary,
    _ => null,
  };
  return hexagram == null
      ? null
      : (
          label: basis,
          hexagram: hexagram,
          moving: basis == '变卦' || basis == '互卦' ? const [] : [reading.moving],
        );
}

class _ReportFigure extends StatelessWidget {
  const _ReportFigure({required this.method, required this.chart});

  final ReadingReportMethod method;
  final GuideChart chart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(24);
    final chartContent = method == ReadingReportMethod.liuyao
        ? JingfangResult(reading: chart.liuyao, compact: true)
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
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (inset, bottom, fill) in [
          (25.0, 0.0, colors.surfaceContainerHighest),
          (12.0, 5.0, colors.surfaceContainerHigh),
        ])
          Positioned(
            left: inset,
            right: inset,
            height: 28,
            bottom: bottom,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: radius,
                border: Border.all(color: colors.outlineVariant),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: dark ? .28 : .12),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: colors.outline.withValues(alpha: .37),
                  ),
                  gradient: RadialGradient(
                    center: const Alignment(-.64, -.82),
                    radius: 1.32,
                    colors: [colors.surface, colors.surfaceContainerHighest],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _ReportContours(
                            colors.outline.withValues(alpha: dark ? .13 : .18),
                          ),
                        ),
                      ),
                    ),
                    Material(
                      type: MaterialType.transparency,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(13, 16, 13, 14),
                        child: chartContent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportContours extends CustomPainter {
  const _ReportContours(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = color
      ..isAntiAlias = true
      ..strokeWidth = .65
      ..style = PaintingStyle.stroke;
    canvas.save();
    canvas.translate(size.width * .73, size.height * .28);
    canvas.rotate(-.36);
    for (var index = 0; index < 7; index++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(36, -12),
          width: size.width * (.50 + .18 * index),
          height: size.width * (.21 + .075 * index),
        ),
        ink,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ReportContours oldDelegate) => color != oldDelegate.color;
}
