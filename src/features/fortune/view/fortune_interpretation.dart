import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/report_body.dart';
import '../../account/account.dart'
    show ArchivedReport, GuestReportRetentionButton;
import '../control/fortune_page_controller.dart';
import '../model/online_fortune.dart';
import 'fortune_period_overview.dart';
import 'fortune_timeline.dart';
import 'fortune_report_history.dart';
import 'fortune_report_origin.dart';

class FortuneInterpretation extends StatelessWidget {
  const FortuneInterpretation({
    super.key,
    required this.fortune,
    required this.openAiPermissions,
  });

  final FortunePageController fortune;
  final VoidCallback openAiPermissions;

  @override
  Widget build(BuildContext context) {
    if (fortune.online == null && !fortune.hasReport) {
      return const _FortuneCard(
        title: '运势解读',
        children: [_FortuneStatus('解读服务暂未配置。')],
      );
    }
    final report = fortune.published;
    final needsAuthorization = fortune.needsAiAuthorization;
    final controls = _FortuneCard(
      title: '运势解读',
      children: [
        if (fortune.loadingReport) const _FortuneStatus('正在读取已存解读…'),
        if (fortune.generating) const _FortuneStatus('正在生成解读…'),
        if (fortune.reportError case final error?) ...[
          _FortuneStatus(error),
          OutlinedButton(
            onPressed: fortune.busy
                ? null
                : () => fortune.readReport(retry: true),
            child: const UiText('重试读取'),
          ),
        ],
        if (fortune.generationError case final error?) _FortuneStatus(error),
        if (needsAuthorization && !fortune.generating) ...[
          const _FortuneStatus('请先开启运势在线解读授权。'),
          OutlinedButton(
            onPressed: openAiPermissions,
            child: const UiText('前往 AI 授权'),
          ),
        ],
        if (!needsAuthorization &&
            !fortune.loadingReport &&
            !fortune.generating &&
            fortune.reportError == null &&
            !fortune.hasReport)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: fortune.canGenerate ? fortune.generate : null,
              child: UiText(fortune.generationError == null ? '解读' : '重试生成'),
            ),
          ),
        if (fortune.savedReport case final archived?)
          FortuneSavedArchive(
            key: ValueKey(archived.entry.id),
            report: archived,
            fortune: fortune,
          ),
        if (report != null) ...[
          ReportOriginLabel(fortuneReadingOrigin(report)),
          UiText(
            fortune.reportSaved
                ? '已存档，可随时回看'
                : fortune.saving
                ? '正在存档…'
                : '暂未存档',
          ),
          // A published report can be retained after it is copied to account history.
          if (fortune.reportSaved)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GuestReportRetentionButton(account: fortune.account),
            ),
          if (fortune.needsSave)
            OutlinedButton(
              onPressed: fortune.busy ? null : fortune.retrySave,
              child: const UiText('重试存档'),
            ),
        ],
      ],
    );
    if (report == null) return controls;
    final tone = FortunePaperTone.forPeriod(report.period);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        controls,
        FortuneTimeline(
          accent: tone.accent,
          paper: tone.notePaper,
          items: [
            for (final MapEntry(:key, :value) in fortuneSectionTitles.entries)
              FortuneTimelineItem(
                icon: switch (key) {
                  'wealth' => Icons.account_balance_wallet_rounded,
                  'romance' => Icons.favorite_rounded,
                  _ => Icons.auto_awesome_rounded,
                },
                title: UiText(value),
                featured: key == 'overall',
                tone: switch (key) {
                  'wealth' => FortuneTimelineTone.lime,
                  'romance' => FortuneTimelineTone.coral,
                  _ => null,
                },
                minimumMarkerHeight: switch (key) {
                  'overall' => 72,
                  'wealth' => 56,
                  _ => 46,
                },
                markerCoverage: key == 'romance' ? .48 : .72,
                gapAfter: key == 'overall' ? 17 : 30,
                child: ReportBody(report.sections[key]!),
              ),
          ],
        ),
      ],
    );
  }
}

class FortuneSavedArchive extends StatelessWidget {
  const FortuneSavedArchive({
    super.key,
    required this.report,
    required this.fortune,
  });

  final ArchivedReport report;
  final FortunePageController fortune;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          report.entry.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      FortuneArchiveDates(
        key: ValueKey(report.entry.id),
        report: report,
        fortune: fortune,
      ),
      const UiText('已存档'),
      GuestReportRetentionButton(account: fortune.account),
      // The same archive can open from the current cycle or without a loaded chart.
      ReportBody(
        report.body,
        origin: fortuneArchiveOrigin(report.context, report.body),
      ),
    ],
  );
}

class FortuneAdvice extends StatefulWidget {
  const FortuneAdvice({
    super.key,
    required this.onRequest,
    this.groups,
    this.loading = false,
    this.error,
  });

  final VoidCallback? onRequest;
  final List<FortuneAdviceGroup>? groups;
  final bool loading;
  final String? error;

  @override
  State<FortuneAdvice> createState() => _FortuneAdviceState();
}

class _FortuneAdviceState extends State<FortuneAdvice> {
  bool _details = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final english = context.uiLanguage == InterfaceLanguage.english;
    final groups = widget.loading || widget.error != null
        ? null
        : widget.groups;
    final hasEvidence = groups?.any((group) => group.items.isNotEmpty) == true;
    return _FortuneCard(
      title: '提运建议',
      children: [
        const UiText('数字、饰品和颜色供日常象征搭配参考。'),
        OutlinedButton(
          onPressed: widget.loading ? null : widget.onRequest,
          child: UiText(widget.error == null ? '按盘面获取建议' : '重试获取建议'),
        ),
        if (widget.loading) const _FortuneStatus('正在读取提运建议…'),
        if (widget.error case final error?) _FortuneStatus(error),
        if (groups != null) ...[
          if (hasEvidence)
            Semantics(
              expanded: _details,
              child: TextButton(
                onPressed: () => setState(() => _details = !_details),
                child: UiText(_details ? '收起依据' : '查看建议依据'),
              ),
            ),
          for (final group in groups) ...[
            Semantics(
              header: true,
              child: UiText('幸运${group.kind}', style: theme.titleMedium),
            ),
            if (group.items.isEmpty) const UiText('目前没有可确认主题的对应建议。'),
            for (final item in group.items) ...[
              Text(item.options.join(english ? ', ' : '、')),
              Text(
                english
                    ? '${context.uiLabel(_methodLabels[item.method]!)} · ${context.uiLabel('主题')} ${item.theme}'
                    : '${_methodLabels[item.method]} · ${item.theme}主题',
                style: theme.bodySmall,
              ),
              if (_details) ...[
                Text(item.reason),
                Text('${context.uiLabel('来源：')}${item.source}'),
                for (final limit in item.limitations) Text(limit),
              ],
            ],
          ],
        ],
      ],
    );
  }
}

const _methodLabels = {'bazi': '八字', 'ziwei': '紫微', 'western': '西方星盘'};

class _FortuneCard extends StatelessWidget {
  const _FortuneCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: UiText(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          ...children,
        ],
      ),
    ),
  );
}

class _FortuneStatus extends StatelessWidget {
  const _FortuneStatus(this.message);

  final String message;

  @override
  Widget build(BuildContext context) =>
      Semantics(liveRegion: true, child: UiText(message));
}
