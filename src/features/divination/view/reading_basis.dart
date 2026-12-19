part of 'reading_report.dart';

// A label alone can introduce advice ("世爻提示先观察…"). Require a
// specific chart term or a relationship before changing its typography.
final _hexagrams = hexagramNames.map(RegExp.escape).join('|');
const _element = r'[金木水火土]';
const _trigram = r'[乾兑离震巽坎艮坤]';
const _branch = r'[子丑寅卯辰巳午未申酉戌亥]';
const _trigramElement = '(?:$_element|（$_element）|\\($_element\\))';
const _line = r'(?:第?[初一二三四五六上1-6]爻|[初上][六九]|[六九][二三四五])';
const _relatives = r'(?:父母|兄弟|子孙|妻财|官鬼)';

RegExp _chartWords(String facts, String labels) => RegExp(
  '(?:$_hexagrams)卦?|$_trigram(?:$_trigramElement(?:为[体用])?|为[体用]|卦)|'
  '上$_trigram下$_trigram|'
  '$_element[生克泄耗助]$_element|'
  '$_line(?:发动|动|变)|动爻(?:[在为]$_line)?|静卦|爻动|卦变|$facts|'
  '(?<label>[本主变之互上下内外]卦|$_line|$labels)|'
  r'(?<relation>相[冲合生克刑害]|[生克泄耗助](?:[金木水火土]|[体用]卦?)|'
  r'比和|得令|失令|受克|得生|得助|发动|旺衰|[有为呈]?[吉凶]象)',
);

final _liuyaoWords = _chartWords(
  '[甲乙丙丁戊己庚辛壬癸]?$_branch$_element$_relatives?|'
      '$_branch$_branch相?[冲合刑害]|'
      r'青龙|朱雀|勾陈|[螣腾]蛇|白虎|玄武|'
      '$_relatives(?:爻|$_element)|'
      r'持世|居应|世[生克冲合]应|应[生克冲合]世|'
      r'六[冲合]卦?|三合局|旬空|空亡|月破|日破|暗动|伏神|飞神|'
      r'回头[生克]|化[进退]神|化空|入墓|旺相|休囚',
  '世应|[世应]爻|月建|日辰|日建|月令|用神|原神|忌神|$_relatives',
);
final _meihuaWords = _chartWords(
  '(?:[体用]卦?|[上下][卦互]|变用)为$_trigram$_trigramElement?|'
      r'体用(?:比和|相[生克]|同气)|(?:体卦?|变?用卦?)[生克泄耗](?:体卦?|用卦?)|'
      r'体旺|体弱|用旺|用弱',
  r'[体用]卦|体用|变用|[上下]互',
);

// 旧报告有时把推导写进综述。只在展示时略去依据，原始记录和普通段落保持不变。
final _overviewClause = RegExp(r'([^，,。！？!?；;：:\n]+)([，,。！？!?；;：:\n]*)');
final _overviewBridge = RegExp(
  r'(?:也|都|则|共同|综合)?(?:显示出?|提示|说明|表明|意味着|预示|暗示|反映出?|指向|代表|象征|提醒|来看)',
);
final _overviewSource = RegExp(
  r'^(?:从|结合|根据|综合|再看|而|但)?(?:六爻|梅花易数|塔罗|卦象|牌面|牌阵|'
  r'[本主变之互体用]卦|体用|体[生克]用|用[生克]体|世应|[世应动]爻|[福用原忌]神|月建|日辰)',
);
final _tarotNames = tarotDeck.map((card) => RegExp.escape(card.name)).join('|');
final _tarotSource = RegExp(
  '^(?:现状|关键影响|趋势)?(?:位的?)?(?:正位|逆位)?(?:$_tarotNames)(?:牌|正位|逆位)',
);

bool _isOverviewSource(String text, ReadingReportMethod method) {
  if (_overviewSource.hasMatch(text)) return true;
  return switch (method) {
    ReadingReportMethod.liuyao => _isLiuyaoBasis(text, false),
    ReadingReportMethod.meihua =>
      _meihuaWords
          .allMatches(text)
          .any((word) => word.namedGroup('relation') == null),
    ReadingReportMethod.tarot =>
      _tarotSource.hasMatch(text) || tarotDeck.any((card) => card.name == text),
  };
}

String _plainOverview(String text, ReadingReportMethod method) {
  final result = StringBuffer();
  var punctuation = '';
  for (final part in _overviewClause.allMatches(text)) {
    var phrase = part[1]!.trim();
    final bridge = _overviewBridge.firstMatch(phrase);
    final source = bridge == null ? phrase : phrase.substring(0, bridge.start);
    if (_isOverviewSource(source, method)) {
      phrase = bridge == null ? '' : phrase.substring(bridge.end).trimLeft();
    }
    if (phrase.isEmpty) {
      // 略去句尾的依据时，让前面的结论仍以句号结束。
      if (result.isNotEmpty && _sentenceEnd.hasMatch(part[2]!)) {
        punctuation = part[2]!;
      }
      continue;
    }
    result.write(punctuation);
    result.write(phrase);
    punctuation = part[2]!;
  }
  if (result.isEmpty) return '这份解读还没有给出明确的结论。';
  result.write(punctuation);
  return result.toString();
}

