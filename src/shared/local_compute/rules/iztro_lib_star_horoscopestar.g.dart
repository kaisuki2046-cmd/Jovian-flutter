// GENERATED from node_modules/iztro/lib/star/horoscopeStar.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v155_horoscopeStar_cache = <String, dynamic>{};
Map v155_horoscopeStar_load() {
  final $exports = v155_horoscopeStar_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $FunctionalStar_1 = absent;
  dynamic $location_1 = absent;
  dynamic $getHoroscopeStar = absent;

  put($exports, "getHoroscopeStar", absent);
  $_1 = v140_index_load();
  $i18n_1 = ziweiNames;
  $FunctionalStar_1 = callFn(defaultFn, <dynamic>[v149_FunctionalStar_load()]);
  $location_1 = v150_location_load();
  $getHoroscopeStar = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $kuiIndex = absent;
    dynamic $yueIndex = absent;
    dynamic $_b = absent;
    dynamic $changIndex = absent;
    dynamic $quIndex = absent;
    dynamic $_c = absent;
    dynamic $luIndex = absent;
    dynamic $yangIndex = absent;
    dynamic $tuoIndex = absent;
    dynamic $maIndex = absent;
    dynamic $_d = absent;
    dynamic $hongluanIndex = absent;
    dynamic $tianxiIndex = absent;
    dynamic $stars = absent;
    dynamic $trans = absent;
    dynamic $nianjieIndex = absent;
    dynamic $heavenlyStem = arg(argv, 0);
    dynamic $earthlyBranch = arg(argv, 1);
    dynamic $scope = arg(argv, 2);

    $_a = callFn(get($location_1, "getKuiYueIndex"), <dynamic>[$heavenlyStem]);
    $kuiIndex = get($_a, "kuiIndex");
    $yueIndex = get($_a, "yueIndex");
    $_b = callFn(get($location_1, "getChangQuIndexByHeavenlyStem"), <dynamic>[$heavenlyStem]);
    $changIndex = get($_b, "changIndex");
    $quIndex = get($_b, "quIndex");
    $_c = callFn(get($location_1, "getLuYangTuoMaIndex"), <dynamic>[$heavenlyStem, $earthlyBranch]);
    $luIndex = get($_c, "luIndex");
    $yangIndex = get($_c, "yangIndex");
    $tuoIndex = get($_c, "tuoIndex");
    $maIndex = get($_c, "maIndex");
    $_d = callFn(get($location_1, "getLuanXiIndex"), <dynamic>[$earthlyBranch]);
    $hongluanIndex = get($_d, "hongluanIndex");
    $tianxiIndex = get($_d, "tianxiIndex");
    $stars = callFn(get($_1, "initStars"), <dynamic>[]);
    $trans = <String, dynamic>{
      "origin": <String, dynamic>{
        "tiankui": callFn(get($i18n_1, "t"), <dynamic>["tiankuiMin"]),
        "tianyue": callFn(get($i18n_1, "t"), <dynamic>["tianyueMin"]),
        "wenchang": callFn(get($i18n_1, "t"), <dynamic>["wenchangMin"]),
        "wenqu": callFn(get($i18n_1, "t"), <dynamic>["wenquMin"]),
        "lucun": callFn(get($i18n_1, "t"), <dynamic>["lucunMin"]),
        "qingyang": callFn(get($i18n_1, "t"), <dynamic>["qingyangMin"]),
        "tuoluo": callFn(get($i18n_1, "t"), <dynamic>["tuoluoMin"]),
        "tianma": callFn(get($i18n_1, "t"), <dynamic>["tianmaMin"]),
        "hongluan": callFn(get($i18n_1, "t"), <dynamic>["hongluanMin"]),
        "tianxi": callFn(get($i18n_1, "t"), <dynamic>["tianxi"]),
      },
      "decadal": <String, dynamic>{
        "tiankui": callFn(get($i18n_1, "t"), <dynamic>["yunkui"]),
        "tianyue": callFn(get($i18n_1, "t"), <dynamic>["yunyue"]),
        "wenchang": callFn(get($i18n_1, "t"), <dynamic>["yunchang"]),
        "wenqu": callFn(get($i18n_1, "t"), <dynamic>["yunqu"]),
        "lucun": callFn(get($i18n_1, "t"), <dynamic>["yunlu"]),
        "qingyang": callFn(get($i18n_1, "t"), <dynamic>["yunyang"]),
        "tuoluo": callFn(get($i18n_1, "t"), <dynamic>["yuntuo"]),
        "tianma": callFn(get($i18n_1, "t"), <dynamic>["yunma"]),
        "hongluan": callFn(get($i18n_1, "t"), <dynamic>["yunluan"]),
        "tianxi": callFn(get($i18n_1, "t"), <dynamic>["yunxi"]),
      },
      "yearly": <String, dynamic>{
        "tiankui": callFn(get($i18n_1, "t"), <dynamic>["liukui"]),
        "tianyue": callFn(get($i18n_1, "t"), <dynamic>["liuyue"]),
        "wenchang": callFn(get($i18n_1, "t"), <dynamic>["liuchang"]),
        "wenqu": callFn(get($i18n_1, "t"), <dynamic>["liuqu"]),
        "lucun": callFn(get($i18n_1, "t"), <dynamic>["liulu"]),
        "qingyang": callFn(get($i18n_1, "t"), <dynamic>["liuyang"]),
        "tuoluo": callFn(get($i18n_1, "t"), <dynamic>["liutuo"]),
        "tianma": callFn(get($i18n_1, "t"), <dynamic>["liuma"]),
        "hongluan": callFn(get($i18n_1, "t"), <dynamic>["liuluan"]),
        "tianxi": callFn(get($i18n_1, "t"), <dynamic>["liuxi"]),
      },
      "monthly": <String, dynamic>{
        "tiankui": callFn(get($i18n_1, "t"), <dynamic>["yuekui"]),
        "tianyue": callFn(get($i18n_1, "t"), <dynamic>["yueyue"]),
        "wenchang": callFn(get($i18n_1, "t"), <dynamic>["yuechang"]),
        "wenqu": callFn(get($i18n_1, "t"), <dynamic>["yuequ"]),
        "lucun": callFn(get($i18n_1, "t"), <dynamic>["yuelu"]),
        "qingyang": callFn(get($i18n_1, "t"), <dynamic>["yueyang"]),
        "tuoluo": callFn(get($i18n_1, "t"), <dynamic>["yuetuo"]),
        "tianma": callFn(get($i18n_1, "t"), <dynamic>["yuema"]),
        "hongluan": callFn(get($i18n_1, "t"), <dynamic>["yueluan"]),
        "tianxi": callFn(get($i18n_1, "t"), <dynamic>["yuexi"]),
      },
      "daily": <String, dynamic>{
        "tiankui": callFn(get($i18n_1, "t"), <dynamic>["rikui"]),
        "tianyue": callFn(get($i18n_1, "t"), <dynamic>["riyue"]),
        "wenchang": callFn(get($i18n_1, "t"), <dynamic>["richang"]),
        "wenqu": callFn(get($i18n_1, "t"), <dynamic>["riqu"]),
        "lucun": callFn(get($i18n_1, "t"), <dynamic>["rilu"]),
        "qingyang": callFn(get($i18n_1, "t"), <dynamic>["riyang"]),
        "tuoluo": callFn(get($i18n_1, "t"), <dynamic>["rituo"]),
        "tianma": callFn(get($i18n_1, "t"), <dynamic>["rima"]),
        "hongluan": callFn(get($i18n_1, "t"), <dynamic>["riluan"]),
        "tianxi": callFn(get($i18n_1, "t"), <dynamic>["rixi"]),
      },
      "hourly": <String, dynamic>{
        "tiankui": callFn(get($i18n_1, "t"), <dynamic>["shikui"]),
        "tianyue": callFn(get($i18n_1, "t"), <dynamic>["shiyue"]),
        "wenchang": callFn(get($i18n_1, "t"), <dynamic>["shichang"]),
        "wenqu": callFn(get($i18n_1, "t"), <dynamic>["shiqu"]),
        "lucun": callFn(get($i18n_1, "t"), <dynamic>["shilu"]),
        "qingyang": callFn(get($i18n_1, "t"), <dynamic>["shiyang"]),
        "tuoluo": callFn(get($i18n_1, "t"), <dynamic>["shituo"]),
        "tianma": callFn(get($i18n_1, "t"), <dynamic>["shima"]),
        "hongluan": callFn(get($i18n_1, "t"), <dynamic>["shiluan"]),
        "tianxi": callFn(get($i18n_1, "t"), <dynamic>["shixi"]),
      },
    };
    if (truth(($scope == "yearly"))) {
      $nianjieIndex = callFn(get($location_1, "getNianjieIndex"), <dynamic>[$earthlyBranch]);
      invoke(get($stars, keyOf($nianjieIndex)), "push", <dynamic>[
        construct(get($FunctionalStar_1, "default"), <dynamic>[
          <String, dynamic>{
            "name": callFn(get($i18n_1, "t"), <dynamic>["nianjie"]),
            "type": "helper",
            "scope": "yearly",
          },
        ]),
      ]);
    }
    invoke(get($stars, keyOf($kuiIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "tiankui"), "type": "soft", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($yueIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "tianyue"), "type": "soft", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($changIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "wenchang"), "type": "soft", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($quIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "wenqu"), "type": "soft", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($luIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "lucun"), "type": "lucun", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($yangIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "qingyang"), "type": "tough", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($tuoIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "tuoluo"), "type": "tough", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($maIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "tianma"), "type": "tianma", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($hongluanIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "hongluan"), "type": "flower", "scope": $scope},
      ]),
    ]);
    invoke(get($stars, keyOf($tianxiIndex)), "push", <dynamic>[
      construct(get($FunctionalStar_1, "default"), <dynamic>[
        <String, dynamic>{"name": get(get($trans, keyOf($scope)), "tianxi"), "type": "flower", "scope": $scope},
      ]),
    ]);
    return $stars;
    return absent;
  };
  put($exports, "getHoroscopeStar", $getHoroscopeStar);
  return $exports;
}
