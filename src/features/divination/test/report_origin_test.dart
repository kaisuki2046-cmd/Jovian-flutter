import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../requests/legacy_reading_archive_codec.dart';
import '../view/guide_conversation.dart';
import '../view/legacy_reading_archive_view.dart';
import '../view/reading_report.dart';
import '../view/reading_report_dialog.dart';

class _Snapshot extends Fake implements GuideRitualSnapshot {
  @override
  String get question => '先核对哪一项？';

  @override
  GuideChart? get chart => null;
}

void main() {
  testWidgets('only a completed cloud report labels the entry and reader', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final report = parseSavedProReport({
      'tarot': '塔罗解读正文。',
      'liuyao': '六爻解读正文。',
      'meihua': '梅花解读正文。',
    });
    Future<void> checkReader({required bool hasReport}) async {
      final label = hasReport ? '查看解读报告' : '查看三套盘面';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ReadingReportEntry(
                label: label,
                hasReport: hasReport,
                onPressed: () => Navigator.of(context).push(
                  readingReportRoute(
                    context,
                    OnlineReading(
                      _Snapshot(),
                      report: hasReport ? report : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final mark = find.text('AI 生成');
      final expected = hasReport ? findsOneWidget : findsNothing;
      expect(mark, expected);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(ReadingReportDialog), matching: mark),
        expected,
      );
      if (hasReport) expect(find.text('塔罗解读正文。'), findsOneWidget);
      await tester.tap(find.byTooltip('关闭报告'));
      await tester.pumpAndSettle();
    }

    await checkReader(hasReport: false);
    await checkReader(hasReport: true);
  });

  testWidgets(
    'follow-ups display their own origin on current and legacy paths',
    (tester) async {
      const followUp = (
        question: '还有什么建议？',
        answer: '先核对时间。',
        explanation: null,
        nextSteps: <String>[],
        evidenceIds: <String>[],
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GuideFollowUpList(followUps: [followUp], evidence: []),
          ),
        ),
      );
      expect(find.text('AI 生成'), findsOneWidget);
      expect(find.text(followUp.answer), findsOneWidget);

      Map<String, Object> reply(String answer, [String? source]) => {
        'schemaVersion': 1,
        'answer': answer,
        if (source != null) 'source': source,
      };
      final archived = decodeLegacyGuideConversations(
        jsonEncode({
          'threads': [
            {
              'id': 'legacy-origins',
              'updatedAt': 1700000000000,
              'messages': [
                {
                  'id': 1,
                  'kind': 'readingSession',
                  'snapshot': {
                    'method': 'combined',
                    'ruleVersion': 'tarot-liuyao-meihua-v1',
                    'stage': 'reading',
                    'question': '之前的问题',
                    'focus': '',
                    'report': reply('旧版云端报告。', 'model'),
                    'followUps': [
                      {'question': '问题一', 'report': reply('旧版规则回复。', 'local')},
                      {'question': '问题二', 'report': reply('旧版云端回复。', 'model')},
                      {'question': '问题三', 'report': reply('未知来源回复。')},
                    ],
                  },
                },
              ],
            },
          ],
        }),
      ).single;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LegacyReadingArchiveView(
              conversation: archived,
              openReport: (_) {},
              close: () {},
            ),
          ),
        ),
      );
      await tester.tap(find.text('旧版综合算事'));
      await tester.pumpAndSettle();

      // A cloud main report does not determine the source of later replies.
      for (final (text, label) in [
        ('旧版云端报告。', 'AI 生成'),
        ('旧版规则回复。', '本地规则结果'),
        ('旧版云端回复。', 'AI 生成'),
        ('未知来源回复。', '生成来源未记录'),
      ]) {
        final reply = find.ancestor(
          of: find.text(text),
          matching: find.byType(GuideFollowUpReply),
        );
        expect(
          find.descendant(of: reply, matching: find.text(label)),
          findsOneWidget,
        );
      }
    },
  );
}
