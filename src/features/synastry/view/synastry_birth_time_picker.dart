import 'package:jovian_destiny/jovian_destiny.dart' show BirthTime;
import 'package:material_ui/material_ui.dart';

import '../../../ui/glass_popup.dart';
import '../../../ui/reading_glass.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/reading_theme.dart';
import '../../destiny/view/birth_display_labels.dart';
import '../../destiny/view/birth_time_date_picker.dart';
import '../model/synastry_birth_time.dart';

String synastryBirthTimeLabel(BuildContext context, BirthTime time) {
  final clock = birthTimeLabel(context, time);
  if (time is! SynastryApproximateTime) return clock;
  if (time.estimated) return '$clock · ${context.uiLabel('推测时间')}';
  final range =
      '${clockMinuteLabel(time.range.start)}–${clockMinuteLabel(time.range.end)}';
  return '$range · ${context.uiLabel('按 {time} 排盘').replaceFirst('{time}', clock)}';
}

enum _BirthTimeMethod {
  exact('知道精确出生时间'),
  range('知道出生时间段'),
  estimate('推测精确出生时间');

  const _BirthTimeMethod(this.label);
  final String label;
}

Future<BirthTime?> pickSynastryBirthTime(
  BuildContext context,
  BirthTime? time,
) async {
  final method = await showGlassSheet<_BirthTimeMethod>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: jovianPageWidth),
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: jovianPageGutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: popupButtonGap,
          children: [
            PopupHeading(
              Icons.schedule_rounded,
              UiText('选择出生时间', style: Theme.of(context).textTheme.titleLarge),
              tone: PopupTone.blue,
            ),
            for (final method in _BirthTimeMethod.values)
              OutlinedButton(
                onPressed: () => Navigator.pop(context, method),
                child: UiText(method.label),
              ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted || method == null) return null;
  final range = time is SynastryApproximateTime ? time.range : null;
  return switch (method) {
    _BirthTimeMethod.exact => pickBirthTime(
      context,
      time,
      requireKnownTime: true,
    ),
    _BirthTimeMethod.range => Navigator.of(context).push<BirthTime>(
      MaterialPageRoute(builder: (_) => _BirthTimeRangePage(initial: range)),
    ),
    _BirthTimeMethod.estimate => Navigator.of(context).push<BirthTime>(
      MaterialPageRoute(
        builder: (_) =>
            _BirthTimeQuestionnaire(range: range ?? SynastryTimeRange.wholeDay),
      ),
    ),
  };
}

class _BirthTimeRangePage extends StatefulWidget {
  const _BirthTimeRangePage({this.initial});

  final SynastryTimeRange? initial;

  @override
  State<_BirthTimeRangePage> createState() => _BirthTimeRangePageState();
}

class _BirthTimeRangePageState extends State<_BirthTimeRangePage> {
  late int _start = widget.initial?.start ?? 12 * 60;
  late int _end = widget.initial?.end ?? 14 * 60;

  Widget _rangeWheels(
    BuildContext context,
    int minute,
    ValueChanged<int> select,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      for (final wheel in birthTimeWheels(
        context,
        BirthTime(hour: minute ~/ 60, minute: minute % 60),
        (time) => select(birthTimeMinute(time)),
        requireKnownTime: true,
      ))
        Expanded(child: wheel),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final range = SynastryTimeRange(_start, _end);
    return _BirthTimeScreen(
      title: '选择出生时间段',
      children: [
        const UiText('请选择出生日期当天的时间段，合盘会暂用时段中点。'),
        const UiText('开始时间'),
        _rangeWheels(
          context,
          _start,
          (minute) => setState(() => _start = minute),
        ),
        const UiText('结束时间'),
        _rangeWheels(context, _end, (minute) => setState(() => _end = minute)),
        if (!range.isValid)
          UiText(
            '同一天内，结束时间要晚于开始时间。',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          )
        else
          Text(
            context
                .uiLabel('按 {time} 排盘')
                .replaceFirst('{time}', clockMinuteLabel(range.midpoint)),
          ),
        FilledButton(
          onPressed: range.isValid
              ? () => Navigator.pop(
                  context,
                  SynastryApproximateTime.midpoint(range),
                )
              : null,
          child: const UiText('使用这个时间段'),
        ),
      ],
    );
  }
}

