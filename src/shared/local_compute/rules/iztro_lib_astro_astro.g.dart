// GENERATED from node_modules/iztro/lib/astro/astro.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v139_astro_cache = <String, dynamic>{};
Map v139_astro_load() {
  final $exports = v139_astro_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_lite_1 = absent;
  dynamic $data_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $star_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $FunctionalAstrolabe_1 = absent;
  dynamic $FunctionalPalace_1 = absent;
  dynamic $palace_1 = absent;
  dynamic $FunctionalStar_1 = absent;
  dynamic $config_1 = absent;
  dynamic $context_1 = absent;
  dynamic $validation_1 = absent;
  dynamic $date_1 = absent;
  dynamic $_plugins = absent;
  dynamic $formatLunarDate = absent;
  dynamic $loadPlugins = absent;
  dynamic $loadPlugin = absent;
  dynamic $config_2 = absent;
  dynamic $getZodiacBySolarDate = absent;
  dynamic $getSignBySolarDate = absent;
  dynamic $getSignByLunarDate = absent;
  dynamic $getMajorStarBySolarDate = absent;
  dynamic $getMajorStarByLunarDate = absent;
  late dynamic $astrolabeBySolarDate;
  late dynamic $bySolar;
  late dynamic $astrolabeByLunarDate;
  late dynamic $byLunar;
  late dynamic $rearrangeAstrolable;
  late dynamic $withOptions;
  $astrolabeBySolarDate = (dynamic self, List argv) {
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $gender = arg(argv, 2);
    dynamic $fixLeap = arg(argv, 3);
    dynamic $language = arg(argv, 4);

    if (truth(($fixLeap == absent))) {
      ($fixLeap = true);
    }
    return callFn($bySolar, <dynamic>[$solarDateStr, $timeIndex, $gender, $fixLeap, $language]);
    return absent;
  };
  $bySolar = (dynamic self, List argv) {
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $gender = arg(argv, 2);
    dynamic $fixLeap = arg(argv, 3);
    dynamic $language = arg(argv, 4);

    if (truth(($fixLeap == absent))) {
      ($fixLeap = true);
    }
    callFn(get($validation_1, "validateDate"), <dynamic>[$solarDateStr]);
    callFn(get($validation_1, "validateTimeIndex"), <dynamic>[$timeIndex]);
    callFn(get($validation_1, "validateGender"), <dynamic>[$gender]);
    callFn(get($validation_1, "validateBoolean"), <dynamic>[$fixLeap, "fixLeap"]);
    return callFn(get($config_1, "withConfig"), <dynamic>[
      callFn(get($config_1, "resolveConfig"), <dynamic>[
        <String, dynamic>{"language": $language},
      ]),
      (dynamic self, List argv) {
        return callFn(get($i18n_1, "withLanguage"), <dynamic>[
          get(callFn(get($config_1, "getConfig"), <dynamic>[]), "language"),
          (dynamic self, List argv) {
            dynamic $palaces = absent;
            dynamic $_a = absent;
            dynamic $solarDate = absent;
            dynamic $tIndex = absent;
            dynamic $chineseDate = absent;
            dynamic $yearly = absent;
            dynamic $earthlyBranchOfYear = absent;
            dynamic $heavenlyStemOfYear = absent;
            dynamic $_b = absent;
            dynamic $bodyIndex = absent;
            dynamic $soulIndex = absent;
            dynamic $heavenlyStemOfSoul = absent;
            dynamic $earthlyBranchOfSoul = absent;
            dynamic $palaceNames = absent;
            dynamic $majorStars = absent;
            dynamic $minorStars = absent;
            dynamic $adjectiveStars = absent;
            dynamic $changsheng12 = absent;
            dynamic $boshi12 = absent;
            dynamic $_c = absent;
            dynamic $jiangqian12 = absent;
            dynamic $suiqian12 = absent;
            dynamic $_d = absent;
            dynamic $decadals = absent;
            dynamic $ages = absent;
            dynamic $i = absent;
            dynamic $heavenlyStemOfPalace = absent;
            dynamic $earthlyBranchOfPalace = absent;
            dynamic $earthlyBranchOfSoulPalace = absent;
            dynamic $earthlyBranchOfBodyPalace = absent;
            dynamic $lunarDate = absent;
            dynamic $soul = absent;
            dynamic $result = absent;

            $palaces = <dynamic>[];
            $_a = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[$solarDateStr, $timeIndex]);
            $solarDate = get($_a, "solarDate");
            $tIndex = get($_a, "timeIndex");
            $chineseDate = callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
              $solarDate,
              $tIndex,
              <String, dynamic>{
                "year": get(callFn(get($config_1, "getConfig"), <dynamic>[]), "yearDivide"),
                "month": get(callFn(get($config_1, "getConfig"), <dynamic>[]), "horoscopeDivide"),
              },
            ]);
            $yearly = get($chineseDate, "yearly");
            $earthlyBranchOfYear = callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(1)), "Earthly"]);
            $heavenlyStemOfYear = callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(0)), "Heavenly"]);
            $_b = callFn(get($palace_1, "getSoulAndBody"), <dynamic>[
              <String, dynamic>{"solarDate": $solarDate, "timeIndex": $tIndex, "fixLeap": $fixLeap},
            ]);
            $bodyIndex = get($_b, "bodyIndex");
            $soulIndex = get($_b, "soulIndex");
            $heavenlyStemOfSoul = get($_b, "heavenlyStemOfSoul");
            $earthlyBranchOfSoul = get($_b, "earthlyBranchOfSoul");
            $palaceNames = callFn(get($palace_1, "getPalaceNames"), <dynamic>[$soulIndex]);
            $majorStars = callFn(get($star_1, "getMajorStar"), <dynamic>[
              <String, dynamic>{"solarDate": $solarDate, "timeIndex": $tIndex, "fixLeap": $fixLeap},
            ]);
            $minorStars = callFn(get($star_1, "getMinorStar"), <dynamic>[$solarDate, $tIndex, $fixLeap]);
            $adjectiveStars = callFn(get($star_1, "getAdjectiveStar"), <dynamic>[
              <String, dynamic>{"solarDate": $solarDate, "timeIndex": $tIndex, "gender": $gender, "fixLeap": $fixLeap},
            ]);
            $changsheng12 = callFn(get($star_1, "getchangsheng12"), <dynamic>[
              <String, dynamic>{"solarDate": $solarDate, "timeIndex": $tIndex, "gender": $gender, "fixLeap": $fixLeap},
            ]);
            $boshi12 = callFn(get($star_1, "getBoShi12"), <dynamic>[$solarDate, $gender]);
            $_c = callFn(get($star_1, "getYearly12"), <dynamic>[$solarDate]);
            $jiangqian12 = get($_c, "jiangqian12");
            $suiqian12 = get($_c, "suiqian12");
            $_d = callFn(get($palace_1, "getHoroscope"), <dynamic>[
              <String, dynamic>{"solarDate": $solarDate, "timeIndex": $tIndex, "gender": $gender, "fixLeap": $fixLeap},
            ]);
            $decadals = get($_d, "decadals");
            $ages = get($_d, "ages");
            {
              $i = 0;
              for (; truth(relation($i, "<", 12)); ($i++)) {
                $heavenlyStemOfPalace = get(
                  get($data_1, "HEAVENLY_STEMS"),
                  keyOf(
                    callFn(get($utils_1, "fixIndex"), <dynamic>[
                      plus(
                        (invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[
                              callFn(get($i18n_1, "kot"), <dynamic>[$heavenlyStemOfSoul, "Heavenly"]),
                            ]) -
                            $soulIndex),
                        $i,
                      ),
                      10,
                    ]),
                  ),
                );
                $earthlyBranchOfPalace = get(
                  get($data_1, "EARTHLY_BRANCHES"),
                  keyOf(callFn(get($utils_1, "fixIndex"), <dynamic>[plus(2, $i)])),
                );
                invoke($palaces, "push", <dynamic>[
                  construct(get($FunctionalPalace_1, "default"), <dynamic>[
                    <String, dynamic>{
                      "index": $i,
                      "name": get($palaceNames, keyOf($i)),
                      "isBodyPalace": ($bodyIndex == $i),
                      "isOriginalPalace": both(
                        (!truth(
                          invoke(<dynamic>["ziEarthly", "chouEarthly"], "includes", <dynamic>[$earthlyBranchOfPalace]),
                        )),
                        () => ($heavenlyStemOfPalace == $heavenlyStemOfYear),
                      ),
                      "heavenlyStem": callFn(get($i18n_1, "t"), <dynamic>[$heavenlyStemOfPalace]),
                      "earthlyBranch": callFn(get($i18n_1, "t"), <dynamic>[$earthlyBranchOfPalace]),
                      "majorStars": get($majorStars, keyOf($i)),
                      "minorStars": get($minorStars, keyOf($i)),
                      "adjectiveStars": get($adjectiveStars, keyOf($i)),
                      "changsheng12": get($changsheng12, keyOf($i)),
                      "boshi12": get($boshi12, keyOf($i)),
                      "jiangqian12": get($jiangqian12, keyOf($i)),
                      "suiqian12": get($suiqian12, keyOf($i)),
                      "decadal": get($decadals, keyOf($i)),
                      "ages": get($ages, keyOf($i)),
                    },
                  ]),
                ]);
              }
            }
            $earthlyBranchOfSoulPalace = get(
              get($data_1, "EARTHLY_BRANCHES"),
              keyOf(callFn(get($utils_1, "fixIndex"), <dynamic>[plus($soulIndex, 2)])),
            );
            $earthlyBranchOfBodyPalace = callFn(get($i18n_1, "t"), <dynamic>[
              get(
                get($data_1, "EARTHLY_BRANCHES"),
                keyOf(callFn(get($utils_1, "fixIndex"), <dynamic>[plus($bodyIndex, 2)])),
              ),
            ]);
            $lunarDate = callFn(get($lunar_lite_1, "solar2lunar"), <dynamic>[$solarDate]);
            $soul = callFn(get($i18n_1, "t"), <dynamic>[
              get(
                get(
                  get($data_1, "earthlyBranches"),
                  keyOf(
                    (truth((get(callFn(get($config_1, "getConfig"), <dynamic>[]), "algorithm") == "zhongzhou"))
                        ? $earthlyBranchOfYear
                        : $earthlyBranchOfSoulPalace),
                  ),
                ),
                "soul",
              ),
            ]);
            $result = construct(get($FunctionalAstrolabe_1, "default"), <dynamic>[
              <String, dynamic>{
                "gender": callFn(get($i18n_1, "t"), <dynamic>[
                  callFn(get($i18n_1, "kot"), <dynamic>[$gender]),
                ]),
                "solarDate": $solarDateStr,
                "lunarDate": callFn($formatLunarDate, <dynamic>[$lunarDate]),
                "chineseDate": callFn(get($utils_1, "translateChineseDate"), <dynamic>[$chineseDate]),
                "rawDates": <String, dynamic>{"lunarDate": $lunarDate, "chineseDate": $chineseDate},
                "time": callFn(get($i18n_1, "t"), <dynamic>[get(get($data_1, "CHINESE_TIME"), keyOf($timeIndex))]),
                "timeRange": get(get($data_1, "TIME_RANGE"), keyOf($timeIndex)),
                "sign": callFn(get($exports, "getSignBySolarDate"), <dynamic>[$solarDateStr, $language]),
                "zodiac": callFn(get($exports, "getZodiacBySolarDate"), <dynamic>[$solarDate, $language]),
                "earthlyBranchOfSoulPalace": callFn(get($i18n_1, "t"), <dynamic>[$earthlyBranchOfSoulPalace]),
                "earthlyBranchOfBodyPalace": $earthlyBranchOfBodyPalace,
                "soul": $soul,
                "body": callFn(get($i18n_1, "t"), <dynamic>[
                  get(get(get($data_1, "earthlyBranches"), keyOf($earthlyBranchOfYear)), "body"),
                ]),
                "fiveElementsClass": callFn(get($palace_1, "getFiveElementsClass"), <dynamic>[
                  $heavenlyStemOfSoul,
                  $earthlyBranchOfSoul,
                ]),
                "palaces": $palaces,
                "copyright": invoke("copyright © 2023-", "concat", <dynamic>[
                  invoke(construct(dateFn, <dynamic>[]), "getFullYear", <dynamic>[]),
                  " iztro (https://github.com/SylarLong/iztro)",
                ]),
              },
            ]);
            callFn(get($context_1, "bindContext"), <dynamic>[$result]);
            invoke($_plugins, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $plugin = arg(argv, 0);

                return invoke($result, "use", <dynamic>[$plugin]);
                return absent;
              },
            ]);
            return $result;
            return absent;
          },
        ]);
        return absent;
      },
    ]);
    return absent;
  };
  $astrolabeByLunarDate = (dynamic self, List argv) {
    dynamic $lunarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $gender = arg(argv, 2);
    dynamic $isLeapMonth = arg(argv, 3);
    dynamic $fixLeap = arg(argv, 4);
    dynamic $language = arg(argv, 5);

    if (truth(($isLeapMonth == absent))) {
      ($isLeapMonth = false);
    }
    if (truth(($fixLeap == absent))) {
      ($fixLeap = true);
    }
    return callFn($byLunar, <dynamic>[$lunarDateStr, $timeIndex, $gender, $isLeapMonth, $fixLeap, $language]);
    return absent;
  };
  $byLunar = (dynamic self, List argv) {
    dynamic $solarDate = absent;
    dynamic $lunarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $gender = arg(argv, 2);
    dynamic $isLeapMonth = arg(argv, 3);
    dynamic $fixLeap = arg(argv, 4);
    dynamic $language = arg(argv, 5);

    if (truth(($isLeapMonth == absent))) {
      ($isLeapMonth = false);
    }
    if (truth(($fixLeap == absent))) {
      ($fixLeap = true);
    }
    callFn(get($validation_1, "validateDate"), <dynamic>[$lunarDateStr, "lunar", $isLeapMonth]);
    callFn(get($validation_1, "validateTimeIndex"), <dynamic>[$timeIndex]);
    callFn(get($validation_1, "validateGender"), <dynamic>[$gender]);
    callFn(get($validation_1, "validateBoolean"), <dynamic>[$isLeapMonth, "isLeapMonth"]);
    callFn(get($validation_1, "validateBoolean"), <dynamic>[$fixLeap, "fixLeap"]);
    $solarDate = callFn(get($lunar_lite_1, "lunar2solar"), <dynamic>[$lunarDateStr, $isLeapMonth]);
    return callFn($bySolar, <dynamic>[
      invoke($solarDate, "toString", <dynamic>[]),
      $timeIndex,
      $gender,
      $fixLeap,
      $language,
    ]);
    return absent;
  };
  $rearrangeAstrolable = (dynamic self, List argv) {
    dynamic $from = absent;
    dynamic $astrolable = absent;
    dynamic $option = absent;
    dynamic $timeIndex = absent;
    dynamic $_b = absent;
    dynamic $fixLeap = absent;
    dynamic $_c = absent;
    dynamic $solarDate = absent;
    dynamic $tIndex = absent;
    dynamic $_d = absent;
    dynamic $soulIndex = absent;
    dynamic $bodyIndex = absent;
    dynamic $fiveElementsClass = absent;
    dynamic $palaceNames = absent;
    dynamic $majorStars = absent;
    dynamic $changsheng12 = absent;
    dynamic $_e = absent;
    dynamic $decadals = absent;
    dynamic $ages = absent;
    dynamic $_f = absent;
    dynamic $tianshiIndex = absent;
    dynamic $tianshangIndex = absent;
    dynamic $tiancaiIndex = absent;
    dynamic $_a = arg(argv, 0);

    $from = get($_a, "from");
    $astrolable = get($_a, "astrolable");
    $option = get($_a, "option");
    $timeIndex = get($option, "timeIndex");
    $_b = get($option, "fixLeap");
    $fixLeap = (truth(($_b == absent)) ? true : $_b);
    $_c = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[get($astrolable, "solarDate"), $timeIndex]);
    $solarDate = get($_c, "solarDate");
    $tIndex = get($_c, "timeIndex");
    $_d = callFn(get($palace_1, "getSoulAndBody"), <dynamic>[
      <String, dynamic>{"solarDate": $solarDate, "timeIndex": $tIndex, "fixLeap": $fixLeap, "from": $from},
    ]);
    $soulIndex = get($_d, "soulIndex");
    $bodyIndex = get($_d, "bodyIndex");
    $fiveElementsClass = callFn(get($palace_1, "getFiveElementsClass"), <dynamic>[
      get($from, "heavenlyStem"),
      get($from, "earthlyBranch"),
    ]);
    $palaceNames = callFn(get($palace_1, "getPalaceNames"), <dynamic>[$soulIndex]);
    $majorStars = callFn(get($star_1, "getMajorStar"), <dynamic>[
      <String, dynamic>{"solarDate": $solarDate, "timeIndex": $tIndex, "fixLeap": $fixLeap, "from": $from},
    ]);
    $changsheng12 = callFn(get($star_1, "getchangsheng12"), <dynamic>[
      <String, dynamic>{
        "solarDate": $solarDate,
        "gender": get($astrolable, "gender"),
        "timeIndex": $tIndex,
        "fixLeap": $fixLeap,
        "from": $from,
      },
    ]);
    $_e = callFn(get($palace_1, "getHoroscope"), <dynamic>[
      <String, dynamic>{
        "solarDate": $solarDate,
        "timeIndex": $tIndex,
        "gender": get($astrolable, "gender"),
        "fixLeap": $fixLeap,
        "from": $from,
      },
    ]);
    $decadals = get($_e, "decadals");
    $ages = get($_e, "ages");
    put($astrolable, "fiveElementsClass", $fiveElementsClass);
    $_f = callFn(get($star_1, "getTianshiTianshangIndex"), <dynamic>[
      get($astrolable, "gender"),
      callFn(get($i18n_1, "kot"), <dynamic>[
        get(get(get(get($astrolable, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
      ]),
      $soulIndex,
    ]);
    $tianshiIndex = get($_f, "tianshiIndex");
    $tianshangIndex = get($_f, "tianshangIndex");
    $tiancaiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        $soulIndex,
        invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[
            get(get(get(get($astrolable, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
          ]),
        ]),
      ),
    ]);
    invoke(get($astrolable, "palaces"), "forEach", <dynamic>[
      (dynamic self, List argv) {
        dynamic $_tianshangIdx = absent;
        dynamic $_tianshiIdx = absent;
        dynamic $_tiancaiIndex = absent;
        dynamic $palace = arg(argv, 0);
        dynamic $i = arg(argv, 1);

        $_tianshangIdx = invoke(get($palace, "adjectiveStars"), "findIndex", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return (callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name")]) == "tianshang");
            return absent;
          },
        ]);
        if ((truth(($_tianshangIdx != (-1))) && truth(($tianshangIndex != $i)))) {
          invoke(get($palace, "adjectiveStars"), "splice", <dynamic>[$_tianshangIdx, 1]);
        }
        if ((truth(($_tianshangIdx == (-1))) && truth(($tianshangIndex == $i)))) {
          invoke(get($palace, "adjectiveStars"), "push", <dynamic>[
            construct(get($FunctionalStar_1, "default"), <dynamic>[
              <String, dynamic>{
                "name": callFn(get($i18n_1, "t"), <dynamic>["tianshang"]),
                "type": "adjective",
                "scope": "origin",
              },
            ]),
          ]);
        }
        $_tianshiIdx = invoke(get($palace, "adjectiveStars"), "findIndex", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return (callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name")]) == "tianshi");
            return absent;
          },
        ]);
        if ((truth(($_tianshiIdx != (-1))) && truth(($tianshiIndex != $i)))) {
          invoke(get($palace, "adjectiveStars"), "splice", <dynamic>[$_tianshiIdx, 1]);
        }
        if ((truth(($_tianshiIdx == (-1))) && truth(($tianshiIndex == $i)))) {
          invoke(get($palace, "adjectiveStars"), "push", <dynamic>[
            construct(get($FunctionalStar_1, "default"), <dynamic>[
              <String, dynamic>{
                "name": callFn(get($i18n_1, "t"), <dynamic>["tianshi"]),
                "type": "adjective",
                "scope": "origin",
              },
            ]),
          ]);
        }
        $_tiancaiIndex = invoke(get($palace, "adjectiveStars"), "findIndex", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);

            return (callFn(get($i18n_1, "kot"), <dynamic>[get($item, "name")]) == "tiancai");
            return absent;
          },
        ]);
        if ((truth(($_tiancaiIndex != (-1))) && truth(($tiancaiIndex != $i)))) {
          invoke(get($palace, "adjectiveStars"), "splice", <dynamic>[$_tiancaiIndex, 1]);
        }
        if ((truth(($_tiancaiIndex == (-1))) && truth(($tiancaiIndex == $i)))) {
          invoke(get($palace, "adjectiveStars"), "push", <dynamic>[
            construct(get($FunctionalStar_1, "default"), <dynamic>[
              <String, dynamic>{
                "name": callFn(get($i18n_1, "t"), <dynamic>["tiancai"]),
                "type": "adjective",
                "scope": "origin",
              },
            ]),
          ]);
        }
        put($palace, "name", get($palaceNames, keyOf($i)));
        put($palace, "majorStars", get($majorStars, keyOf($i)));
        put($palace, "changsheng12", get($changsheng12, keyOf($i)));
        put($palace, "decadal", get($decadals, keyOf($i)));
        put($palace, "ages", get($ages, keyOf($i)));
        put($palace, "isBodyPalace", ($bodyIndex == $i));
        return absent;
      },
    ]);
    put(
      $astrolable,
      "earthlyBranchOfSoulPalace",
      callFn(get($i18n_1, "t"), <dynamic>[
        get(invoke($astrolable, "palace", <dynamic>["命宫"]), "earthlyBranch"),
      ]),
    );
    put(
      $astrolable,
      "earthlyBranchOfBodyPalace",
      callFn(get($i18n_1, "t"), <dynamic>[
        get(invoke($astrolable, "palace", <dynamic>["身宫"]), "earthlyBranch"),
      ]),
    );
    return $astrolable;
    return absent;
  };
  $withOptions = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $type = absent;
    dynamic $dateStr = absent;
    dynamic $timeIndex = absent;
    dynamic $gender = absent;
    dynamic $isLeapMonth = absent;
    dynamic $fixLeap = absent;
    dynamic $language = absent;
    dynamic $astroType = absent;
    dynamic $cfg = absent;
    dynamic $option = arg(argv, 0);

    $_a = get($option, "type");
    $type = (truth(($_a == absent)) ? "solar" : $_a);
    $dateStr = get($option, "dateStr");
    $timeIndex = get($option, "timeIndex");
    $gender = get($option, "gender");
    $isLeapMonth = get($option, "isLeapMonth");
    $fixLeap = get($option, "fixLeap");
    $language = get($option, "language");
    $astroType = get($option, "astroType");
    $cfg = get($option, "config");
    if (!truth(invoke(<dynamic>["solar", "lunar"], "includes", <dynamic>[$type]))) {
      throw construct(errorFn, <dynamic>["invalid date type."]);
    }
    if ((truth(($astroType != absent)) &&
        !truth(invoke(<dynamic>["heaven", "earth", "human"], "includes", <dynamic>[$astroType])))) {
      throw construct(errorFn, <dynamic>["invalid astroType."]);
    }
    return callFn(get($config_1, "withConfig"), <dynamic>[
      callFn(get($config_1, "resolveConfig"), <dynamic>[
        <String, dynamic>{"language": $language},
        callFn(get($config_1, "resolveConfig"), <dynamic>[$cfg]),
      ]),
      (dynamic self, List argv) {
        return callFn(get($i18n_1, "withLanguage"), <dynamic>[
          get(callFn(get($config_1, "getConfig"), <dynamic>[]), "language"),
          (dynamic self, List argv) {
            dynamic $result = absent;
            dynamic $bodyPalace = absent;
            dynamic $_a = absent;
            dynamic $heavenlyStem = absent;
            dynamic $earthlyBranch = absent;
            dynamic $_b = absent;

            if (truth(($type == "solar"))) {
              ($result = callFn($bySolar, <dynamic>[$dateStr, $timeIndex, $gender, $fixLeap, $language]));
            } else {
              ($result = callFn($byLunar, <dynamic>[$dateStr, $timeIndex, $gender, $isLeapMonth, $fixLeap, $language]));
            }
            switch ($astroType) {
              case "earth":
                {
                  {
                    $bodyPalace = invoke($result, "palace", <dynamic>["身宫"]);
                    $_a = $bodyPalace;
                    $heavenlyStem = get($_a, "heavenlyStem");
                    $earthlyBranch = get($_a, "earthlyBranch");
                    return callFn($rearrangeAstrolable, <dynamic>[
                      <String, dynamic>{
                        "from": <String, dynamic>{"heavenlyStem": $heavenlyStem, "earthlyBranch": $earthlyBranch},
                        "astrolable": $result,
                        "option": $option,
                      },
                    ]);
                  }
                }
              case "human":
                {
                  {
                    $bodyPalace = invoke($result, "palace", <dynamic>["福德"]);
                    $_b = $bodyPalace;
                    $heavenlyStem = get($_b, "heavenlyStem");
                    $earthlyBranch = get($_b, "earthlyBranch");
                    return callFn($rearrangeAstrolable, <dynamic>[
                      <String, dynamic>{
                        "from": <String, dynamic>{"heavenlyStem": $heavenlyStem, "earthlyBranch": $earthlyBranch},
                        "astrolable": $result,
                        "option": $option,
                      },
                    ]);
                  }
                }
              default:
                {
                  {
                    return $result;
                  }
                }
            }
            return absent;
          },
        ]);
        return absent;
      },
    ]);
    return absent;
  };

  put(
    $exports,
    "getMajorStarByLunarDate",
    put(
      $exports,
      "getMajorStarBySolarDate",
      put(
        $exports,
        "getSignByLunarDate",
        put(
          $exports,
          "getSignBySolarDate",
          put(
            $exports,
            "getZodiacBySolarDate",
            put(
              $exports,
              "withOptions",
              put(
                $exports,
                "rearrangeAstrolable",
                put(
                  $exports,
                  "byLunar",
                  put(
                    $exports,
                    "astrolabeByLunarDate",
                    put(
                      $exports,
                      "bySolar",
                      put(
                        $exports,
                        "astrolabeBySolarDate",
                        put(
                          $exports,
                          "resetConfig",
                          put(
                            $exports,
                            "getConfig",
                            put($exports, "config", put($exports, "loadPlugin", put($exports, "loadPlugins", absent))),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  $lunar_lite_1 = v141_index_load();
  $data_1 = ziweiTables;
  $i18n_1 = ziweiNames;
  $star_1 = v140_index_load();
  $utils_1 = v135_index_load();
  $FunctionalAstrolabe_1 = callFn(defaultFn, <dynamic>[v136_FunctionalAstrolabe_load()]);
  $FunctionalPalace_1 = callFn(defaultFn, <dynamic>[v148_FunctionalPalace_load()]);
  $palace_1 = v138_palace_load();
  $FunctionalStar_1 = callFn(defaultFn, <dynamic>[v149_FunctionalStar_load()]);
  $config_1 = v137_config_load();
  $context_1 = v143_context_load();
  $validation_1 = v146_validation_load();
  $date_1 = v142_date_load();
  $_plugins = <dynamic>[];
  $formatLunarDate = (dynamic self, List argv) {
    dynamic $language = absent;
    dynamic $lunarDate = arg(argv, 0);

    $language = callFn(get($i18n_1, "getLanguage"), <dynamic>[]);
    if ((truth(($language == "zh-CN")) || truth(($language == "zh-TW")))) {
      return invoke($lunarDate, "toString", <dynamic>[true]);
    }
    return callFn(get($i18n_1, "t"), <dynamic>[
      "lunarDate",
      <String, dynamic>{
        "year": get($lunarDate, "lunarYear"),
        "month": get($lunarDate, "lunarMonth"),
        "day": get($lunarDate, "lunarDay"),
        "leapMonth": (truth(get($lunarDate, "isLeap")) ? callFn(get($i18n_1, "t"), <dynamic>["leapMonth"]) : ""),
      },
    ]);
    return absent;
  };
  $loadPlugins = (dynamic self, List argv) {
    dynamic $plugins = arg(argv, 0);

    invoke(get(get(arrayFn, "prototype"), "push"), "apply", <dynamic>[$_plugins, $plugins]);
    return absent;
  };
  put($exports, "loadPlugins", $loadPlugins);
  $loadPlugin = (dynamic self, List argv) {
    dynamic $plugin = arg(argv, 0);

    invoke($_plugins, "push", <dynamic>[$plugin]);
    return absent;
  };
  put($exports, "loadPlugin", $loadPlugin);
  $config_2 = v137_config_load();
  $exports["config"] = callFn((dynamic self, List argv) {
    return get($config_2, "config");
    return absent;
  }, []);
  $exports["getConfig"] = callFn((dynamic self, List argv) {
    return get($config_2, "getConfig");
    return absent;
  }, []);
  $exports["resetConfig"] = callFn((dynamic self, List argv) {
    return get($config_2, "resetConfig");
    return absent;
  }, []);
  put($exports, "astrolabeBySolarDate", $astrolabeBySolarDate);
  put($exports, "bySolar", $bySolar);
  put($exports, "astrolabeByLunarDate", $astrolabeByLunarDate);
  put($exports, "byLunar", $byLunar);
  put($exports, "rearrangeAstrolable", $rearrangeAstrolable);
  put($exports, "withOptions", $withOptions);
  $getZodiacBySolarDate = (dynamic self, List argv) {
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $language = arg(argv, 1);

    callFn(get($validation_1, "validateDate"), <dynamic>[$solarDateStr]);
    return callFn(get($i18n_1, "withLanguage"), <dynamic>[
      ((truth(($language != null)) && truth(($language != absent)))
          ? $language
          : get(callFn(get($config_1, "getConfig"), <dynamic>[]), "language")),
      (dynamic self, List argv) {
        dynamic $yearly = absent;

        $yearly = get(
          callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
            $solarDateStr,
            0,
            <String, dynamic>{"year": get(callFn(get($config_1, "getConfig"), <dynamic>[]), "yearDivide")},
          ]),
          "yearly",
        );
        return callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[
            callFn(get($lunar_lite_1, "getZodiac"), <dynamic>[get($yearly, keyOf(1))]),
          ]),
        ]);
        return absent;
      },
    ]);
    return absent;
  };
  put($exports, "getZodiacBySolarDate", $getZodiacBySolarDate);
  $getSignBySolarDate = (dynamic self, List argv) {
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $language = arg(argv, 1);

    callFn(get($validation_1, "validateDate"), <dynamic>[$solarDateStr]);
    return callFn(get($i18n_1, "withLanguage"), <dynamic>[
      ((truth(($language != null)) && truth(($language != absent)))
          ? $language
          : get(callFn(get($config_1, "getConfig"), <dynamic>[]), "language")),
      (dynamic self, List argv) {
        return callFn(get($i18n_1, "t"), <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[
            callFn(get($lunar_lite_1, "getSign"), <dynamic>[$solarDateStr]),
          ]),
        ]);
        return absent;
      },
    ]);
    return absent;
  };
  put($exports, "getSignBySolarDate", $getSignBySolarDate);
  $getSignByLunarDate = (dynamic self, List argv) {
    dynamic $lunarDateStr = arg(argv, 0);
    dynamic $isLeapMonth = arg(argv, 1);
    dynamic $language = arg(argv, 2);

    callFn(get($validation_1, "validateDate"), <dynamic>[$lunarDateStr, "lunar", $isLeapMonth]);
    if (truth(($isLeapMonth != absent))) {
      callFn(get($validation_1, "validateBoolean"), <dynamic>[$isLeapMonth, "isLeapMonth"]);
    }
    return callFn(get($i18n_1, "withLanguage"), <dynamic>[
      ((truth(($language != null)) && truth(($language != absent)))
          ? $language
          : get(callFn(get($config_1, "getConfig"), <dynamic>[]), "language")),
      (dynamic self, List argv) {
        dynamic $solarDate = absent;

        $solarDate = callFn(get($lunar_lite_1, "lunar2solar"), <dynamic>[$lunarDateStr, $isLeapMonth]);
        return callFn(get($exports, "getSignBySolarDate"), <dynamic>[
          invoke($solarDate, "toString", <dynamic>[]),
          $language,
        ]);
        return absent;
      },
    ]);
    return absent;
  };
  put($exports, "getSignByLunarDate", $getSignByLunarDate);
  $getMajorStarBySolarDate = (dynamic self, List argv) {
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $fixLeap = arg(argv, 2);
    dynamic $language = arg(argv, 3);

    if (truth(($fixLeap == absent))) {
      ($fixLeap = true);
    }
    callFn(get($validation_1, "validateDate"), <dynamic>[$solarDateStr]);
    callFn(get($validation_1, "validateTimeIndex"), <dynamic>[$timeIndex]);
    callFn(get($validation_1, "validateBoolean"), <dynamic>[$fixLeap, "fixLeap"]);
    return callFn(get($i18n_1, "withLanguage"), <dynamic>[
      ((truth(($language != null)) && truth(($language != absent)))
          ? $language
          : get(callFn(get($config_1, "getConfig"), <dynamic>[]), "language")),
      (dynamic self, List argv) {
        dynamic $param = absent;
        dynamic $soulIndex = absent;
        dynamic $majorStars = absent;
        dynamic $stars = absent;

        $param = callFn(assignFn, <dynamic>[
          callFn(assignFn, <dynamic>[
            <String, dynamic>{},
            callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[$solarDateStr, $timeIndex]),
          ]),
          <String, dynamic>{"fixLeap": $fixLeap},
        ]);
        $soulIndex = get(callFn(get($palace_1, "getSoulAndBody"), <dynamic>[$param]), "soulIndex");
        $majorStars = callFn(get($star_1, "getMajorStar"), <dynamic>[$param]);
        $stars = invoke(get($majorStars, keyOf($soulIndex)), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);

            return (get($star, "type") == "major");
            return absent;
          },
        ]);
        if (truth(get($stars, "length"))) {
          return invoke(
            invoke($stars, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $star = arg(argv, 0);

                return callFn(get($i18n_1, "t"), <dynamic>[get($star, "name")]);
                return absent;
              },
            ]),
            "join",
            <dynamic>[","],
          );
        }
        return invoke(
          invoke(
            invoke(
              get($majorStars, keyOf(callFn(get($utils_1, "fixIndex"), <dynamic>[plus($soulIndex, 6)]))),
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $star = arg(argv, 0);

                  return (get($star, "type") == "major");
                  return absent;
                },
              ],
            ),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $star = arg(argv, 0);

                return callFn(get($i18n_1, "t"), <dynamic>[get($star, "name")]);
                return absent;
              },
            ],
          ),
          "join",
          <dynamic>[","],
        );
        return absent;
      },
    ]);
    return absent;
  };
  put($exports, "getMajorStarBySolarDate", $getMajorStarBySolarDate);
  $getMajorStarByLunarDate = (dynamic self, List argv) {
    dynamic $solarDate = absent;
    dynamic $lunarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $isLeapMonth = arg(argv, 2);
    dynamic $fixLeap = arg(argv, 3);
    dynamic $language = arg(argv, 4);

    if (truth(($isLeapMonth == absent))) {
      ($isLeapMonth = false);
    }
    if (truth(($fixLeap == absent))) {
      ($fixLeap = true);
    }
    callFn(get($validation_1, "validateDate"), <dynamic>[$lunarDateStr, "lunar", $isLeapMonth]);
    callFn(get($validation_1, "validateBoolean"), <dynamic>[$isLeapMonth, "isLeapMonth"]);
    $solarDate = callFn(get($lunar_lite_1, "lunar2solar"), <dynamic>[$lunarDateStr, $isLeapMonth]);
    return callFn(get($exports, "getMajorStarBySolarDate"), <dynamic>[
      invoke($solarDate, "toString", <dynamic>[]),
      $timeIndex,
      $fixLeap,
      $language,
    ]);
    return absent;
  };
  put($exports, "getMajorStarByLunarDate", $getMajorStarByLunarDate);
  return $exports;
}
