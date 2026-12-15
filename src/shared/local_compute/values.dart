part of 'engine.dart';

/// Missing fields are distinct from explicit nulls, especially in archived charts.
enum _Missing { value }

/// Sparse legacy archives can lack a whole sub-object. Only projection errors
/// caused by those omitted fields may fall back to the saved rows.
class _MissingProperty extends StateError {
  _MissingProperty(String key) : super('Missing receiver of $key');
}

const absent = _Missing.value;
bool nil(dynamic x) => x == null || x == absent;
dynamic arg(List a, int i) => i >= 0 && i < a.length ? a[i] : absent;
bool truth(dynamic x) =>
    !nil(x) && x != false && x != '' && x != 0 && !(x is num && x.isNaN);
dynamic both(dynamic x, Function f) => truth(x) ? f() : x;
dynamic either(dynamic x, Function f) => truth(x) ? x : f();
dynamic fallback(dynamic x, Function f) => nil(x) ? f() : x;
dynamic defaultValue(dynamic x, Function f) => x == absent ? f() : x;
String kindOf(dynamic v) => switch (v) {
  _Missing _ => 'undefined',
  num _ => 'number',
  String _ => 'string',
  Function _ => 'function',
  bool _ => 'boolean',
  BigInt _ => 'bigint',
  _ => 'object',
};
String textOf(dynamic v) {
  if (v == absent) return 'undefined';
  if (v is num && v == 0) return '0';
  if (v is double && v.abs() < 1e21 && v.toString().endsWith('.0'))
    return v.toString().split('.').first;
  if (v is List) return v.map((i) => nil(i) ? '' : textOf(i)).join(',');
  if (v is Map)
    return v['toString'] is Function
        ? callFn(v['toString'], [], v)
        : '[object Object]';
  return v.toString();
}

String keyOf(dynamic v) => v is String ? v : textOf(v);
dynamic numberOf(dynamic v) => v is num
    ? v
    : v == null || v == false || v == ''
    ? 0
    : v == true
    ? 1
    : num.tryParse(textOf(v)) ?? double.nan;
bool equalLoose(dynamic a, dynamic b) =>
    a == b ||
    (nil(a) && nil(b)) ||
    (!nil(a) &&
        !nil(b) &&
        (a is num || b is num) &&
        numberOf(a) == numberOf(b));
dynamic plus(dynamic a, dynamic b) {
  if (a is num && b is num) return a + b;
  if (a is String || b is String || a is List || b is List)
    return textOf(a) + textOf(b);
  return numberOf(a) + numberOf(b);
}

dynamic remainder(dynamic a, dynamic b) => a.remainder(b);
bool relation(dynamic a, String op, dynamic b) {
  if (a is String && b is String) {
    a = a.compareTo(b);
    b = 0;
  }
  if (a is! num) a = numberOf(a);
  if (b is! num) b = numberOf(b);
  return switch (op) {
    '<' => a < b,
    '<=' => a <= b,
    '>' => a > b,
    _ => a >= b,
  };
}

/// Plain records and keyed collections have different key types and iteration semantics.
class _Table {
  final data = <dynamic, dynamic>{};
}

Iterable valuesOf(dynamic x) {
  if (x is Iterable) return x;
  if (x is _Table) return x.data.entries.map((e) => [e.key, e.value]);
  if (x is String) return x.split('');
  throw StateError('Cannot iterate ${x.runtimeType}');
}

Map<String, dynamic> fields(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return {for (final key in v.keys) keyOf(key): v[key]};
  if (v is List || v is String)
    return {for (var i = 0; i < v.length; i++) '$i': v[i]};
  return {};
}

List<String> keysOf(dynamic v) {
  final keys = fields(v).keys.toList();
  if (!keys.any((k) => int.tryParse(k) != null)) return keys;
  final numbers =
      keys
          .where(
            (k) =>
                int.tryParse(k) != null &&
                int.parse(k) >= 0 &&
                int.parse(k).toString() == k,
          )
          .toList()
        ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
  return [...numbers, ...keys.where((k) => !numbers.contains(k))];
}

Map<String, dynamic> omit(dynamic o, List keys) =>
    <String, dynamic>{...fields(o)}..removeWhere((k, v) => keys.contains(k));
bool hasKey(dynamic o, dynamic k) =>
    o is Map ? o.containsKey(keyOf(k)) : fields(o).containsKey(keyOf(k));
bool deleteKey(dynamic o, String k) {
  o.remove(k);
  return true;
}

dynamic put(dynamic o, String k, dynamic v) {
  if (o is List) {
    if (k == 'length') {
      o.length = v;
      return v;
    }
    final i = int.parse(k);
    while (o.length <= i) {
      o.add(absent);
    }
    return o[i] = v;
  }
  return o[k] = v;
}