class _BirthTimeQuestionnaire extends StatefulWidget {
  const _BirthTimeQuestionnaire({required this.range});

  final SynastryTimeRange range;

  @override
  State<_BirthTimeQuestionnaire> createState() =>
      _BirthTimeQuestionnaireState();
}

class _BirthTimeQuestionnaireState extends State<_BirthTimeQuestionnaire> {
  final _answers = <int, BirthTimeAnswer>{};
  final _current = <int, BirthTimeAnswer>{};
  late var _questions = birthTimeQuestions(widget.range, _answers);
  var _round = 1;
  BirthTimeEstimate? _result;

  void _finishRound() {
    setState(() {
      _answers.addAll(_current);
      _current.clear();
      _result = estimateBirthTime(widget.range, _answers);
      _questions = birthTimeQuestions(widget.range, _answers);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = _result;
    return _BirthTimeScreen(
      key: ValueKey((_round, result != null)),
      title: '推测精确出生时间',
      children: result == null
          ? [
              Text(
                context
                    .uiLabel('第 {round} 轮 · 已答 {done}/{total} 题')
                    .replaceFirst('{round}', '$_round')
                    .replaceFirst('{done}', '${_current.length}')
                    .replaceFirst('{total}', '${_questions.length}'),
                style: theme.textTheme.titleMedium,
              ),
              const UiText('请按出生记录或家人的回忆作答。没有线索时，选「不确定」。'),
              for (final (index, minute) in _questions.indexed)
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Text(
                          '${index + 1}. ${context.uiLabel('出生时间在 {time} 之前吗？').replaceFirst('{time}', clockMinuteLabel(minute))}',
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final (answer, label) in const [
                              (BirthTimeAnswer.yes, '是'),
                              (BirthTimeAnswer.no, '否'),
                              (BirthTimeAnswer.unsure, '不确定'),
                            ])
                              FrostedChip(
                                child: ChoiceChip(
                                  label: UiText(label),
                                  selected: _current[minute] == answer,
                                  onSelected: (selected) => setState(() {
                                    if (selected) {
                                      _current[minute] = answer;
                                    } else {
                                      _current.remove(minute);
                                    }
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              FilledButton(
                onPressed: _current.length == _questions.length
                    ? _finishRound
                    : null,
                child: const UiText('查看推测结果'),
              ),
            ]
          : [
              const UiText('可能的出生时间'),
              Text(
                clockMinuteLabel(result.minute),
                style: theme.textTheme.headlineMedium,
              ),
              Text(
                context
                    .uiLabel('参考可信度 {percent}%')
                    .replaceFirst('{percent}', '${result.confidence}'),
                style: theme.textTheme.titleMedium,
              ),
              Text(
                context
                    .uiLabel('累计 {total} 题 · {clues} 条明确线索')
                    .replaceFirst('{total}', '${_answers.length}')
                    .replaceFirst('{clues}', '${result.clueCount}'),
              ),
              if (result.confidence == 0)
                const UiText('目前没有足够线索缩小范围，请把时间当作暂用参考。'),
              const UiText('百分比根据线索数量、一致性和候选范围计算，仅供参考，无法验证实际出生时间。'),
              FilledButton(
                onPressed: () => Navigator.pop(
                  context,
                  SynastryApproximateTime.estimate(widget.range, result.minute),
                ),
                child: const UiText('使用这个时间'),
              ),
              if (_questions.length == birthTimeRoundSize)
                OutlinedButton(
                  onPressed: () => setState(() {
                    _round++;
                    _result = null;
                  }),
                  child: const UiText('继续测十题'),
                ),
            ],
    );
  }
}

class _BirthTimeScreen extends StatelessWidget {
  const _BirthTimeScreen({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: UiText(title)),
    body: SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: jovianPageWidth),
          child: ListView(
            padding: jovianPagePadding,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: children,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
