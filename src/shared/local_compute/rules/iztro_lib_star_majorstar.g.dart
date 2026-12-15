// GENERATED from node_modules/iztro/lib/star/majorStar.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v151_majorStar_cache = <String, dynamic>{};
Map v151_majorStar_load() {
  final $exports = v151_majorStar_cache;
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
  dynamic $getMajorStar = absent;

  put($exports, "getMajorStar", absent);
  $lunar_lite_1 = v141_index_load();
  $_1 = v140_index_load();
  $i18n_1 = ziweiNames;
  $utils_1 = v135_index_load();
  $FunctionalStar_1 = callFn(defaultFn, <dynamic>[v149_FunctionalStar_load()]);
  $location_1 = v150_location_load();
  $astro_1 = v134_index_load();
  $date_1 = v142_date_load();
  $getMajorStar = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $solarDate = absent;
    dynamic $timeIndex = absent;
    dynamic $_b = absent;
    dynamic $ziweiIndex = absent;
    dynamic $tianfuIndex = absent;
    dynamic $yearly = absent;
    dynamic $stars = absent;
    dynamic $ziweiGroup = absent;
    dynamic $tianfuGroup = absent;
    dynamic $param = arg(argv, 0);

    $_a = callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[get($param, "solarDate"), get($param, "timeIndex")]);
    $solarDate = get($_a, "solarDate");
    $timeIndex = get($_a, "timeIndex");
    $_b = callFn(get($location_1, "getStartIndex"), <dynamic>[
      callFn(assignFn, <dynamic>[
        callFn(assignFn, <dynamic>[<String, dynamic>{}, $param]),
        <String, dynamic>{"solarDate": $solarDate, "timeIndex": $timeIndex},
      ]),
    ]);
    $ziweiIndex = get($_b, "ziweiIndex");
    $tianfuIndex = get($_b, "tianfuIndex");
    $yearly = get(
      callFn(get($lunar_lite_1, "getHeavenlyStemAndEarthlyBranchBySolarDate"), <dynamic>[
        $solarDate,
        $timeIndex,
        <String, dynamic>{"year": get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "yearDivide")},
      ]),
      "yearly",
    );
    $stars = callFn(get($_1, "initStars"), <dynamic>[]);
    $ziweiGroup = <dynamic>["ziweiMaj", "tianjiMaj", "", "taiyangMaj", "wuquMaj", "tiantongMaj", "", "", "lianzhenMaj"];
    $tianfuGroup = <dynamic>[
      "tianfuMaj",
      "taiyinMaj",
      "tanlangMaj",
      "jumenMaj",
      "tianxiangMaj",
      "tianliangMaj",
      "qishaMaj",
      "",
      "",
      "",
      "pojunMaj",
    ];
    invoke($ziweiGroup, "forEach", <dynamic>[
      (dynamic self, List argv) {
        dynamic $s = arg(argv, 0);
        dynamic $i = arg(argv, 1);

        if (truth(($s != ""))) {
          invoke(
            get($stars, keyOf(callFn(get($utils_1, "fixIndex"), <dynamic>[($ziweiIndex - $i)]))),
            "push",
            <dynamic>[
              construct(get($FunctionalStar_1, "default"), <dynamic>[
                <String, dynamic>{
                  "name": callFn(get($i18n_1, "t"), <dynamic>[$s]),
                  "type": "major",
                  "scope": "origin",
                  "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>[
                    callFn(get($i18n_1, "t"), <dynamic>[$s]),
                    callFn(get($utils_1, "fixIndex"), <dynamic>[($ziweiIndex - $i)]),
                  ]),
                  "mutagen": callFn(get($utils_1, "getMutagen"), <dynamic>[
                    callFn(get($i18n_1, "t"), <dynamic>[$s]),
                    get($yearly, keyOf(0)),
                  ]),
                },
              ]),
            ],
          );
        }
        return absent;
      },
    ]);
    invoke($tianfuGroup, "forEach", <dynamic>[
      (dynamic self, List argv) {
        dynamic $s = arg(argv, 0);
        dynamic $i = arg(argv, 1);

        if (truth(($s != ""))) {
          invoke(
            get($stars, keyOf(callFn(get($utils_1, "fixIndex"), <dynamic>[plus($tianfuIndex, $i)]))),
            "push",
            <dynamic>[
              construct(get($FunctionalStar_1, "default"), <dynamic>[
                <String, dynamic>{
                  "name": callFn(get($i18n_1, "t"), <dynamic>[$s]),
                  "type": "major",
                  "scope": "origin",
                  "brightness": callFn(get($utils_1, "getBrightness"), <dynamic>[
                    callFn(get($i18n_1, "t"), <dynamic>[$s]),
                    callFn(get($utils_1, "fixIndex"), <dynamic>[plus($tianfuIndex, $i)]),
                  ]),
                  "mutagen": callFn(get($utils_1, "getMutagen"), <dynamic>[
                    callFn(get($i18n_1, "t"), <dynamic>[$s]),
                    get($yearly, keyOf(0)),
                  ]),
                },
              ]),
            ],
          );
        }
        return absent;
      },
    ]);
    return $stars;
    return absent;
  };
  put($exports, "getMajorStar", $getMajorStar);
  return $exports;
}
