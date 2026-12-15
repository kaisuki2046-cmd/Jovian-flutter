// GENERATED from node_modules/iztro/lib/utils/date.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v142_date_cache = <String, dynamic>{};
Map v142_date_load() {
  final $exports = v142_date_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_lite_1 = absent;
  dynamic $lunar_typescript_1 = absent;
  dynamic $config_1 = absent;
  dynamic $validation_1 = absent;
  dynamic $normalizeDayBoundary = absent;

  put($exports, "normalizeDayBoundary", absent);
  $lunar_lite_1 = v141_index_load();
  $lunar_typescript_1 = lunarLibrary;
  $config_1 = v137_config_load();
  $validation_1 = v146_validation_load();
  $normalizeDayBoundary = (dynamic self, List argv) {
    dynamic $solarDate = absent;
    dynamic $_a = absent;
    dynamic $year = absent;
    dynamic $month = absent;
    dynamic $day = absent;
    dynamic $nextDate = absent;
    dynamic $date = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);

    $solarDate = (truth((kindOf($date) == "string"))
        ? $date
        : invoke(
            invoke(callFn(get($lunar_lite_1, "normalizeDateStr"), <dynamic>[$date]), "slice", <dynamic>[0, 3]),
            "join",
            <dynamic>["-"],
          ));
    if (truth(($timeIndex != 12))) {
      return <String, dynamic>{"solarDate": $solarDate, "timeIndex": $timeIndex};
    }
    if (truth((get(callFn(get($config_1, "getConfig"), <dynamic>[]), "dayDivide") == "current"))) {
      return <String, dynamic>{"solarDate": $solarDate, "timeIndex": 0};
    }
    $_a = callFn(get($lunar_lite_1, "normalizeDateStr"), <dynamic>[$date]);
    $year = get($_a, keyOf(0));
    $month = get($_a, keyOf(1));
    $day = get($_a, keyOf(2));
    $nextDate = invoke(
      invoke(invoke(get($lunar_typescript_1, "Solar"), "fromYmd", <dynamic>[$year, $month, $day]), "next", <dynamic>[
        1,
      ]),
      "toYmd",
      <dynamic>[],
    );
    callFn(get($validation_1, "validateDate"), <dynamic>[$nextDate]);
    return <String, dynamic>{"solarDate": $nextDate, "timeIndex": 0};
    return absent;
  };
  put($exports, "normalizeDayBoundary", $normalizeDayBoundary);
  return $exports;
}
