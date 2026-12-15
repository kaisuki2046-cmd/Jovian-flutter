part of 'engine.dart';

dynamic restFn(dynamic s, List a) => omit(a[0], a[1]);

/// Static operations used by the generated rules. No dynamic code evaluation.
dynamic booleanFn(dynamic s, List a) => truth(a.first);
dynamic stringFn(dynamic s, List a) => textOf(a.first);
dynamic numberFn(dynamic s, List a) => numberOf(a.first);
dynamic bigIntFn(dynamic s, List a) => BigInt.from(a.first);
dynamic errorFn(dynamic s, List a) => FormatException(a.first);
dynamic abortFn(dynamic s, List a) => {
  'signal': {'aborted': false},
};
dynamic setFn(dynamic s, List a) =>
    nil(arg(a, 0)) ? <dynamic>{} : valuesOf(a.first).toSet();
dynamic mapFn(dynamic s, List a) {
  final table = _Table();
  if (!nil(arg(a, 0)))
    for (final pair in valuesOf(a.first)) {
      table.data[pair[0]] = pair[1];
    }
  return table;
}

dynamic arrayFn(dynamic s, List a) => a.length == 1 && a.first is int
    ? List<dynamic>.filled(a.first, absent, growable: true)
    : a;
final _properties = Expando<Map<String, dynamic>>();
dynamic assignFn(dynamic s, List a) {
  final out = a.first;
  final target = out is Function
      ? (_properties[out] ??= <String, dynamic>{})
      : out;
  for (final v in a.skip(1)) {
    target.addAll(fields(v));
  }
  return out;
}

dynamic spreadArrayFn(dynamic s, List a) => <dynamic>[...a[0], ...a[1]];
dynamic defaultFn(dynamic s, List a) =>
    a.first is Map && a.first['__esModule'] == true
    ? a.first
    : {'default': a.first};
dynamic namespaceFn(dynamic s, List a) => a.first;
dynamic exportFn(dynamic s, List a) {
  (a[1] as Map).addAll(omit(a.first, ['default']));
  return absent;
}

dynamic staticMethod(Function f, String k) {
  if (k == 'prototype')
    return _prototypes.putIfAbsent(
      f,
      () => f == arrayFn ? {'push': (s, a) => invoke(s, 'push', a)} : {},
    );
  if (f == numberFn)
    return (s, List a) {
      final v = arg(a, 0);
      return v is num &&
          v.isFinite &&
          (k == 'isFinite' ||
              v == v.truncate() &&
                  (k != 'isSafeInteger' || v.abs() < 9007199254740992));
    };
  if (f == dateFn && k == 'parse')
    return (s, a) =>
        DateTime.tryParse(a.first)?.millisecondsSinceEpoch ?? double.nan;
  if (f == dateFn && k == 'UTC')
    return (s, a) => _utc(a).millisecondsSinceEpoch;
  if (f == bigIntFn && k == 'asUintN') return (s, a) => a[1].toUnsigned(a[0]);
  if (f == arrayFn && k == 'isArray') return (s, a) => a.first is List;
  if (f == arrayFn && k == 'from')
    return (s, List a) {
      final v = a.first;
      final rows = v is Map
          ? List<dynamic>.filled(v['length'].toInt(), absent)
          : valuesOf(v).toList();
      return a.length > 1 ? invoke(rows, 'map', [a[1]]) : rows;
    };
  throw UnsupportedError('Static method $k');
}

