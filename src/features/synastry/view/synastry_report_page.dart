import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../ui/frosted_glass.dart';

import '../../../ui/jovian_icon.dart';
import '../../../ui/interface_language.dart';
import '../../../ui/report_body.dart';
import '../../account/account.dart';
import '../control/synastry_page_controller.dart';
import '../model/synastry_relationship.dart';
import 'synastry_orb_field.dart';
import 'synastry_report_overview.dart';
import 'synastry_report_transition.dart';
import 'synastry_share_sheet.dart';

RawDialogRoute<void> synastryReportRoute(
  BuildContext context, {
  required Widget content,
  required AccountController? account,
  required ValueGetter<bool> sharePreviewAvailable,
  required ValueGetter<String?> sharePair,
  required Listenable shareChanges,
  ValueGetter<Offset?>? historyTarget,
  SynastryArchiveCardFlight? archiveCard,
}) {
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final motion = !synastryReduceMotion(context);
  final cardFlight = motion ? archiveCard : null;
  final orbColor = motion && historyTarget != null
      ? nextSynastryOrbColor()
      : null;
  return _ReportRoute(
    barrierLabel: MaterialLocalizations.of(context).closeButtonTooltip,
    barrierColor: Theme.of(context).colorScheme.shadow.withValues(alpha: .32),
    transitionDuration: cardFlight != null
        ? synastryArchiveOpenDuration
        : motion
        ? const Duration(milliseconds: 250)
        : Duration.zero,
    shrinkToCard: cardFlight != null,
    flyOnClose: orbColor != null,
    pageBuilder: (context, animation, _) => themes.wrap(
      _ReportDialog(
        account: account,
        sharePreviewAvailable: sharePreviewAvailable,
        sharePair: sharePair,
        shareChanges: shareChanges,
        content: content,
        animation: animation,
        historyTarget: motion ? historyTarget : null,
        orbColor: orbColor,
        archiveCard: cardFlight,
      ),
    ),
    transitionBuilder: (_, _, _, child) => child,
  );
}

class _ReportRoute extends RawDialogRoute<void> {
  _ReportRoute({
    required super.pageBuilder,
    required super.barrierLabel,
    required super.barrierColor,
    required super.transitionDuration,
    required super.transitionBuilder,
    required this.flyOnClose,
    required this.shrinkToCard,
  });

  final bool flyOnClose;
  final bool shrinkToCard;

  @override
  Duration get reverseTransitionDuration {
    if (shrinkToCard) return synastryArchiveCloseDuration;
    if (flyOnClose) return synastryReportDismissDuration;
    return super.reverseTransitionDuration;
  }

  @override
  Curve get barrierCurve => flyOnClose
      ? const Interval(.63, 1, curve: Curves.easeIn)
      : super.barrierCurve;
}

class _ReportDialog extends StatelessWidget {
  const _ReportDialog({
    required this.content,
    required this.account,
    required this.sharePreviewAvailable,
    required this.sharePair,
    required this.shareChanges,
    required this.animation,
    required this.historyTarget,
    required this.orbColor,
    required this.archiveCard,
  });

  final Widget content;
  final AccountController? account;
  final ValueGetter<bool> sharePreviewAvailable;
  final ValueGetter<String?> sharePair;
  final Listenable shareChanges;
  final Animation<double> animation;
  final ValueGetter<Offset?>? historyTarget;
  final Color? orbColor;
  final SynastryArchiveCardFlight? archiveCard;

