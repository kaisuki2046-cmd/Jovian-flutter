// GENERATED from node_modules/iztro/lib/star/decorativeStar.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v154_decorativeStar_cache = <String, dynamic>{};
Map v154_decorativeStar_load() {
  final $exports = v154_decorativeStar_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $lunar_lite_1 = absent;
  dynamic $astro_1 = absent;
  dynamic $data_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $utils_1 = absent;
  dynamic $location_1 = absent;
  dynamic $date_1 = absent;
  dynamic $getChangesheng12StartIndex = absent;
  dynamic $getchangsheng12 = absent;
  dynamic $getBoShi12 = absent;
  dynamic $getJiangqian12StartIndex = absent;
  dynamic $getYearly12 = absent;

  put(
    $exports,
    "getYearly12",
    put(
      $exports,
      "getJiangqian12StartIndex",
      put(
        $exports,
        "getBoShi12",
        put($exports, "getchangsheng12", put($exports, "getChangesheng12StartIndex", absent)),
      ),
    ),
  );
  $lunar_lite_1 = v141_index_load();
  $astro_1 = v134_index_load();
  $data_1 = ziweiTables;
  $i18n_1 = ziweiNames;
  $utils_1 = v135_index_load();
  $location_1 = v150_location_load();
  $date_1 = v142_date_load();
  $getChangesheng12StartIndex = (dynamic self, List argv) {
    dynamic $fiveElementClass = absent;
    dynamic $startIdx = absent;
    dynamic $fiveElementClassName = arg(argv, 0);

    $fiveElementClass = callFn(get($i18n_1, "kot"), <dynamic>[$fiveElementClassName]);
    $startIdx = 0;
    switch (get(get($data_1, "FiveElementsClass"), keyOf($fiveElementClass))) {
      case 2:
        {
          {
            ($startIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["shen"]));
            break;
          }
        }
      case 3:
        {
          {
            ($startIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["hai"]));
            break;
          }
        }
      case 4:
        {
          {
            ($startIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["si"]));
            break;
          }
        }
      case 5:
        {
          {
            ($startIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["shen"]));
            break;
          }
        }
      case 6:
        {
          {
            ($startIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["yin"]));
            break;
          }
        }
    }
    return $startIdx;
    return absent;
  };
  put($exports, "getChangesheng12StartIndex", $getChangesheng12StartIndex);
  $getchangsheng12 = (dynamic self, List argv) {
    dynamic $gender = absent;
    dynamic $solarDate = absent;
    dynamic $changsheng12 = absent;
    dynamic $genderKey = absent;
    dynamic $yearly = absent;
    dynamic $earthlyBranchNameOfYear = absent;
    dynamic $earthlyBranchOfYear = absent;
    dynamic $_a = absent;
    dynamic $heavenlyStemOfSoul = absent;
    dynamic $earthlyBranchOfSoul = absent;
    dynamic $fiveElementClass = absent;
    dynamic $stars = absent;
    dynamic $startIdx = absent;
    dynamic $i = absent;
    dynamic $idx = absent;
    dynamic $param = arg(argv, 0);

    $gender = get($param, "gender");
    $solarDate = get(
      callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[get($param, "solarDate"), get($param, "timeIndex")]),
      "solarDate",
    );
    $changsheng12 = <dynamic>[];
    $genderKey = callFn(get($i18n_1, "kot"), <dynamic>[$gender]);
    $yearly = get(
      callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
        $solarDate,
        0,
        <String, dynamic>{"year": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "yearDivide")},
      ]),
      "yearly",
    );
    $earthlyBranchNameOfYear = get($yearly, keyOf(1));
    $earthlyBranchOfYear = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchNameOfYear, "Earthly"]);
    $_a = callFn(get($astro_1, "getSoulAndBody"), <dynamic>[$param]);
    $heavenlyStemOfSoul = get($_a, "heavenlyStemOfSoul");
    $earthlyBranchOfSoul = get($_a, "earthlyBranchOfSoul");
    $fiveElementClass = callFn(get($astro_1, "getFiveElementsClass"), <dynamic>[
      $heavenlyStemOfSoul,
      $earthlyBranchOfSoul,
    ]);
    $stars = <dynamic>[
      "changsheng",
      "muyu",
      "guandai",
      "linguan",
      "diwang",
      "shuai",
      "bing",
      "si",
      "mu",
      "jue",
      "tai",
      "yang",
    ];
    $startIdx = callFn(get($exports, "getChangesheng12StartIndex"), <dynamic>[$fiveElementClass]);
    {
      $i = 0;
      for (; truth(relation($i, "<", get($stars, "length"))); ($i++)) {
        $idx = 0;
        if (truth(
          (get(get($data_1, "GENDER"), keyOf($genderKey)) ==
              get(get(get($data_1, "earthlyBranches"), keyOf($earthlyBranchOfYear)), "yinYang")),
        )) {
          ($idx = callFn(get($utils_1, "fixIndex"), <dynamic>[plus($i, $startIdx)]));
        } else {
          ($idx = callFn(get($utils_1, "fixIndex"), <dynamic>[($startIdx - $i)]));
        }
        put($changsheng12, keyOf($idx), callFn(get($i18n_1, "t"), <dynamic>[get($stars, keyOf($i))]));
      }
    }
    return $changsheng12;
    return absent;
  };
  put($exports, "getchangsheng12", $getchangsheng12);
  $getBoShi12 = (dynamic self, List argv) {
    dynamic $genderKey = absent;
    dynamic $yearly = absent;
    dynamic $heavenlyStemNameOfYear = absent;
    dynamic $earthlyBranchNameOfYear = absent;
    dynamic $earthlyBranchOfYear = absent;
    dynamic $stars = absent;
    dynamic $luIndex = absent;
    dynamic $boshi12 = absent;
    dynamic $i = absent;
    dynamic $idx = absent;
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $gender = arg(argv, 1);

    $genderKey = callFn(get($i18n_1, "kot"), <dynamic>[$gender]);
    $yearly = get(
      callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
        $solarDateStr,
        0,
        <String, dynamic>{"year": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "yearDivide")},
      ]),
      "yearly",
    );
    $heavenlyStemNameOfYear = get($yearly, keyOf(0));
    $earthlyBranchNameOfYear = get($yearly, keyOf(1));
    $earthlyBranchOfYear = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchNameOfYear, "Earthly"]);
    $stars = <dynamic>[
      "boshi",
      "lishi",
      "qinglong",
      "xiaohao",
      "jiangjun",
      "zhoushu",
      "faylian",
      "xishen",
      "bingfu",
      "dahao",
      "fubing",
      "guanfu",
    ];
    $luIndex = get(
      callFn(get($location_1, "getLuYangTuoMaIndex"), <dynamic>[$heavenlyStemNameOfYear, $earthlyBranchNameOfYear]),
      "luIndex",
    );
    $boshi12 = <dynamic>[];
    {
      $i = 0;
      for (; truth(relation($i, "<", get($stars, "length"))); ($i++)) {
        $idx = callFn(get($utils_1, "fixIndex"), <dynamic>[
          (truth(
                (get(get($data_1, "GENDER"), keyOf($genderKey)) ==
                    get(get(get($data_1, "earthlyBranches"), keyOf($earthlyBranchOfYear)), "yinYang")),
              )
              ? plus($luIndex, $i)
              : ($luIndex - $i)),
        ]);
        put($boshi12, keyOf($idx), callFn(get($i18n_1, "t"), <dynamic>[get($stars, keyOf($i))]));
      }
    }
    return $boshi12;
    return absent;
  };
  put($exports, "getBoShi12", $getBoShi12);
  $getJiangqian12StartIndex = (dynamic self, List argv) {
    dynamic $jqStartIdx = absent;
    dynamic $earthlyBranchOfYear = absent;
    dynamic $earthlyBranchName = arg(argv, 0);

    $jqStartIdx = (-1);
    $earthlyBranchOfYear = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    if (truth(invoke(<dynamic>["yinEarthly", "wuEarthly", "xuEarthly"], "includes", <dynamic>[$earthlyBranchOfYear]))) {
      ($jqStartIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["woo"]));
    } else {
      if (truth(
        invoke(<dynamic>["shenEarthly", "ziEarthly", "chenEarthly"], "includes", <dynamic>[$earthlyBranchOfYear]),
      )) {
        ($jqStartIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["zi"]));
      } else {
        if (truth(
          invoke(<dynamic>["siEarthly", "youEarthly", "chouEarthly"], "includes", <dynamic>[$earthlyBranchOfYear]),
        )) {
          ($jqStartIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["you"]));
        } else {
          if (truth(
            invoke(<dynamic>["haiEarthly", "maoEarthly", "weiEarthly"], "includes", <dynamic>[$earthlyBranchOfYear]),
          )) {
            ($jqStartIdx = callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>["mao"]));
          }
        }
      }
    }
    return callFn(get($utils_1, "fixIndex"), <dynamic>[$jqStartIdx]);
    return absent;
  };
  put($exports, "getJiangqian12StartIndex", $getJiangqian12StartIndex);
  $getYearly12 = (dynamic self, List argv) {
    dynamic $jiangqian12 = absent;
    dynamic $suiqian12 = absent;
    dynamic $algorithm = absent;
    dynamic $yearly = absent;
    dynamic $ts12shen = absent;
    dynamic $i = absent;
    dynamic $idx = absent;
    dynamic $jq12shen = absent;
    dynamic $jiangqian12StartIndex = absent;
    dynamic $solarDateStr = arg(argv, 0);

    $jiangqian12 = <dynamic>[];
    $suiqian12 = <dynamic>[];
    $algorithm = get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "algorithm");
    $yearly = get(
      callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
        $solarDateStr,
        0,
        <String, dynamic>{"year": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "horoscopeDivide")},
      ]),
      "yearly",
    );
    $ts12shen = (truth(($algorithm == "zhongzhou"))
        ? <dynamic>[
            "suijian",
            "huiqi",
            "sangmen",
            "guansuo",
            "gwanfu",
            "xiaohao",
            "suipo",
            "longde",
            "baihu",
            "tiande",
            "diaoke",
            "bingfu",
          ]
        : <dynamic>[
            "suijian",
            "huiqi",
            "sangmen",
            "guansuo",
            "gwanfu",
            "xiaohao",
            "dahao",
            "longde",
            "baihu",
            "tiande",
            "diaoke",
            "bingfu",
          ]);
    {
      $i = 0;
      for (; truth(relation($i, "<", get($ts12shen, "length"))); ($i++)) {
        $idx = callFn(get($utils_1, "fixIndex"), <dynamic>[
          plus(callFn(get($utils_1, "fixEarthlyBranchIndex"), <dynamic>[get($yearly, keyOf(1))]), $i),
        ]);
        put($suiqian12, keyOf($idx), callFn(get($i18n_1, "t"), <dynamic>[get($ts12shen, keyOf($i))]));
      }
    }
    $jq12shen = <dynamic>[
      "jiangxing",
      "panan",
      "suiyi",
      "xiishen",
      "huagai",
      "jiesha",
      "zhaisha",
      "tiansha",
      "zhibei",
      "xianchi",
      "yuesha",
      "wangshen",
    ];
    $jiangqian12StartIndex = callFn(get($exports, "getJiangqian12StartIndex"), <dynamic>[get($yearly, keyOf(1))]);
    {
      $i = 0;
      for (; truth(relation($i, "<", get($jq12shen, "length"))); ($i++)) {
        $idx = callFn(get($utils_1, "fixIndex"), <dynamic>[plus($jiangqian12StartIndex, $i)]);
        put($jiangqian12, keyOf($idx), callFn(get($i18n_1, "t"), <dynamic>[get($jq12shen, keyOf($i))]));
      }
    }
    return <String, dynamic>{"suiqian12": $suiqian12, "jiangqian12": $jiangqian12};
    return absent;
  };
  put($exports, "getYearly12", $getYearly12);
  return $exports;
}
