// GENERATED from node_modules/iztro/lib/star/minorStar.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v152_minorStar_cache = <String, dynamic>{};
Map v152_minorStar_load() {
  final $exports = v152_minorStar_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_lite_1 = absent;
  dynamic $_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $FunctionalStar_1 = absent;
  dynamic $location_1 = absent;
  dynamic $astro_1 = absent;
  dynamic $date_1 = absent;
  dynamic $getMinorStar = absent;

  put($exports, "getMinorStar", absent);
  $lunar_lite_1 = v141_index_load();
  $_1 = v140_index_load();
  $i18n_1 = ziweiNames;
  $utils_1 = v135_index_load();
  $FunctionalStar_1 = callFn(defaultFn, <dynamic>[v149_FunctionalStar_load()]);
  $location_1 = v150_location_load();
  $astro_1 = v134_index_load();
  $date_1 = v142_date_load();
  $getMinorStar = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $solarDate = absent;
    dynamic $tIndex = absent;
    dynamic $stars = absent;
    dynamic $yearly = absent;
    dynamic $monthIndex = absent;
    dynamic $_b = absent;
    dynamic $zuoIndex = absent;
    dynamic $youIndex = absent;
    dynamic $_c = absent;
    dynamic $changIndex = absent;
    dynamic $quIndex = absent;
    dynamic $_d = absent;
    dynamic $kuiIndex = absent;
    dynamic $yueIndex = absent;
    dynamic $_e = absent;
    dynamic $huoIndex = absent;
    dynamic $lingIndex = absent;
    dynamic $_f = absent;
    dynamic $kongIndex = absent;
    dynamic $jieIndex = absent;
    dynamic $_g = absent;
    dynamic $luIndex = absent;
    dynamic $yangIndex = absent;
    dynamic $tuoIndex = absent;
    dynamic $maIndex = absent;
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $fixLeap = arg(argv, 2);

    $_a = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[$solarDateStr, $timeIndex]);
    $solarDate = get($_a, "solarDate");
    $tIndex = get($_a, "timeIndex");
    $stars = callFn(get($_1, "initStars"), <dynamic>[]);
    $yearly = get(
      callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
        $solarDate,
        $tIndex,
        <String, dynamic>{"year": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "yearDivide")},
      ]),
      "yearly",
    );
    $monthIndex = callFn(get($utils_1, "fixLunarMonthIndex"), <dynamic>[$solarDate, $tIndex, $fixLeap]);
    $_b = callFn(get($location_1, "getZuoYouIndex"), <dynamic>[plus($monthIndex, 1)]);
    $zuoIndex = get($_b, "zuoIndex");
    $youIndex = get($_b, "youIndex");
    $_c = callFn(get($location_1, "getChangQuIndex"), <dynamic>[$tIndex]);
    $changIndex = get($_c, "changIndex");
    $quIndex = get($_c, "quIndex");
    $_d = callFn(get($location_1, "getKuiYueIndex"), <dynamic>[get($yearly, keyOf(0))]);
    $kuiIndex = get($_d, "kuiIndex");
    $yueIndex = get($_d, "yueIndex");
    $_e = callFn(get($location_1, "getHuoLingIndex"), <dynamic>[get($yearly, keyOf(1)), $tIndex]);
    $huoIndex = get($_e, "huoIndex");
    $lingIndex = get($_e, "lingIndex");
    $_f = callFn(get($location_1, "getKongJieIndex"), <dynamic>[$tIndex]);
    $kongIndex = get($_f, "kongIndex");
    $jieIndex = get($_f, "jieIndex");
    $_g = callFn(get($location_1, "getLuYangTuoMaIndex"), <dynamic>[get($yearly, keyOf(0)), get($yearly, keyOf(1))]);
    $luIndex = get($_g, "luIndex");
    $yangIndex = get($_g, "yangIndex");
    $tuoIndex = get($_g, "tuoIndex");
    $maIndex = get($_g, "maIndex");
    invoke(get($stars, keyOf($zuoIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["zuofuMin"]),
          "type": "soft",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["左辅", $zuoIndex]),
          "mutagen": callFn(get($utils_1, "getMutagen"), <dynamic>["左辅", get($yearly, keyOf(0))]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($youIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["youbiMin"]),
          "type": "soft",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["右弼", $youIndex]),
          "mutagen": callFn(get($utils_1, "getMutagen"), <dynamic>["右弼", get($yearly, keyOf(0))]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($changIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["wenchangMin"]),
          "type": "soft",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["文昌", $changIndex]),
          "mutagen": callFn(get($utils_1, "getMutagen"), <dynamic>["文昌", get($yearly, keyOf(0))]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($quIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["wenquMin"]),
          "type": "soft",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["文曲", $quIndex]),
          "mutagen": callFn(get($utils_1, "getMutagen"), <dynamic>["文曲", get($yearly, keyOf(0))]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($kuiIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tiankuiMin"]),
          "type": "soft",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["天魁", $kuiIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($yueIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianyueMin"]),
          "type": "soft",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["天钺", $yueIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($luIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["lucunMin"]),
          "type": "lucun",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["禄存", $luIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($maIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianmaMin"]),
          "type": "tianma",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["天马", $maIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($kongIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["dikongMin"]),
          "type": "tough",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["地空", $kongIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($jieIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["dijieMin"]),
          "type": "tough",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["地劫", $jieIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($huoIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["huoxingMin"]),
          "type": "tough",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["火星", $huoIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($lingIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["lingxingMin"]),
          "type": "tough",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["铃星", $lingIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($yangIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["qingyangMin"]),
          "type": "tough",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["擎羊", $yangIndex]),
        },
      ]),
    ]);
    invoke(get($stars, keyOf($tuoIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tuoluoMin"]),
          "type": "tough",
          "scope": "origin",
          "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>["陀罗", $tuoIndex]),
        },
      ]),
    ]);
    return $stars;
    return absent;
  };
  put($exports, "getMinorStar", $getMinorStar);
  return $exports;
}
