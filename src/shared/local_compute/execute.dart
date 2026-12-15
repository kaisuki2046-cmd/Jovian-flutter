part of 'engine.dart';

/// Isolate-local clocks. One operation owns an isolate and its progress sink.
final clocks = <String, int Function(int)>{};
void Function(String)? _progress;
DateTime? _referenceClock;
dynamic progressEvent(dynamic self, List a) {
  _progress?.call(a.first['stage']);
  return absent;
}

void traceFailure(Object error, StackTrace stack) {
  if (const bool.fromEnvironment('traceRules')) {
    print('$error\n${stack.toString().split('\n').take(9).join('\n')}');
  }
}

/// Load the time zones referenced by the authorized profile and target window.
Future<Map<String, int Function(int)>> prepareClocks(Map operation) async {
  final zones = {'UTC', 'Asia/Shanghai'};
  void collect(dynamic node) {
    if (node is Map) {
      for (final key in node.keys) {
        final v = node[key];
        if ((key == 'timeZone' || key == 'displayTimezone') && v is String)
          zones.add(v);
        if (v is Map) collect(v);
      }
    }
  }

  collect(operation);
  final id = operation['profile']?['place']?['id'];
  if (id is String) {
    final place = catalogPlace(id);
    if (place is Map) zones.add(place['timeZone']);
  }
  for (final z in zones) {
    if (clocks.containsKey(z)) continue;
    try {
      clocks[z] = await civilClock(z);
    } on FormatException {
      continue;
    }
  }
  return {
    for (final zone in zones)
      if (clocks.containsKey(zone)) zone: clocks[zone]!,
  };
}

/// Native callers prepare the timezone data on the Flutter asset isolate.
Future<Map<String, dynamic>> calculate(
  Map operation, {
  void Function(String)? onProgress,
  Map<String, int Function(int)>? offsets,
  DateTime? referenceClock,
}) async {
  _referenceClock = referenceClock;
  _positions.clear();
  _progress = onProgress;
  clocks.addAll(offsets ?? await prepareClocks(operation));
  return clean(await runOperation(operation));
}