  Future<void> _share(BuildContext context) => showSynastryShareSheet(
    context,
    account: account,
    previewAvailable: sharePreviewAvailable,
    readPair: sharePair,
    changes: shareChanges,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SynastryReportTransition(
      animation: animation,
      historyTarget: historyTarget,
      orbColor: orbColor,
      archiveCard: archiveCard,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: context.uiLabel('合盘报告'),
        child: Material(
          key: const ValueKey('synastry-report-panel'),
          color: colors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.outlineVariant),
          ),
          elevation: 16,
          shadowColor: colors.shadow.withValues(alpha: .36),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 9, 9, 7),
                child: Row(
                  children: [
                    Expanded(
                      child: UiText('合盘报告', style: theme.textTheme.titleLarge),
                    ),
                    ListenableBuilder(
                      listenable: shareChanges,
                      builder: (context, _) => Tooltip(
                        message: context.uiLabel('分享合盘报告'),
                        child: TextButton(
                          onPressed: sharePreviewAvailable()
                              ? () => _share(context)
                              : null,
                          child: const UiText('分享'),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: context.uiLabel('关闭合盘报告'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const JovianIcon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              Expanded(
                child: SingleChildScrollView(
                  key: const PageStorageKey('synastry-report-paper'),
                  padding: const EdgeInsets.fromLTRB(13, 14, 13, 18),
                  child: content,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SynastryCurrentReading extends StatelessWidget {
  const SynastryCurrentReading({
    super.key,
    required this.controller,
    required this.edition,
    required this.relationships,
    required this.first,
    required this.second,
    this.ownerPhoto,
    this.retryComparison,
    this.openAccount,
    this.openPermissions,
  });

  final SynastryPageController controller;
  final SynastryEdition edition;
  final Set<SynastryRelationship> relationships;
  final SynastryReportPerson first;
  final SynastryReportPerson second;
  final Future<Uint8List?>? ownerPhoto;
  final VoidCallback? retryComparison;
  final VoidCallback? openAccount;
  final VoidCallback? openPermissions;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, controller.account]),
    builder: (context, _) {
      final report = controller.report;
      final chart = controller.result;
      final hasSession = controller.hasSession;
      final needsPermission = controller.needsPermission;
      final fullReading = report == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SynastryReadingPaper(
                  key: ObjectKey(report),
                  body: report,
                  edition: controller.reportEdition ?? edition,
                  lockedRelationships: relationships,
                  savedAt: controller.savedAt,
                  fromArchive: controller.reportFromArchive,
                ),
                if (controller.needsSave)
                  TextButton(
                    onPressed: controller.busy ? null : controller.retrySave,
                    child: const UiText('重试存档'),
                  ),
              ],
            );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (controller.busy || controller.restoringLatest)
            LinearProgressIndicator(semanticsLabel: context.uiLabel('正在处理合盘')),
          if (chart != null)
            FutureBuilder<Uint8List?>(
              future: ownerPhoto,
              builder: (context, snapshot) {
                final photo = snapshot.data;
                return SynastryReportOverview(
                  result: chart,
                  edition: edition,
                  first: photo == null
                      ? first
                      : (name: first.name, image: MemoryImage(photo)),
                  second: second,
                  sample: controller.usesSampleProfiles,
                  approximate: controller.usesApproximateBirthTime,
                  firstChart: controller.a,
                  secondChart: controller.b,
                  fullReading: fullReading,
                  openFullReading:
                      fullReading != null && controller.reportFromArchive,
                );
              },
            ),
          if (controller.message case final message?) _Notice(message),
          if (chart != null && controller.usesApproximateBirthTime)
            const _Notice('本次合盘使用了暂估的出生时间，盘面会随实际时间变化。'),
          if (fullReading != null && chart == null) fullReading,
          if (chart != null && report == null) ...[
            if (controller.usesSampleProfiles)
              const _Notice('当前使用测试资料，未生成在线解读。')
            else ...[
              if (hasSession &&
                  (!controller.summaryConfigured || needsPermission))
                OutlinedButton(
                  onPressed: controller.busy
                      ? null
                      : controller.restoreComparedReport,
                  child: const UiText('查看此组合已存解读'),
                ),
              if (!controller.summaryConfigured)
                const _Notice('在线解读服务暂未配置。')
              else if (!hasSession || needsPermission)
                OutlinedButton(
                  onPressed: hasSession
                      ? openPermissions ?? openAccount
                      : openAccount,
                  child: UiText(hasSession ? '前往 AI 授权' : '登录或进入游客体验后生成解读'),
                )
              else
                FilledButton(
                  onPressed: controller.busy
                      ? null
                      : () => controller.generateSummary(edition: edition),
                  child: const UiText('生成合盘解读'),
                ),
            ],
          ] else if (!controller.busy &&
              !controller.restoringLatest &&
              report == null) ...[
            if (controller.latestRestoreFailed) const _Notice('暂时无法读取已存合盘。'),
            if (retryComparison case final retry?)
              OutlinedButton(
                onPressed: controller.canCompare ? retry : null,
                child: const UiText('重新合盘'),
              )
            else
              TextButton(
                onPressed: controller.restoreLatest,
                child: const UiText('重试读取'),
              ),
          ],
        ],
      );
    },
  );
}

class SynastryReadingPaper extends StatefulWidget {
  const SynastryReadingPaper({
    super.key,
    required this.body,
    required this.edition,
    required this.savedAt,
    required this.fromArchive,
    this.lockedRelationships,
    this.statusLabel,
  });

  final String body;
  final SynastryEdition edition;
  final DateTime? savedAt;
  final bool fromArchive;
  final Set<SynastryRelationship>? lockedRelationships;
  final String? statusLabel;

  @override
  State<SynastryReadingPaper> createState() => _ReadingPaperState();
}

class _ReadingPaperState extends State<SynastryReadingPaper> {
  static final _relationshipsByLabel = {
    for (final relationship in SynastryRelationship.values)
      relationship.label: relationship,
  };
  static final _headings = RegExp(
    '^## (${_relationshipsByLabel.keys.map(RegExp.escape).join('|')})'
    r'[ \t]*\r?$',
    multiLine: true,
  );

  late SynastryRelationship _selected = widget.edition.relationship;
  late final _sections = _split(widget.body);

  Map<SynastryRelationship, String> _split(String body) {
    final matches = _headings.allMatches(body).toList(growable: false);
    final locked = widget.lockedRelationships != null;
    if (matches.isEmpty ||
        (!locked && body.substring(0, matches.first.start).trim().isNotEmpty)) {
      return {};
    }
    final results = <SynastryRelationship, String>{};
    for (var index = 0; index < matches.length; index++) {
      final match = matches[index];
      final relationship = _relationshipsByLabel[match[1]]!;
      if (results.containsKey(relationship)) {
        if (locked) continue;
        return {};
      }
      results[relationship] = body
          .substring(
            match.end,
            index + 1 < matches.length ? matches[index + 1].start : body.length,
          )
          .trim();
    }
    return results;
  }

  String _bodyFor(SynastryRelationship relationship) =>
      _sections[relationship] ??
      (_sections.isEmpty && relationship == widget.edition.relationship
          ? widget.body
          : '');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = widget.savedAt?.toLocal();
    final subtitle = widget.statusLabel != null
        ? context.uiLabel(widget.statusLabel!)
        : date == null
        ? context.uiLabel('本次解读暂未存档')
        : '${context.uiLabel('已存档 · ')}${MaterialLocalizations.of(context).formatMediumDate(date)}';
    final locked = widget.lockedRelationships;
    final section = _sections.containsKey(_selected)
        ? _selected
        : _sections.keys.firstOrNull;
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 11,
          children: [
            UiText('合盘解读', style: theme.textTheme.titleLarge),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (widget.fromArchive)
              UiText(
                '从合盘存档读取',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            if (locked == null && _sections.length > 1)
              Wrap(
                spacing: 6,
                runSpacing: 2,
                children: [
                  for (final relationship in _sections.keys)
                    FrostedChip(
                      child: ChoiceChip(
                        label: UiText(relationship.label),
                        selected: relationship == section,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _selected = relationship),
                      ),
                    ),
                ],
              ),
            const Divider(height: 1),
            if (locked == null) ...[
              if (section != null)
                ReportHeading(context.uiLabel(section.label)),
              ReportBody(_sections[section] ?? widget.body),
            ] else
              for (final relationship in SynastryRelationship.values)
                if (locked.contains(relationship)) ...[
                  ReportHeading(context.uiLabel(relationship.label)),
                  if (_bodyFor(relationship) case final text
                      when text.trim().isNotEmpty)
                    ReportBody(text)
                  else
                    const _Notice('本次未生成所选关系的解读。'),
                ],
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Semantics(
      liveRegion: true,
      child: UiText(text, textAlign: TextAlign.start),
    ),
  );
}