dynamic maybeGet(dynamic o, String k) => nil(o) ? absent : get(o, k);
dynamic get(dynamic o, String k) {
  if (o is Map) return o.containsKey(k) ? o[k] : absent;
  if (o is List || o is String) {
    if (k == 'length') return o.length;
    final i = int.tryParse(k);
    return i != null && i >= 0 && i < o.length ? o[i] : absent;
  }
  if (o is _Table && k == 'size') return o.data.length;
  if (o is Set && k == 'size') return o.length;
  if (o is DartClass) return o.statics[k] ?? absent;
  if (o is Function) return _properties[o]?[k] ?? staticMethod(o, k);
  if (nil(o)) throw _MissingProperty(k);
  return absent;
}

/// Cartesian vectors and time objects keep the original constructor identity.
class DartClass {
  DartClass(this.name, this.create, this.methods, this.statics);
  final String name;
  final Function create;
  final Map<String, dynamic> methods, statics;
}

final _types = Expando<Object>();
final _prototypes = <Function, Map<String, dynamic>>{};
dynamic construct(dynamic f, List a) {
  if (f == mapFn ||
      f == setFn ||
      f == dateFn ||
      f == arrayFn ||
      f == errorFn ||
      f == abortFn ||
      f == zoneFn)
    return callFn(f, a);
  final obj = <String, dynamic>{
    ...?(f is DartClass ? f.methods : _prototypes[f]),
  };
  _types[obj] = f;
  final result = callFn(f is DartClass ? f.create : f, a, obj);
  return result is Map || result is List ? result : obj;
}

bool isKind(dynamic v, dynamic t) => t == errorFn
    ? v is _MissingProperty
    : t == arrayFn
    ? v is List
    : t == dateFn
    ? v is _Date
    : v is Map && _types[v] == t;
dynamic emptyFn(dynamic self, List a) => absent;
dynamic callFn(dynamic fn, List args, [dynamic self = absent]) =>
    fn(self, args);
dynamic maybeCall(dynamic fn, List a) => nil(fn) ? absent : callFn(fn, a);
dynamic maybeInvoke(dynamic o, String k, List a) =>
    nil(o) ? absent : invoke(o, k, a);
int _offset(dynamic n, int length, int fallback) {
  if (n == absent) return fallback;
  final i = numberOf(n).toInt() as int;
  return (i < 0 ? length + i : i).clamp(0, length);
}

List _flatten(Iterable rows, int depth) => [
  for (final v in rows)
    if (depth > 0 && v is List) ..._flatten(v, depth - 1) else v,
];