final objectClass = <String, dynamic>{
  'keys': (s, a) => keysOf(a.first),
  'getOwnPropertyNames': (s, a) => keysOf(a.first),
  'getPrototypeOf': (s, a) => _prototypes[_types[a.first]],
  'values': (s, a) => [for (final k in keysOf(a.first)) get(a.first, k)],
  'entries': (s, a) => [
    for (final k in keysOf(a.first)) [k, get(a.first, k)],
  ],
  'fromEntries': (s, a) => <String, dynamic>{
    for (final p in valuesOf(a.first)) keyOf(p[0]): p[1],
  },
  'hasOwn': (s, a) => hasKey(a.first, a[1]),
  'freeze': (s, a) => a.first,
  'assign': assignFn,
  'defineProperty': (s, a) => put(a.first, a[1], a[2]['value']),
};
final jsonClass = {
  'parse': (s, a) => jsonDecode(a.first),
  'stringify': (s, a) => jsonEncode(clean(a.first)),
};
final debugClass = {'trace': emptyFn};
final mathClass = <String, dynamic>{
  'PI': math.pi,
  'atan2': (s, a) => math.atan2(a[0], a[1]),
  'sin': (s, a) => math.sin(a.first),
  'cos': (s, a) => math.cos(a.first),
  'tan': (s, a) => math.tan(a.first),
  'asin': (s, a) => math.asin(a.first),
  'acos': (s, a) => math.acos(a.first),
  'atan': (s, a) => math.atan(a.first),
  'min': (s, List a) => a.fold<num>(double.infinity, (n, v) => math.min(n, v)),
  'max': (s, List a) =>
      a.fold<num>(double.negativeInfinity, (n, v) => math.max(n, v)),
  'sign': (s, a) => a.first.sign,
  'abs': (s, a) => a.first.abs(),
  'floor': (s, a) => a.first.floor(),
  'ceil': (s, a) => a.first.ceil(),
  'round': (s, a) => (a.first + 0.5).floor(),
  'hypot': (s, List a) => orbitHypot(a),
  'sqrt': (s, a) => math.sqrt(a.first),
  'pow': (s, a) => math.pow(a.first, a[1]),
  'exp': (s, a) => math.exp(a.first),
  'cbrt': (s, a) => math.pow(a.first, 1 / 3),
  'log10': (s, a) => math.log(a.first) / math.ln10,
};

/// Dates are kept in UTC. Civil timezone offsets are looked up before calculation.
DateTime _utc(List a) {
  int n(int i, [int d = 0]) => a.length > i ? a[i].toInt() : d;
  return DateTime.utc(n(0), n(1) + 1, n(2, 1), n(3), n(4), n(5), n(6));
}

class _Date {
  _Date(this.value);
  DateTime value;
  dynamic method(String k, List a) {
    final d = value;
    switch (k.replaceFirst('UTC', '')) {
      case 'getTime':
        return d.millisecondsSinceEpoch;
      case 'getFullYear':
        return k.contains('UTC') ? d.year : d.toLocal().year;
      case 'getMonth':
        return (k.contains('UTC') ? d : d.toLocal()).month - 1;
      case 'getDate':
        return k.contains('UTC') ? d.day : d.toLocal().day;
      case 'getDay':
        return d.weekday % 7;
      case 'getHours':
        return d.hour;
      case 'getMinutes':
        return d.minute;
      case 'getSeconds':
        return d.second;
      case 'getMilliseconds':
        return d.millisecond;
      case 'setFullYear':
        value = _utc([
          a.first,
          a.length > 1 ? a[1] : d.month - 1,
          a.length > 2 ? a[2] : d.day,
          d.hour,
          d.minute,
          d.second,
          d.millisecond,
        ]);
        return value.millisecondsSinceEpoch;
      case 'setHours':
        value = _utc([d.year, d.month - 1, d.day, ...a]);
        return value.millisecondsSinceEpoch;
      case 'toISOString':
        return d.toIso8601String();
      default:
        throw UnsupportedError(k);
    }
  }
}

DateTime _instant(num n) =>
    DateTime.fromMillisecondsSinceEpoch(n.toInt(), isUtc: true);
dynamic dateFn(dynamic s, List a) {
  if (a.isEmpty)
    return _Date(
      _instant((_referenceClock ?? DateTime.now()).millisecondsSinceEpoch),
    );
  final x = a.first;
  return _Date(
    a.length > 1
        ? _utc(a)
        : x is _Date
        ? x.value
        : x is String
        ? DateTime.parse(x).toUtc()
        : _instant(x),
  );
}