final _link = RegExp(
  r'^(?:[ \t·的为是属在于居临逢受得落入持与和同皆均俱都又亦而被有见]|'
  r'[生克冲合泄耗助]|[一二三四五六上初]位){0,10}$',
);
final _lead = RegExp(
  r'^\s*(?:但是?|而|且|却|又|虽(?:然)?|同时|再看|因(?:为)?|从|仍|本|也|皆|均|两者|二者){0,3}\s*$',
);

// 六爻以整段卦爻短句为单位。术语只用来判断性质，不在动词、六亲之间切换字号。
final _liuyaoReadingStart = RegExp(
  r'(?:这也?|也|则|往往|通常|可能)?(?:说明|表明|显示|提示|预示|意味着|象征|代表|反映|暗示|提醒|建议)|'
  r'由此可见|可见|因此|所以|也就是说|换句话说|对你来说|需防|需要注意',
);
final _liuyaoLink = RegExp(r'^\s*(?:发?动\s*而?\s*)?(?:化[为出]?|[生克冲合泄耗助制])\s*$');

bool _isLiuyaoBasis(String phrase, bool afterBasis) {
  int? labelEnd;
  for (final word in _liuyaoWords.allMatches(phrase)) {
    if (word.namedGroup('label') != null) {
      // “妻财动生官鬼”有一对六亲和动词，“父母和兄弟”则是日常称谓。
      if ((labelEnd != null || afterBasis) &&
          _liuyaoLink.hasMatch(phrase.substring(labelEnd ?? 0, word.start))) {
        return true;
      }
      labelEnd = word.end;
    } else if (word.namedGroup('relation') == null ||
        (labelEnd != null &&
            _link.hasMatch(phrase.substring(labelEnd, word.start))) ||
        (afterBasis && _lead.hasMatch(phrase.substring(0, word.start)))) {
      return true;
    }
  }
  return false;
}

Iterable<TextRange> _liuyaoBasis(String text, int start) sync* {
  var previousEnd = start > 0 ? start : -1;
  for (final clause in _clause.allMatches(text, start)) {
    final raw = clause.group(0)!;
    final split = _liuyaoReadingStart.firstMatch(raw)?.start;
    final phrase = split == null ? raw : raw.substring(0, split);
    if (!_isLiuyaoBasis(phrase, previousEnd == clause.start)) continue;
    previousEnd = clause.start + phrase.length;
    if (split == null && previousEnd < text.length) previousEnd++;
    yield TextRange(start: clause.start, end: previousEnd);
  }
}

// 单个术语嵌在解释里时，整句保留正文字号，例如「但体克用也意味着消耗」。
bool _inlineMeihuaTerm(String text) {
  final terms = _meihuaWords.allMatches(text).take(2).toList();
  return terms.length == 1 && text.trim() != terms.single[0];
}

Iterable<TextRange> _meihuaBasis(String text, int start) sync* {
  var previousEnd = start > 0 ? start : -1;
  for (final clause in _clause.allMatches(text, start)) {
    final raw = clause.group(0)!;
    // 「水生木，用生体说明…」中的用生体仍是紧接前项的盘面依据。
    final continuation =
        clause.start > 0 &&
        previousEnd == clause.start &&
        '，,、'.contains(text[clause.start - 1]) &&
        _meihuaWords.matchAsPrefix(raw) != null;
    if (!continuation && _inlineMeihuaTerm(raw)) continue;
    int? from, factEnd;
    var last = 0;
    for (final word in _meihuaWords.allMatches(raw)) {
      final gap = raw.substring(last, word.start);
      if (from == null || !_link.hasMatch(gap)) {
        if (factEnd != null) {
          yield TextRange(
            start: clause.start + from!,
            end: clause.start + factEnd,
          );
        }
        factEnd = null;
        from = last == 0 && _lead.hasMatch(gap) ? 0 : word.start;
        // A short continuation ("且相冲") only belongs to a preceding fact.
        if (word.namedGroup('relation') != null &&
            (from != 0 || previousEnd != clause.start)) {
          from = null;
          last = word.end;
          continue;
        }
      }
      last = word.end;
      if (word.namedGroup('label') == null) factEnd = last;
    }
    if (from == null || factEnd == null) continue;
    previousEnd = clause.start + factEnd;
    if (factEnd == raw.length && previousEnd < text.length) previousEnd++;
    yield TextRange(start: clause.start + from, end: previousEnd);
  }
}
