// GENERATED from node_modules/iztro/lib/astro/palace.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v138_palace_cache = <String, dynamic>{};
Map v138_palace_load() {
  final $exports = v138_palace_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_lite_1 = absent;
  dynamic $data_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $astro_1 = absent;
  dynamic $date_1 = absent;
  dynamic $getSoulAndBody = absent;
  dynamic $getFiveElementsClass = absent;
  dynamic $getPalaceNames = absent;
  dynamic $getHoroscope = absent;

  put(
    $exports,
    "getHoroscope",
    put($exports, "getPalaceNames", put($exports, "getFiveElementsClass", put($exports, "getSoulAndBody", absent))),
  );
  $lunar_lite_1 = v141_index_load();
  $data_1 = ziweiTables;
  $i18n_1 = ziweiNames;
  $utils_1 = v135_index_load();
  $astro_1 = v139_astro_load();
  $date_1 = v142_date_load();
  $getSoulAndBody = (dynamic self, List argv) {
    dynamic $fixLeap = absent;
    dynamic $from = absent;
    dynamic $_a = absent;
    dynamic $solarDate = absent;
    dynamic $timeIndex = absent;
    dynamic $_b = absent;
    dynamic $yearly = absent;
    dynamic $hourly = absent;
    dynamic $earthlyBranchOfTime = absent;
    dynamic $heavenlyStemOfYear = absent;
    dynamic $firstIndex = absent;
    dynamic $monthIndex = absent;
    dynamic $soulIndex = absent;
    dynamic $bodyIndex = absent;
    dynamic $startHevenlyStem = absent;
    dynamic $heavenlyStemOfSoulIndex = absent;
    dynamic $heavenlyStemOfSoul = absent;
    dynamic $earthlyBranchOfSoul = absent;
    dynamic $param = arg(argv, 0);

    $fixLeap = get($param, "fixLeap");
    $from = get($param, "from");
    $_a = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[get($param, "solarDate"), get($param, "timeIndex")]);
    $solarDate = get($_a, "solarDate");
    $timeIndex = get($_a, "timeIndex");
    $_b = callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
      $solarDate,
      $timeIndex,
      <String, dynamic>{
        "year": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "yearDivide"),
        "month": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "horoscopeDivide"),
      },
    ]);
    $yearly = get($_b, "yearly");
    $hourly = get($_b, "hourly");
    $earthlyBranchOfTime = callFn(get($i18n_1, "kot"), <dynamic>[get($hourly, keyOf(1)), "Earthly"]);
    $heavenlyStemOfYear = callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(0)), "Heavenly"]);
    $firstIndex = invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>["yinEarthly"]);
    $monthIndex = callFn(get($utils_1, "fixLunarMonthIndex"), <dynamic>[$solarDate, $timeIndex, $fixLeap]);
    $soulIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      ($monthIndex - invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranchOfTime])),
    ]);
    $bodyIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus($monthIndex, invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranchOfTime])),
    ]);
    if ((truth(((truth(($from == null)) || truth(($from == absent))) ? absent : get($from, "heavenlyStem"))) &&
        truth(((truth(($from == null)) || truth(($from == absent))) ? absent : get($from, "earthlyBranch"))))) {
      ($soulIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[get($from, "earthlyBranch")]));
    }
    $startHevenlyStem = get(get($data_1, "TIGER_RULE"), keyOf($heavenlyStemOfYear));
    $heavenlyStemOfSoulIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$startHevenlyStem]), $soulIndex),
      10,
    ]);
    $heavenlyStemOfSoul = callFn(get($i18n_1, "t"), <dynamic>[
      get(get($data_1, "HEAVENLY_STEMS"), keyOf($heavenlyStemOfSoulIndex)),
    ]);
    $earthlyBranchOfSoul = callFn(get($i18n_1, "t"), <dynamic>[
      get(
        get($data_1, "EARTHLY_BRANCHES"),
        keyOf(callFn(get($utils_1, "fixIndex"), <dynamic>[plus($soulIndex, $firstIndex)])),
      ),
    ]);
    return <String, dynamic>{
      "soulIndex": $soulIndex,
      "bodyIndex": $bodyIndex,
      "heavenlyStemOfSoul": $heavenlyStemOfSoul,
      "earthlyBranchOfSoul": $earthlyBranchOfSoul,
    };
    return absent;
  };
  put($exports, "getSoulAndBody", $getSoulAndBody);
  $getFiveElementsClass = (dynamic self, List argv) {
    dynamic $fiveElementsTable = absent;
    dynamic $heavenlyStem = absent;
    dynamic $earthlyBranch = absent;
    dynamic $heavenlyStemNumber = absent;
    dynamic $earthlyBranchNumber = absent;
    dynamic $index = absent;
    dynamic $heavenlyStemName = arg(argv, 0);
    dynamic $earthlyBranchName = arg(argv, 1);

    $fiveElementsTable = <dynamic>["wood3rd", "metal4th", "water2nd", "fire6th", "earth5th"];
    $heavenlyStem = callFn(get($i18n_1, "kot"), <dynamic>[$heavenlyStemName, "Heavenly"]);
    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    $heavenlyStemNumber = plus(
      invoke(mathClass, "floor", <dynamic>[
        (invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$heavenlyStem]) / 2),
      ]),
      1,
    );
    $earthlyBranchNumber = plus(
      invoke(mathClass, "floor", <dynamic>[
        (callFn(get($utils_1, "fixIndex"), <dynamic>[
              invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]),
              6,
            ]) /
            2),
      ]),
      1,
    );
    $index = plus($heavenlyStemNumber, $earthlyBranchNumber);
    while (truth(relation($index, ">", 5))) {
      ($index = ($index - 5));
    }
    return callFn(get($i18n_1, "t"), <dynamic>[get($fiveElementsTable, keyOf(($index - 1)))]);
    return absent;
  };
  put($exports, "getFiveElementsClass", $getFiveElementsClass);
  $getPalaceNames = (dynamic self, List argv) {
    dynamic $names = absent;
    dynamic $i = absent;
    dynamic $idx = absent;
    dynamic $fromIndex = arg(argv, 0);

    $names = <dynamic>[];
    {
      $i = 0;
      for (; truth(relation($i, "<", get(get($data_1, "PALACES"), "length"))); ($i++)) {
        $idx = callFn(get($utils_1, "fixIndex"), <dynamic>[($i - $fromIndex)]);
        put($names, keyOf($i), callFn(get($i18n_1, "t"), <dynamic>[get(get($data_1, "PALACES"), keyOf($idx))]));
      }
    }
    return $names;
    return absent;
  };
  put($exports, "getPalaceNames", $getPalaceNames);
  $getHoroscope = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $_b = absent;
    dynamic $gender = absent;
    dynamic $from = absent;
    dynamic $_c = absent;
    dynamic $solarDate = absent;
    dynamic $timeIndex = absent;
    dynamic $decadals = absent;
    dynamic $genderKey = absent;
    dynamic $yearly = absent;
    dynamic $heavenlyStem = absent;
    dynamic $earthlyBranch = absent;
    dynamic $_d = absent;
    dynamic $soulIndex = absent;
    dynamic $heavenlyStemOfSoul = absent;
    dynamic $earthlyBranchOfSoul = absent;
    dynamic $fiveElementsClass = absent;
    dynamic $startHeavenlyStem = absent;
    dynamic $i = absent;
    dynamic $idx = absent;
    dynamic $start = absent;
    dynamic $heavenlyStemIndex = absent;
    dynamic $earthlyBranchIndex = absent;
    dynamic $ageIdx = absent;
    dynamic $ages = absent;
    dynamic $age = absent;
    dynamic $j = absent;
    dynamic $param = arg(argv, 0);

    $gender = get($param, "gender");
    $from = get($param, "from");
    $_c = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[get($param, "solarDate"), get($param, "timeIndex")]);
    $solarDate = get($_c, "solarDate");
    $timeIndex = get($_c, "timeIndex");
    $decadals = <dynamic>[];
    $genderKey = callFn(get($i18n_1, "kot"), <dynamic>[$gender]);
    $yearly = get(
      callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
        $solarDate,
        $timeIndex,
        <String, dynamic>{"year": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "yearDivide")},
      ]),
      "yearly",
    );
    $heavenlyStem = callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(0)), "Heavenly"]);
    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(1)), "Earthly"]);
    $_d = callFn(get($exports, "getSoulAndBody"), <dynamic>[
      callFn(assignFn, <dynamic>[
        callFn(assignFn, <dynamic>[<String, dynamic>{}, $param]),
        <String, dynamic>{"solarDate": $solarDate, "timeIndex": $timeIndex},
      ]),
    ]);
    $soulIndex = get($_d, "soulIndex");
    $heavenlyStemOfSoul = get($_d, "heavenlyStemOfSoul");
    $earthlyBranchOfSoul = get($_d, "earthlyBranchOfSoul");
    $fiveElementsClass = callFn(get($i18n_1, "kot"), <dynamic>[
      callFn(get($exports, "getFiveElementsClass"), <dynamic>[
        ((truth(
                  (($_a = ((truth(($from == null)) || truth(($from == absent)))
                          ? absent
                          : get($from, "heavenlyStem"))) !=
                      null),
                ) &&
                truth(($_a != absent)))
            ? $_a
            : $heavenlyStemOfSoul),
        ((truth(
                  (($_b = ((truth(($from == null)) || truth(($from == absent)))
                          ? absent
                          : get($from, "earthlyBranch"))) !=
                      null),
                ) &&
                truth(($_b != absent)))
            ? $_b
            : $earthlyBranchOfSoul),
      ]),
    ]);
    $startHeavenlyStem = get(get($data_1, "TIGER_RULE"), keyOf($heavenlyStem));
    {
      $i = 0;
      for (; truth(relation($i, "<", 12)); ($i++)) {
        $idx =
            (truth(
              (get(get($data_1, "GENDER"), keyOf($genderKey)) ==
                  get(get(get($data_1, "earthlyBranches"), keyOf($earthlyBranch)), "yinYang")),
            )
            ? callFn(get($utils_1, "fixIndex"), <dynamic>[plus($soulIndex, $i)])
            : callFn(get($utils_1, "fixIndex"), <dynamic>[($soulIndex - $i)]));
        $start = plus(get(get($data_1, "FiveElementsClass"), keyOf($fiveElementsClass)), (10 * $i));
        $heavenlyStemIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
          plus(invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$startHeavenlyStem]), $idx),
          10,
        ]);
        $earthlyBranchIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
          plus(invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>["yinEarthly"]), $idx),
        ]);
        put($decadals, keyOf($idx), <String, dynamic>{
          "range": <dynamic>[$start, plus($start, 9)],
          "heavenlyStem": callFn(get($i18n_1, "t"), <dynamic>[
            get(get($data_1, "HEAVENLY_STEMS"), keyOf($heavenlyStemIndex)),
          ]),
          "earthlyBranch": callFn(get($i18n_1, "t"), <dynamic>[
            get(get($data_1, "EARTHLY_BRANCHES"), keyOf($earthlyBranchIndex)),
          ]),
        });
      }
    }
    $ageIdx = callFn(get($utils_1, "getAgeIndex"), <dynamic>[get($yearly, keyOf(1))]);
    $ages = <dynamic>[];
    {
      $i = 0;
      for (; truth(relation($i, "<", 12)); ($i++)) {
        $age = <dynamic>[];
        {
          $j = 0;
          for (; truth(relation($j, "<", 10)); ($j++)) {
            invoke($age, "push", <dynamic>[plus(plus((12 * $j), $i), 1)]);
          }
        }
        $idx = (truth((callFn(get($i18n_1, "kot"), <dynamic>[$gender]) == "male"))
            ? callFn(get($utils_1, "fixIndex"), <dynamic>[plus($ageIdx, $i)])
            : callFn(get($utils_1, "fixIndex"), <dynamic>[($ageIdx - $i)]));
        put($ages, keyOf($idx), $age);
      }
    }
    return <String, dynamic>{"decadals": $decadals, "ages": $ages};
    return absent;
  };
  put($exports, "getHoroscope", $getHoroscope);
  return $exports;
}
