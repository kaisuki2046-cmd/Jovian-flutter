import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../ui/interface_language.dart';
import '../model/synastry_relationship.dart';

part 'synastry_report_topics.dart';

typedef SynastryReportPerson = ({String name, ImageProvider? image});

class SynastryReportOverview extends StatefulWidget {
  const SynastryReportOverview({
    super.key,
    required this.result,
    required this.edition,
    required this.first,
    required this.second,
    required this.sample,
    required this.approximate,
    this.firstChart,
    this.secondChart,
    this.fullReading,
    this.openFullReading = false,
  });

  final Map<String, Object?> result;
  final SynastryEdition edition;
  final SynastryReportPerson first;
  final SynastryReportPerson second;
  final bool sample;
  final bool approximate;
  final Map<String, Object?>? firstChart;
  final Map<String, Object?>? secondChart;
  final Widget? fullReading;
  final bool openFullReading;

  @override
  State<SynastryReportOverview> createState() => _SynastryReportOverviewState();
}

enum _ReportTab { overview, insights, evidence, full }

enum _Perspective {
  mutual('共同视角', 'mutual'),
  first('A 看 B', 'b_to_a'),
  second('B 看 A', 'a_to_b');

  const _Perspective(this.label, this.direction);
  final String label;
  final String direction;
}

class _SynastryReportOverviewState extends State<SynastryReportOverview> {
  late _ReportTab _tab = widget.openFullReading
      ? _ReportTab.full
      : _ReportTab.overview;
  _Perspective _perspective = _Perspective.mutual;
  int? _topic;

