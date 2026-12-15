// GENERATED from node_modules/iztro/lib/utils/index.js by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../engine.dart';

final v135_index_cache = <String, dynamic>{};
Map v135_index_load() {
  final $exports = v135_index_cache;
  if ($exports.isNotEmpty) return $exports;
  $exports["__esModule"] = true;
  dynamic $data_1 = absent;
  dynamic $star_1 = absent;
  dynamic $i18n_1 = absent;
  dynamic $lunar_lite_1 = absent;
  dynamic $astro_1 = absent;
  dynamic $date_1 = absent;
  dynamic $getTargetMutagens = absent;
  dynamic $fixIndex = absent;
  dynamic $earthlyBranchIndexToPalaceIndex = absent;
  dynamic $getBrightness = absent;
  dynamic $getMutagen = absent;
  dynamic $getMutagensByHeavenlyStem = absent;
  dynamic $fixEarthlyBranchIndex = absent;
  dynamic $fixLunarMonthIndex = absent;
  dynamic $fixLunarDayIndex = absent;
  dynamic $mergeStars = absent;
  dynamic $timeToIndex = absent;
  dynamic $getAgeIndex = absent;
  dynamic $translateChineseDate = absent;

  put(
    $exports,
    "translateChineseDate",
    put(
      $exports,
      "getAgeIndex",
      put(
        $exports,
        "timeToIndex",
        put(
          $exports,
          "mergeStars",
          put(
            $exports,
            "fixLunarDayIndex",
            put(
              $exports,
              "fixLunarMonthIndex",
              put(
                $exports,
                "fixEarthlyBranchIndex",
                put(
                  $exports,
                  "getMutagensByHeavenlyStem",
                  put(
                    $exports,
                    "getMutagen",
                    put(
                      $exports,
                      "getBrightness",
                      put($exports, "earthlyBranchIndexToPalaceIndex", put($exports, "fixIndex", absent)),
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
  $data_1 = ziweiTables;
  $star_1 = v140_index_load();
  $i18n_1 = ziweiNames;
  $lunar_lite_1 = v141_index_load();
  $astro_1 = v134_index_load();
  $date_1 = v142_date_load();
  $getTargetMutagens = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $_b = absent;
    dynamic $mutagens = absent;
    dynamic $result = absent;
    dynamic $heavenlyStem = arg(argv, 0);

    $mutagens = get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "mutagens");

    if ((truth($mutagens) && truth(get($mutagens, keyOf($heavenlyStem))))) {
      ($result = ((truth((($_a = get($mutagens, keyOf($heavenlyStem))) != null)) && truth(($_a != absent)))
          ? $_a
          : <dynamic>[]));
    } else {
      ($result =
          ((truth((($_b = get(get(get($data_1, "heavenlyStems"), keyOf($heavenlyStem)), "mutagen")) != null)) &&
              truth(($_b != absent)))
          ? $_b
          : <dynamic>[]));
    }
    return $result;
    return absent;
  };
  $fixIndex = (dynamic self, List argv) {
    dynamic $res = absent;
    dynamic $index = arg(argv, 0);
    dynamic $max = arg(argv, 1);

    if (truth(($max == absent))) {
      ($max = 12);
    }
    if (truth(relation($index, "<", 0))) {
      return callFn(get($exports, "fixIndex"), <dynamic>[plus($index, $max), $max]);
    }
    if (truth(relation($index, ">", ($max - 1)))) {
      return callFn(get($exports, "fixIndex"), <dynamic>[($index - $max), $max]);
    }
    $res = (truth(((1 / $index) == (-double.infinity))) ? 0 : $index);
    return $res;
    return absent;
  };
  put($exports, "fixIndex", $fixIndex);
  $earthlyBranchIndexToPalaceIndex = (dynamic self, List argv) {
    dynamic $earthlyBranch = absent;
    dynamic $yin = absent;
    dynamic $earthlyBranchName = arg(argv, 0);

    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    $yin = callFn(get($i18n_1, "kot"), <dynamic>["yinEarthly", "Earthly"]);
    return callFn(get($exports, "fixIndex"), <dynamic>[
      (invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]) -
          invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$yin])),
    ]);
    return absent;
  };
  put($exports, "earthlyBranchIndexToPalaceIndex", $earthlyBranchIndexToPalaceIndex);
  $getBrightness = (dynamic self, List argv) {
    dynamic $_a = absent;
    dynamic $star = absent;
    dynamic $brightness = absent;
    dynamic $targetBrightness = absent;
    dynamic $starName = arg(argv, 0);
    dynamic $index = arg(argv, 1);

    $star = callFn(get($i18n_1, "kot"), <dynamic>[$starName]);
    $brightness = get(callFn(get($astro_1, "getConfig"), <dynamic>[]), "brightness");
    $targetBrightness = (truth(get($brightness, keyOf($star)))
        ? get($brightness, keyOf($star))
        : ((truth((($_a = get(get($data_1, "STARS_INFO"), keyOf($star))) == null)) || truth(($_a == absent)))
              ? absent
              : get($_a, "brightness")));
    if (!truth($targetBrightness)) {
      return "";
    }
    return callFn(get($i18n_1, "t"), <dynamic>[
      get($targetBrightness, keyOf(callFn(get($exports, "fixIndex"), <dynamic>[$index]))),
    ]);
    return absent;
  };
  put($exports, "getBrightness", $getBrightness);
  $getMutagen = (dynamic self, List argv) {
    dynamic $heavenlyStem = absent;
    dynamic $starKey = absent;
    dynamic $target = absent;
    dynamic $starName = arg(argv, 0);
    dynamic $heavenlyStemName = arg(argv, 1);

    $heavenlyStem = callFn(get($i18n_1, "kot"), <dynamic>[$heavenlyStemName, "Heavenly"]);
    $starKey = callFn(get($i18n_1, "kot"), <dynamic>[$starName]);
    $target = callFn($getTargetMutagens, <dynamic>[$heavenlyStem]);
    return callFn(get($i18n_1, "t"), <dynamic>[
      get(get($data_1, "MUTAGEN"), keyOf(invoke($target, "indexOf", <dynamic>[$starKey]))),
    ]);
    return absent;
  };
  put($exports, "getMutagen", $getMutagen);
  $getMutagensByHeavenlyStem = (dynamic self, List argv) {
    dynamic $heavenlyStem = absent;
    dynamic $target = absent;
    dynamic $heavenlyStemName = arg(argv, 0);

    $heavenlyStem = callFn(get($i18n_1, "kot"), <dynamic>[$heavenlyStemName, "Heavenly"]);
    $target = callFn($getTargetMutagens, <dynamic>[$heavenlyStem]);
    return invoke($target, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);

        return callFn(get($i18n_1, "t"), <dynamic>[$star]);
        return absent;
      },
    ]);
    return absent;
  };
  put($exports, "getMutagensByHeavenlyStem", $getMutagensByHeavenlyStem);
  $fixEarthlyBranchIndex = (dynamic self, List argv) {
    dynamic $earthlyBranch = absent;
    dynamic $earthlyBranchName = arg(argv, 0);

    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    return callFn(get($exports, "fixIndex"), <dynamic>[
      (invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>[$earthlyBranch]) -
          invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>["yinEarthly"])),
    ]);
    return absent;
  };
  put($exports, "fixEarthlyBranchIndex", $fixEarthlyBranchIndex);
  $fixLunarMonthIndex = (dynamic self, List argv) {
    dynamic $solarDate = absent;
    dynamic $_a = absent;
    dynamic $lunarMonth = absent;
    dynamic $lunarDay = absent;
    dynamic $isLeap = absent;
    dynamic $firstIndex = absent;
    dynamic $needToAdd = absent;
    dynamic $solarDateStr = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);
    dynamic $fixLeap = arg(argv, 2);

    $solarDate = get(callFn(get($date_1, "normalizeDayBoundary"), <dynamic>[$solarDateStr, $timeIndex]), "solarDate");
    $_a = callFn(get($lunar_lite_1, "solar2lunar"), <dynamic>[$solarDate]);
    $lunarMonth = get($_a, "lunarMonth");
    $lunarDay = get($_a, "lunarDay");
    $isLeap = get($_a, "isLeap");
    $firstIndex = invoke(get($data_1, "EARTHLY_BRANCHES"), "indexOf", <dynamic>["yinEarthly"]);
    $needToAdd = both(both($isLeap, () => $fixLeap), () => relation($lunarDay, ">", 15));
    return callFn(get($exports, "fixIndex"), <dynamic>[
      plus((plus($lunarMonth, 1) - $firstIndex), (truth($needToAdd) ? 1 : 0)),
    ]);
    return absent;
  };
  put($exports, "fixLunarMonthIndex", $fixLunarMonthIndex);
  $fixLunarDayIndex = (dynamic self, List argv) {
    dynamic $lunarDay = arg(argv, 0);
    dynamic $timeIndex = arg(argv, 1);

    return (truth(relation($timeIndex, ">=", 12)) ? $lunarDay : ($lunarDay - 1));
    return absent;
  };
  put($exports, "fixLunarDayIndex", $fixLunarDayIndex);
  $mergeStars = (dynamic self, List argv) {
    dynamic $stars = absent;
    dynamic $_i = absent;
    dynamic $finalStars = absent;

    $stars = <dynamic>[];
    {
      $_i = 0;
      for (; truth(relation($_i, "<", get(argv, "length"))); ($_i++)) {
        put($stars, keyOf($_i), get(argv, keyOf($_i)));
      }
    }
    $finalStars = callFn(get($star_1, "initStars"), <dynamic>[]);
    invoke($stars, "forEach", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);

        invoke($item, "forEach", <dynamic>[
          (dynamic self, List argv) {
            dynamic $subItem = arg(argv, 0);
            dynamic $index = arg(argv, 1);

            invoke(get(get(arrayFn, "prototype"), "push"), "apply", <dynamic>[
              get($finalStars, keyOf($index)),
              $subItem,
            ]);
            return absent;
          },
        ]);
        return absent;
      },
    ]);
    return $finalStars;
    return absent;
  };
  put($exports, "mergeStars", $mergeStars);
  $timeToIndex = (dynamic self, List argv) {
    dynamic $hour = arg(argv, 0);

    if (truth(($hour == 0))) {
      return 0;
    }
    if (truth(($hour == 23))) {
      return 12;
    }
    return invoke(mathClass, "floor", <dynamic>[(plus($hour, 1) / 2)]);
    return absent;
  };
  put($exports, "timeToIndex", $timeToIndex);
  $getAgeIndex = (dynamic self, List argv) {
    dynamic $earthlyBranch = absent;
    dynamic $ageIdx = absent;
    dynamic $earthlyBranchName = arg(argv, 0);

    $earthlyBranch = callFn(get($i18n_1, "kot"), <dynamic>[$earthlyBranchName, "Earthly"]);
    $ageIdx = (-1);
    if (truth(invoke(<dynamic>["yinEarthly", "wuEarthly", "xuEarthly"], "includes", <dynamic>[$earthlyBranch]))) {
      ($ageIdx = callFn(get($exports, "fixEarthlyBranchIndex"), <dynamic>["chen"]));
    } else {
      if (truth(invoke(<dynamic>["shenEarthly", "ziEarthly", "chenEarthly"], "includes", <dynamic>[$earthlyBranch]))) {
        ($ageIdx = callFn(get($exports, "fixEarthlyBranchIndex"), <dynamic>["xu"]));
      } else {
        if (truth(invoke(<dynamic>["siEarthly", "youEarthly", "chouEarthly"], "includes", <dynamic>[$earthlyBranch]))) {
          ($ageIdx = callFn(get($exports, "fixEarthlyBranchIndex"), <dynamic>["wei"]));
        } else {
          if (truth(
            invoke(<dynamic>["haiEarthly", "maoEarthly", "weiEarthly"], "includes", <dynamic>[$earthlyBranch]),
          )) {
            ($ageIdx = callFn(get($exports, "fixIndex"), <dynamic>[
              callFn(get($exports, "fixEarthlyBranchIndex"), <dynamic>["chou"]),
            ]));
          }
        }
      }
    }
    return $ageIdx;
    return absent;
  };
  put($exports, "getAgeIndex", $getAgeIndex);
  $translateChineseDate = (dynamic self, List argv) {
    dynamic $yearly = absent;
    dynamic $monthly = absent;
    dynamic $daily = absent;
    dynamic $hourly = absent;
    dynamic $chineseDate = arg(argv, 0);

    $yearly = get($chineseDate, "yearly");
    $monthly = get($chineseDate, "monthly");
    $daily = get($chineseDate, "daily");
    $hourly = get($chineseDate, "hourly");
    if ((((truth(
                  invoke($yearly, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $item = arg(argv, 0);

                      return relation(
                        get(
                          callFn(get($i18n_1, "t"), <dynamic>[
                            callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                          ]),
                          "length",
                        ),
                        ">",
                        1,
                      );
                      return absent;
                    },
                  ]),
                ) ||
                truth(
                  invoke($monthly, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $item = arg(argv, 0);

                      return relation(
                        get(
                          callFn(get($i18n_1, "t"), <dynamic>[
                            callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                          ]),
                          "length",
                        ),
                        ">",
                        1,
                      );
                      return absent;
                    },
                  ]),
                )) ||
            truth(
              invoke($daily, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);

                  return relation(
                    get(
                      callFn(get($i18n_1, "t"), <dynamic>[
                        callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                      ]),
                      "length",
                    ),
                    ">",
                    1,
                  );
                  return absent;
                },
              ]),
            )) ||
        truth(
          invoke($hourly, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);

              return relation(
                get(
                  callFn(get($i18n_1, "t"), <dynamic>[
                    callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                  ]),
                  "length",
                ),
                ">",
                1,
              );
              return absent;
            },
          ]),
        ))) {
      return invoke(
        invoke(
          invoke(
            invoke("", "concat", <dynamic>[
              invoke(
                invoke($yearly, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $item = arg(argv, 0);

                    return callFn(get($i18n_1, "t"), <dynamic>[
                      callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                    ]);
                    return absent;
                  },
                ]),
                "join",
                <dynamic>[" "],
              ),
              " - ",
            ]),
            "concat",
            <dynamic>[
              invoke(
                invoke($monthly, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $item = arg(argv, 0);

                    return callFn(get($i18n_1, "t"), <dynamic>[
                      callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                    ]);
                    return absent;
                  },
                ]),
                "join",
                <dynamic>[" "],
              ),
              " - ",
            ],
          ),
          "concat",
          <dynamic>[
            invoke(
              invoke($daily, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);

                  return callFn(get($i18n_1, "t"), <dynamic>[
                    callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                  ]);
                  return absent;
                },
              ]),
              "join",
              <dynamic>[" "],
            ),
            " - ",
          ],
        ),
        "concat",
        <dynamic>[
          invoke(
            invoke($hourly, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);

                return callFn(get($i18n_1, "t"), <dynamic>[
                  callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                ]);
                return absent;
              },
            ]),
            "join",
            <dynamic>[" "],
          ),
        ],
      );
    }
    return invoke(
      invoke(
        invoke(
          invoke("", "concat", <dynamic>[
            invoke(
              invoke($yearly, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);

                  return callFn(get($i18n_1, "t"), <dynamic>[
                    callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                  ]);
                  return absent;
                },
              ]),
              "join",
              <dynamic>[""],
            ),
            " ",
          ]),
          "concat",
          <dynamic>[
            invoke(
              invoke($monthly, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);

                  return callFn(get($i18n_1, "t"), <dynamic>[
                    callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                  ]);
                  return absent;
                },
              ]),
              "join",
              <dynamic>[""],
            ),
            " ",
          ],
        ),
        "concat",
        <dynamic>[
          invoke(
            invoke($daily, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $item = arg(argv, 0);

                return callFn(get($i18n_1, "t"), <dynamic>[
                  callFn(get($i18n_1, "kot"), <dynamic>[$item]),
                ]);
                return absent;
              },
            ]),
            "join",
            <dynamic>[""],
          ),
          " ",
        ],
      ),
      "concat",
      <dynamic>[
        invoke(
          invoke($hourly, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $item = arg(argv, 0);

              return callFn(get($i18n_1, "t"), <dynamic>[
                callFn(get($i18n_1, "kot"), <dynamic>[$item]),
              ]);
              return absent;
            },
          ]),
          "join",
          <dynamic>[""],
        ),
      ],
    );
    return absent;
  };
  put($exports, "translateChineseDate", $translateChineseDate);
  return $exports;
}
