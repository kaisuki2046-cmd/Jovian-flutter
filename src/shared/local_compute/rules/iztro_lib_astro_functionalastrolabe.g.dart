// GENERATED from node_modules/iztro/lib/astro/FunctionalAstrolabe.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v136_FunctionalAstrolabe_cache = <String, dynamic>{};
Map v136_FunctionalAstrolabe_load() {
  final $exports = v136_FunctionalAstrolabe_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $context_1 = absent;
  dynamic $dayjs_1 = absent;
  dynamic $lunar_lite_1 = absent;
  dynamic $lunar_typescript_1 = absent;
  dynamic $data_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $star_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $analyzer_1 = absent;
  dynamic $palace_1 = absent;
  dynamic $FunctionalHoroscope_1 = absent;
  dynamic $config_1 = absent;
  dynamic $validation_1 = absent;
  dynamic $toJSON_1 = absent;
  dynamic $date_1 = absent;
  dynamic $_getHoroscopeBySolarDate = absent;
  dynamic $FunctionalAstrolabe = absent;

  $context_1 = v143_context_load();
  $dayjs_1 = callFn(defaultFn, <dynamic>[dayClock]);
  $lunar_lite_1 = v141_index_load();
  $lunar_typescript_1 = lunarLibrary;
  $data_1 = ziweiTables;
  $i18n_1 = ziweiNames;
  $star_1 = v140_index_load();
  $utils_1 = v135_index_load();
  $analyzer_1 = v144_analyzer_load();
  $palace_1 = v138_palace_load();
  $FunctionalHoroscope_1 = callFn(defaultFn, <dynamic>[v145_FunctionalHoroscope_load()]);
  $config_1 = v137_config_load();
  $validation_1 = v146_validation_load();
  $toJSON_1 = v147_toJSON_load();
  $date_1 = v142_date_load();
  $_getHoroscopeBySolarDate = (dynamic self, List argv) {
    dynamic $_birthday = absent;
    dynamic $convertTimeIndex = absent;
    dynamic $targetTimeIndex = absent;
    dynamic $_a = absent;
    dynamic $solarDate = absent;
    dynamic $adjustedTargetTimeIndex = absent;
    dynamic $_date = absent;
    dynamic $_b = absent;
    dynamic $yearly = absent;
    dynamic $monthly = absent;
    dynamic $daily = absent;
    dynamic $hourly = absent;
    dynamic $nominalAge = absent;
    dynamic $isChildhood = absent;
    dynamic $decadalIndex = absent;
    dynamic $heavenlyStemOfDecade = absent;
    dynamic $earthlyBranchOfDecade = absent;
    dynamic $ageIndex = absent;
    dynamic $yearlyIndex = absent;
    dynamic $monthlyIndex = absent;
    dynamic $dailyIndex = absent;
    dynamic $hourlyIndex = absent;
    dynamic $heavenlyStemOfAge = absent;
    dynamic $earthlyBranchOfAge = absent;
    dynamic $palaces = absent;
    dynamic $targetIndex = absent;
    dynamic $targetPalace = absent;
    dynamic $leapAddition = absent;
    dynamic $dateLeapAddition = absent;
    dynamic $scope = absent;
    dynamic $$ = arg(argv, 0);
    dynamic $targetDate = arg(argv, 1);
    dynamic $timeIndex = arg(argv, 2);

    if (truth(($targetDate == absent))) {
      ($targetDate = construct(dateFn, <dynamic>[]));
    }
    callFn(get($validation_1, "validateDate"), <dynamic>[$targetDate]);
    if (truth(($timeIndex != absent))) {
      callFn(get($validation_1, "validateTimeIndex"), <dynamic>[$timeIndex]);
    }
    $_birthday = get(get($$, "rawDates"), "lunarDate");
    $convertTimeIndex = callFn(get($utils_1, "timeToIndex"), <dynamic>[
      invoke(callFn(get($dayjs_1, "default"), <dynamic>[$targetDate]), "hour", <dynamic>[]),
    ]);
    $targetTimeIndex = ((truth(($timeIndex != null)) && truth(($timeIndex != absent)))
        ? $timeIndex
        : $convertTimeIndex);
    $_a = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[$targetDate, $targetTimeIndex]);
    $solarDate = get($_a, "solarDate");
    $adjustedTargetTimeIndex = get($_a, "timeIndex");
    $_date = callFn(get($lunar_lite_1, "solar2lunar"), <dynamic>[$solarDate]);
    $_b = callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
      $solarDate,
      $adjustedTargetTimeIndex,
      <String, dynamic>{
        "year": get(callFn(get($config_1, "getConfig"), <dynamic>[]), "horoscopeDivide"),
        "month": get(callFn(get($config_1, "getConfig"), <dynamic>[]), "horoscopeDivide"),
      },
    ]);
    $yearly = get($_b, "yearly");
    $monthly = get($_b, "monthly");
    $daily = get($_b, "daily");
    $hourly = get($_b, "hourly");
    $nominalAge = (get($_date, "lunarYear") - get($_birthday, "lunarYear"));
    $isChildhood = false;
    if (truth((get(callFn(get($config_1, "getConfig"), <dynamic>[]), "ageDivide") == "birthday"))) {
      if ((truth(relation(get($_date, "lunarMonth"), ">", get($_birthday, "lunarMonth"))) ||
          (truth((get($_date, "lunarMonth") == get($_birthday, "lunarMonth"))) &&
              truth(relation(get($_date, "lunarDay"), ">", get($_birthday, "lunarDay")))))) {
        ($nominalAge = plus($nominalAge, 1));
      }
    } else {
      ($nominalAge = plus($nominalAge, 1));
    }
    $decadalIndex = (-1);
    $heavenlyStemOfDecade = "jia";
    $earthlyBranchOfDecade = "zi";
    $ageIndex = (-1);
    $yearlyIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[get($yearly, keyOf(1))]);
    $monthlyIndex = (-1);
    $dailyIndex = (-1);
    $hourlyIndex = (-1);
    $heavenlyStemOfAge = "jia";
    $earthlyBranchOfAge = "zi";
    invoke(get($$, "palaces"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $decadal = absent;
        dynamic $_a = arg(argv, 0);
        dynamic $index = arg(argv, 1);

        $decadal = get($_a, "decadal");
        if ((truth(relation($nominalAge, ">=", get(get($decadal, "range"), keyOf(0)))) &&
            truth(relation($nominalAge, "<=", get(get($decadal, "range"), keyOf(1)))))) {
          ($decadalIndex = $index);
          ($heavenlyStemOfDecade = get($decadal, "heavenlyStem"));
          ($earthlyBranchOfDecade = get($decadal, "earthlyBranch"));
          return true;
        }
        return absent;
      },
    ]);
    if (truth(relation($decadalIndex, "<", 0))) {
      $palaces = <dynamic>["命宫", "财帛", "疾厄", "夫妻", "福德", "官禄"];
      $targetIndex = get($palaces, keyOf(($nominalAge - 1)));
      $targetPalace = invoke($$, "palace", <dynamic>[$targetIndex]);
      if (truth($targetPalace)) {
        ($isChildhood = true);
        ($decadalIndex = get($targetPalace, "index"));
        ($heavenlyStemOfDecade = get($targetPalace, "heavenlyStem"));
        ($earthlyBranchOfDecade = get($targetPalace, "earthlyBranch"));
      }
    }
    invoke(get($$, "palaces"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $ages = absent;
        dynamic $heavenlyStem = absent;
        dynamic $earthlyBranch = absent;
        dynamic $_a = arg(argv, 0);
        dynamic $index = arg(argv, 1);

        $ages = get($_a, "ages");
        $heavenlyStem = get($_a, "heavenlyStem");
        $earthlyBranch = get($_a, "earthlyBranch");
        if (truth(invoke($ages, "includes", <dynamic>[$nominalAge]))) {
          ($ageIndex = $index);
          ($heavenlyStemOfAge = $heavenlyStem);
          ($earthlyBranchOfAge = $earthlyBranch);
          return true;
        }
        return absent;
      },
    ]);
    $leapAddition = ((truth(get($_birthday, "isLeap")) && truth(relation(get($_birthday, "lunarDay"), ">", 15)))
        ? 1
        : 0);
    $dateLeapAddition = ((truth(get($_date, "isLeap")) && truth(relation(get($_date, "lunarDay"), ">", 15))) ? 1 : 0);
    ($monthlyIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        plus(
          ($yearlyIndex - plus(get($_birthday, "lunarMonth"), $leapAddition)),
          invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[
            callFn(get($i18n_1, "kot"), <dynamic>[
              get(get(get(get($$, "rawDates"), "chineseDate"), "hourly"), keyOf(1)),
            ]),
          ]),
        ),
        plus(get($_date, "lunarMonth"), $dateLeapAddition),
      ),
    ]));
    ($dailyIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[(plus($monthlyIndex, get($_date, "lunarDay")) - 1)]));
    ($hourlyIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        $dailyIndex,
        invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($hourly, keyOf(1)), "Earthly"]),
        ]),
      ),
    ]));
    $scope = <String, dynamic>{
      "solarDate": invoke(
        invoke(callFn(get($lunar_lite_1, "normalizeDateStr"), <dynamic>[$targetDate]), "slice", <dynamic>[0, 3]),
        "join",
        <dynamic>["-"],
      ),
      "lunarDate": invoke($_date, "toString", <dynamic>[true]),
      "decadal": <String, dynamic>{
        "index": $decadalIndex,
        "name": (truth($isChildhood)
            ? callFn(get($i18n_1, "t"), <dynamic>["childhood"])
            : callFn(get($i18n_1, "t"), <dynamic>["decadal"])),
        "heavenlyStem": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[$heavenlyStemOfDecade, "Heavnly"]),
        ]),
        "earthlyBranch": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchOfDecade, "Earthly"]),
        ]),
        "palaceNames": callFn(get($palace_1, "getPalaceNames"), <dynamic>[$decadalIndex]),
        "mutagen": callFn(get($utils_1, "getMutagensByHeavenlyStem"), <dynamic>[$heavenlyStemOfDecade]),
        "stars": callFn(get($star_1, "getHoroscopeStar"), <dynamic>[
          $heavenlyStemOfDecade,
          $earthlyBranchOfDecade,
          "decadal",
        ]),
      },
      "age": <String, dynamic>{
        "index": $ageIndex,
        "nominalAge": $nominalAge,
        "name": callFn(get($i18n_1, "t"), <dynamic>["turn"]),
        "heavenlyStem": $heavenlyStemOfAge,
        "earthlyBranch": $earthlyBranchOfAge,
        "palaceNames": callFn(get($palace_1, "getPalaceNames"), <dynamic>[$ageIndex]),
        "mutagen": callFn(get($utils_1, "getMutagensByHeavenlyStem"), <dynamic>[$heavenlyStemOfAge]),
      },
      "yearly": <String, dynamic>{
        "index": $yearlyIndex,
        "name": callFn(get($i18n_1, "t"), <dynamic>["yearly"]),
        "heavenlyStem": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(0)), "Heavenly"]),
        ]),
        "earthlyBranch": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(1)), "Earthly"]),
        ]),
        "palaceNames": callFn(get($palace_1, "getPalaceNames"), <dynamic>[$yearlyIndex]),
        "mutagen": callFn(get($utils_1, "getMutagensByHeavenlyStem"), <dynamic>[get($yearly, keyOf(0))]),
        "stars": callFn(get($star_1, "getHoroscopeStar"), <dynamic>[
          get($yearly, keyOf(0)),
          get($yearly, keyOf(1)),
          "yearly",
        ]),
        "yearlyDecStar": callFn(get($star_1, "getYearly12"), <dynamic>[$solarDate]),
      },
      "monthly": <String, dynamic>{
        "index": $monthlyIndex,
        "name": callFn(get($i18n_1, "t"), <dynamic>["monthly"]),
        "heavenlyStem": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($monthly, keyOf(0)), "Heavenly"]),
        ]),
        "earthlyBranch": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($monthly, keyOf(1)), "Earthly"]),
        ]),
        "palaceNames": callFn(get($palace_1, "getPalaceNames"), <dynamic>[$monthlyIndex]),
        "mutagen": callFn(get($utils_1, "getMutagensByHeavenlyStem"), <dynamic>[get($monthly, keyOf(0))]),
        "stars": callFn(get($star_1, "getHoroscopeStar"), <dynamic>[
          get($monthly, keyOf(0)),
          get($monthly, keyOf(1)),
          "monthly",
        ]),
      },
      "daily": <String, dynamic>{
        "index": $dailyIndex,
        "name": callFn(get($i18n_1, "t"), <dynamic>["daily"]),
        "heavenlyStem": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($daily, keyOf(0)), "Heavenly"]),
        ]),
        "earthlyBranch": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($daily, keyOf(1)), "Earthly"]),
        ]),
        "palaceNames": callFn(get($palace_1, "getPalaceNames"), <dynamic>[$dailyIndex]),
        "mutagen": callFn(get($utils_1, "getMutagensByHeavenlyStem"), <dynamic>[get($daily, keyOf(0))]),
        "stars": callFn(get($star_1, "getHoroscopeStar"), <dynamic>[
          get($daily, keyOf(0)),
          get($daily, keyOf(1)),
          "daily",
        ]),
      },
      "hourly": <String, dynamic>{
        "index": $hourlyIndex,
        "name": callFn(get($i18n_1, "t"), <dynamic>["hourly"]),
        "heavenlyStem": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($hourly, keyOf(0)), "Heavenly"]),
        ]),
        "earthlyBranch": callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[get($hourly, keyOf(1)), "Earthly"]),
        ]),
        "palaceNames": callFn(get($palace_1, "getPalaceNames"), <dynamic>[$hourlyIndex]),
        "mutagen": callFn(get($utils_1, "getMutagensByHeavenlyStem"), <dynamic>[get($hourly, keyOf(0))]),
        "stars": callFn(get($star_1, "getHoroscopeStar"), <dynamic>[
          get($hourly, keyOf(0)),
          get($hourly, keyOf(1)),
          "hourly",
        ]),
      },
    };
    return construct(get($FunctionalHoroscope_1, "default"), <dynamic>[$scope, $$]);
    return absent;
  };
  $FunctionalAstrolabe = callFn((dynamic self, List argv) {
    late dynamic $FunctionalAstrolabe;
    $FunctionalAstrolabe = (dynamic self, List argv) {
      dynamic $_this = absent;
      dynamic $data = arg(argv, 0);

      $_this = self;
      put(self, "plugins", <dynamic>[]);
      put(self, "toJSON", (dynamic self, List argv) {
        return callFn(get($toJSON_1, "serialize"), <dynamic>[$_this]);
        return absent;
      });
      put(self, "star", (dynamic self, List argv) {
        dynamic $targetStar = absent;
        dynamic $starName = arg(argv, 0);

        invoke(get($_this, "palaces"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);

            invoke(
              callFn(spreadArrayFn, <dynamic>[
                callFn(spreadArrayFn, <dynamic>[
                  callFn(spreadArrayFn, <dynamic>[<dynamic>[], get($p, "majorStars"), true]),
                  get($p, "minorStars"),
                  true,
                ]),
                get($p, "adjectiveStars"),
                true,
              ]),
              "some",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);

                  if (truth(
                    (callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name")]) ==
                        callFn(get($i18n_1, "kot"), <dynamic>[$starName])),
                  )) {
                    ($targetStar = $item);
                    invoke($targetStar, "setPalace", <dynamic>[$p]);
                    invoke($targetStar, "setAstrolabe", <dynamic>[$_this]);
                  }
                  return absent;
                },
              ],
            );
            return absent;
          },
        ]);
        if (!truth($targetStar)) {
          throw construct(errorFn, <dynamic>["invalid star name."]);
        }
        return $targetStar;
        return absent;
      });
      put(self, "horoscope", (dynamic self, List argv) {
        dynamic $targetDate = arg(argv, 0);
        dynamic $timeIndexOfTarget = arg(argv, 1);

        if (truth(($targetDate == absent))) {
          ($targetDate = construct(dateFn, <dynamic>[]));
        }
        return callFn($_getHoroscopeBySolarDate, <dynamic>[$_this, $targetDate, $timeIndexOfTarget]);
        return absent;
      });
      put(self, "decadalList", (dynamic self, List argv) {
        dynamic $birthYear = absent;

        $birthYear = get(get(get($_this, "rawDates"), "lunarDate"), "lunarYear");
        return invoke(
          invoke(callFn(spreadArrayFn, <dynamic>[<dynamic>[], get($_this, "palaces"), true]), "sort", <dynamic>[
            (dynamic self, List argv) {
              dynamic $previous = arg(argv, 0);
              dynamic $next = arg(argv, 1);

              return (get(get(get($previous, "decadal"), "range"), keyOf(0)) -
                  get(get(get($next, "decadal"), "range"), keyOf(0)));
              return absent;
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $index = absent;
              dynamic $palaceName = absent;
              dynamic $decadal = absent;
              dynamic $_a = arg(argv, 0);

              $index = get($_a, "index");
              $palaceName = get($_a, "name");
              $decadal = get($_a, "decadal");
              return <String, dynamic>{
                "index": $index,
                "name": callFn(get($i18n_1, "t"), <dynamic>["decadal"]),
                "palaceName": $palaceName,
                "ageRange": callFn(spreadArrayFn, <dynamic>[<dynamic>[], get($decadal, "range"), true]),
                "yearRange": <dynamic>[
                  (plus($birthYear, get(get($decadal, "range"), keyOf(0))) - 1),
                  (plus($birthYear, get(get($decadal, "range"), keyOf(1))) - 1),
                ],
                "heavenlyStem": get($decadal, "heavenlyStem"),
                "earthlyBranch": get($decadal, "earthlyBranch"),
                "palaceNames": callFn(get($palace_1, "getPalaceNames"), <dynamic>[$index]),
                "mutagen": callFn(get($utils_1, "getMutagensByHeavenlyStem"), <dynamic>[get($decadal, "heavenlyStem")]),
                "stars": callFn(get($star_1, "getHoroscopeStar"), <dynamic>[
                  get($decadal, "heavenlyStem"),
                  get($decadal, "earthlyBranch"),
                  "decadal",
                ]),
              };
              return absent;
            },
          ],
        );
        return absent;
      });
      put(self, "yearlyList", (dynamic self, List argv) {
        dynamic $decadalPalaces = absent;
        dynamic $palace = absent;
        dynamic $birthYear = absent;
        dynamic $_a = absent;
        dynamic $startAge = absent;
        dynamic $endAge = absent;
        dynamic $timeIndex = absent;
        dynamic $indexOrName = arg(argv, 0);

        $decadalPalaces =
            invoke(callFn(spreadArrayFn, <dynamic>[<dynamic>[], get($_this, "palaces"), true]), "sort", <dynamic>[
              (dynamic self, List argv) {
                dynamic $previous = arg(argv, 0);
                dynamic $next = arg(argv, 1);

                return (get(get(get($previous, "decadal"), "range"), keyOf(0)) -
                    get(get(get($next, "decadal"), "range"), keyOf(0)));
                return absent;
              },
            ]);
        $palace = (truth((kindOf($indexOrName) == "number"))
            ? get($decadalPalaces, keyOf($indexOrName))
            : invoke($_this, "palace", <dynamic>[$indexOrName]));
        if (!truth($palace)) {
          throw construct(errorFn, <dynamic>["invalid decadal index or palace name."]);
        }
        $birthYear = get(get(get($_this, "rawDates"), "lunarDate"), "lunarYear");
        $_a = get(get($palace, "decadal"), "range");
        $startAge = get($_a, keyOf(0));
        $endAge = get($_a, keyOf(1));
        $timeIndex = invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[
            get(get(get(get($_this, "rawDates"), "chineseDate"), "hourly"), keyOf(1)),
            "Earthly",
          ]),
        ]);
        return invoke(arrayFn, "from", <dynamic>[
          <String, dynamic>{"length": plus(($endAge - $startAge), 1)},
          (dynamic self, List argv) {
            dynamic $age = absent;
            dynamic $year = absent;
            dynamic $targetDate = absent;
            dynamic $yearly = absent;
            dynamic $_ = arg(argv, 0);
            dynamic $index = arg(argv, 1);

            $age = plus($startAge, $index);
            $year = (plus($birthYear, $age) - 1);
            $targetDate = invoke(
              callFn(get($lunar_lite_1, "lunar2solar"), <dynamic>[
                invoke("", "concat", <dynamic>[$year, "-6-1"]),
              ]),
              "toString",
              <dynamic>[],
            );
            $yearly = get(invoke($_this, "horoscope", <dynamic>[$targetDate, $timeIndex]), "yearly");
            return <String, dynamic>{
              "index": get($yearly, "index"),
              "name": get($yearly, "name"),
              "age": $age,
              "year": $year,
              "heavenlyStem": get($yearly, "heavenlyStem"),
              "earthlyBranch": get($yearly, "earthlyBranch"),
              "palaceNames": get($yearly, "palaceNames"),
              "mutagen": get($yearly, "mutagen"),
              "stars": get($yearly, "stars"),
            };
            return absent;
          },
        ]);
        return absent;
      });
      put(self, "monthlyList", (dynamic self, List argv) {
        dynamic $age = absent;
        dynamic $timeIndex = absent;
        dynamic $periods = absent;
        dynamic $year = arg(argv, 0);
        dynamic $fixLeap = arg(argv, 1);

        if (truth(($fixLeap == absent))) {
          ($fixLeap = true);
        }
        if (((!truth(invoke(numberFn, "isInteger", <dynamic>[$year])) || truth(relation($year, "<", 1))) ||
            truth(relation($year, ">", 9999)))) {
          throw construct(errorFn, <dynamic>["invalid year."]);
        }
        $age = plus(($year - get(get(get($_this, "rawDates"), "lunarDate"), "lunarYear")), 1);
        $timeIndex = invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[
            get(get(get(get($_this, "rawDates"), "chineseDate"), "hourly"), keyOf(1)),
            "Earthly",
          ]),
        ]);
        $periods = invoke(
          invoke(
            invoke(get($lunar_typescript_1, "LunarYear"), "fromYear", <dynamic>[$year]),
            "getMonthsInYear",
            <dynamic>[],
          ),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $rawMonth = absent;
              dynamic $month = absent;
              dynamic $isLeapMonth = absent;
              dynamic $lastDay = absent;
              dynamic $lunarMonth = arg(argv, 0);

              $rawMonth = invoke($lunarMonth, "getMonth", <dynamic>[]);
              $month = invoke(mathClass, "abs", <dynamic>[$rawMonth]);
              $isLeapMonth = relation($rawMonth, "<", 0);
              $lastDay = invoke($lunarMonth, "getDayCount", <dynamic>[]);
              if ((truth($isLeapMonth) && truth($fixLeap))) {
                return <dynamic>[
                  <String, dynamic>{
                    "month": $month,
                    "isLeapMonth": $isLeapMonth,
                    "part": "first",
                    "dayRange": <dynamic>[1, 15],
                  },
                  <String, dynamic>{
                    "month": $month,
                    "isLeapMonth": $isLeapMonth,
                    "part": "second",
                    "dayRange": <dynamic>[16, $lastDay],
                  },
                ];
              }
              return <dynamic>[
                <String, dynamic>{
                  "month": $month,
                  "isLeapMonth": $isLeapMonth,
                  "part": "normal",
                  "dayRange": <dynamic>[1, $lastDay],
                },
              ];
              return absent;
            },
          ],
        );
        return invoke($periods, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $month = absent;
            dynamic $isLeapMonth = absent;
            dynamic $part = absent;
            dynamic $dayRange = absent;
            dynamic $targetDay = absent;
            dynamic $targetDate = absent;
            dynamic $monthly = absent;
            dynamic $_a = arg(argv, 0);

            $month = get($_a, "month");
            $isLeapMonth = get($_a, "isLeapMonth");
            $part = get($_a, "part");
            $dayRange = get($_a, "dayRange");
            $targetDay = (truth(($part == "second")) ? 16 : 1);
            $targetDate = invoke(
              callFn(get($lunar_lite_1, "lunar2solar"), <dynamic>[
                invoke(
                  invoke(invoke("", "concat", <dynamic>[$year, "-"]), "concat", <dynamic>[$month, "-"]),
                  "concat",
                  <dynamic>[$targetDay],
                ),
                $isLeapMonth,
              ]),
              "toString",
              <dynamic>[],
            );
            $monthly = get(invoke($_this, "horoscope", <dynamic>[$targetDate, $timeIndex]), "monthly");
            return <String, dynamic>{
              "index": get($monthly, "index"),
              "name": get($monthly, "name"),
              "age": $age,
              "year": $year,
              "month": $month,
              "isLeapMonth": $isLeapMonth,
              "part": $part,
              "dayRange": $dayRange,
              "heavenlyStem": get($monthly, "heavenlyStem"),
              "earthlyBranch": get($monthly, "earthlyBranch"),
              "palaceNames": get($monthly, "palaceNames"),
              "mutagen": get($monthly, "mutagen"),
              "stars": get($monthly, "stars"),
            };
            return absent;
          },
        ]);
        return absent;
      });
      put(self, "palace", (dynamic self, List argv) {
        dynamic $indexOrName = arg(argv, 0);

        return callFn(get($analyzer_1, "getPalace"), <dynamic>[$_this, $indexOrName]);
        return absent;
      });
      put(self, "surroundedPalaces", (dynamic self, List argv) {
        dynamic $indexOrName = arg(argv, 0);

        return callFn(get($analyzer_1, "getSurroundedPalaces"), <dynamic>[$_this, $indexOrName]);
        return absent;
      });
      put(self, "flankingPalaces", (dynamic self, List argv) {
        dynamic $indexOrName = arg(argv, 0);

        return callFn(get($analyzer_1, "getFlankingPalaces"), <dynamic>[$_this, $indexOrName]);
        return absent;
      });
      put(self, "isSurrounded", (dynamic self, List argv) {
        dynamic $indexOrName = arg(argv, 0);
        dynamic $stars = arg(argv, 1);

        return invoke(invoke($_this, "surroundedPalaces", <dynamic>[$indexOrName]), "have", <dynamic>[$stars]);
        return absent;
      });
      put(self, "isSurroundedOneOf", (dynamic self, List argv) {
        dynamic $indexOrName = arg(argv, 0);
        dynamic $stars = arg(argv, 1);

        return invoke(invoke($_this, "surroundedPalaces", <dynamic>[$indexOrName]), "haveOneOf", <dynamic>[$stars]);
        return absent;
      });
      put(self, "notSurrounded", (dynamic self, List argv) {
        dynamic $indexOrName = arg(argv, 0);
        dynamic $stars = arg(argv, 1);

        return invoke(invoke($_this, "surroundedPalaces", <dynamic>[$indexOrName]), "notHave", <dynamic>[$stars]);
        return absent;
      });
      put(self, "gender", get($data, "gender"));
      put(self, "solarDate", get($data, "solarDate"));
      put(self, "lunarDate", get($data, "lunarDate"));
      put(self, "chineseDate", get($data, "chineseDate"));
      put(self, "rawDates", get($data, "rawDates"));
      put(self, "time", get($data, "time"));
      put(self, "timeRange", get($data, "timeRange"));
      put(self, "sign", get($data, "sign"));
      put(self, "zodiac", get($data, "zodiac"));
      put(self, "earthlyBranchOfBodyPalace", get($data, "earthlyBranchOfBodyPalace"));
      put(self, "earthlyBranchOfSoulPalace", get($data, "earthlyBranchOfSoulPalace"));
      put(self, "soul", get($data, "soul"));
      put(self, "body", get($data, "body"));
      put(self, "fiveElementsClass", get($data, "fiveElementsClass"));
      put(self, "palaces", get($data, "palaces"));
      put(self, "copyright", get($data, "copyright"));
      return self;
      return absent;
    };
    put(get($FunctionalAstrolabe, "prototype"), "use", (dynamic self, List argv) {
      dynamic $plugin = arg(argv, 0);

      invoke(get(self, "plugins"), "push", <dynamic>[$plugin]);
      invoke($plugin, "apply", <dynamic>[self]);
      return absent;
    });
    return $FunctionalAstrolabe;
    return absent;
  }, <dynamic>[]);
  put($exports, "default", $FunctionalAstrolabe);
  callFn(get($context_1, "registerContextClass"), <dynamic>[get($FunctionalAstrolabe, "prototype")]);
  return $exports;
}