  @override
  void didUpdateWidget(SynastryReportOverview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.openFullReading && widget.openFullReading) {
      _tab = _ReportTab.full;
    }
  }

  _Guide get _guide => _guides[widget.edition.relationship]!;

  List<Map> get _sections {
    final comparison = widget.result['comparison'];
    final sections = comparison is Map ? comparison['sections'] : null;
    return sections is List ? sections.whereType<Map>().toList() : const [];
  }

  Map? _system(String id) {
    for (final section in _sections) {
      if (section['system'] == id) return section;
    }
    return null;
  }

  List<Map> _observations(Map? section) {
    final list = section?['evidence'];
    if (list is! List) return const [];
    return list.whereType<Map>().where((item) {
      final text = item['observation'];
      return item['direction'] == _perspective.direction &&
          text is String &&
          text.trim().isNotEmpty;
    }).toList();
  }

  String _coverageLabel(Object? coverage) => switch (coverage) {
    'complete' => '盘面资料完整',
    'limited' => '盘面资料有限',
    _ => '暂无可用依据',
  };

  @override
  Widget build(BuildContext context) {
    final tab = _tab == _ReportTab.full && widget.fullReading == null
        ? _ReportTab.overview
        : _tab;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        _hero(context),
        _choices<_ReportTab>(
          context,
          selected: tab,
          values: [
            _ReportTab.overview,
            _ReportTab.insights,
            _ReportTab.evidence,
            if (widget.fullReading != null) _ReportTab.full,
          ],
          text: (tab) => switch (tab) {
            _ReportTab.overview => '关系概览',
            _ReportTab.insights => '专项洞察',
            _ReportTab.evidence => '命理依据',
            _ReportTab.full => '完整解读',
          },
          onChange: (tab) => setState(() => _tab = tab),
        ),
        switch (tab) {
          _ReportTab.overview => _overview(context),
          _ReportTab.insights => _insights(context),
          _ReportTab.evidence => _evidence(context),
          _ReportTab.full => widget.fullReading!,
        },
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final theme = Theme.of(context);
    final accent = switch (widget.edition.relationship) {
      SynastryRelationship.romance => _Tone.pink,
      SynastryRelationship.friendship => _Tone.blue,
      SynastryRelationship.family => _Tone.yellow,
      SynastryRelationship.collaboration => _Tone.green,
    };
    final tags = switch (widget.edition.relationship) {
      SynastryRelationship.romance => ['亲密感', '共同生活'],
      SynastryRelationship.friendship => ['共同兴趣', '相互陪伴'],
      SynastryRelationship.family => ['家庭支持', '个人空间'],
      SynastryRelationship.collaboration => ['分工协商', '共担风险'],
    };
    final bool complete = <String>[
      'bazi',
      'western',
    ].every((id) => _system(id)?['coverage'] == 'complete');
    return _Panel(
      tone: accent,
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 13,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              _Tag(widget.edition.label, strong: true),
              _Tag(
                widget.sample
                    ? '示例资料'
                    : widget.approximate
                    ? '出生时间暂估'
                    : complete
                    ? '盘面资料完整'
                    : '依据范围见命理依据',
              ),
            ],
          ),
          Row(
            children: [
              Expanded(child: _person(context, widget.first, _Tone.blue)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.all_inclusive_rounded,
                  color: accent.ink(context),
                  size: 23,
                ),
              ),
              Expanded(child: _person(context, widget.second, _Tone.pink)),
            ],
          ),
          Divider(height: 1, color: accent.ink(context).withValues(alpha: .18)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              _heading(context, _guide.headline, large: true),
              UiText(
                _guide.intro,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
              Wrap(
                spacing: 5,
                runSpacing: 4,
                children: [for (final topic in tags) _Tag(topic)],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _person(
    BuildContext context,
    SynastryReportPerson person,
    _Tone color,
  ) => Row(
    spacing: 8,
    children: [
      CircleAvatar(
        radius: 19,
        foregroundImage: person.image,
        backgroundColor: color.chip(context),
        foregroundColor: color.ink(context),
        child: const Icon(Icons.person_outline_rounded, size: 21),
      ),
      Expanded(
        child: Text(
          person.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    ],
  );

  Widget _overview(BuildContext context) {
    final theme = Theme.of(context);
    final topics = _guide.topics;
    final selected = _topic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Panel(
          padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
          child: Row(
            spacing: 13,
            children: [
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: 64,
                  child: CustomPaint(
                    painter: _TopicRing(
                      _Tone.values
                          .map((tone) => tone.segment(context))
                          .toList(),
                      selected,
                    ),
                    child: Center(
                      child: Icon(
                        selected == null
                            ? Icons.auto_awesome_rounded
                            : topics[selected].icon,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    _heading(context, '四维关系画像'),
                    const _Caption('点击下方主题，查看可以聊聊的方向。'),
                  ],
                ),
              ),
            ],
          ),
        ),
        _grid(context, [
          for (var i = 0; i < topics.length; i++)
            _topicCard(context, topics[i], i),
        ]),
        if (selected != null)
          _Panel(
            key: ValueKey(topics[selected].title),
            tone: _Tone.values[selected],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                _heading(context, topics[selected].title),
                UiText(
                  topics[selected].detail,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              _heading(context, '优势与摩擦'),
              const _Caption('下面是可以和对方核对的相处线索。'),
              _bulletGroup(context, '可以发挥的优势', _guide.strengths, _Tone.green),
              Divider(height: 1, color: theme.colorScheme.outlineVariant),
              _bulletGroup(context, '值得留意的摩擦', _guide.frictions, _Tone.pink),
            ],
          ),
        ),
      ],
    );
  }

  Widget _topicCard(BuildContext context, _Topic topic, int i) {
    final theme = Theme.of(context);
    final tone = _Tone.values[i];
    final selected = i == _topic;
    return _Panel(
      tone: tone,
      selected: selected,
      padding: EdgeInsets.zero,
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: () => setState(() => _topic = selected ? null : i),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _IconStamp(topic.icon, tone),
                    Icon(
                      selected
                          ? Icons.expand_less_rounded
                          : Icons.north_east_rounded,
                      size: 15,
                      color: tone.ink(context),
                    ),
                  ],
                ),
                _heading(context, topic.title),
                UiText(
                  topic.preview,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _insights(BuildContext context) {
    final theme = Theme.of(context);
    final (subject, other) = switch (_perspective) {
      _Perspective.first => (widget.first.name, widget.second.name),
      _Perspective.second => (widget.second.name, widget.first.name),
      _Perspective.mutual => ('', ''),
    };
    const topics = [
      (Icons.lightbulb_outline_rounded, '创造资源', '说清彼此能提供的资源'),
      (Icons.wallet_outlined, '守住预算', '先确认共同投入的上限'),
      (Icons.fact_check_outlined, '风险决策', '列出风险与退出条件'),
      (Icons.shield_outlined, '利益边界', '记录归属与分配方式'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Panel(
          tone: _Tone.yellow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                spacing: 9,
                children: [
                  const _IconStamp(
                    Icons.account_balance_wallet_outlined,
                    _Tone.yellow,
                  ),
                  Expanded(child: _heading(context, '双向财务互补', large: true)),
                ],
              ),
              _perspectives(context),
              Text(
                _perspective == _Perspective.mutual
                    ? '共同核对预算、分摊、风险和资源归属。把口头期待写成双方都看得懂的约定。'
                    : _perspective == _Perspective.first
                    ? '$subject 可以和 $other 核对有哪些资源能共享、是否附带条件，以及自己能投入多少。'
                    : '$subject 可以和 $other 确认共同支出怎么分担、谁能确认风险，以及改变计划时如何退出。',
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
              _grid(context, [
                for (final (icon, title, detail) in topics)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(alpha: .62),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Icon(
                            icon,
                            size: 18,
                            color: _Tone.yellow.ink(context),
                          ),
                          _heading(context, title),
                          _Caption(detail),
                        ],
                      ),
                    ),
                  ),
              ]),
              const _Caption('财务内容用于讨论相处方式，不预测收益。'),
            ],
          ),
        ),
        _elementComparison(context),
        _Panel(
          tone: _Tone.green,
          child: _bulletGroup(context, '相处说明书', [
            for (final topic in _guide.topics) '${topic.title}　${topic.detail}',
          ], _Tone.green),
        ),
        _Panel(
          tone: _Tone.pink,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 7,
            children: [
              _heading(context, '冲突循环'),
              UiText(
                _guide.loop,
                style: theme.textTheme.titleSmall?.copyWith(height: 1.5),
              ),
              const _Caption('试试怎样打断这个循环'),
              UiText(
                _guide.reset,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ),
        ),
        _Panel(
          tone: _Tone.blue,
          child: _bulletGroup(context, '关系提问卡', _guide.questions, _Tone.blue),
        ),
      ],
    );
  }

  Widget _elementComparison(BuildContext context) {
    final first = _elementWeights(widget.firstChart);
    final second = _elementWeights(widget.secondChart);
    return _Panel(
      tone: _Tone.blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 9,
        children: [
          _heading(context, '双方五行分布'),
          if (first.isEmpty || second.isEmpty)
            const _Caption('双方完整的五行权重暂不可用。')
          else ...[
            const _Caption('排盘引擎给出的五行权重占比，仅用于对照命盘结构。'),
            for (final (person, weights, tone) in [
              (widget.first.name, first, _Tone.blue),
              (widget.second.name, second, _Tone.pink),
            ]) ...[
              Text(person, style: Theme.of(context).textTheme.titleSmall),
              for (final (name, color) in const [
                ('木', _Tone.green),
                ('火', _Tone.pink),
                ('土', _Tone.yellow),
                ('金', _Tone.yellow),
                ('水', _Tone.blue),
              ])
                Row(
                  spacing: 8,
                  children: [
                    UiText(name),
                    Expanded(
                      child: LinearProgressIndicator(
                        semanticsLabel: '$person · $name',
                        value: weights[name],
                        color: color.ink(context),
                        backgroundColor: tone.chip(context),
                        borderRadius: BorderRadius.circular(20),
                        minHeight: 5,
                      ),
                    ),
                    Text('${(weights[name]! * 100).round()}%'),
                  ],
                ),
            ],
          ],
        ],
      ),
    );
  }

  Map<String, double> _elementWeights(Map<String, Object?>? chart) {
    Object? field(Object? node, String key) => node is Map ? node[key] : null;
    if (chart?['timeKnown'] != true) return const {};
    final raw = field(chart?['bazi'], 'rawResult');
    if (raw is! List || raw.length != 1) return const {};
    final analysis = field(field(raw.single, 'analysis'), 'L2');
    final assessment = field(
      field(analysis, 'assessments'),
      'fiveElementStrength',
    );
    final elements = field(assessment, 'elements');
    if (elements is! List) return const {};
    const names = {'木', '火', '土', '金', '水'};
    final points = <String, double>{};
    for (final row in elements.whereType<Map>()) {
      if (row case {
        'element': final String name,
        'score': final num score,
      } when names.contains(name) && score.isFinite && score >= 0) {
        points[name] = score.toDouble();
      }
    }
    if (points.length != names.length) return const {};
    final total = points.values.fold(0.0, (sum, value) => sum + value);
    if (total <= 0) return const {};
    return points.map((key, value) => MapEntry(key, value / total));
  }

  Widget _evidence(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      _heading(context, '盘面观察', large: true),
      const _Caption('这里展示当前盘面可核对的观察，分开列出八字与西方星盘。'),
      _perspectives(context),
      for (final (id, title, icon, tone) in [
        ('bazi', '八字', Icons.grid_view_rounded, _Tone.green),
        ('western', '西方星盘', Icons.brightness_5_outlined, _Tone.blue),
      ])
        _evidenceCard(context, _system(id), title, icon, tone),
    ],
  );

  Widget _evidenceCard(
    BuildContext context,
    Map? section,
    String title,
    IconData icon,
    _Tone tone,
  ) {
    final observations = _observations(section);
    final limitation = section?['limitation'];
    final rawNotes = section?['coverageNotes'];
    final notes = rawNotes is List
        ? rawNotes.whereType<String>().where((note) => note.trim().isNotEmpty)
        : const <String>[];
    return _Panel(
      tone: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              _IconStamp(icon, tone),
              Expanded(child: _heading(context, title)),
            ],
          ),
          _Caption(_coverageLabel(section?['coverage'])),
          if (limitation is String && limitation.trim().isNotEmpty)
            _Caption(limitation),
          for (final note in notes) _Caption(note),
          if (observations.isEmpty)
            const _Caption('这个视角暂时没有可展示的观察。')
          else
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: ValueKey((title, _perspective)),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 4),
                title: UiText('查看盘面依据 · ${observations.length} 条'),
                children: [
                  for (final observation in observations)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: UiText(observation['observation'] as String),
                      subtitle: _sources(observation).isEmpty
                          ? null
                          : _Caption(_sources(observation)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _sources(Map observation) {
    final sources = observation['sources'];
    return sources is List ? sources.whereType<String>().join(' · ') : '';
  }

  Widget _perspectives(BuildContext context) => _choices(
    context,
    selected: _perspective,
    values: _Perspective.values,
    text: (item) => item.label,
    onChange: (item) => setState(() => _perspective = item),
    compact: true,
  );
}

Widget _choices<T>(
  BuildContext context, {
  required T selected,
  required List<T> values,
  required String Function(T) text,
  required ValueChanged<T> onChange,
  bool compact = false,
}) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  return Wrap(
    spacing: compact ? 5 : 7,
    runSpacing: 3,
    children: [
      for (final item in values)
        ChoiceChip(
          label: UiText(text(item)),
          selected: item == selected,
          showCheckmark: false,
          onSelected: (_) => onChange(item),
          selectedColor: colors.onSurface,
          backgroundColor: colors.surface,
          shape: const StadiumBorder(),
          side: BorderSide(
            color: item == selected ? colors.onSurface : colors.outlineVariant,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 2 : 7,
            vertical: 2,
          ),
          labelStyle: theme.textTheme.labelLarge?.copyWith(
            color: item == selected ? colors.surface : colors.onSurface,
            fontWeight: item == selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
    ],
  );
}

Widget _grid(BuildContext context, List<Widget> children) => LayoutBuilder(
  builder: (context, constraints) {
    final oneColumn =
        constraints.maxWidth < 255 ||
        MediaQuery.textScalerOf(context).scale(15) > 23;
    if (oneColumn) {
      return Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return Column(
      spacing: 8,
      children: [
        for (var i = 0; i < children.length; i += 2)
          IntrinsicHeight(
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[i]),
                Expanded(child: children[i + 1]),
              ],
            ),
          ),
      ],
    );
  },
);

