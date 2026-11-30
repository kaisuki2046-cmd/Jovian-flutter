import '../../../ui/report_body.dart';
import '../model/online_fortune.dart';

// Old archives used the same three section titles and lacked generationMode.
const _noMatch = {
  'overall': '本期暂无足够资料判断整体趋势。',
  'wealth': '本期暂无足够资料判断财运趋势。',
  'romance': '本期暂无足够资料判断桃花运。',
};

ReportOrigin fortuneReadingOrigin(PublishedFortune report) =>
    _origin(report.generationMode, () {
      return _noMatch.entries.every(
        (entry) => report.sections[entry.key] == entry.value,
      );
    });

ReportOrigin fortuneArchiveOrigin(Map<String, Object?> context, String body) {
  final mode = context['generationMode'];
  if (mode == null && !isFortuneRecordId(context['reportId'])) {
    return ReportOrigin.unknown;
  }
  return _origin(
    mode,
    () =>
        body ==
        [
          for (final entry in fortuneSectionTitles.entries)
            '## ${entry.value}\n\n${_noMatch[entry.key]}',
        ].join('\n\n'),
  );
}

ReportOrigin _origin(Object? generationMode, bool Function() isLegacyFallback) {
  return switch (generationMode) {
    'cloud_llm' => ReportOrigin.ai,
    'no_matching_knowledge' => ReportOrigin.local,
    null => isLegacyFallback() ? ReportOrigin.local : ReportOrigin.ai,
    _ => ReportOrigin.unknown,
  };
}
