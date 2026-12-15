// GENERATED from node_modules/iztro/lib/star/adjectiveStar.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v153_adjectiveStar_cache = <String, dynamic>{};
Map v153_adjectiveStar_load() {
  final $exports = v153_adjectiveStar_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_lite_1 = absent;
  dynamic $_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $FunctionalStar_1 = absent;
  dynamic $location_1 = absent;
  dynamic $astro_1 = absent;
  dynamic $date_1 = absent;
  dynamic $getAdjectiveStar = absent;

  put($exports, "getAdjectiveStar", absent);
  $lunar_lite_1 = v141_index_load();
  $_1 = v140_index_load();
  $i18n_1 = ziweiNames;
  $FunctionalStar_1 = callFn(defaultFn, <dynamic>[v149_FunctionalStar_load()]);
  $location_1 = v150_location_load();
  $astro_1 = v134_index_load();
  $date_1 = v142_date_load();
  $getAdjectiveStar = (dynamic self, List argv) {
    dynamic $fixLeap = absent;
    dynamic $_a = absent;
    dynamic $solarDate = absent;
    dynamic $timeIndex = absent;
    dynamic $algorithm = absent;
    dynamic $stars = absent;
    dynamic $yearly = absent;
    dynamic $yearlyIndex = absent;
    dynamic $monthlyIndex = absent;
    dynamic $dailyIndex = absent;
    dynamic $timelyIndex = absent;
    dynamic $_b = absent;
    dynamic $hongluanIndex = absent;
    dynamic $tianxiIndex = absent;
    dynamic $suiqian12 = absent;
    dynamic $param = arg(argv, 0);

    $fixLeap = get($param, "fixLeap");
    $_a = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[get($param, "solarDate"), get($param, "timeIndex")]);
    $solarDate = get($_a, "solarDate");
    $timeIndex = get($_a, "timeIndex");
    $algorithm = get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "algorithm");
    $stars = callFn(get($_1, "initStars"), <dynamic>[]);
    $yearly = get(
      callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
        $solarDate,
        $timeIndex,
        <String, dynamic>{"year": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "yearDivide")},
      ]),
      "yearly",
    );
    $yearlyIndex = callFn(get($location_1, "getYearlyStarIndex"), <dynamic>[$param]);
    $monthlyIndex = callFn(get($location_1, "getMonthlyStarIndex"), <dynamic>[$solarDate, $timeIndex, $fixLeap]);
    $dailyIndex = callFn(get($location_1, "getDailyStarIndex"), <dynamic>[$solarDate, $timeIndex, $fixLeap]);
    $timelyIndex = callFn(get($location_1, "getTimelyStarIndex"), <dynamic>[$timeIndex]);
    $_b = callFn(get($location_1, "getLuanXiIndex"), <dynamic>[get($yearly, keyOf(1))]);
    $hongluanIndex = get($_b, "hongluanIndex");
    $tianxiIndex = get($_b, "tianxiIndex");
    $suiqian12 = get(callFn(get($_1, "getYearly12"), <dynamic>[$solarDate]), "suiqian12");
    invoke(get($stars, keyOf($hongluanIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["hongluan"]),
          "type": "flower",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf($tianxiIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianxi"]),
          "type": "flower",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($monthlyIndex, "tianyaoIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianyao"]),
          "type": "flower",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "xianchiIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["xianchi"]),
          "type": "flower",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($monthlyIndex, "yuejieIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["jieshen"]),
          "type": "helper",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($dailyIndex, "santaiIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["santai"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($dailyIndex, "bazuoIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["bazuo"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($dailyIndex, "enguangIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["engguang"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($dailyIndex, "tianguiIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tiangui"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "longchiIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["longchi"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "fenggeIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["fengge"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tiancaiIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tiancai"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tianshouIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianshou"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($timelyIndex, "taifuIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["taifu"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($timelyIndex, "fenggaoIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["fenggao"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($monthlyIndex, "tianwuIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianwu"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "huagaiIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["huagai"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tianguanIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianguan"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tianfuIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianfu"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tianchuIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianchu"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($monthlyIndex, "tianyueIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianyue"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tiandeIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tiande"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "yuedeIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["yuede"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tiankongIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tiankong"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "xunkongIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["xunkong"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    if (truth(($algorithm != "zhongzhou"))) {
      invoke(get($stars, keyOf(get($yearlyIndex, "jieluIndex"))), "push", <dynamic>[
        construct(get($FunctionalStar_1, "default"), <dynamic>[
          <String, dynamic>{
            "name": callFn(get($i18n_1, "t"), <dynamic>["jielu"]),
            "type": "adjective",
            "scope": "origin",
          },
        ]),
      ]);
      invoke(get($stars, keyOf(get($yearlyIndex, "kongwangIndex"))), "push", <dynamic>[
        construct(get($FunctionalStar_1, "default"), <dynamic>[
          <String, dynamic>{
            "name": callFn(get($i18n_1, "t"), <dynamic>["kongwang"]),
            "type": "adjective",
            "scope": "origin",
          },
        ]),
      ]);
    } else {
      invoke(
        get(
          $stars,
          keyOf(
            invoke($suiqian12, "indexOf", <dynamic>[
              callFn(get($i18n_1, "t"), <dynamic>[
                callFn(get($i18n_1, "kot"), <dynamic>["longde"]),
              ]),
            ]),
          ),
        ),
        "push",
        <dynamic>[
          construct(get($FunctionalStar_1, "default"), <dynamic>[
            <String, dynamic>{
              "name": callFn(get($i18n_1, "t"), <dynamic>["longde"]),
              "type": "adjective",
              "scope": "origin",
            },
          ]),
        ],
      );
      invoke(get($stars, keyOf(get($yearlyIndex, "jiekongIndex"))), "push", <dynamic>[
        construct(get($FunctionalStar_1, "default"), <dynamic>[
          <String, dynamic>{
            "name": callFn(get($i18n_1, "t"), <dynamic>["jiekong"]),
            "type": "adjective",
            "scope": "origin",
          },
        ]),
      ]);
      invoke(get($stars, keyOf(get($yearlyIndex, "jieshaAdjIndex"))), "push", <dynamic>[
        construct(get($FunctionalStar_1, "default"), <dynamic>[
          <String, dynamic>{
            "name": callFn(get($i18n_1, "t"), <dynamic>["jieshaAdj"]),
            "type": "adjective",
            "scope": "origin",
          },
        ]),
      ]);
      invoke(get($stars, keyOf(get($yearlyIndex, "dahaoAdjIndex"))), "push", <dynamic>[
        construct(get($FunctionalStar_1, "default"), <dynamic>[
          <String, dynamic>{
            "name": callFn(get($i18n_1, "t"), <dynamic>["dahao"]),
            "type": "adjective",
            "scope": "origin",
          },
        ]),
      ]);
    }
    invoke(get($stars, keyOf(get($yearlyIndex, "guchenIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["guchen"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "guasuIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["guasu"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "feilianIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["feilian"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "posuiIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["posui"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($monthlyIndex, "tianxingIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianxing"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($monthlyIndex, "yinshaIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["yinsha"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tiankuIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianku"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tianxuIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianxu"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tianshiIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianshi"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "tianshangIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["tianshang"]),
          "type": "adjective",
          "scope": "origin",
        },
      ]),
    ]);
    invoke(get($stars, keyOf(get($yearlyIndex, "nianjieIndex"))), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{
          "name": callFn(get($i18n_1, "t"), <dynamic>["nianjie"]),
          "type": "helper",
          "scope": "origin",
        },
      ]),
    ]);
    return $stars;
    return absent;
  };
  put($exports, "getAdjectiveStar", $getAdjectiveStar);
  return $exports;
}