dynamic dayClock(dynamic s, List a) => {'hour': (s, a) => 0};
final intlClass = {'DateTimeFormat': zoneFn};
dynamic zoneFn(dynamic s, List a) {
  final zone = a.length > 1 ? a[1]['timeZone'] : 'UTC';
  final clock = clocks[zone];
  if (clock == null) throw FormatException('Invalid IANA time zone: $zone');
  DateTime local(num n) => _instant(clock(n.toInt()));
  return {
    'resolvedOptions': (s, a) => {'timeZone': zone},
    'format': (s, a) => local(a.first).toIso8601String().substring(0, 10),
    'formatToParts': (s, a) {
      final d = local(a.first);
      return [
        for (final e in {
          'year': d.year,
          'month': d.month,
          'day': d.day,
          'hour': d.hour,
          'minute': d.minute,
          'second': d.second,
        }.entries)
          {'type': e.key, 'value': e.value.toString()},
      ];
    },
  };
}

/// Only simplified Chinese is requested by the client. Preserve the fixed engine's
/// translation key precedence for duplicate labels (including palace and star names).
final ziweiTables = dictionaries['tables'];
dynamic withLanguage(dynamic s, List a) => callFn(a[1], []);
final ziweiNames = <String, dynamic>{
  'withLanguage': withLanguage,
  'getLanguage': (s, a) => 'zh-CN',
  'getGlobalLanguage': (s, a) => 'zh-CN',
  'setLanguage': emptyFn,
  't': (s, a) => truth(a.first) ? dictionaries['zh'][a.first] ?? a.first : '',
  'kot': (s, List a) {
    final value = a.first, filter = arg(a, 1);
    final alias = dictionaries['aliases'][value];
    if (alias != null) return alias;
    for (final k in dictionaries['reverse'][value] ?? []) {
      if (!truth(filter) || k.contains(filter)) return k;
    }
    return value;
  },
};

