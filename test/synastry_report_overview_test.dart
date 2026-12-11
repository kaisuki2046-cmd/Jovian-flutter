import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/synastry/model/synastry_relationship.dart';
import '../src/features/synastry/view/synastry_report_overview.dart';
import '../src/ui/theme.dart';

const _comparison = <String, Object?>{
  'comparison': {
    'sections': [
      {
        'system': 'bazi',
        'coverage': 'complete',
        'evidence': [
          {'direction': 'mutual', 'observation': '双方地支对照'},
          {'direction': 'a_to_b', 'observation': '来自 A 的盘面观察'},
          {'direction': 'b_to_a', 'observation': '来自 B 的盘面观察'},
        ],
      },
      {
        'system': 'western',
        'coverage': 'limited',
        'limitation': '出生时辰不明，宫位暂不可用。',
        'evidence': [],
      },
    ],
  },
};

const _chart = <String, Object?>{
  'timeKnown': true,
  'bazi': {
    'rawResult': [
      {
        'analysis': {
          'L2': {
            'assessments': {
              'fiveElementStrength': {
                'elements': [
                  {'element': '木', 'score': 4},
                  {'element': '火', 'score': 2},
                  {'element': '土', 'score': 1},
                  {'element': '金', 'score': 1},
                  {'element': '水', 'score': 2},
                ],
              },
            },
          },
        },
      },
    ],
  },
};

Future<void> _show(
  WidgetTester tester, {
  required Brightness brightness,
  required SynastryEdition edition,
  bool sample = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: jovianTheme(brightness),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: SynastryReportOverview(
            result: _comparison,
            edition: edition,
            first: (name: '晨', image: null),
            second: (name: '小雨', image: null),
            sample: sample,
            approximate: false,
            firstChart: _chart,
            secondChart: _chart,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final item = find.text(label);
  await tester.ensureVisible(item);
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void main() {
  for (final (edition, topic) in [
    (SynastryEdition.romance, '浪漫吸引'),
    (SynastryEdition.friendship, '兴趣共鸣'),
    (SynastryEdition.kinship, '情绪理解'),
    (SynastryEdition.collaboration, '执行协作'),
  ]) {
    testWidgets('shows ${edition.name} topics on a narrow display', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 690));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _show(
        tester,
        brightness: Brightness.light,
        edition: edition,
        sample: true,
      );
      expect(find.text('晨'), findsOneWidget);
      expect(find.text('小雨'), findsOneWidget);
      expect(find.text('示例资料'), findsOneWidget);
      expect(find.text('四维关系画像'), findsOneWidget);
      await _tap(tester, topic);
      expect(find.byKey(ValueKey(topic)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('switches financial and evidence perspectives in dark mode', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _show(
      tester,
      brightness: Brightness.dark,
      edition: SynastryEdition.collaboration,
    );
    await _tap(tester, '专项洞察');
    expect(find.text('双向财务互补'), findsOneWidget);
    expect(find.text('双方五行分布'), findsOneWidget);
    expect(find.text('40%'), findsNWidgets(2));
    await _tap(tester, 'A 看 B');
    expect(find.textContaining('晨 可以和 小雨'), findsOneWidget);
    await _tap(tester, '命理依据');
    expect(find.text('出生时辰不明，宫位暂不可用。'), findsOneWidget);
    await _tap(tester, '查看盘面依据 · 1 条');
    expect(find.text('来自 B 的盘面观察'), findsOneWidget);
    expect(find.text('来自 A 的盘面观察'), findsNothing);
    await _tap(tester, 'B 看 A');
    await _tap(tester, '查看盘面依据 · 1 条');
    expect(find.text('来自 A 的盘面观察'), findsOneWidget);
    expect(find.text('来自 B 的盘面观察'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