Widget _bulletGroup(
  BuildContext context,
  String title,
  List<String> items,
  _Tone tone,
) {
  final theme = Theme.of(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      _heading(context, title),
      for (final item in items)
        Row(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Icon(Icons.circle, size: 8, color: tone.ink(context)),
            ),
            Expanded(
              child: UiText(
                item,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
            ),
          ],
        ),
    ],
  );
}

Widget _heading(BuildContext context, String title, {bool large = false}) {
  final theme = Theme.of(context);
  return Semantics(
    header: true,
    child: UiText(
      title,
      style:
          (large ? theme.textTheme.headlineSmall : theme.textTheme.titleMedium)
              ?.copyWith(fontWeight: FontWeight.w800, height: 1.2),
    ),
  );
}

enum _Tone {
  pink(0xfff6cedf, 0xffef9fc3, 0xff7b3d59),
  blue(0xffcbdcf6, 0xff9dbdee, 0xff3f5780),
  green(0xffd7e5bd, 0xffb4ca82, 0xff556a34),
  yellow(0xfff8e6ab, 0xffecc760, 0xff775622);

  const _Tone(this.pastel, this.bright, this.deep);
  final int pastel;
  final int bright;
  final int deep;

  bool _dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color panel(BuildContext context) {
    final surface = Theme.of(context).scaffoldBackgroundColor;
    return Color.lerp(surface, Color(_dark(context) ? deep : pastel), .78)!;
  }

