import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;
import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../../../ui/report_glass_surface.dart';
import '../../../ui/theme.dart';
import '../model/fortune_daily_note_archive.dart';
import 'fortune_note_sheet.dart';
import 'fortune_period_overview.dart';

typedef _HistoryEntry = ({
  FortuneDailyNote note,
  FortunePaperTone tone,
  Key key,
});

class FortuneNoteHistoryPage extends StatefulWidget {
  const FortuneNoteHistoryPage({super.key, required this.today});

  final DateTime today;

  @override
  State<FortuneNoteHistoryPage> createState() => _FortuneNoteHistoryPageState();
}

class _FortuneNoteHistoryPageState extends State<FortuneNoteHistoryPage> {
  late final _archive = const FortuneDailyNoteArchive().read();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: jovianTabToolbar(
      context,
      label: '历史便签',
      automaticallyImplyLeading: true,
    ),
    body: SafeArea(
      top: false,
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: jovianPageWidth),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(scrollbars: false),
            child: FutureBuilder(
              future: _archive,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final notes = snapshot.data ?? const <FortuneDailyNote>[];
                final recorded = notes.map((note) => note.dateKey).toSet();
                final examples = <_HistoryEntry>[];
                var sampleDate = widget.today;
                for (final (index, (tone, sample, colors))
                    in _samples.indexed) {
                  FortuneDailyNote note;
                  do {
                    sampleDate = DateUtils.addDaysToDate(sampleDate, -1);
                    note = FortuneDailyNote(
                      date: sampleDate,
                      sample: sample,
                      luckyColors: colors,
                    );
                  } while (recorded.contains(note.dateKey));
                  examples.add((
                    note: note,
                    tone: tone,
                    key: ValueKey(('fortune-history-sample', index)),
                  ));
                }
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _SectionTitle(
                        '已留存',
                        description: notes.isEmpty ? '每日便签展示后会自动留存。' : null,
                      ),
                    ),
                    ..._byMonth(context, [
                      for (final note in notes)
                        (
                          note: note,
                          tone: FortuneNoteTopic.daily.tone,
                          key: ValueKey(('fortune-history-note', note.dateKey)),
                        ),
                    ]),
                    const SliverToBoxAdapter(child: _SectionTitle('示例')),
                    ..._byMonth(context, examples),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.paddingOf(context).bottom,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  Iterable<Widget> _byMonth(
    BuildContext context,
    List<_HistoryEntry> notes,
  ) sync* {
    final months = <DateTime, List<_HistoryEntry>>{};
    for (final entry in notes) {
      final date = entry.note.date;
      final month = DateTime(date.year, date.month);
      months.putIfAbsent(month, () => []).add(entry);
    }
    final format = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    for (final MapEntry(key: month, value: entries) in months.entries) {
      yield SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 5),
          child: Row(
            spacing: 10,
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    format.formatMonthYear(month),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const Expanded(child: Divider(height: 1)),
            ],
          ),
        ),
      );
      yield SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        sliver: SliverLayoutBuilder(
          builder: (context, bounds) {
            const gap = 12.0;
            final width = (bounds.crossAxisExtent - gap) / 2;
            final layout = FortuneNoteLayout.of(
              context,
              bounds.crossAxisExtent,
            );
            return SliverGrid.builder(
              itemCount: entries.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: gap,
                crossAxisSpacing: gap,
                mainAxisExtent: width / layout.previewSize.aspectRatio,
              ),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return _ArchivedSheet(
                  key: entry.key,
                  note: entry.note,
                  tone: entry.tone,
                  layout: layout,
                );
              },
            );
          },
        ),
      );
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.description});

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        UiText(title, style: Theme.of(context).textTheme.titleMedium),
        if (description case final body?) UiText(body),
      ],
    ),
  );
}

class _ArchivedSheet extends StatelessWidget {
  const _ArchivedSheet({
    super.key,
    required this.note,
    required this.tone,
    required this.layout,
  });

