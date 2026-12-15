// GENERATED from node_modules/iztro/lib/utils/validation.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v146_validation_cache = <String, dynamic>{};
Map v146_validation_load() {
  final $exports = v146_validation_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_typescript_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $validateDate = absent;
  dynamic $validateTimeIndex = absent;
  dynamic $validateGender = absent;
  dynamic $validateBoolean = absent;

  put(
    $exports,
    "validateBoolean",
    put($exports, "validateGender", put($exports, "validateTimeIndex", put($exports, "validateDate", absent))),
  );
  $lunar_typescript_1 = lunarLibrary;
  $i18n_1 = ziweiNames;
  $validateDate = (dynamic self, List argv) {
    dynamic $parts = absent;
    dynamic $_a = absent;
    dynamic $day_1 = absent;
    dynamic $time = absent;
    dynamic $_b = absent;
    dynamic $hour = absent;
    dynamic $minute = absent;
    dynamic $_c = absent;
    dynamic $second = absent;
    dynamic $year = absent;
    dynamic $month = absent;
    dynamic $day = absent;
    dynamic $lunarYear = absent;
    dynamic $leap = absent;
    dynamic $lunarMonth = absent;
    dynamic $days = absent;
    dynamic $date = arg(argv, 0);
    dynamic $type = arg(argv, 1);
    dynamic $isLeapMonth = arg(argv, 2);

    if (truth(($type == absent))) {
      ($type = "solar");
    }
    if (truth(($isLeapMonth == absent))) {
      ($isLeapMonth = false);
    }

    if (truth(isKind($date, dateFn))) {
      if (!truth(invoke(numberFn, "isFinite", <dynamic>[invoke($date, "getTime", <dynamic>[])]))) {
        throw construct(errorFn, <dynamic>["invalid date."]);
      }
      ($parts = <dynamic>[
        invoke($date, "getFullYear", <dynamic>[]),
        plus(invoke($date, "getMonth", <dynamic>[]), 1),
        invoke($date, "getDate", <dynamic>[]),
      ]);
    } else {
      if ((truth((kindOf($date) != "string")) ||
          !truth(
            invoke(
              RegExp(
                "^\\d{1,4}([-/.])\\d{1,2}\\1\\d{1,2}(?: \\d{1,2}:\\d{1,2}(?::\\d{1,2})?)?\$",
                caseSensitive: true,
                unicode: false,
              ),
              "test",
              <dynamic>[$date],
            ),
          ))) {
        throw construct(errorFn, <dynamic>["invalid date."]);
      }
      $_a = invoke($date, "split", <dynamic>[" "]);
      $day_1 = get($_a, keyOf(0));
      $time = get($_a, keyOf(1));
      ($parts = invoke(
        invoke($day_1, "split", <dynamic>[RegExp("[-/.]", caseSensitive: true, unicode: false)]),
        "map",
        <dynamic>[numberFn],
      ));
      if (truth($time)) {
        $_b = invoke(invoke($time, "split", <dynamic>[":"]), "map", <dynamic>[numberFn]);
        $hour = get($_b, keyOf(0));
        $minute = get($_b, keyOf(1));
        $_c = get($_b, keyOf(2));
        $second = (truth(($_c == absent)) ? 0 : $_c);
        if (((truth(relation($hour, ">", 23)) || truth(relation($minute, ">", 59))) ||
            truth(relation($second, ">", 59)))) {
          throw construct(errorFn, <dynamic>["invalid time."]);
        }
      }
    }
    $year = get($parts, keyOf(0));
    $month = get($parts, keyOf(1));
    $day = get($parts, keyOf(2));
    if (((((truth(relation($year, "<", 1)) || truth(relation($year, ">", 9999))) || truth(relation($month, "<", 1))) ||
            truth(relation($month, ">", 12))) ||
        truth(relation($day, "<", 1)))) {
      throw construct(errorFn, <dynamic>["invalid date."]);
    }
    if (truth(($type == "lunar"))) {
      $lunarYear = invoke(get($lunar_typescript_1, "LunarYear"), "fromYear", <dynamic>[$year]);
      $leap = both($isLeapMonth, () => (invoke($lunarYear, "getLeapMonth", <dynamic>[]) == $month));
      $lunarMonth = invoke($lunarYear, "getMonth", <dynamic>[(truth($leap) ? (-$month) : $month)]);
      if ((!truth($lunarMonth) || truth(relation($day, ">", invoke($lunarMonth, "getDayCount", <dynamic>[]))))) {
        throw construct(errorFn, <dynamic>["invalid lunar date."]);
      }
    } else {
      if ((((truth(($year == 1582)) && truth(($month == 10))) && truth(relation($day, ">=", 5))) &&
          truth(relation($day, "<=", 14)))) {
        throw construct(errorFn, <dynamic>["invalid solar date."]);
      }
      $leap = invoke(get($lunar_typescript_1, "SolarUtil"), "isLeapYear", <dynamic>[$year]);
      $days = <dynamic>[31, (truth($leap) ? 29 : 28), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
      if (truth(relation($day, ">", get($days, keyOf(($month - 1)))))) {
        throw construct(errorFn, <dynamic>["invalid solar date."]);
      }
    }
    return absent;
  };
  put($exports, "validateDate", $validateDate);
  $validateTimeIndex = (dynamic self, List argv) {
    dynamic $index = arg(argv, 0);

    if (((!truth(invoke(numberFn, "isInteger", <dynamic>[$index])) || truth(relation($index, "<", 0))) ||
        truth(relation($index, ">", 12)))) {
      throw construct(errorFn, <dynamic>["invalid timeIndex: expected an integer from 0 to 12."]);
    }
    return absent;
  };
  put($exports, "validateTimeIndex", $validateTimeIndex);
  $validateGender = (dynamic self, List argv) {
    dynamic $gender = arg(argv, 0);

    if ((truth((kindOf($gender) != "string")) ||
        !truth(
          invoke(
            <dynamic>["male", "female"],
            "includes",
            <dynamic>[
              callFn(get($i18n_1, "kot"), <dynamic>[$gender]),
            ],
          ),
        ))) {
      throw construct(errorFn, <dynamic>["invalid gender."]);
    }
    return absent;
  };
  put($exports, "validateGender", $validateGender);
  $validateBoolean = (dynamic self, List argv) {
    dynamic $value = arg(argv, 0);
    dynamic $name = arg(argv, 1);

    if (truth((kindOf($value) != "boolean"))) {
      throw construct(errorFn, <dynamic>[
        invoke("invalid ", "concat", <dynamic>[$name, ": expected a boolean."]),
      ]);
    }
    return absent;
  };
  put($exports, "validateBoolean", $validateBoolean);
  return $exports;
}
