import 'dart:ui' as ui;

import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/report_body.dart';
import 'liuyao_form.dart';
import 'meihua_page.dart';
import 'reading_report.dart';
import 'tarot_cards.dart';

final _reportBackdrop = ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18);

DialogRoute<void> readingReportRoute(
  BuildContext context,
  OnlineReading reading, {
  Offset? Function()? archiveTarget,
  ValueChanged<double>? onArchiveHighlight,
  GuideHistoryEntry? history,
}) => _ReadingReportRoute(
  context,
  reading,
  archiveTarget,
  onArchiveHighlight,
  history,
);

class _ReadingReportRoute extends DialogRoute<void> {
  _ReadingReportRoute(
    BuildContext context,
    OnlineReading reading,
    this.archiveTarget,
    this.onArchiveHighlight,
    GuideHistoryEntry? history,
  ) : reducedMotion = MediaQuery.disableAnimationsOf(context),
      super(
        context: context,
        barrierLabel: context.uiLabel('关闭报告'),
        barrierColor: Theme.of(
          context,
        ).colorScheme.scrim.withValues(alpha: .42),
        builder: (_) => ReadingReportDialog(reading: reading, history: history),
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
    required this.hasReport,
  });

  final String label;
  final VoidCallback onPressed;
  final bool hasReport;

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
          child: const Icon(Icons.auto_stories_outlined, size: 20),
        ),
        title: UiText(label, style: theme.textTheme.titleMedium),
        isThreeLine: hasReport,
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasReport) const ReportOriginLabel(ReportOrigin.ai),
            Text(
              [
                for (final method in ReadingReportMethod.values)
                  context.uiLabel(method.label),
              ].join(' · '),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class ReadingReportDialog extends StatelessWidget {
  const ReadingReportDialog({super.key, required this.reading, this.history});

  final OnlineReading reading;
  final GuideHistoryEntry? history;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final snapshot = reading.snapshot;
    final report = reading.report;
    final title = report == null ? '三套盘面' : '解读报告';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final tabHeight = MediaQuery.textScalerOf(
      context,
    ).scale(32).clamp(46.0, 96.0);
    final dark = theme.brightness == Brightness.dark;
    return DefaultTabController(
      length: ReadingReportMethod.values.length,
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
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surfaceContainerHighest
                            .withValues(alpha: .65),
                        foregroundColor: colors.onSurface,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              // Only the Pro interpretation is model-generated. Charts can open on their own.
              if (report != null)
                const Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(22, 0, 22, 8),
                  child: ReportOriginLabel(ReportOrigin.ai),
                ),
              if (snapshot.question.trim().isNotEmpty)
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
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 9),
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    final showIcons = bounds.maxWidth >= 330 && tabHeight <= 50;
                    final trackRadius = BorderRadius.circular(19);
                    final tabRadius = BorderRadius.circular(16);
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: .58,
                        ),
                        borderRadius: trackRadius,
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: TabBar(
                          labelColor: colors.onSurface,
                          unselectedLabelColor: colors.onSurfaceVariant,
                          labelStyle: theme.textTheme.titleSmall,
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 3,
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          splashBorderRadius: tabRadius,
                          indicator: BoxDecoration(
                            color: dark
                                ? colors.surfaceContainerHigh
                                : colors.surface,
                            borderRadius: tabRadius,
                            border: Border.all(color: colors.outlineVariant),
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
                            for (final method in ReadingReportMethod.values)
                              Tab(
                                height: tabHeight,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (showIcons) ...[
                                      Icon(_methodIcon(method), size: 16),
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
                    );
                  },
                ),
              ),
              Expanded(
                child: SelectionArea(
                  child: TabBarView(
                    children: [
                      for (final method in ReadingReportMethod.values)
                        _ReportPage(
                          method: method,
                          report: report,
                          chart: snapshot.chart,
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
              origin: ReportOrigin.ai,
              flat: true,
            ),
          ],
        ],
      ],
    );
  }
}

class _ReportPage extends StatelessWidget {
  const _ReportPage({
    required this.method,
    required this.report,
    required this.chart,
    this.historyNotes,
  });

  final ReadingReportMethod method;
  final ProReport? report;
  final GuideChart? chart;
  final Widget? historyNotes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final outline = BorderSide(color: colors.outlineVariant);
    final foldShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: outline,
    );
    final current = report;
    final chartNote = switch (method) {
      ReadingReportMethod.tarot => null,
      ReadingReportMethod.liuyao => chart?.liuyao.base.interpretation,
      ReadingReportMethod.meihua => chart?.meihua.interpretation,
    };
    final details = [
      if (current is ProParagraphReport)
        for (final paragraph in current.sections[method.name]!)
          if (paragraph.detail case final detail?) detail,
      if (chartNote != null && chartNote.trim().isNotEmpty) chartNote,
    ];
    return SingleChildScrollView(
      key: PageStorageKey(('report-page', method)),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (chart case final chart?)
            _ReportFigure(method: method, chart: chart),
          if (current != null) ...[
            if (chart != null) const SizedBox(height: 20),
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(17, 17, 17, 19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: UiText('简要解读', style: theme.textTheme.titleMedium),
                    ),
                    const SizedBox(height: 11),
                    const Divider(height: 1),
                    const SizedBox(height: 13),
                    ReadingReportSection(report: current, method: method),
                  ],
                ),
              ),
            ),
          ],
          if (details.isNotEmpty) ...[
            const SizedBox(height: 18),
            ExpansionTile(
              key: PageStorageKey(('report-details', method)),
              title: UiText('查看详细解释', style: theme.textTheme.titleSmall),
              leading: Icon(
                Icons.notes_rounded,
                size: 20,
                color: colors.primary,
              ),
              tilePadding: const EdgeInsets.symmetric(horizontal: 14),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              shape: foldShape,
              collapsedShape: foldShape,
              backgroundColor: colors.surface,
              collapsedBackgroundColor: colors.surface.withValues(alpha: .70),
              children: [ReadingReportDetails(paragraphs: details)],
            ),
          ],
          if (historyNotes != null) ...[
            const SizedBox(height: 18),
            historyNotes!,
          ],
        ],
      ),
    );
  }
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
    final chartContent = switch (method) {
      ReadingReportMethod.tarot => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 382),
          child: TarotReveal(draw: chart.tarot),
        ),
      ),
      ReadingReportMethod.liuyao => JingfangResult(
        reading: chart.liuyao,
        compact: true,
      ),
      ReadingReportMethod.meihua => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MeihuaResult(reading: chart.meihua, compact: true),
          const SizedBox(height: 8),
          UiText(
            chart.meihuaInputSource == MeihuaInputSource.tarotClick
                ? '梅花取数来自三次抽牌的点击时刻。'
                : '梅花取数来自三枚自动生成的数。',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    };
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
                        padding: EdgeInsets.fromLTRB(
                          13,
                          method == ReadingReportMethod.tarot ? 18 : 16,
                          13,
                          14,
                        ),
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
