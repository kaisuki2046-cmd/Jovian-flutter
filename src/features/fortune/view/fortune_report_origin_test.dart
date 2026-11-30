import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_fortune/jovian_fortune.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/report_body.dart';
import '../model/online_fortune.dart';
import 'fortune_report_origin.dart';

void main() {
  const noMatch = {
    'overall': '本期暂无足够资料判断整体趋势。',
    'wealth': '本期暂无足够资料判断财运趋势。',
    'romance': '本期暂无足够资料判断桃花运。',
  };
  final id = 'a' * 64;
  final legacy = {'reportId': id};
  final fallback = [
    for (final entry in fortuneSectionTitles.entries)
      '## ${entry.value}\n\n${noMatch[entry.key]}',
  ].join('\n\n');

  test('published source distinguishes cloud and all-local fallbacks', () {
    PublishedFortune report(String? mode) => PublishedFortune(
      id,
      id,
      id,
      FortunePeriod.day,
      noMatch,
      generationMode: mode,
    );

    expect(fortuneReadingOrigin(report('cloud_llm')), ReportOrigin.ai);
    expect(
      fortuneReadingOrigin(report('no_matching_knowledge')),
      ReportOrigin.local,
    );
    expect(fortuneReadingOrigin(report(null)), ReportOrigin.local);
    expect(report('cloud_llm').toJson()['generationMode'], 'cloud_llm');
  });

  testWidgets('old report history shows a source before the text', (
    tester,
  ) async {
    final cloud = fallback.replaceFirst(noMatch['overall']!, '从本周的工作安排开始。');
    expect(fortuneArchiveOrigin(legacy, cloud), ReportOrigin.ai);
    expect(fortuneArchiveOrigin(legacy, fallback), ReportOrigin.local);
    expect(fortuneArchiveOrigin(const {}, cloud), ReportOrigin.unknown);
    expect(
      fortuneArchiveOrigin({
        ...legacy,
        'generationMode': 'cloud_llm',
      }, fallback),
      ReportOrigin.ai,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReportBody(cloud, origin: fortuneArchiveOrigin(legacy, cloud)),
        ),
      ),
    );
    final label = find.text('AI 生成');
    final text = find.text('从本周的工作安排开始。');
    expect(label, findsOneWidget);
    expect(tester.getTopLeft(label).dy, lessThan(tester.getTopLeft(text).dy));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReportBody(
            fallback,
            origin: fortuneArchiveOrigin(legacy, fallback),
          ),
        ),
      ),
    );
    expect(find.text('本地规则结果'), findsOneWidget);
    expect(find.text('AI 生成'), findsNothing);
  });
}
