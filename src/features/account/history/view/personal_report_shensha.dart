part of 'personal_report_page.dart';

typedef _ShenNotes = ({String english, _ReportWords reading});

const _shenNotes = <String, _ShenNotes>{
  '天乙贵人': (
    english: 'Heavenly Helper',
    reading: (
      '遇到转折时，可以先找有经验、愿意给具体意见的人。准备好问题和上下文，比泛泛求助更容易接住支持。',
      'At a turning point, look for experienced people who offer specific advice. A clear question and context make support easier to use.',
    ),
  ),
  '文昌贵人': (
    english: 'Literary Star',
    reading: (
      '整理、写作与系统学习是值得培养的方向。把读过的材料写成自己的提纲，再向别人解释一遍。',
      'Writing, organizing ideas and systematic study are worth cultivating. Outline what you read in your own words and explain it to someone.',
    ),
  ),
  '学堂': (
    english: 'Academic Hall',
    reading: (
      '有清楚的课程脉络时，更容易把零散知识连到一起。先搭一个章节框架，再从习题或案例检验掌握程度。',
      'A coherent course helps connect scattered knowledge. Outline the main sections, then check your understanding through problems or cases.',
    ),
  ),
  '词馆': (
    english: 'Literary Hall',
    reading: (
      '阅读、写作和复述相互配合时，比较容易吸收新知识。把术语改写成自己的说法，再听一次具体反馈。',
      'Reading, writing and retelling can help new ideas stick. Explain a term in your own words and get one piece of concrete feedback.',
    ),
  ),
  '桃花': (
    english: 'Peach Blossom',
    reading: (
      '在人群里比较容易被留意，风格与表达能打开相识的机会。判断一段关系时，多观察彼此是否愿意持续投入。',
      'Style and expression can make it easier to be noticed and meet people. Notice whether both sides keep showing up over time.',
    ),
  ),
  '驿马': (
    english: 'Traveling Horse',
    reading: (
      '换环境、接触陌生领域时，容易看到新选项。迁动前弄清目标、适应成本，以及哪些事值得带到下一站。',
      'Changing environments can reveal options. Identify your goal, the cost of adapting, and what you want to carry into the next setting.',
    ),
  ),
  '将星': (
    english: 'General Star',
    reading: (
      '需要定方向或有人站出来承担时，你可以先试着主持一次小范围的协调，把共同目标和分工说清楚。',
      'When a direction or owner is needed, try coordinating a small effort and making the shared goal and roles clear.',
    ),
  ),
  '华盖': (
    english: 'Canopy Star',
    reading: (
      '独处有助于沉进去思考，也可能让他人猜不出你的状态。给深入研究留时间，同时约一个回到交流中的时点。',
      'Solitude can support deep thought and leave others unsure how you are doing. Set aside focused time and a point to reconnect.',
    ),
  ),
  '禄神': (
    english: 'Prosperity Star',
    reading: (
      '稳定的技能和可重复的流程有利于积累。看看哪些成果可以通过长期练习和清晰的交付持续变好。',
      'Stable skills and repeatable processes support steady accumulation. Look at what improves with deliberate practice and clear delivery.',
    ),
  ),
  '空亡': (
    english: 'Void',
    reading: (
      '遇到暂时悬而未定的事，先分清缺少的条件，再决定要等、核实还是换一种做法。',
      'When something is still unsettled, identify what is missing before deciding to wait, check a fact or change approach.',
    ),
  ),
};

String _shenName(BuildContext context, String name) =>
    _reportWords(context, (name, _shenNotes[name]?.english ?? name));

String _pillarName(BuildContext context, Pillar pillar) =>
    context.uiLabel(switch (pillar) {
      Pillar.year => '年柱',
      Pillar.month => '月柱',
      Pillar.day => '日柱',
      Pillar.hour => '时柱',
    });

class _ShenShaSummary extends StatelessWidget {
  const _ShenShaSummary({required this.names});

  final List<String> names;

  Color _dotColor(BuildContext context, String name) {
    final color = switch (name) {
      '桃花' => const Color(0xffdc768b),
      '天乙贵人' => const Color(0xff439e85),
      '驿马' => const Color(0xffda9438),
      '华盖' => const Color(0xff9e83c9),
      '文昌贵人' => const Color(0xff638fc2),
      '学堂' => const Color(0xff4e9faa),
      '词馆' => const Color(0xffb67ca9),
      '将星' => const Color(0xffcf7660),
      '禄神' => const Color(0xff8a9e58),
      _ => const Color(0xff808ba0),
    };
    return Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(color, Colors.white, .3)!
        : color;
  }

  @override
  Widget build(BuildContext context) {
    if (names.isEmpty) return const UiText('这份命盘暂无可展示的神煞。');
    return DefaultTextStyle.merge(
      style: _summaryLineStyle,
      child: Center(
        key: const ValueKey('personal-report-shensha-cover'),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, name) in names.indexed) ...[
                if (index > 0) const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: _summaryLabel(
                    _dotColor(context, name),
                    Text(_shenName(context, name), textAlign: TextAlign.start),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ShenShaDetail extends StatelessWidget {
  const _ShenShaDetail({required this.hits});

  final List<ReportShenSha> hits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('personal-report-shensha-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hits.isEmpty) const UiText('这份命盘暂无可展示的神煞。'),
        for (final (index, hit) in hits.indexed) ...[
          if (index > 0) const Divider(height: 32),
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _shenName(context, hit.name),
                style: theme.textTheme.titleMedium,
              ),
              Text(
                hit.pillars.map((p) => _pillarName(context, p)).join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (_shenNotes[hit.name] case final notes?) ...[
            const SizedBox(height: 7),
            Text(
              _reportWords(context, notes.reading),
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.65),
            ),
          ],
        ],
      ],
    );
  }
}
