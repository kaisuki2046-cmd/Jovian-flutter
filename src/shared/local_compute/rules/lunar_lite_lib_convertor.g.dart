// GENERATED from node_modules/lunar-lite/lib/convertor.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v158_convertor_cache = <String, dynamic>{};
Map v158_convertor_load() {
  final $exports = v158_convertor_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_typescript_1 = absent;
  dynamic $normalizeDateStr = absent;
  dynamic $solar2lunar = absent;
  dynamic $lunar2solar = absent;

  put($exports, "lunar2solar", put($exports, "solar2lunar", put($exports, "normalizeDateStr", absent)));
  $lunar_typescript_1 = lunarLibrary;
  $normalizeDateStr = (dynamic self, List argv) {
    dynamic $date = arg(argv, 0);

    if (truth(isKind($date, dateFn))) {
      return <dynamic>[
        invoke($date, "getFullYear", <dynamic>[]),
        plus(invoke($date, "getMonth", <dynamic>[]), 1),
        invoke($date, "getDate", <dynamic>[]),
        invoke($date, "getHours", <dynamic>[]),
        invoke($date, "getMinutes", <dynamic>[]),
        invoke($date, "getSeconds", <dynamic>[]),
      ];
    }
    return invoke(
      invoke(
        invoke(invoke($date, "split", <dynamic>[RegExp("[ ]+", caseSensitive: true, unicode: false)]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return invoke($item, "split", <dynamic>[RegExp("[-:/.]", caseSensitive: true, unicode: false)]);
            return absent;
          },
        ]),
        "reduce",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $prev = arg(argv, 0);
            dynamic $next = arg(argv, 1);

            return invoke($prev, "concat", <dynamic>[$next]);
            return absent;
          },
          <dynamic>[],
        ],
      ),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);

          return invoke(mathClass, "abs", <dynamic>[numberOf($item)]);
          return absent;
        },
      ],
    );
    return absent;
  };
  put($exports, "normalizeDateStr", $normalizeDateStr);
  $solar2lunar = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $year = absent;
    dynamic $month = absent;
    dynamic $day = absent;
    dynamic $solar = absent;
    dynamic $lunar = absent;
    dynamic $lunarYear = absent;
    dynamic $lunarMonth = absent;
    dynamic $lunarDay = absent;
    dynamic $isLeap = absent;
    dynamic $dateStr = arg(argv, 0);

    $_a = callFn(get($exports, "normalizeDateStr"), <dynamic>[$dateStr]);
    $year = get($_a, keyOf(0));
    $month = get($_a, keyOf(1));
    $day = get($_a, keyOf(2));
    $solar = invoke(get($lunar_typescript_1, "Solar"), "fromYmd", <dynamic>[$year, $month, $day]);
    $lunar = invoke($solar, "getLunar", <dynamic>[]);
    $lunarYear = invoke($lunar, "getYear", <dynamic>[]);
    $lunarMonth = invoke(mathClass, "abs", <dynamic>[invoke($lunar, "getMonth", <dynamic>[])]);
    $lunarDay = invoke($lunar, "getDay", <dynamic>[]);
    $isLeap = relation(invoke($lunar, "getMonth", <dynamic>[]), "<", 0);
    return <String, dynamic>{
      "lunarYear": $lunarYear,
      "lunarMonth": $lunarMonth,
      "lunarDay": $lunarDay,
      "isLeap": $isLeap,
      "toString": (dynamic self, List argv) {
        dynamic $toCnStr = arg(argv, 0);

        if (truth($toCnStr)) {
          return invoke($lunar, "toString", <dynamic>[]);
        }
        return invoke(
          invoke(invoke("", "concat", <dynamic>[$lunarYear, "-"]), "concat", <dynamic>[$lunarMonth, "-"]),
          "concat",
          <dynamic>[$lunarDay],
        );
        return absent;
      },
    };
    return absent;
  };
  put($exports, "solar2lunar", $solar2lunar);
  $lunar2solar = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $year = absent;
    dynamic $month = absent;
    dynamic $day = absent;
    dynamic $leapMonth = absent;
    dynamic $selectedMonth = absent;
    dynamic $solar = absent;
    dynamic $solarYear = absent;
    dynamic $solarMonth = absent;
    dynamic $solarDay = absent;
    dynamic $dateStr = arg(argv, 0);
    dynamic $isLeapMonth = arg(argv, 1);

    $_a = callFn(get($exports, "normalizeDateStr"), <dynamic>[$dateStr]);
    $year = get($_a, keyOf(0));
    $month = get($_a, keyOf(1));
    $day = get($_a, keyOf(2));
    $leapMonth = (truth($isLeapMonth)
        ? invoke(
            invoke(get($lunar_typescript_1, "LunarYear"), "fromYear", <dynamic>[$year]),
            "getLeapMonth",
            <dynamic>[],
          )
        : 0);
    $selectedMonth = ((truth(relation($leapMonth, ">", 0)) && truth(($leapMonth == $month))) ? (-$month) : $month);
    $solar = invoke(
      invoke(get($lunar_typescript_1, "Lunar"), "fromYmd", <dynamic>[$year, $selectedMonth, $day]),
      "getSolar",
      <dynamic>[],
    );
    $solarYear = invoke($solar, "getYear", <dynamic>[]);
    $solarMonth = invoke($solar, "getMonth", <dynamic>[]);
    $solarDay = invoke($solar, "getDay", <dynamic>[]);
    return <String, dynamic>{
      "solarYear": $solarYear,
      "solarMonth": $solarMonth,
      "solarDay": $solarDay,
      "toString": (dynamic self, List argv) {
        return invoke(
          invoke(invoke("", "concat", <dynamic>[$solarYear, "-"]), "concat", <dynamic>[$solarMonth, "-"]),
          "concat",
          <dynamic>[$solarDay],
        );
        return absent;
      },
    };
    return absent;
  };
  put($exports, "lunar2solar", $lunar2solar);
  return $exports;
}
