part of 'reading_report_dialog.dart';

// Use the saved chart for both new and archived readings. Free-form AI detail
// can contain personal advice, so it does not belong in the technical view.
List<(String, String)> _tarotTerms(TarotFace face) => [
  ('牌面', _tarotImagery[face.card.id]!),
  (
    face.orientation == TarotOrientation.reversed ? '逆位' : '正位',
    face.traditionalMeaning,
  ),
];

const _positions = ['初爻', '二爻', '三爻', '四爻', '五爻', '上爻'];

String _trigram(Trigram trigram) => '${trigram.name}${trigram.element}';

String _structure(Hexagram hexagram) =>
    '${hexagram.name} · 上${_trigram(hexagram.upper)} · 下${_trigram(hexagram.lower)}';

List<(String, String)> _meihuaTerms(
  MeihuaReading reading,
  Set<_MeihuaBasis> basis,
) {
  final pair =
      basis.contains(_MeihuaBasis.body) || basis.contains(_MeihuaBasis.use);
  return [
    if (pair || basis.contains(_MeihuaBasis.primary)) ...[
      ('本卦', reading.primary.name),
      ('体卦', _trigram(reading.body)),
      ('用卦', _trigram(reading.use)),
      ('生克', reading.relation),
    ],
    if (basis.contains(_MeihuaBasis.nuclear)) ...[
      ('互卦', reading.nuclear.name),
      ('上互', _trigram(reading.nuclear.upper)),
      ('下互', _trigram(reading.nuclear.lower)),
    ],
    if (basis.contains(_MeihuaBasis.changed)) ...[
      ('动爻', _positions[reading.moving - 1]),
      ('变卦', reading.changed.name),
      ('变用', _trigram(reading.changedUse)),
      ('生克', reading.changedRelation),
    ],
  ];
}

String _lineTerms(JingfangLine line) => [
  '${line.stem}${line.branch}${line.element}',
  line.relative,
  line.spirit,
  if (line.isVoid) '旬空',
  if (line.monthOpposed) '月冲',
].join(' · ');

List<(String, String)> _liuyaoTerms(JingfangReading chart, String paragraph) {
  final base = chart.base;
  final opening = paragraph.split(RegExp(r'[。！？!?\n]')).first;
  final change =
      RegExp(r'动爻|变卦|之卦|爻动').hasMatch(opening) ||
      (base.moving.isNotEmpty && opening.contains(base.changed.name));
  final roles = RegExp(r'世爻|应爻|世应|世在|应在').hasMatch(opening);
  final positions = {
    if (roles) ...[base.shi, base.ying],
    for (final (i, name) in _positions.indexed)
      if (opening.contains(name)) i + 1,
    if (change) ...base.moving,
  };
  return [
    if (opening.contains('本卦') || (!change && positions.isEmpty)) ...[
      ('本卦', _structure(base.primary)),
      ('卦宫', '${base.palace.name}宫 · 五行属${base.palace.element}'),
      ('世应', '世在${_positions[base.shi - 1]} · 应在${_positions[base.ying - 1]}'),
    ],
    if (change)
      if (base.moving.isEmpty)
        ('动爻', '静卦 · 无动爻')
      else
        ('变卦', _structure(base.changed)),
    for (final position in positions)
      (
        _positions[position - 1],
        [
          if (position == base.shi) '世爻',
          if (position == base.ying) '应爻',
          base.lines[position - 1].kind,
          _lineTerms(chart.originalLines[position - 1]),
          if (base.moving.contains(position))
            '动化 ${_lineTerms(chart.changedLines[position - 1])}',
        ].join(' · '),
      ),
    if (roles || opening.contains('旬空')) ('旬空', chart.voidBranches.join('、')),
    if (opening.contains('月建') || opening.contains('日辰'))
      ('月日', '月柱 ${chart.calendar.month} · 日辰 ${chart.calendar.day}'),
  ];
}
