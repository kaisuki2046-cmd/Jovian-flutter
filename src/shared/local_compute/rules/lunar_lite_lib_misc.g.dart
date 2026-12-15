// GENERATED from node_modules/lunar-lite/lib/misc.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v156_misc_cache = <String, dynamic>{};
Map v156_misc_load() {
  final $exports = v156_misc_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_typescript_1 = absent;
  dynamic $constants_1 = absent;
  dynamic $convertor_1 = absent;
  dynamic $getSign = absent;
  dynamic $getZodiac = absent;
  dynamic $getTotalDaysOfLunarMonth = absent;

  put($exports, "getTotalDaysOfLunarMonth", put($exports, "getZodiac", put($exports, "getSign", absent)));
  $lunar_typescript_1 = lunarLibrary;
  $constants_1 = v161_constants_load();
  $convertor_1 = v158_convertor_load();
  $getSign = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $year = absent;
    dynamic $month = absent;
    dynamic $day = absent;
    dynamic $solarDateStr = arg(argv, 0);

    $_a = callFn(get($convertor_1, "normalizeDateStr"), <dynamic>[$solarDateStr]);
    $year = get($_a, keyOf(0));
    $month = get($_a, keyOf(1));
    $day = get($_a, keyOf(2));
    return plus(
      invoke(
        invoke(get($lunar_typescript_1, "Solar"), "fromYmd", <dynamic>[$year, $month, $day]),
        "getXingZuo",
        <dynamic>[],
      ),
      "座",
    );
    return absent;
  };
  put($exports, "getSign", $getSign);
  $getZodiac = (dynamic self, List argv) {
    dynamic $earthlyBranchOfYear = arg(argv, 0);

    return get(
      get($constants_1, "ZODIAC"),
      keyOf(invoke(get($constants_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranchOfYear])),
    );
    return absent;
  };
  put($exports, "getZodiac", $getZodiac);
  $getTotalDaysOfLunarMonth = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $_b = absent;
    dynamic $lunarYear = absent;
    dynamic $lunarMonth = absent;
    dynamic $isLeap = absent;
    dynamic $month = absent;
    dynamic $solarDateStr = arg(argv, 0);

    $_b = callFn(get($convertor_1, "solar2lunar"), <dynamic>[$solarDateStr]);
    $lunarYear = get($_b, "lunarYear");
    $lunarMonth = get($_b, "lunarMonth");
    $isLeap = get($_b, "isLeap");
    $month = invoke(get($lunar_typescript_1, "LunarMonth"), "fromYm", <dynamic>[
      $lunarYear,
      (truth($isLeap) ? (0 - $lunarMonth) : $lunarMonth),
    ]);
    return ((truth(
              (($_a = ((truth(($month == null)) || truth(($month == absent)))
                      ? absent
                      : invoke($month, "getDayCount", <dynamic>[]))) !=
                  null),
            ) &&
            truth(($_a != absent)))
        ? $_a
        : 0);
    return absent;
  };
  put($exports, "getTotalDaysOfLunarMonth", $getTotalDaysOfLunarMonth);
  return $exports;
}