/// Stable sorting is required for ties in evidence and interval ordering.
dynamic invoke(dynamic o, String k, List a) {
  final x = arg(a, 0), y = arg(a, 1), z = arg(a, 2);
  if (o is Map && o.containsKey(k)) return callFn(o[k], a, o);
  if (o is DartClass) return callFn(o.statics[k], a, o);
  if (k == 'toString')
    return (o is BigInt || o is int) && x != absent
        ? o.toRadixString(x)
        : textOf(o);
  if (o is _Table) {
    final m = o.data;
    switch (k) {
      case 'has':
        return m.containsKey(x);
      case 'get':
        return m.containsKey(x) ? m[x] : absent;
      case 'set':
        m[x] = y;
        return o;
      case 'keys':
        return m.keys.toList();
      case 'values':
        return m.values.toList();
      case 'entries':
        return valuesOf(o).toList();
      case 'delete':
        return m.remove(x) != null;
    }
  }
  if (o is Set) {
    if (k == 'forEach') {
      for (final e in o) {
        callFn(x, [e, e, o]);
      }
      return absent;
    }
    switch (k) {
      case 'has':
        return o.contains(x);
      case 'add':
        o.add(x);
        return o;
      case 'delete':
        return o.remove(x);
      case 'values':
      case 'keys':
        return o.toList();
    }
  }
  if (o is List || o is String) {
    final int size = o.length;
    switch (k) {
      case 'slice':
        final start = _offset(x, size, 0),
            end = math.max(start, _offset(y, size, size));
        return o is List ? o.sublist(start, end) : o.substring(start, end);
      case 'at':
        return get(o, keyOf(x < 0 ? size + x : x));
      case 'indexOf':
        return o.indexOf(x, _offset(y, size, 0));
      case 'includes':
        return o.contains(x);
    }
  }
  if (o is List) {
    final size = o.length;
    dynamic apply(int i) => callFn(x, [o[i], i, o]);
    switch (k) {
      case 'map':
        return <dynamic>[for (int i = 0; i < size; i++) apply(i)];
      case 'filter':
        return <dynamic>[
          for (int i = 0; i < size; i++)
            if (truth(apply(i))) o[i],
        ];
      case 'forEach':
        for (int i = 0; i < size; i++) {
          apply(i);
        }
        return absent;
      case 'find':
      case 'findIndex':
      case 'some':
      case 'every':
      case 'findLast':
        for (int j = 0; j < size; j++) {
          final i = k == 'findLast' ? size - 1 - j : j;
          if (truth(apply(i)) != (k == 'every'))
            return k == 'every'
                ? false
                : k == 'some'
                ? true
                : k == 'findIndex'
                ? i
                : o[i];
        }
        return k == 'every'
            ? true
            : k == 'some'
            ? false
            : k == 'findIndex'
            ? -1
            : absent;
      case 'reduce':
        dynamic acc = a.length > 1 ? y : o.first;
        for (int i = a.length > 1 ? 0 : 1; i < size; i++) {
          acc = callFn(x, [acc, o[i], i, o]);
        }
        return acc;
      case 'flatMap':
        return _flatten([for (int i = 0; i < size; i++) apply(i)], 1);
      case 'flat':
        return _flatten(o, x == absent ? 1 : x);
      case 'push':
        o.addAll(a);
        return o.length;
      case 'splice':
        final i = _offset(x, size, 0), end = math.min(size, i + (y as int));
        final r = o.sublist(i, end);
        o.replaceRange(i, end, a.skip(2));
        return r;
      case 'concat':
        return <dynamic>[...o, ..._flatten(a, 1)];
      case 'join':
        return o
            .map((v) => nil(v) ? '' : textOf(v))
            .join(x == absent ? ',' : x);
      case 'fill':
        o.fillRange(_offset(y, size, 0), _offset(z, size, size), x);
        return o;
      case 'entries':
        return [
          for (int i = 0; i < size; i++) [i, o[i]],
        ];
      case 'keys':
        return List.generate(size, (i) => i);
      case 'values':
        return o;
      case 'sort':
        final indices = List.generate(size, (i) => i)
          ..sort((i, j) {
            final c = x == absent
                ? textOf(o[i]).compareTo(textOf(o[j]))
                : callFn(x, [o[i], o[j]]);
            return c < 0
                ? -1
                : c > 0
                ? 1
                : i.compareTo(j);
          });
        final sorted = indices.map((i) => o[i]).toList();
        for (int i = 0; i < size; i++) {
          o[i] = sorted[i];
        }
        return o;
    }
  }
  if (o is String) {
    switch (k) {
      case 'startsWith':
        return o.startsWith(x);
      case 'endsWith':
        return o.endsWith(x);
      case 'padStart':
        return o.padLeft(x, y == absent ? ' ' : y);
      case 'split':
        return x == absent ? [o] : o.split(x);
      case 'trim':
        return o.trim();
      case 'toLowerCase':
        return o.toLowerCase();
      case 'concat':
        return o + a.map(textOf).join();
      case 'charCodeAt':
        return o.codeUnitAt(x);
      case 'match':
        return _match(x, o);
      case 'replace':
        return o.replaceFirst(x, y);
      case 'localeCompare':
        return o.toLowerCase().compareTo(x.toLowerCase());
    }
  }
  if (o is RegExp) {
    if (k == 'test') return o.hasMatch(textOf(x));
    if (k == 'exec') return _match(o, textOf(x));
  }
  if (o is num && k == 'toFixed') return o.toStringAsFixed(x);
  if (o is Function) {
    if (_properties[o]?.containsKey(k) == true)
      return callFn(_properties[o]![k], a);
    if (k == 'call') return callFn(o, a.skip(1).toList(), x);
    if (k == 'apply') return callFn(o, y, x);
    return callFn(staticMethod(o, k), a);
  }
  if (o is _Date) return o.method(k, a);
  return lunarMethod(o, k, a);
}

dynamic _match(RegExp re, String v) {
  final m = re.firstMatch(v);
  return m == null
      ? null
      : [for (int i = 0; i <= m.groupCount; i++) m[i] ?? absent];
}

/// The JSON representation is part of the synastry fact fingerprint.
dynamic clean(dynamic x) {
  if (x is Map)
    return <String, dynamic>{
      for (final k in keysOf(x))
        if (x[k] != absent && x[k] is! Function) k: clean(x[k]),
    };
  if (x is Iterable) return x.map(clean).toList();
  if (x is num) {
    if (!x.isFinite) return null;
    if (x.abs() < 9007199254740992 && x == x.toInt()) return x.toInt();
  }
  return x == absent || x is Function ? null : x;
}
