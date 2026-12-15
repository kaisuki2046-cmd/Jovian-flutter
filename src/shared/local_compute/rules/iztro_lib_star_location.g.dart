// GENERATED from node_modules/iztro/lib/star/location.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v150_location_cache = <String, dynamic>{};
Map v150_location_load() {
  final $exports = v150_location_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_lite_1 = absent;
  dynamic $astro_1 = absent;
  dynamic $data_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $date_1 = absent;
  dynamic $getStartIndex = absent;
  dynamic $getLuYangTuoMaIndex = absent;
  dynamic $getKuiYueIndex = absent;
  dynamic $getZuoYouIndex = absent;
  dynamic $getChangQuIndex = absent;
  dynamic $getDailyStarIndex = absent;
  dynamic $getTimelyStarIndex = absent;
  dynamic $getKongJieIndex = absent;
  dynamic $getHuoLingIndex = absent;
  dynamic $getLuanXiIndex = absent;
  dynamic $getHuagaiXianchiIndex = absent;
  dynamic $getGuGuaIndex = absent;
  dynamic $getJieshaAdjIndex = absent;
  dynamic $getDahaoIndex = absent;
  dynamic $getYearlyStarIndex = absent;
  dynamic $getTianshiTianshangIndex = absent;
  dynamic $getNianjieIndex = absent;
  dynamic $getMonthlyStarIndex = absent;
  dynamic $getChangQuIndexByHeavenlyStem = absent;

  put(
    $exports,
    "getChangQuIndexByHeavenlyStem",
    put(
      $exports,
      "getMonthlyStarIndex",
      put(
        $exports,
        "getNianjieIndex",
        put(
          $exports,
          "getTianshiTianshangIndex",
          put(
            $exports,
            "getYearlyStarIndex",
            put(
              $exports,
              "getDahaoIndex",
              put(
                $exports,
                "getJieshaAdjIndex",
                put(
                  $exports,
                  "getGuGuaIndex",
                  put(
                    $exports,
                    "getHuagaiXianchiIndex",
                    put(
                      $exports,
                      "getLuanXiIndex",
                      put(
                        $exports,
                        "getHuoLingIndex",
                        put(
                          $exports,
                          "getKongJieIndex",
                          put(
                            $exports,
                            "getTimelyStarIndex",
                            put(
                              $exports,
                              "getDailyStarIndex",
                              put(
                                $exports,
                                "getChangQuIndex",
                                put(
                                  $exports,
                                  "getZuoYouIndex",
                                  put(
                                    $exports,
                                    "getKuiYueIndex",
                                    put($exports, "getLuYangTuoMaIndex", put($exports, "getStartIndex", absent)),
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
          ),
        ),
      ),
    ),
  );
  $lunar_lite_1 = v141_index_load();
  $astro_1 = v134_index_load();
  $data_1 = ziweiTables;
  $i18n_1 = ziweiNames;
  $utils_1 = v135_index_load();
  $date_1 = v142_date_load();
  $getStartIndex = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $_b = absent;
    dynamic $fixLeap = absent;
    dynamic $from = absent;
    dynamic $_c = absent;
    dynamic $solarDate = absent;
    dynamic $timeIndex = absent;
    dynamic $_d = absent;
    dynamic $heavenlyStemOfSoul = absent;
    dynamic $earthlyBranchOfSoul = absent;
    dynamic $lunarDay = absent;
    dynamic $baseHeavenlyStem = absent;
    dynamic $baseEarthlyBranch = absent;
    dynamic $fiveElements = absent;
    dynamic $fiveElementsValue = absent;
    dynamic $remainder = absent;
    dynamic $quotient = absent;
    dynamic $offset = absent;
    dynamic $divisor = absent;
    dynamic $ziweiIndex = absent;
    dynamic $tianfuIndex = absent;
    dynamic $param = arg(argv, 0);

    $fixLeap = get($param, "fixLeap");
    $from = get($param, "from");
    $_c = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[get($param, "solarDate"), get($param, "timeIndex")]);
    $solarDate = get($_c, "solarDate");
    $timeIndex = get($_c, "timeIndex");
    $_d = callFn(get($astro_1, "getSoulAndBody"), <dynamic>[
      <String, dynamic>{"solarDate": $solarDate, "timeIndex": $timeIndex, "fixLeap": $fixLeap},
    ]);
    $heavenlyStemOfSoul = get($_d, "heavenlyStemOfSoul");
    $earthlyBranchOfSoul = get($_d, "earthlyBranchOfSoul");
    $lunarDay = get(callFn(get($lunar_lite_1, "solar2lunar"), <dynamic>[$solarDate]), "lunarDay");
    $baseHeavenlyStem =
        ((truth(
              (($_a = ((truth(($from == null)) || truth(($from == absent))) ? absent : get($from, "heavenlyStem"))) !=
                  null),
            ) &&
            truth(($_a != absent)))
        ? $_a
        : $heavenlyStemOfSoul);
    $baseEarthlyBranch =
        ((truth(
              (($_b = ((truth(($from == null)) || truth(($from == absent))) ? absent : get($from, "earthlyBranch"))) !=
                  null),
            ) &&
            truth(($_b != absent)))
        ? $_b
        : $earthlyBranchOfSoul);
    $fiveElements = callFn(get($i18n_1, "kot"), <dynamic>[
      callFn(get($astro_1, "getFiveElementsClass"), <dynamic>[$baseHeavenlyStem, $baseEarthlyBranch]),
    ]);
    $fiveElementsValue = get(get($data_1, "FiveElementsClass"), keyOf($fiveElements));
    $remainder = (-1);

    $offset = (-1);
    do {
      ($offset++);
      $divisor = plus($lunarDay, $offset);
      ($quotient = invoke(mathClass, "floor", <dynamic>[($divisor / $fiveElementsValue)]));
      ($remainder = remainder($divisor, $fiveElementsValue));
    } while (truth(($remainder != 0)));
    ($quotient = remainder($quotient, 12));
    $ziweiIndex = ($quotient - 1);
    if (truth((remainder($offset, 2) == 0))) {
      ($ziweiIndex = plus($ziweiIndex, $offset));
    } else {
      ($ziweiIndex = ($ziweiIndex - $offset));
    }
    ($ziweiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[$ziweiIndex]));
    $tianfuIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[(12 - $ziweiIndex)]);
    return <String, dynamic>{"ziweiIndex": $ziweiIndex, "tianfuIndex": $tianfuIndex};
    return absent;
  };
  put($exports, "getStartIndex", $getStartIndex);
  $getLuYangTuoMaIndex = (dynamic self, List argv) {
    dynamic $luIndex = absent;
    dynamic $maIndex = absent;
    dynamic $heavenlyStem = absent;
    dynamic $earthlyBranch = absent;
    dynamic $heavenlyStemName = arg(argv, 0);
    dynamic $earthlyBranchName = arg(argv, 1);

    $luIndex = (-1);
    $maIndex = 0;
    $heavenlyStem = callFn(get($i18n_1, "kot"), <dynamic>[$heavenlyStemName, "Heavenly"]);
    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    switch ($earthlyBranch) {
      case "yinEarthly":
      case "wuEarthly":
      case "xuEarthly":
        {
          ($maIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["shen"]));
          break;
        }
      case "shenEarthly":
      case "ziEarthly":
      case "chenEarthly":
        {
          ($maIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]));
          break;
        }
      case "siEarthly":
      case "youEarthly":
      case "chouEarthly":
        {
          ($maIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["hai"]));
          break;
        }
      case "haiEarthly":
      case "maoEarthly":
      case "weiEarthly":
        {
          ($maIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["si"]));
          break;
        }
    }
    switch ($heavenlyStem) {
      case "jiaHeavenly":
        {
          {
            ($luIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]));
            break;
          }
        }
      case "yiHeavenly":
        {
          {
            ($luIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]));
            break;
          }
        }
      case "bingHeavenly":
      case "wuHeavenly":
        {
          {
            ($luIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["si"]));
            break;
          }
        }
      case "dingHeavenly":
      case "jiHeavenly":
        {
          {
            ($luIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]));
            break;
          }
        }
      case "gengHeavenly":
        {
          {
            ($luIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["shen"]));
            break;
          }
        }
      case "xinHeavenly":
        {
          {
            ($luIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]));
            break;
          }
        }
      case "renHeavenly":
        {
          {
            ($luIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["hai"]));
            break;
          }
        }
      case "guiHeavenly":
        {
          {
            ($luIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["zi"]));
            break;
          }
        }
    }
    return <String, dynamic>{
      "luIndex": $luIndex,
      "maIndex": $maIndex,
      "yangIndex": callFn(get($utils_1, "fixIndex"), <dynamic>[plus($luIndex, 1)]),
      "tuoIndex": callFn(get($utils_1, "fixIndex"), <dynamic>[($luIndex - 1)]),
    };
    return absent;
  };
  put($exports, "getLuYangTuoMaIndex", $getLuYangTuoMaIndex);
  $getKuiYueIndex = (dynamic self, List argv) {
    dynamic $kuiIndex = absent;
    dynamic $yueIndex = absent;
    dynamic $heavenlyStem = absent;
    dynamic $heavenlyStemName = arg(argv, 0);

    $kuiIndex = (-1);
    $yueIndex = (-1);
    $heavenlyStem = callFn(get($i18n_1, "kot"), <dynamic>[$heavenlyStemName, "Heavenly"]);
    switch ($heavenlyStem) {
      case "jiaHeavenly":
      case "wuHeavenly":
      case "gengHeavenly":
        {
          ($kuiIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chou"]));
          ($yueIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["wei"]));
          break;
        }
      case "yiHeavenly":
      case "jiHeavenly":
        {
          ($kuiIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["zi"]));
          ($yueIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["shen"]));
          break;
        }
      case "xinHeavenly":
        {
          ($kuiIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]));
          ($yueIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]));
          break;
        }
      case "bingHeavenly":
      case "dingHeavenly":
        {
          ($kuiIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["hai"]));
          ($yueIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]));
          break;
        }
      case "renHeavenly":
      case "guiHeavenly":
        {
          ($kuiIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]));
          ($yueIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["si"]));
          break;
        }
    }
    return <String, dynamic>{"kuiIndex": $kuiIndex, "yueIndex": $yueIndex};
    return absent;
  };
  put($exports, "getKuiYueIndex", $getKuiYueIndex);
  $getZuoYouIndex = (dynamic self, List argv) {
    dynamic $zuoIndex = absent;
    dynamic $youIndex = absent;
    dynamic $lunarMonth = arg(argv, 0);

    $zuoIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chen"]), ($lunarMonth - 1)),
    ]);
    $youIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      (callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["xu"]) - ($lunarMonth - 1)),
    ]);
    return <String, dynamic>{"zuoIndex": $zuoIndex, "youIndex": $youIndex};
    return absent;
  };
  put($exports, "getZuoYouIndex", $getZuoYouIndex);
  $getChangQuIndex = (dynamic self, List argv) {
    dynamic $changIndex = absent;
    dynamic $quIndex = absent;
    dynamic $timeIndex = arg(argv, 0);

    $changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      (callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["xu"]) -
          callFn(get($utils_1, "fixIndex"), <dynamic>[$timeIndex])),
    ]);
    $quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chen"]),
        callFn(get($utils_1, "fixIndex"), <dynamic>[$timeIndex]),
      ),
    ]);
    return <String, dynamic>{"changIndex": $changIndex, "quIndex": $quIndex};
    return absent;
  };
  put($exports, "getChangQuIndex", $getChangQuIndex);
  $getDailyStarIndex = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $solarDate = absent;
    dynamic $tIndex = absent;
    dynamic $lunarDay = absent;
    dynamic $monthIndex = absent;
    dynamic $_b = absent;
    dynamic $zuoIndex = absent;
    dynamic $youIndex = absent;
    dynamic $_c = absent;
    dynamic $changIndex = absent;
    dynamic $quIndex = absent;
    dynamic $dayIndex = absent;
    dynamic $santaiIndex = absent;
    dynamic $bazuoIndex = absent;
    dynamic $enguangIndex = absent;
    dynamic $tianguiIndex = absent;
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $fixLeap = arg(argv, 2);

    $_a = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[$solarDateStr, $timeIndex]);
    $solarDate = get($_a, "solarDate");
    $tIndex = get($_a, "timeIndex");
    $lunarDay = get(callFn(get($lunar_lite_1, "solar2lunar"), <dynamic>[$solarDate]), "lunarDay");
    $monthIndex = callFn(get($utils_1, "fixLunarMonthIndex"), <dynamic>[$solarDate, $tIndex, $fixLeap]);
    $_b = callFn(get($exports, "getZuoYouIndex"), <dynamic>[plus($monthIndex, 1)]);
    $zuoIndex = get($_b, "zuoIndex");
    $youIndex = get($_b, "youIndex");
    $_c = callFn(get($exports, "getChangQuIndex"), <dynamic>[$tIndex]);
    $changIndex = get($_c, "changIndex");
    $quIndex = get($_c, "quIndex");
    $dayIndex = callFn(get($utils_1, "fixLunarDayIndex"), <dynamic>[$lunarDay, $tIndex]);
    $santaiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[remainder(plus($zuoIndex, $dayIndex), 12)]);
    $bazuoIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[remainder(($youIndex - $dayIndex), 12)]);
    $enguangIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[(remainder(plus($changIndex, $dayIndex), 12) - 1)]);
    $tianguiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[(remainder(plus($quIndex, $dayIndex), 12) - 1)]);
    return <String, dynamic>{
      "santaiIndex": $santaiIndex,
      "bazuoIndex": $bazuoIndex,
      "enguangIndex": $enguangIndex,
      "tianguiIndex": $tianguiIndex,
    };
    return absent;
  };
  put($exports, "getDailyStarIndex", $getDailyStarIndex);
  $getTimelyStarIndex = (dynamic self, List argv) {
    dynamic $taifuIndex = absent;
    dynamic $fenggaoIndex = absent;
    dynamic $timeIndex = arg(argv, 0);

    $taifuIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]),
        callFn(get($utils_1, "fixIndex"), <dynamic>[$timeIndex]),
      ),
    ]);
    $fenggaoIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]),
        callFn(get($utils_1, "fixIndex"), <dynamic>[$timeIndex]),
      ),
    ]);
    return <String, dynamic>{"taifuIndex": $taifuIndex, "fenggaoIndex": $fenggaoIndex};
    return absent;
  };
  put($exports, "getTimelyStarIndex", $getTimelyStarIndex);
  $getKongJieIndex = (dynamic self, List argv) {
    dynamic $fixedTimeIndex = absent;
    dynamic $haiIndex = absent;
    dynamic $kongIndex = absent;
    dynamic $jieIndex = absent;
    dynamic $timeIndex = arg(argv, 0);

    $fixedTimeIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[$timeIndex]);
    $haiIndex = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["hai"]);
    $kongIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[($haiIndex - $fixedTimeIndex)]);
    $jieIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[plus($haiIndex, $fixedTimeIndex)]);
    return <String, dynamic>{"kongIndex": $kongIndex, "jieIndex": $jieIndex};
    return absent;
  };
  put($exports, "getKongJieIndex", $getKongJieIndex);
  $getHuoLingIndex = (dynamic self, List argv) {
    dynamic $huoIndex = absent;
    dynamic $lingIndex = absent;
    dynamic $fixedTimeIndex = absent;
    dynamic $earthlyBranch = absent;
    dynamic $earthlyBranchName = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);

    $huoIndex = (-1);
    $lingIndex = (-1);
    $fixedTimeIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[$timeIndex]);
    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    switch ($earthlyBranch) {
      case "yinEarthly":
      case "wuEarthly":
      case "xuEarthly":
        {
          {
            ($huoIndex = plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chou"]), $fixedTimeIndex));
            ($lingIndex = plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]), $fixedTimeIndex));
            break;
          }
        }
      case "shenEarthly":
      case "ziEarthly":
      case "chenEarthly":
        {
          {
            ($huoIndex = plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]), $fixedTimeIndex));
            ($lingIndex = plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["xu"]), $fixedTimeIndex));
            break;
          }
        }
      case "siEarthly":
      case "youEarthly":
      case "chouEarthly":
        {
          {
            ($huoIndex = plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]), $fixedTimeIndex));
            ($lingIndex = plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["xu"]), $fixedTimeIndex));
            break;
          }
        }
      case "haiEarthly":
      case "weiEarthly":
      case "maoEarthly":
        {
          {
            ($huoIndex = plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]), $fixedTimeIndex));
            ($lingIndex = plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["xu"]), $fixedTimeIndex));
            break;
          }
        }
    }
    return <String, dynamic>{
      "huoIndex": callFn(get($utils_1, "fixIndex"), <dynamic>[$huoIndex]),
      "lingIndex": callFn(get($utils_1, "fixIndex"), <dynamic>[$lingIndex]),
    };
    return absent;
  };
  put($exports, "getHuoLingIndex", $getHuoLingIndex);
  $getLuanXiIndex = (dynamic self, List argv) {
    dynamic $earthlyBranch = absent;
    dynamic $hongluanIndex = absent;
    dynamic $tianxiIndex = absent;
    dynamic $earthlyBranchName = arg(argv, 0);

    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    $hongluanIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      (callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]) -
          invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch])),
    ]);
    $tianxiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[plus($hongluanIndex, 6)]);
    return <String, dynamic>{"hongluanIndex": $hongluanIndex, "tianxiIndex": $tianxiIndex};
    return absent;
  };
  put($exports, "getLuanXiIndex", $getLuanXiIndex);
  $getHuagaiXianchiIndex = (dynamic self, List argv) {
    dynamic $hgIdx = absent;
    dynamic $xcIdx = absent;
    dynamic $earthlyBranch = absent;
    dynamic $earthlyBranchName = arg(argv, 0);

    $hgIdx = (-1);
    $xcIdx = (-1);
    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    switch ($earthlyBranch) {
      case "yinEarthly":
      case "wuEarthly":
      case "xuEarthly":
        {
          {
            ($hgIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["xu"]));
            ($xcIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]));
            break;
          }
        }
      case "shenEarthly":
      case "ziEarthly":
      case "chenEarthly":
        {
          {
            ($hgIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chen"]));
            ($xcIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]));
            break;
          }
        }
      case "siEarthly":
      case "youEarthly":
      case "chouEarthly":
        {
          {
            ($hgIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chou"]));
            ($xcIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]));
            break;
          }
        }
      case "haiEarthly":
      case "weiEarthly":
      case "maoEarthly":
        {
          {
            ($hgIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["wei"]));
            ($xcIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["zi"]));
            break;
          }
        }
    }
    return <String, dynamic>{
      "huagaiIndex": callFn(get($utils_1, "fixIndex"), <dynamic>[$hgIdx]),
      "xianchiIndex": callFn(get($utils_1, "fixIndex"), <dynamic>[$xcIdx]),
    };
    return absent;
  };
  put($exports, "getHuagaiXianchiIndex", $getHuagaiXianchiIndex);
  $getGuGuaIndex = (dynamic self, List argv) {
    dynamic $guIdx = absent;
    dynamic $guaIdx = absent;
    dynamic $earthlyBranch = absent;
    dynamic $earthlyBranchName = arg(argv, 0);

    $guIdx = (-1);
    $guaIdx = (-1);
    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    switch ($earthlyBranch) {
      case "yinEarthly":
      case "maoEarthly":
      case "chenEarthly":
        {
          {
            ($guIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["si"]));
            ($guaIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chou"]));
            break;
          }
        }
      case "siEarthly":
      case "wuEarthly":
      case "weiEarthly":
        {
          {
            ($guIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["shen"]));
            ($guaIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chen"]));
            break;
          }
        }
      case "shenEarthly":
      case "youEarthly":
      case "xuEarthly":
        {
          {
            ($guIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["hai"]));
            ($guaIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["wei"]));
            break;
          }
        }
      case "haiEarthly":
      case "ziEarthly":
      case "chouEarthly":
        {
          {
            ($guIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]));
            ($guaIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["xu"]));
            break;
          }
        }
    }
    return <String, dynamic>{
      "guchenIndex": callFn(get($utils_1, "fixIndex"), <dynamic>[$guIdx]),
      "guasuIndex": callFn(get($utils_1, "fixIndex"), <dynamic>[$guaIdx]),
    };
    return absent;
  };
  put($exports, "getGuGuaIndex", $getGuGuaIndex);
  $getJieshaAdjIndex = (dynamic self, List argv) {
    dynamic $earthlyBranchKey = arg(argv, 0);

    switch ($earthlyBranchKey) {
      case "shenEarthly":
      case "ziEarthly":
      case "chenEarthly":
        {
          return 3;
        }
      case "haiEarthly":
      case "maoEarthly":
      case "weiEarthly":
        {
          return 6;
        }
      case "yinEarthly":
      case "wuEarthly":
      case "xuEarthly":
        {
          return 9;
        }
      case "siEarthly":
      case "youEarthly":
      case "chouEarthly":
        {
          return 0;
        }
    }
    return absent;
  };
  put($exports, "getJieshaAdjIndex", $getJieshaAdjIndex);
  $getDahaoIndex = (dynamic self, List argv) {
    dynamic $matched = absent;
    dynamic $earthlyBranchKey = arg(argv, 0);

    $matched = get(<dynamic>[
      "weiEarthly",
      "wuEarthly",
      "youEarthly",
      "shenEarthly",
      "haiEarthly",
      "xuEarthly",
      "chouEarthly",
      "ziEarthly",
      "maoEarthly",
      "yinEarthly",
      "siEarthly",
      "chenEarthly",
    ], keyOf(invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranchKey])));
    return callFn(get($utils_1, "fixIndex"), <dynamic>[
      (invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$matched]) - 2),
    ]);
    return absent;
  };
  put($exports, "getDahaoIndex", $getDahaoIndex);
  $getYearlyStarIndex = (dynamic self, List argv) {
    dynamic $gender = absent;
    dynamic $fixLeap = absent;
    dynamic $_a = absent;
    dynamic $solarDate = absent;
    dynamic $timeIndex = absent;
    dynamic $horoscopeDivide = absent;
    dynamic $yearly = absent;
    dynamic $_b = absent;
    dynamic $soulIndex = absent;
    dynamic $bodyIndex = absent;
    dynamic $heavenlyStem = absent;
    dynamic $earthlyBranch = absent;
    dynamic $_c = absent;
    dynamic $huagaiIndex = absent;
    dynamic $xianchiIndex = absent;
    dynamic $_d = absent;
    dynamic $guchenIndex = absent;
    dynamic $guasuIndex = absent;
    dynamic $tiancaiIndex = absent;
    dynamic $tianshouIndex = absent;
    dynamic $tianchuIndex = absent;
    dynamic $posuiIndex = absent;
    dynamic $feilianIndex = absent;
    dynamic $longchiIndex = absent;
    dynamic $fenggeIndex = absent;
    dynamic $tiankuIndex = absent;
    dynamic $tianxuIndex = absent;
    dynamic $tianguanIndex = absent;
    dynamic $tianfuIndex = absent;
    dynamic $tiandeIndex = absent;
    dynamic $yuedeIndex = absent;
    dynamic $tiankongIndex = absent;
    dynamic $jieluIndex = absent;
    dynamic $kongwangIndex = absent;
    dynamic $xunkongIndex = absent;
    dynamic $yinyang = absent;
    dynamic $jiekongIndex = absent;
    dynamic $jieshaAdjIndex = absent;
    dynamic $nianjieIndex = absent;
    dynamic $dahaoAdjIndex = absent;
    dynamic $_e = absent;
    dynamic $tianshiIndex = absent;
    dynamic $tianshangIndex = absent;
    dynamic $param = arg(argv, 0);

    $gender = get($param, "gender");
    $fixLeap = get($param, "fixLeap");
    $_a = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[get($param, "solarDate"), get($param, "timeIndex")]);
    $solarDate = get($_a, "solarDate");
    $timeIndex = get($_a, "timeIndex");
    $horoscopeDivide = get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "horoscopeDivide");
    $yearly = get(
      callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
        $solarDate,
        $timeIndex,
        <String, dynamic>{"year": $horoscopeDivide},
      ]),
      "yearly",
    );
    $_b = callFn(get($astro_1, "getSoulAndBody"), <dynamic>[
      <String, dynamic>{"solarDate": $solarDate, "timeIndex": $timeIndex, "fixLeap": $fixLeap},
    ]);
    $soulIndex = get($_b, "soulIndex");
    $bodyIndex = get($_b, "bodyIndex");
    $heavenlyStem = callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(0)), "Heavenly"]);
    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[get($yearly, keyOf(1)), "Earthly"]);
    $_c = callFn(get($exports, "getHuagaiXianchiIndex"), <dynamic>[get($yearly, keyOf(1))]);
    $huagaiIndex = get($_c, "huagaiIndex");
    $xianchiIndex = get($_c, "xianchiIndex");
    $_d = callFn(get($exports, "getGuGuaIndex"), <dynamic>[get($yearly, keyOf(1))]);
    $guchenIndex = get($_d, "guchenIndex");
    $guasuIndex = get($_d, "guasuIndex");
    $tiancaiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus($soulIndex, invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch])),
    ]);
    $tianshouIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus($bodyIndex, invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch])),
    ]);
    $tianchuIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "si",
          "woo",
          "zi",
          "si",
          "woo",
          "shen",
          "yin",
          "woo",
          "you",
          "hai",
        ], keyOf(invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$heavenlyStem]))),
      ]),
    ]);
    $posuiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "si",
          "chou",
          "you",
        ], keyOf(remainder(invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]), 3))),
      ]),
    ]);
    $feilianIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "shen",
          "you",
          "xu",
          "si",
          "woo",
          "wei",
          "yin",
          "mao",
          "chen",
          "hai",
          "zi",
          "chou",
        ], keyOf(invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]))),
      ]),
    ]);
    $longchiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chen"]),
        invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]),
      ),
    ]);
    $fenggeIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      (callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["xu"]) -
          invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch])),
    ]);
    $tiankuIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      (callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]) -
          invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch])),
    ]);
    $tianxuIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]),
        invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]),
      ),
    ]);
    $tianguanIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "wei",
          "chen",
          "si",
          "yin",
          "mao",
          "you",
          "hai",
          "you",
          "xu",
          "woo",
        ], keyOf(invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$heavenlyStem]))),
      ]),
    ]);
    $tianfuIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "you",
          "shen",
          "zi",
          "hai",
          "mao",
          "yin",
          "woo",
          "si",
          "woo",
          "si",
        ], keyOf(invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$heavenlyStem]))),
      ]),
    ]);
    $tiandeIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]),
        invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]),
      ),
    ]);
    $yuedeIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["si"]),
        invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]),
      ),
    ]);
    $tiankongIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[get($yearly, keyOf(1))]), 1),
    ]);
    $jieluIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "shen",
          "woo",
          "chen",
          "yin",
          "zi",
        ], keyOf(remainder(invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$heavenlyStem]), 5))),
      ]),
    ]);
    $kongwangIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "you",
          "wei",
          "si",
          "mao",
          "chou",
        ], keyOf(remainder(invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$heavenlyStem]), 5))),
      ]),
    ]);
    $xunkongIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(
        (plus(
              callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[get($yearly, keyOf(1))]),
              invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>["guiHeavenly"]),
            ) -
            invoke(get($data_1, "HEAVENLY_STEMS"), "indexOf", <dynamic>[$heavenlyStem])),
        1,
      ),
    ]);
    $yinyang = remainder(invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]), 2);
    if (truth(($yinyang != remainder($xunkongIndex, 2)))) {
      ($xunkongIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[plus($xunkongIndex, 1)]));
    }
    $jiekongIndex = (truth(($yinyang == 0)) ? $jieluIndex : $kongwangIndex);
    $jieshaAdjIndex = callFn(get($exports, "getJieshaAdjIndex"), <dynamic>[$earthlyBranch]);
    $nianjieIndex = callFn(get($exports, "getNianjieIndex"), <dynamic>[get($yearly, keyOf(1))]);
    $dahaoAdjIndex = callFn(get($exports, "getDahaoIndex"), <dynamic>[$earthlyBranch]);
    $_e = callFn(get($exports, "getTianshiTianshangIndex"), <dynamic>[$gender, $earthlyBranch, $soulIndex]);
    $tianshiIndex = get($_e, "tianshiIndex");
    $tianshangIndex = get($_e, "tianshangIndex");
    return <String, dynamic>{
      "xianchiIndex": $xianchiIndex,
      "huagaiIndex": $huagaiIndex,
      "guchenIndex": $guchenIndex,
      "guasuIndex": $guasuIndex,
      "tiancaiIndex": $tiancaiIndex,
      "tianshouIndex": $tianshouIndex,
      "tianchuIndex": $tianchuIndex,
      "posuiIndex": $posuiIndex,
      "feilianIndex": $feilianIndex,
      "longchiIndex": $longchiIndex,
      "fenggeIndex": $fenggeIndex,
      "tiankuIndex": $tiankuIndex,
      "tianxuIndex": $tianxuIndex,
      "tianguanIndex": $tianguanIndex,
      "tianfuIndex": $tianfuIndex,
      "tiandeIndex": $tiandeIndex,
      "yuedeIndex": $yuedeIndex,
      "tiankongIndex": $tiankongIndex,
      "jieluIndex": $jieluIndex,
      "kongwangIndex": $kongwangIndex,
      "xunkongIndex": $xunkongIndex,
      "tianshangIndex": $tianshangIndex,
      "tianshiIndex": $tianshiIndex,
      "jiekongIndex": $jiekongIndex,
      "jieshaAdjIndex": $jieshaAdjIndex,
      "nianjieIndex": $nianjieIndex,
      "dahaoAdjIndex": $dahaoAdjIndex,
    };
    return absent;
  };
  put($exports, "getYearlyStarIndex", $getYearlyStarIndex);
  $getTianshiTianshangIndex = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $yinyang = absent;
    dynamic $algorithm = absent;
    dynamic $genderYinyang = absent;
    dynamic $sameYinyang = absent;
    dynamic $tianshangIndex = absent;
    dynamic $tianshiIndex = absent;
    dynamic $gender = arg(argv, 0);
    dynamic $earthlyBranch = arg(argv, 1);
    dynamic $soulIndex = arg(argv, 2);

    $yinyang = remainder(invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]), 2);
    $algorithm = get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "algorithm");
    $genderYinyang = <dynamic>["male", "female"];
    $sameYinyang =
        ($yinyang ==
        invoke($genderYinyang, "indexOf", <dynamic>[
          callFn(get($i18n_1, "kot"), <dynamic>[$gender]),
        ]));
    $tianshangIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(invoke(get($data_1, "PALACES"), "indexOf", <dynamic>["friendsPalace"]), $soulIndex),
    ]);
    $tianshiIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(invoke(get($data_1, "PALACES"), "indexOf", <dynamic>["healthPalace"]), $soulIndex),
    ]);
    if ((truth(($algorithm == "zhongzhou")) && !truth($sameYinyang))) {
      [
        ($_a = <dynamic>[$tianshangIndex, $tianshiIndex]),
        ($tianshiIndex = get($_a, keyOf(0))),
        ($tianshangIndex = get($_a, keyOf(1))),
      ].last;
    }
    return <String, dynamic>{"tianshangIndex": $tianshangIndex, "tianshiIndex": $tianshiIndex};
    return absent;
  };
  put($exports, "getTianshiTianshangIndex", $getTianshiTianshangIndex);
  $getNianjieIndex = (dynamic self, List argv) {
    dynamic $earthlyBranch = absent;
    dynamic $earthlyBranchName = arg(argv, 0);

    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    return callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "xu",
          "you",
          "shen",
          "wei",
          "woo",
          "si",
          "chen",
          "mao",
          "yin",
          "chou",
          "zi",
          "hai",
        ], keyOf(invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]))),
      ]),
    ]);
    return absent;
  };
  put($exports, "getNianjieIndex", $getNianjieIndex);
  $getMonthlyStarIndex = (dynamic self, List argv) {
    dynamic $monthIndex = absent;
    dynamic $jieshenIndex = absent;
    dynamic $tianyaoIndex = absent;
    dynamic $tianxingIndex = absent;
    dynamic $yinshaIndex = absent;
    dynamic $tianyueIndex = absent;
    dynamic $tianwuIndex = absent;
    dynamic $solarDate = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $fixLeap = arg(argv, 2);

    $monthIndex = callFn(get($utils_1, "fixLunarMonthIndex"), <dynamic>[$solarDate, $timeIndex, $fixLeap]);
    $jieshenIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "shen",
          "xu",
          "zi",
          "yin",
          "chen",
          "woo",
        ], keyOf(invoke(mathClass, "floor", <dynamic>[($monthIndex / 2)]))),
      ]),
    ]);
    $tianyaoIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["chou"]), $monthIndex),
    ]);
    $tianxingIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]), $monthIndex),
    ]);
    $yinshaIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>["yin", "zi", "xu", "shen", "woo", "chen"], keyOf(remainder($monthIndex, 6))),
      ]),
    ]);
    $tianyueIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>[
          "xu",
          "si",
          "chen",
          "yin",
          "wei",
          "mao",
          "hai",
          "wei",
          "yin",
          "woo",
          "xu",
          "yin",
        ], keyOf($monthIndex)),
      ]),
    ]);
    $tianwuIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
      callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[
        get(<dynamic>["si", "shen", "yin", "hai"], keyOf(remainder($monthIndex, 4))),
      ]),
    ]);
    return <String, dynamic>{
      "yuejieIndex": $jieshenIndex,
      "tianyaoIndex": $tianyaoIndex,
      "tianxingIndex": $tianxingIndex,
      "yinshaIndex": $yinshaIndex,
      "tianyueIndex": $tianyueIndex,
      "tianwuIndex": $tianwuIndex,
    };
    return absent;
  };
  put($exports, "getMonthlyStarIndex", $getMonthlyStarIndex);
  $getChangQuIndexByHeavenlyStem = (dynamic self, List argv) {
    dynamic $changIndex = absent;
    dynamic $quIndex = absent;
    dynamic $heavenlyStem = absent;
    dynamic $heavenlyStemName = arg(argv, 0);

    $changIndex = (-1);
    $quIndex = (-1);
    $heavenlyStem = callFn(get($i18n_1, "kot"), <dynamic>[$heavenlyStemName, "Heavenly"]);
    switch ($heavenlyStem) {
      case "jiaHeavenly":
        {
          ($changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["si"]),
          ]));
          ($quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]),
          ]));
          break;
        }
      case "yiHeavenly":
        {
          ($changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]),
          ]));
          ($quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["shen"]),
          ]));
          break;
        }
      case "bingHeavenly":
      case "wuHeavenly":
        {
          ($changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["shen"]),
          ]));
          ($quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]),
          ]));
          break;
        }
      case "dingHeavenly":
      case "jiHeavenly":
        {
          ($changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]),
          ]));
          ($quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["si"]),
          ]));
          break;
        }
      case "gengHeavenly":
        {
          ($changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["hai"]),
          ]));
          ($quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]),
          ]));
          break;
        }
      case "xinHeavenly":
        {
          ($changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["zi"]),
          ]));
          ($quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]),
          ]));
          break;
        }
      case "renHeavenly":
        {
          ($changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]),
          ]));
          ($quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["zi"]),
          ]));
          break;
        }
      case "guiHeavenly":
        {
          ($changIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]),
          ]));
          ($quIndex = callFn(get($utils_1, "fixIndex"), <dynamic>[
            callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["hai"]),
          ]));
          break;
        }
    }
    return <String, dynamic>{"changIndex": $changIndex, "quIndex": $quIndex};
    return absent;
  };
  put($exports, "getChangQuIndexByHeavenlyStem", $getChangQuIndexByHeavenlyStem);
  return $exports;
}
