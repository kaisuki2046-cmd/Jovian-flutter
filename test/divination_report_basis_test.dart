import 'package:flutter_test/flutter_test.dart';
import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/divination/view/offline_report_sample.dart';
import '../src/features/divination/view/reading_report.dart';

Future<List<TextSpan>> _render(
  WidgetTester tester,
  ReadingReportMethod method,
  String paragraph, {
  Brightness brightness = Brightness.light,
  bool savedText = false,
}) async {
  final data = offlineReportSample().report!.toJson();
  (data[method.name] as List).first = {'text': paragraph, 'detail': '进阶解读。'};
  final report = savedText
      ? parseSavedProReport({
          for (final m in ReadingReportMethod.values) m.name: paragraph,
        })
      : parseProReport(data);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Scaffold(
        body: ReadingReportSection(
          report: report,
          method: method,
          paragraphIndex: 0,
        ),
      ),
    ),
  );
  final widget = tester.widget<Text>(find.text(paragraph.replaceAll('**', '')));
  return (widget.textSpan! as TextSpan).children!.cast<TextSpan>();
}

void main() {
  testWidgets('三份旧报告的综述只留白话判断，综述和行动建议沿用白话字重，不改存档', (tester) async {
    const action = '行动建议 · 今晚先**核对安排**。';
    for (final (method, source, expected) in [
      (
        ReadingReportMethod.liuyao,
        '六爻显示今天思虑多、压力在，但并非不可化解。世爻父母持世，你对自己要求高，容易因外部标准而焦虑；'
            '妻财动生官鬼，注意利益纠纷；子孙空亡化兄弟，福神无力，需靠自己稳住。变卦屯卦提示开头难，后渐顺，只要不急于求成，能平稳度过。',
        '今天思虑多、压力在，但并非不可化解。你对自己要求高，容易因外部标准而焦虑；'
            '注意利益纠纷；需靠自己稳住。开头难，后渐顺，只要不急于求成，能平稳度过。',
      ),
      (
        ReadingReportMethod.meihua,
        '梅花易数显示沟通有进展。体用比和，变卦水地比提示对方愿意**一起商量**。',
        '沟通有进展。对方愿意一起商量。',
      ),
      (
        ReadingReportMethod.tarot,
        '星币三正位说明可以**共同分工**，恋人和父母都愿意帮忙。',
        '可以共同分工，恋人和父母都愿意帮忙。',
      ),
    ]) {
      final data = offlineReportSample().report!.toJson();
      final items = data[method.name] as List;
      final raw = '综述 · $source\n$action';
      items.last = {'text': raw};
      final report = parseSavedProReport(data) as ProParagraphReport;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReadingReportSection(
              report: report,
              method: method,
              paragraphIndex: items.length - 1,
            ),
          ),
        ),
      );
      for (final (title, prose) in [('综述', expected), ('行动建议', '今晚先核对安排。')]) {
        final widget = tester.widget<Text>(find.text('$title · $prose'));
        if (method != ReadingReportMethod.meihua) {
          expect(widget.style?.fontFamily, 'JovianReadingSC');
        }
        expect(widget.style?.fontWeight, const FontWeight(550));
        expect(widget.style?.shadows, isNull);
      }
      expect(report.sections[method.name]!.last.text, raw);
    }
  });

  testWidgets('六爻的连续盘面依据沿用首句样式，其余正文统一中粗字重', (tester) async {
    const first = '本卦兑为泽，世爻六位未土父母持世，应爻三位丑土父母。';
    const more = '世爻临青龙，本有吉象，但月建子水耗土，日辰卯木克土，兑为泽世应俱为父母土，且相冲，';
    final spans = await _render(
      tester,
      ReadingReportMethod.liuyao,
      first + more.replaceFirst('青龙', '**青龙**') + '说明双方**仍需协调时间**。',
    );
    expect(spans.first.text, first);
    expect(spans.first.style!.foreground, isNull);
    expect(spans.first.style!.color!.toARGB32(), 0xab14161b);
    expect(spans[1].text, more);
    expect(spans[1].style, spans.first.style);
    expect(spans[2].text, '说明双方仍需协调时间。');
    expect(spans[2].style?.fontWeight, const FontWeight(550));
  });

  testWidgets('六爻按整句显示动生、动化和六亲，不在一句中截断字号', (tester) async {
    const opening = '二爻卯木动化寅木妻财，四爻亥水动化申金兄弟。';
    const relations = '妻财动生官鬼，子孙动化兄弟，';
    const reading = '显示今天财务或资源方面可能有小波动，同时人际关系上易有竞争或分歧。';
    const change = '二爻卯木临勾陈，动而化进神，但被日辰卯木并起，';
    const conclusion = '力量增强，需防因钱财或利益引发不快。';
    final spans = await _render(
      tester,
      ReadingReportMethod.liuyao,
      opening +
          '妻财动生**官鬼**，子孙动化兄弟，' +
          reading.replaceFirst('财务或资源方面', '**财务或资源方面**') +
          change +
          conclusion,
    );
    expect(spans.map((span) => span.text), [
      opening,
      relations,
      reading,
      change,
      conclusion,
    ]);
    for (final i in [0, 1, 3]) {
      expect(spans[i].style, spans.first.style);
      expect(spans[i].style!.fontWeight, FontWeight.w300);
    }
    for (final i in [2, 4]) {
      expect(spans[i].style?.fontWeight, const FontWeight(550));
      expect(spans[i].style?.fontSize, isNull);
    }
  });

  testWidgets('梅花易数的体用、生克、互卦及变卦在解读中间也按依据显示', (tester) async {
    final spans = await _render(
      tester,
      ReadingReportMethod.meihua,
      '本卦水雷屯。双方已有分工。体卦为震木，用卦为坎水，水生木，用生体说明**能得到支持**。'
      '互卦山地剥，变卦水地比，下一步还要看对方能否如约到场。',
      brightness: Brightness.dark,
    );
    expect(
      spans.where((s) => s.style == spans.first.style).map((s) => s.text),
      ['本卦水雷屯。', '体卦为震木，用卦为坎水，水生木，用生体', '互卦山地剥，变卦水地比，'],
    );
    final prose = spans.where((s) => s.style != spans.first.style);
    expect(prose.map((s) => s.text), [
      '双方已有分工。',
      '说明能得到支持。',
      '下一步还要看对方能否如约到场。',
    ]);
    for (final span in prose) {
      expect(span.style?.fontWeight, const FontWeight(550));
      expect(span.style?.shadows, isNull);
    }
  });

  testWidgets('梅花易数解释中单独出现的术语与上下文同字号同字重', (tester) async {
    const opening = '本卦风泽中孚，体卦兑金，用卦巽木，体克用。';
    const prose = '你对今天的事情有较强的掌控力。但体克用也意味着消耗，需注意别因过度主导而忽略他人感受。';
    for (final savedText in [false, true]) {
      final spans = await _render(
        tester,
        ReadingReportMethod.meihua,
        opening + prose.replaceFirst('体克用', '**体克用**'),
        savedText: savedText,
      );
      expect(spans.map((s) => s.text), [opening, prose]);
      expect(spans.first.style!.fontSize, isNotNull);
      expect(spans.last.style!.fontSize, isNull);
      expect(spans.last.style!.fontWeight, const FontWeight(550));
    }
    final spans = await _render(
      tester,
      ReadingReportMethod.meihua,
      '体克用也意味着消耗。你可以先听听对方的想法。',
    );
    expect(spans.single.style!.fontWeight, const FontWeight(550));
    final titled = await _render(
      tester,
      ReadingReportMethod.meihua,
      '互卦 · 途中衔接值得留意。若换乘时间太短，会比较疲惫。',
    );
    expect(titled.first.text, '互卦 · 途中衔接值得留意。');
    expect(titled.first.style!.fontSize, isNotNull);
  });

  testWidgets('补充的干支、带括号的五行和动爻与前后正文分开', (tester) async {
    final liuyao = await _render(
      tester,
      ReadingReportMethod.liuyao,
      '本卦兑为泽。双方还在商量，丑未相冲说明时间上存在分歧。',
    );
    expect(liuyao[2].text, '丑未相冲');
    expect(liuyao[2].style, liuyao.first.style);
    final meihua = await _render(
      tester,
      ReadingReportMethod.meihua,
      '本卦水雷屯。对方没有马上离开的打算。体卦为震（木），用卦为坎（水），动爻在五爻，事情还有转机。',
    );
    expect(meihua[1].text, '对方没有马上离开的打算。');
    expect(meihua[2].text, '体卦为震（木），用卦为坎（水），动爻在五爻，');
    expect(meihua[2].style, meihua.first.style);
  });

  testWidgets('旧版报告保留日常用语，塔罗不套用卦爻样式', (tester) async {
    const advice = '父母和兄弟都希望你能马上离开，世爻提示先听对方的想法。自动化能节省时间。';
    final spans = await _render(
      tester,
      ReadingReportMethod.liuyao,
      '本卦兑为泽。$advice应爻临白虎，说明双方仍有分歧。',
      savedText: true,
    );
    expect(spans[1].text, advice);
    expect(spans[1].style?.fontWeight, const FontWeight(550));
    expect(spans[2].style, spans.first.style);
    final changes = await _render(
      tester,
      ReadingReportMethod.liuyao,
      '本卦兑为泽。妻财 动生 官鬼，兄弟化子孙，说明有新的分工。',
    );
    expect(changes[1].text, '妻财 动生 官鬼，兄弟化子孙，');
    expect(changes[1].style, changes.first.style);
    final tarot = await _render(
      tester,
      ReadingReportMethod.tarot,
      '现状 · 星币三正位。青龙是对方的代号。',
    );
    expect(tarot.last.text, '青龙是对方的代号。');
    expect(tarot.last.style?.fontWeight, const FontWeight(550));
    expect(tarot.last.style?.fontSize, isNull);
  });
}
