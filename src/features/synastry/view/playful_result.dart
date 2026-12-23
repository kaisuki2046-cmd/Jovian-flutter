import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/jovian_icon.dart';
import '../model/playful_archive.dart';
import '../model/playful_badge.dart';
import '../model/playful_sample.dart';
import 'playful_report.dart';
import 'synastry_night_scene.dart' show SynastryReportGarden;
import 'synastry_orb_field.dart' show synastryReduceMotion;
import 'synastry_report_transition.dart';

Route<void> playfulResultRoute(
  BuildContext context,
  PlayfulEntry entry, {
  Rect? origin,
  PlayfulSample? report,
  Future<void> Function(StaffIssue)? onIssue,
  ValueGetter<Offset?>? historyTarget,
  bool fromHistory = false,
}) {
  final reduce = synastryReduceMotion(context);
  final animateSave = !fromHistory && !reduce && historyTarget != null;
  final color = animateSave ? nextSynastryOrbColor() : null;
  final unfold = !fromHistory && !reduce && origin != null;
  final fade = reduce ? Duration.zero : const Duration(milliseconds: 220);
  final opening = unfold ? const Duration(milliseconds: 640) : fade;
  Widget transition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
    Widget child,
  ) => SynastryReportTransition(
    animation: animation,
    historyTarget: historyTarget,
    orbColor: color,
    fullScreen: true,
    openingButton: unfold ? origin : null,
    child: child,
  );

  final result = report == null
      ? _ManualResult(entry, fromHistory)
      : PlayfulReport(
          report: report,
          fromHistory: fromHistory,
          staffNumber: entry.staffNumber,
          initialIssue: entry.issuedBadge,
          onIssue: onIssue,
        );

  // Keep the garden visible behind a new reading. Archived reports
  // still have their own full page and return to the history list.
  if (report != null && !fromHistory) {
    return SynastryReportDialogRoute(
      barrierLabel: MaterialLocalizations.of(context).closeButtonTooltip,
      barrierColor: const Color(0x59110e2b),
      transitionDuration: opening,
      flyOnClose: animateSave,
      transitionBuilder: transition,
      pageBuilder: (context, animation, _) => _ReportPopup(result),
    );
  }

  return PageRouteBuilder<void>(
    opaque: report != null,
    barrierColor: report == null ? Colors.black38 : null,
    transitionDuration: opening,
    reverseTransitionDuration: animateSave
        ? synastryReportDismissDuration
        : fade,
    pageBuilder: (context, _, _) => result,
    transitionsBuilder: transition,
  );
}

class _ReportPopup extends StatelessWidget {
  const _ReportPopup(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, bounds) {
        final size = Size(
          math.min(420, bounds.maxWidth * .87),
          math.min(840, bounds.maxHeight * .88),
        );
        // Keep the three meter labels on one line on narrow phones.
        // Below this scale, let the reading scroll instead of shrinking further.
        final scale = (size.width / 336).clamp(.82, 1.0);
        final layout = size / scale;
        return Dialog(
          insetPadding: EdgeInsets.zero,
          constraints: BoxConstraints.tight(size),
          elevation: 0,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xbafff5e6), width: 1.2),
          ),
          clipBehavior: Clip.antiAlias,
          child: FittedBox(
            child: SizedBox.fromSize(
              size: layout,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(size: layout),
                child: child,
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _ManualResult extends StatelessWidget {
  const _ManualResult(this.entry, this.fromHistory);
  final PlayfulEntry entry;
  final bool fromHistory;

  @override
  Widget build(BuildContext sheet) {
    final pair = '${entry.person}  ×  ${entry.name}';
    final score = entry.score!;
    final reduce = synastryReduceMotion(sheet);
    final theme = Theme.of(sheet);
    final tone = theme.brightness == Brightness.dark
        ? const Color(0xffffd58c)
        : const Color(0xff5e4565);

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(26),
                clipBehavior: Clip.antiAlias,
                child: SynastryReportGarden(
                  fromHistory: fromHistory,
                  child: ColoredBox(
                    color: theme.colorScheme.surface.withValues(alpha: .72),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  pair,
                                  style: theme.textTheme.titleMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                onPressed: () => Navigator.pop(sheet),
                                icon: const JovianIcon(Icons.close_rounded),
                                tooltip: sheet.uiLabel('关闭'),
                              ),
                            ],
                          ),
                          UiText('默契度', style: theme.textTheme.labelLarge),
                          TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: reduce ? score.toDouble() : 0,
                              end: score.toDouble(),
                            ),
                            duration: reduce
                                ? Duration.zero
                                : const Duration(milliseconds: 820),
                            curve: Curves.easeOutCubic,
                            builder: (_, value, _) => Text(
                              '${value.round()}%',
                              style: theme.textTheme.displayMedium?.copyWith(
                                color: tone,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          UiText(
                            entry.title,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          UiText(
                            entry.quip ?? '',
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 8),
                          UiText(
                            '趣味合盘 · 仅供娱乐',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: () => Navigator.pop(sheet),
                            child: UiText(fromHistory ? '返回合盘记录' : '返回趣味合盘'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