  final FortuneDailyNote note;
  final FortunePaperTone tone;
  final FortuneNoteLayout layout;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox.fromSize(
      size: layout.previewSize,
      child: Center(
        child: SizedBox(
          width: layout.width,
          height: layout.height,
          child: FortuneNoteSheet(
            date: note.date,
            sample: note.sample,
            luckyColors: note.luckyColors,
            tone: tone,
            sideOverhang: layout.sideOverhang,
            assistantMaxHeight: layout.height * .5,
            onOpen: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => _NoteDetail(note: note)),
            ),
          ),
        ),
      ),
    ),
  );
}

class _NoteDetail extends StatelessWidget {
  const _NoteDetail({required this.note});

  final FortuneDailyNote note;

  @override
  Widget build(BuildContext context) {
    final background = reportBackground(Theme.of(context).colorScheme);
    return Scaffold(
      backgroundColor: background,
      appBar: jovianTabToolbar(
        context,
        label: MaterialLocalizations.of(context).formatMediumDate(note.date),
        automaticallyImplyLeading: true,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: jovianPageWidth),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: SingleChildScrollView(
                padding: jovianScrollPadding(context, jovianPagePadding),
                child: FortunePeriodOverview(
                  period: FortunePeriod.day,
                  date: note.date,
                  sample: note.sample,
                  luckyColors: note.luckyColors,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _Sample = (
  FortunePaperTone,
  FortunePeriodSample,
  List<FortuneLuckyColor>,
);

_Sample _sample(
  FortunePaperTone tone,
  List<FortuneLuckyColor> colors,
  String summary,
  String favorable,
  String unfavorable,
  String romance,
  String finances,
  String reading,
  String advice,
) => (
  tone,
  (
    summary: summary,
    reading: reading,
    advice: advice,
    outing: (
      favorable: favorable,
      unfavorable: unfavorable,
      detail: '宜$favorable。\n忌$unfavorable。',
    ),
    romance: (summary: romance, detail: '$romance。'),
    finances: (summary: finances, detail: '$finances。'),
  ),
  colors,
);

final _samples = [
  _sample(
    FortunePaperTone.blue,
    const [(label: '雾霾蓝', color: Color(0xff85a5c4)), fortuneCreamYellow],
    '先对齐计划，再开始忙。',
    '提前换乘',
    '挤末班车',
    '先问对方时间',
    '分开记预算',
    '适合确认分工，尤其是要与别人交接的任务。',
    '列出固定支出和本周计划，先把需要别人确认的事发出去。',
  ),
  _sample(
    FortunePaperTone.lilac,
    const [
      (label: '雾紫', color: Color(0xffac8fca)),
      fortuneSkyBlue,
      fortuneCreamYellow,
    ],
    '把不急的决定留到明天。',
    '看展、慢行',
    '临时赶场',
    '约安静的活动',
    '暂缓冲动下单',
    '如果安排太紧，留下一件最期待的事就够了。',
    '提前查好展馆时间，给来回路上留一点余裕。',
  ),
  _sample(
    FortunePaperTone.sage,
    const [(label: '苔绿', color: Color(0xff7f9a70)), fortuneCreamYellow],
    '给日常换一条路线。',
    '走熟路、办杂事',
    '高峰赶车',
    '问候老朋友',
    '对一下账单',
    '适合处理积下来的小事，熟悉的环境能让你更专注。',
    '顺路安排要办的两件事，核对自动扣款的日期和金额。',
  ),
  _sample(
    FortunePaperTone.peach,
    const [(label: '燕麦黄', color: Color(0xffd7bf79)), fortuneSkyBlue],
    '把一天过得松快些。',
    '近处走走',
    '临时绕远',
    '分享一首歌',
    '记下零碎开销',
    '节奏放慢以后，你会更容易发现少做哪一件事也无妨。',
    '给下午留半小时散步，把想做的事按远近排一排。',
  ),
];