  Color chip(BuildContext context) =>
      Color(bright).withValues(alpha: _dark(context) ? .20 : .52);
  Color ink(BuildContext context) => Color(_dark(context) ? pastel : deep);
  Color segment(BuildContext context) => Color(bright);
}

class _Panel extends StatelessWidget {
  const _Panel({
    super.key,
    required this.child,
    this.tone,
    this.selected = false,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final _Tone? tone;
  final bool selected;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: tone?.panel(context) ?? colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected
              ? (tone?.ink(context) ?? colors.onSurface)
              : colors.outlineVariant.withValues(alpha: .6),
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

class _IconStamp extends StatelessWidget {
  const _IconStamp(this.icon, this.tone);

  final IconData icon;
  final _Tone tone;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: tone.chip(context),
      borderRadius: BorderRadius.circular(11),
    ),
    child: SizedBox.square(
      dimension: 31,
      child: Icon(icon, size: 18, color: tone.ink(context)),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {this.strong = false});

  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: strong
            ? colors.onSurface
            : colors.surface.withValues(alpha: .62),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: UiText(
          text,
          style: theme.textTheme.labelMedium?.copyWith(
            color: strong ? colors.surface : colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => UiText(
    text,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
  );
}

class _TopicRing extends CustomPainter {
  const _TopicRing(this.colors, this.selected);

  final List<Color> colors;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - 8,
    );
    for (var i = 0; i < colors.length; i++) {
      final active = selected == null || selected == i;
      canvas.drawArc(
        circle,
        -math.pi / 2 + i * math.pi / 2 + .19,
        math.pi / 2 - .38,
        false,
        Paint()
          ..color = colors[i].withValues(alpha: active ? 1 : .43)
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected == i ? 10 : 8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_TopicRing oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.colors.asMap().entries.any(
        (item) => colors[item.key] != item.value,
      );
}