/// Bridge the pinned Dart lunar API, including the different name for counted luck cycles.
final solarClass = {
  'fromYmdHms': (s, a) => Solar.fromYmdHms(a[0], a[1], a[2], a[3], a[4], a[5]),
  'fromYmd': (s, a) => Solar.fromYmd(a[0], a[1], a[2]),
};
final lunarMonthClass = {'fromYm': (s, a) => LunarMonth.fromYm(a[0], a[1])};
final lunarYearClass = {'fromYear': (s, a) => LunarYear.fromYear(a[0])};
final lunarUtil = <String, dynamic>{
  'SHI_SHEN': LunarUtil.SHI_SHEN,
  'JIA_ZI': LunarUtil.JIA_ZI,
  'NAYIN': LunarUtil.NAYIN,
  'WU_XING_GAN': LunarUtil.WU_XING_GAN,
  'WU_XING_ZHI': LunarUtil.WU_XING_ZHI,
  'CHANG_SHENG': EightChar.CHANG_SHENG,
  'CHANG_SHENG_OFFSET': EightChar.CHANG_SHENG_OFFSET,
  'ZHI_HIDE_GAN': LunarUtil.ZHI_HIDE_GAN,
  'getXunKong': (s, a) => LunarUtil.getXunKong(a.first),
  'getXun': (s, a) => LunarUtil.getXun(a.first),
};
final lunarLibrary = <String, dynamic>{
  'Solar': solarClass,
  'LunarYear': lunarYearClass,
  'LunarMonth': lunarMonthClass,
  'LunarUtil': lunarUtil,
  'SolarUtil': {'isLeapYear': (s, a) => SolarUtil.isLeapYear(a.first)},
  'Lunar': {'fromYmd': (s, a) => Lunar.fromYmd(a[0], a[1], a[2])},
};
dynamic lunarMethod(dynamic o, String k, List a) {
  switch (k) {
    case 'getYun':
      return o.getYun(a.first, a.length > 1 ? a[1] : 1);
    case 'getDaYun':
      return a.isEmpty ? o.getDaYun() : o.getDaYunBy(a.first);
    case 'nextYear':
      return o.nextYear(a.first);
    case 'next':
      return o.next(a.first);
    case 'getLunar':
      return o.getLunar();
    case 'getPrevJie':
      return o.getPrevJie();
    case 'getNextJie':
      return o.getNextJie();
    case 'getPrevQi':
      return o.getPrevQi();
    case 'getMonthInGanZhiExact':
      return o.getMonthInGanZhiExact();
    case 'getEightChar':
      return o.getEightChar();
    case 'getGanZhi':
      return o.getGanZhi();
    case 'getStartAge':
      return o.getStartAge();
    case 'getEndAge':
      return o.getEndAge();
    case 'isForward':
      return o.isForward();
    case 'toYmdHms':
      return o.toYmdHms();
    case 'getYearInGanZhiExact':
      return o.getYearInGanZhiExact();
    case 'getDayInGanZhiExact':
      return o.getDayInGanZhiExact();
    case 'getTimeInGanZhi':
      return o.getTimeInGanZhi();
    case 'getMonth':
      return o.getMonth();
    case 'getDay':
      return o.getDay();
    // Sect 1 changes month at the solar-term date, even before its exact minute.
    case 'getDayYi':
      return LunarUtil.getDayYi(o.getMonthInGanZhi(), o.getDayInGanZhi());
    case 'getDayJi':
      return LunarUtil.getDayJi(o.getMonthInGanZhi(), o.getDayInGanZhi());
    case 'getDayInGanZhi':
      return o.getDayInGanZhi();
    case 'getJieQi':
      return o.getJieQi();
    case 'getZhiXing':
      return o.getZhiXing();
    case 'getDayInGanZhiExact2':
      return o.getDayInGanZhiExact2();
    case 'getYear':
      return o.getYear();
    case 'getYearInGanZhi':
      return o.getYearInGanZhi();
    case 'getLeapMonth':
      return o.getLeapMonth();
    case 'getSolar':
      return o.getSolar();
    case 'getName':
      return o.getName();
    case 'toYmd':
      return o.toYmd();
    case 'getStartSolar':
      return o.getStartSolar();
    case 'getIndex':
      return o.getIndex();
    case 'getStartYear':
      return o.getStartYear();
    case 'getEndYear':
      return o.getEndYear();
    case 'getLiuNian':
      return o.getLiuNian();
    case 'getAge':
      return o.getAge();
    case 'getLiuYue':
      return o.getLiuYue();
    case 'getStartMonth':
      return o.getStartMonth();
    case 'getStartDay':
      return o.getStartDay();
    case 'getStartHour':
      return o.getStartHour();
    case 'getDayCount':
      return o.getDayCount();
    case 'getMonthsInYear':
      return o.getMonthsInYear();
    case 'getJieQiTable':
      return o.getJieQiTable();
    case 'getYearGan':
      return o.getYearGan();
    case 'getYearGanByLiChun':
      return o.getYearGanByLiChun();
    case 'getYearZhi':
      return o.getYearZhi();
    case 'getYearZhiByLiChun':
      return o.getYearZhiByLiChun();
    case 'getDayGanExact':
      return o.getDayGanExact();
    case 'getDayZhiExact':
      return o.getDayZhiExact();
    case 'getTimeGan':
      return o.getTimeGan();
    case 'getTimeZhi':
      return o.getTimeZhi();
    case 'getMonthGanExact':
      return o.getMonthGanExact();
    case 'getMonthZhiExact':
      return o.getMonthZhiExact();
    case 'getXingZuo':
      return o.getXingZuo();
    default:
      throw UnsupportedError('Method $k on ${o.runtimeType}');
  }
}
