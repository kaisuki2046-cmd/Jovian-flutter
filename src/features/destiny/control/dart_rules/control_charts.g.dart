// GENERATED from src/features/destiny/control/charts.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v2_charts_chartVersions = <String, dynamic>{
  "bazi": <String, dynamic>{
    "engineName": "lunar-javascript",
    "engineVersion": "1.7.8",
    "rulesetVersion": "utc8-jie-local-civil-late-zi-next-v1",
  },
  "ziwei": <String, dynamic>{
    "engineName": "iztro",
    "engineVersion": "2.6.5",
    "rulesetVersion": "standard-new-year-leap-split-late-zi-current-v1",
  },
  "western": <String, dynamic>{
    "engineName": "astronomy-engine",
    "engineVersion": "2.1.19",
    "rulesetVersion": "tropical-whole-sign-v1",
  },
};
dynamic v2_charts_lunarAt(dynamic self, List argv) {
  dynamic $clock = arg(argv, 0);
  return invoke(
    invoke(solarClass, "fromYmdHms", <dynamic>[
      invoke($clock, "getUTCFullYear", <dynamic>[]),
      plus(invoke($clock, "getUTCMonth", <dynamic>[]), 1),
      invoke($clock, "getUTCDate", <dynamic>[]),
      invoke($clock, "getUTCHours", <dynamic>[]),
      invoke($clock, "getUTCMinutes", <dynamic>[]),
      invoke($clock, "getUTCSeconds", <dynamic>[]),
    ]),
    "getLunar",
    <dynamic>[],
  );
  return absent;
}

dynamic v2_charts_baziPillarLabels = <String, dynamic>{"year": "年柱", "month": "月柱", "day": "日柱", "hour": "时柱"};
dynamic v2_charts_baziPillars = invoke(objectClass, "keys", <dynamic>[v2_charts_baziPillarLabels]);
dynamic v2_charts_classicalRegions = construct(mapFn, <dynamic>[
  <dynamic>[
    <dynamic>["410302", "豫"],
    <dynamic>["410303", "豫"],
    <dynamic>["410304", "豫"],
    <dynamic>["140110", "冀"],
    <dynamic>["321002", "扬"],
    <dynamic>["320303", "徐"],
    <dynamic>["610104", "雍"],
  ],
]);
dynamic v2_charts_classicalBirthRegion(dynamic self, List argv) {
  dynamic $place = arg(argv, 0);
  return ((truth((maybeGet($place, "countryCode") == "CN")) && truth(get($place, "adminCode")))
      ? invoke(v2_charts_classicalRegions, "get", <dynamic>[get($place, "adminCode")])
      : absent);
  return absent;
}

dynamic v2_charts_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v2_charts_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v2_charts_noblemanBranches = <dynamic>["丑未", "子申", "亥酉", "亥酉", "丑未", "子申", "丑未", "寅午", "巳卯", "巳卯"];
dynamic v2_charts_wenChangBranches = "巳午申酉申酉亥子寅卯";
dynamic v2_charts_luBranches = "寅卯巳午巳午申酉亥子";
dynamic v2_charts_baziNoblemanBranches(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  return fallback(
    get(v2_charts_noblemanBranches, keyOf(invoke(v2_charts_stems, "indexOf", <dynamic>[$stem]))),
    () => "",
  );
  return absent;
}

dynamic v2_charts_branchGroups = <dynamic>[
  <String, dynamic>{"group": "申子辰", "horse": "寅", "general": "子", "canopy": "辰", "peach": "酉"},
  <String, dynamic>{"group": "寅午戌", "horse": "申", "general": "午", "canopy": "戌", "peach": "卯"},
  <String, dynamic>{"group": "巳酉丑", "horse": "亥", "general": "酉", "canopy": "丑", "peach": "午"},
  <String, dynamic>{"group": "亥卯未", "horse": "巳", "general": "卯", "canopy": "未", "peach": "子"},
];
dynamic v2_charts_shenShaForPillar(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $targetBranch = arg(argv, 2);
  dynamic $knownBranches = defaultValue(arg(argv, 3), () => <String, dynamic>{});
  dynamic $matches = construct(mapFn, <dynamic>[]);
  dynamic $match(dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    dynamic $source = arg(argv, 1);
    dynamic $branches = arg(argv, 2);
    if (!truth(invoke($branches, "includes", <dynamic>[$targetBranch]))) {
      return absent;
    }
    dynamic $existing = invoke($matches, "get", <dynamic>[$name]);
    if (truth($existing)) {
      invoke($existing, "push", <dynamic>[$source]);
    } else {
      invoke($matches, "set", <dynamic>[
        $name,
        <dynamic>[$source],
      ]);
    }
    return absent;
  }

  for (final loop1 in valuesOf(<dynamic>["year", "day"])) {
    dynamic $source = loop1;
    {
      dynamic $sourcePillar = get($pillars, keyOf($source));
      dynamic $branch = fallback(maybeGet($sourcePillar, keyOf(1)), () => get($knownBranches, keyOf($source)));
      if (truth($sourcePillar)) {
        dynamic $stem = get($sourcePillar, keyOf(0));
        dynamic $stemIndex = invoke(v2_charts_stems, "indexOf", <dynamic>[$stem]);
        callFn($match, <dynamic>[
          "天乙贵人",
          $source,
          callFn(v2_charts_baziNoblemanBranches, <dynamic>[$stem]),
        ]);
        callFn($match, <dynamic>["文昌贵人", $source, get(v2_charts_wenChangBranches, keyOf($stemIndex))]);
      }
      if (truth(($source == $target))) {
        continue;
      }
      if (truth($sourcePillar)) {
        callFn($match, <dynamic>[
          "空亡",
          $source,
          invoke(lunarUtil, "getXunKong", <dynamic>[$sourcePillar]),
        ]);
      }
      if (!truth($branch)) {
        continue;
      }
      dynamic $group = invoke(v2_charts_branchGroups, "find", <dynamic>[
        (dynamic self, List argv) {
          final temp2 = arg(argv, 0);
          dynamic $group = get(temp2, "group");
          return invoke($group, "includes", <dynamic>[$branch]);
        },
      ]);
      callFn($match, <dynamic>["驿马", $source, get($group, "horse")]);
      callFn($match, <dynamic>["将星", $source, get($group, "general")]);
      callFn($match, <dynamic>["华盖", $source, get($group, "canopy")]);
      callFn($match, <dynamic>["桃花", $source, get($group, "peach")]);
    }
  }
  if (truth(get($pillars, "day"))) {
    callFn($match, <dynamic>[
      "禄神",
      "day",
      get(
        v2_charts_luBranches,
        keyOf(invoke(v2_charts_stems, "indexOf", <dynamic>[get(get($pillars, "day"), keyOf(0))])),
      ),
    ]);
  }
  return invoke(
    <dynamic>[...valuesOf($matches)],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp3 = valuesOf(arg(argv, 0)).toList();
        dynamic $name = arg(temp3, 0);
        dynamic $sourcePillars = arg(temp3, 1);
        return <String, dynamic>{"name": $name, "sourcePillars": $sourcePillars};
      },
    ],
  );
  return absent;
}

dynamic v2_charts_tenGodsForPillar(dynamic self, List argv) {
  dynamic $dayStem = arg(argv, 0);
  dynamic $position = arg(argv, 1);
  dynamic $value = arg(argv, 2);
  final temp4 = valuesOf($value).toList();
  dynamic $stem = arg(temp4, 0);
  dynamic $branch = arg(temp4, 1);
  return <String, dynamic>{
    "heavenlyStem": (truth(($position == "day"))
        ? "日主"
        : get(get(lunarUtil, "SHI_SHEN"), keyOf(plus($dayStem, $stem)))),
    "hiddenStems": invoke(get(get(lunarUtil, "ZHI_HIDE_GAN"), keyOf($branch)), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $hidden = arg(argv, 0);
        return <String, dynamic>{
          "stem": $hidden,
          "tenGod": get(get(lunarUtil, "SHI_SHEN"), keyOf(plus($dayStem, $hidden))),
        };
      },
    ]),
  };
  return absent;
}

dynamic v2_charts_isBaZiPillar(dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  if ((truth((kindOf($value) != "string")) || truth((get($value, "length") != 2)))) {
    return false;
  }
  dynamic $stem = invoke(v2_charts_stems, "indexOf", <dynamic>[get($value, keyOf(0))]);
  dynamic $branch = invoke(v2_charts_branches, "indexOf", <dynamic>[get($value, keyOf(1))]);
  return both(
    both(relation($stem, ">=", 0), () => relation($branch, ">=", 0)),
    () => (remainder($stem, 2) == remainder($branch, 2)),
  );
  return absent;
}

dynamic v2_charts_detailsFromKnownBaZiPillars(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  dynamic $position = arg(argv, 1);
  final temp5 = $pillars;
  dynamic $year = get(temp5, "year");
  dynamic $day = get(temp5, "day");
  dynamic $value = get($pillars, keyOf($position));
  return <String, dynamic>{
    "tenGods": ((truth($day) && truth($value))
        ? callFn(v2_charts_tenGodsForPillar, <dynamic>[get($day, keyOf(0)), $position, $value])
        : absent),
    "shenSha": (((truth($year) && truth($day)) && truth($value))
        ? callFn(v2_charts_shenShaForPillar, <dynamic>[
            <String, dynamic>{"year": $year, "day": $day},
            $position,
            get($value, keyOf(1)),
          ])
        : absent),
  };
  return absent;
}

dynamic v2_charts_shenShaFromKnownBaZiPillars(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  dynamic $position = arg(argv, 1);
  dynamic $knownBranches = defaultValue(arg(argv, 2), () => <String, dynamic>{});
  dynamic $targetBranch = fallback(
    maybeGet(get($pillars, keyOf($position)), keyOf(1)),
    () => get($knownBranches, keyOf($position)),
  );
  if ((((!truth($targetBranch) ||
              (((!truth(get($pillars, "year")) && !truth(get($pillars, "day"))) &&
                      !truth(get($knownBranches, "year"))) &&
                  !truth(get($knownBranches, "day")))) ||
          !truth(
            invoke(invoke(objectClass, "values", <dynamic>[$pillars]), "every", <dynamic>[v2_charts_isBaZiPillar]),
          )) ||
      truth(
        invoke(invoke(objectClass, "entries", <dynamic>[$knownBranches]), "some", <dynamic>[
          (dynamic self, List argv) {
            final temp6 = valuesOf(arg(argv, 0)).toList();
            dynamic $key = arg(temp6, 0);
            dynamic $branch = arg(temp6, 1);
            return either(
              either(
                either((!truth($branch)), () => (get($branch, "length") != 1)),
                () => (!truth(invoke(v2_charts_branches, "includes", <dynamic>[$branch]))),
              ),
              () => both(get($pillars, keyOf($key)), () => (get(get($pillars, keyOf($key)), keyOf(1)) != $branch)),
            );
          },
        ]),
      ))) {
    return absent;
  }
  return callFn(v2_charts_shenShaForPillar, <dynamic>[$pillars, $position, $targetBranch, $knownBranches]);
  return absent;
}

dynamic v2_charts_describeBaZiPillars(dynamic self, List argv) {
  dynamic $pillars = arg(argv, 0);
  dynamic $dayStem = get(get($pillars, "day"), keyOf(0));
  dynamic $tenGods = <String, dynamic>{};
  dynamic $shenSha = <String, dynamic>{};
  for (final loop7 in valuesOf(v2_charts_baziPillars)) {
    dynamic $position = loop7;
    {
      put(
        $tenGods,
        keyOf($position),
        callFn(v2_charts_tenGodsForPillar, <dynamic>[$dayStem, $position, get($pillars, keyOf($position))]),
      );
      put(
        $shenSha,
        keyOf($position),
        callFn(v2_charts_shenShaForPillar, <dynamic>[
          $pillars,
          $position,
          get(get($pillars, keyOf($position)), keyOf(1)),
        ]),
      );
    }
  }
  return <String, dynamic>{
    ...fields($pillars),
    "tenGods": $tenGods,
    "shenSha": $shenSha,
    "shenShaRulesetVersion": "natal-shensha-v1",
  };
  return absent;
}

dynamic v2_charts_calculateBaZi(dynamic self, List argv) {
  dynamic $instant = arg(argv, 0);
  dynamic $wallTime = arg(argv, 1);
  dynamic $gender = arg(argv, 2);
  dynamic $termTime = plus($instant, (8 * 3600000));
  dynamic $terms = callFn(v2_charts_lunarAt, <dynamic>[
    construct(dateFn, <dynamic>[$termTime]),
  ]);
  dynamic $local = callFn(v2_charts_lunarAt, <dynamic>[
    construct(dateFn, <dynamic>[$wallTime]),
  ]);
  dynamic $previousJie = maybeInvoke(
    maybeInvoke(invoke($terms, "getPrevJie", <dynamic>[]), "getSolar", <dynamic>[]),
    "toYmdHms",
    <dynamic>[],
  );
  dynamic $elapsedDays = (truth($previousJie)
      ? (($termTime -
                invoke(dateFn, "parse", <dynamic>[
                  plus(invoke($previousJie, "replace", <dynamic>[" ", "T"]), "Z"),
                ])) /
            86400000)
      : double.nan);
  dynamic $solarMonthXun = ((truth(relation($elapsedDays, ">=", 0)) && truth(relation($elapsedDays, "<", 10)))
      ? "early"
      : null);
  dynamic $previousQi = maybeInvoke(invoke($terms, "getPrevQi", <dynamic>[]), "getName", <dynamic>[]);
  dynamic $fetalMonthPillar = invoke(
    callFn(v2_charts_lunarAt, <dynamic>[
      construct(dateFn, <dynamic>[($termTime - (300 * 86400000))]),
    ]),
    "getMonthInGanZhiExact",
    <dynamic>[],
  );
  dynamic $yun = ((truth(($gender == "male")) || truth(($gender == "female")))
      ? invoke(invoke($terms, "getEightChar", <dynamic>[]), "getYun", <dynamic>[
          (truth(($gender == "male")) ? 1 : 0),
          2,
        ])
      : absent);
  dynamic $startSolar = maybeInvoke($yun, "getStartSolar", <dynamic>[]);
  dynamic $luckPeriods = fallback(
    maybeInvoke(maybeInvoke(maybeInvoke($yun, "getDaYun", <dynamic>[11]), "slice", <dynamic>[1]), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $period = arg(argv, 0);
        return <String, dynamic>{
          "ganZhi": invoke($period, "getGanZhi", <dynamic>[]),
          "startAge": invoke($period, "getStartAge", <dynamic>[]),
          "endAge": invoke($period, "getEndAge", <dynamic>[]),
        };
      },
    ]),
    () => <dynamic>[],
  );
  dynamic $luckContext =
      (((truth($yun) && truth($startSolar)) && (truth(($gender == "male")) || truth(($gender == "female"))))
      ? <String, dynamic>{
          "profile": "lunar-javascript-beijing-jie-sect2-v1",
          "gender": $gender,
          "direction": (truth(invoke($yun, "isForward", <dynamic>[])) ? "forward" : "backward"),
          "periods": invoke($luckPeriods, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $period = arg(argv, 0);
              dynamic $index = arg(argv, 1);
              dynamic $boundary = (dynamic self, List argv) {
                dynamic $years = arg(argv, 0);
                return invoke(
                  construct(dateFn, <dynamic>[
                    plus(
                      invoke(
                        invoke(invoke($startSolar, "nextYear", <dynamic>[$years]), "toYmdHms", <dynamic>[]),
                        "replace",
                        <dynamic>[" ", "T"],
                      ),
                      "+08:00",
                    ),
                  ]),
                  "toISOString",
                  <dynamic>[],
                );
              };
              return <String, dynamic>{
                ...fields($period),
                "start": callFn($boundary, <dynamic>[($index * 10)]),
                "endExclusive": callFn($boundary, <dynamic>[(plus($index, 1) * 10)]),
              };
              return absent;
            },
          ]),
        }
      : absent);
  return <String, dynamic>{
    ...fields(
      callFn(v2_charts_describeBaZiPillars, <dynamic>[
        <String, dynamic>{
          "year": invoke($terms, "getYearInGanZhiExact", <dynamic>[]),
          "month": invoke($terms, "getMonthInGanZhiExact", <dynamic>[]),
          "day": invoke($local, "getDayInGanZhiExact", <dynamic>[]),
          "hour": invoke($local, "getTimeInGanZhi", <dynamic>[]),
        },
      ]),
    ),
    "solarMonthXun": $solarMonthXun,
    "previousQi": $previousQi,
    "fetalMonthPillar": $fetalMonthPillar,
    "luckPeriods": $luckPeriods,
    ...fields(both($luckContext, () => <String, dynamic>{"luckContext": $luckContext})),
  };
  return absent;
}

dynamic v2_charts_lunarBirthDate(dynamic self, List argv) {
  final temp8 = arg(argv, 0);
  dynamic $year = get(temp8, "year");
  dynamic $month = get(temp8, "month");
  dynamic $day = get(temp8, "day");
  dynamic $lunar = invoke(
    invoke(solarClass, "fromYmdHms", <dynamic>[$year, $month, $day, 12, 0, 0]),
    "getLunar",
    <dynamic>[],
  );
  dynamic $lunarMonth = invoke($lunar, "getMonth", <dynamic>[]);
  return <String, dynamic>{
    "lunarMonth": invoke(mathClass, "abs", <dynamic>[$lunarMonth]),
    "lunarDay": invoke($lunar, "getDay", <dynamic>[]),
    "leap": relation($lunarMonth, "<", 0),
  };
  return absent;
}

dynamic v2_charts_ziweiTimeIndex(dynamic self, List argv) {
  dynamic $wallTime = arg(argv, 0);
  return invoke(mathClass, "floor", <dynamic>[
    (plus(invoke(construct(dateFn, <dynamic>[$wallTime]), "getUTCHours", <dynamic>[]), 1) / 2),
  ]);
  return absent;
}

dynamic v2_charts_ziweiBrightnessProfile = "iztro-2.6.5-default-with-zhongzhou-assistants-v1";
dynamic v2_charts_ziweiAssistantBrightness = <String, dynamic>{
  "左辅": <String, dynamic>{
    "子": "旺",
    "丑": "庙",
    "寅": "庙",
    "卯": "陷",
    "辰": "庙",
    "巳": "平",
    "午": "旺",
    "未": "庙",
    "申": "平",
    "酉": "陷",
    "戌": "庙",
    "亥": "闲",
  },
  "右弼": <String, dynamic>{
    "子": "庙",
    "丑": "庙",
    "寅": "旺",
    "卯": "陷",
    "辰": "庙",
    "巳": "平",
    "午": "旺",
    "未": "庙",
    "申": "闲",
    "酉": "陷",
    "戌": "庙",
    "亥": "平",
  },
};
dynamic v2_charts_ziweiAssistantBrightnessLabel(dynamic self, List argv) {
  dynamic $star = arg(argv, 0);
  return ((truth(get($star, "brightness")) &&
          truth(invoke(objectClass, "hasOwn", <dynamic>[v2_charts_ziweiAssistantBrightness, get($star, "name")])))
      ? plus(plus(plus(get($star, "name"), "（"), get($star, "brightness")), "）")
      : absent);
  return absent;
}

dynamic v2_charts_calculateZiwei(dynamic self, List argv) {
  dynamic $profile = arg(argv, 0);
  dynamic $timeIndex = arg(argv, 1);
  if (truth((get($profile, "gender") == "other"))) {
    return null;
  }
  final temp9 = get($profile, "date");
  dynamic $year = get(temp9, "year");
  dynamic $month = get(temp9, "month");
  dynamic $day = get(temp9, "day");
  dynamic $dateStr = invoke(
    invoke(
      <dynamic>[$year, $month, $day],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $part = arg(argv, 0);
          return invoke(callFn(stringFn, <dynamic>[$part]), "padStart", <dynamic>[2, "0"]);
        },
      ],
    ),
    "join",
    <dynamic>["-"],
  );
  dynamic $chart = invoke(
    invoke((ziweiAstro()), "withOptions", <dynamic>[
      <String, dynamic>{
        "dateStr": $dateStr,
        "timeIndex": $timeIndex,
        "gender": get($profile, "gender"),
        "fixLeap": true,
        "language": "zh-CN",
        "config": <String, dynamic>{
          "yearDivide": "normal",
          "horoscopeDivide": "normal",
          "ageDivide": "normal",
          "dayDivide": "current",
          "algorithm": "default",
        },
      },
    ]),
    "toJSON",
    <dynamic>[],
  );
  dynamic $markers = <dynamic>["禄", "权", "科", "忌"];
  dynamic $placements = invoke(get($chart, "palaces"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp10 = arg(argv, 0);
      dynamic $majorStars = get(temp10, "majorStars");
      dynamic $minorStars = get(temp10, "minorStars");
      dynamic $adjectiveStars = get(temp10, "adjectiveStars");
      return <dynamic>[
        ...valuesOf(
          construct(setFn, <dynamic>[
            invoke(
              <dynamic>[...valuesOf($majorStars), ...valuesOf($minorStars), ...valuesOf($adjectiveStars)],
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp11 = arg(argv, 0);
                  dynamic $name = get(temp11, "name");
                  return $name;
                },
              ],
            ),
          ]),
        ),
      ];
    },
  ]);
  dynamic $yearPillar = invoke(get(get(get($chart, "rawDates"), "chineseDate"), "yearly"), "join", <dynamic>[""]);
  dynamic $birthYearTargets = invoke((ziweiUtil()), "getMutagensByHeavenlyStem", <dynamic>[
    get(get(get(get($chart, "rawDates"), "chineseDate"), "yearly"), keyOf(0)),
  ]);
  dynamic $withStarProvenance(dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $birthYearMarker = get(
      $markers,
      keyOf(
        invoke($birthYearTargets, "findIndex", <dynamic>[
          (dynamic self, List argv) {
            dynamic $name = arg(argv, 0);
            return ($name == get($star, "name"));
          },
        ]),
      ),
    );
    return <String, dynamic>{
      ...fields($star),
      ...fields(
        both(get($star, "brightness"), () => <String, dynamic>{"brightnessProfile": v2_charts_ziweiBrightnessProfile}),
      ),
      ...fields(
        both(
          both($birthYearMarker, () => (get($star, "mutagen") == $birthYearMarker)),
          () => <String, dynamic>{"mutagenOrigin": "birth_year"},
        ),
      ),
    };
    return absent;
  }

  dynamic $time = get($profile, "time");
  dynamic $sameHour = both(
    maybeGet($time, "timeKnown"),
    () =>
        (remainder(invoke(mathClass, "floor", <dynamic>[(plus(get($time, "hour"), 1) / 2)]), 12) ==
        remainder($timeIndex, 12)),
  );
  dynamic $natalTimeBand = (truth($sameHour)
      ? get(
          <dynamic>["early", "middle", "late"],
          keyOf(
            invoke(mathClass, "floor", <dynamic>[
              (remainder(plus(plus((get($time, "hour") * 60), get($time, "minute")), 60), 120) / 40),
            ]),
          ),
        )
      : null);
  return <String, dynamic>{
    ...fields($chart),
    "yearPillar": $yearPillar,
    "yearNaYin": fallback(get(get(lunarUtil, "NAYIN"), keyOf($yearPillar)), () => null),
    "natalHourIndex": remainder($timeIndex, 12),
    "natalTimeBand": $natalTimeBand,
    "palaces": invoke(get($chart, "palaces"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        dynamic $targets = invoke((ziweiUtil()), "getMutagensByHeavenlyStem", <dynamic>[get($palace, "heavenlyStem")]);
        dynamic $stemTransformations = invoke($markers, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $marker = arg(argv, 0);
            dynamic $index = arg(argv, 1);
            return <String, dynamic>{"marker": $marker, "star": get($targets, keyOf($index))};
          },
        ]);
        dynamic $hasUniqueLandings = both(
          (get($targets, "length") == get($markers, "length")),
          () => invoke($stemTransformations, "every", <dynamic>[
            (dynamic self, List argv) {
              final temp12 = arg(argv, 0);
              dynamic $star = get(temp12, "star");
              return (get(
                    invoke($placements, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $name = arg(argv, 0);
                        return ($name == $star);
                      },
                    ]),
                    "length",
                  ) ==
                  1);
            },
          ]),
        );
        return <String, dynamic>{
          ...fields($palace),
          ...fields(
            (truth($hasUniqueLandings)
                ? <String, dynamic>{"stemTransformations": $stemTransformations}
                : <String, dynamic>{}),
          ),
          "majorStars": invoke(get($palace, "majorStars"), "map", <dynamic>[$withStarProvenance]),
          "adjectiveStars": invoke(get($palace, "adjectiveStars"), "map", <dynamic>[$withStarProvenance]),
          "minorStars": invoke(
            invoke(get($palace, "minorStars"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $star = arg(argv, 0);
                if ((truth((get($star, "name") != "左辅")) && truth((get($star, "name") != "右弼")))) {
                  return $star;
                }
                dynamic $brightness = get(
                  get(v2_charts_ziweiAssistantBrightness, keyOf(get($star, "name"))),
                  keyOf(get($palace, "earthlyBranch")),
                );
                return (truth($brightness) ? <String, dynamic>{...fields($star), "brightness": $brightness} : $star);
                return absent;
              },
            ]),
            "map",
            <dynamic>[$withStarProvenance],
          ),
        };
        return absent;
      },
    ]),
  };
  return absent;
}

dynamic v2_charts_planetNames = <String, dynamic>{
  "Sun": "太阳",
  "Moon": "月亮",
  "Mercury": "水星",
  "Venus": "金星",
  "Mars": "火星",
  "Jupiter": "木星",
  "Saturn": "土星",
  "Uranus": "天王星",
  "Neptune": "海王星",
  "Pluto": "冥王星",
};
dynamic v2_charts_planets = invoke(objectClass, "keys", <dynamic>[v2_charts_planetNames]);
dynamic v2_charts_aspects = <dynamic>[
  <dynamic>[0, "合相"],
  <dynamic>[60, "六分相"],
  <dynamic>[90, "四分相"],
  <dynamic>[120, "三分相"],
  <dynamic>[180, "对分相"],
];
dynamic v2_charts_aspectOrb = 6;
dynamic v2_charts_radians = (get(mathClass, "PI") / 180);
dynamic v2_charts_normalize = (dynamic self, List argv) {
  dynamic $degrees = arg(argv, 0);
  return remainder(plus(remainder($degrees, 360), 360), 360);
};
dynamic v2_charts_zodiacNames = <dynamic>[
  "白羊座",
  "金牛座",
  "双子座",
  "巨蟹座",
  "狮子座",
  "处女座",
  "天秤座",
  "天蝎座",
  "射手座",
  "摩羯座",
  "水瓶座",
  "双鱼座",
];
dynamic v2_charts_signIndex = (dynamic self, List argv) {
  dynamic $longitude = arg(argv, 0);
  return invoke(mathClass, "floor", <dynamic>[
    (callFn(v2_charts_normalize, <dynamic>[$longitude]) / 30),
  ]);
};
dynamic v2_charts_trueLunarNodeProfile = "astronomy-engine-osculating-node-ect-v1";
dynamic v2_charts_westernStationaryHourlyLimit = 1e-7;
dynamic v2_charts_isWesternTimeFact = (dynamic self, List argv) {
  final temp13 = arg(argv, 0);
  dynamic $kind = get(temp13, "kind");
  return either(
    either(
      either(
        either(
          either(
            either(
              either(
                either(
                  either(
                    either(
                      either(
                        either(
                          either(($kind == "planet_house"), () => ($kind == "house_sign")),
                          () => ($kind == "angle_sign"),
                        ),
                        () => ($kind == "western_sect"),
                      ),
                      () => ($kind == "planet_longitude"),
                    ),
                    () => ($kind == "planet_daily_motion"),
                  ),
                  () => ($kind == "planet_hourly_motion"),
                ),
                () => ($kind == "western_true_node_longitude"),
              ),
              () => ($kind == "western_fixed_star_longitude"),
            ),
            () => ($kind == "western_cardano_dignity"),
          ),
          () => ($kind == "western_ptolemy_parent"),
        ),
        () => invoke($kind, "startsWith", <dynamic>["western_geometry_"]),
      ),
      () => invoke($kind, "startsWith", <dynamic>["western_profile_"]),
    ),
    () => invoke($kind, "startsWith", <dynamic>["western_lilly_"]),
  );
};
dynamic v2_charts_baziStemPhase(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $branch = arg(argv, 1);
  dynamic $direction = (truth((remainder(invoke(v2_charts_stems, "indexOf", <dynamic>[$stem]), 2) == 0)) ? 1 : (-1));
  return get(
    get(lunarUtil, "CHANG_SHENG"),
    keyOf(
      remainder(
        plus(
          plus(
            get(get(lunarUtil, "CHANG_SHENG_OFFSET"), keyOf($stem)),
            ($direction * invoke(v2_charts_branches, "indexOf", <dynamic>[$branch])),
          ),
          12,
        ),
        12,
      ),
    ),
  );
  return absent;
}

dynamic v2_charts_chartFacts = <String, dynamic>{
  "bazi": (dynamic self, List argv) {
    dynamic $chart = arg(argv, 0);
    return <dynamic>[
      ...valuesOf(
        (truth(get($chart, "solarMonthXun"))
            ? <dynamic>[
                <String, dynamic>{"kind": "bazi_solar_month_xun", "band": get($chart, "solarMonthXun")},
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth(get($chart, "previousQi"))
            ? <dynamic>[
                <String, dynamic>{"kind": "bazi_previous_qi", "term": get($chart, "previousQi")},
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth(get($chart, "fetalMonthPillar"))
            ? <dynamic>[
                <String, dynamic>{"kind": "bazi_fetal_month", "ganZhi": get($chart, "fetalMonthPillar")},
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        invoke(fallback(get($chart, "luckPeriods"), () => <dynamic>[]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $period = arg(argv, 0);
            return <String, dynamic>{"kind": "bazi_decadal_range", ...fields($period)};
          },
        ]),
      ),
      ...valuesOf(
        invoke(v2_charts_baziPillars, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return <dynamic>[
              <String, dynamic>{"kind": "pillar", "position": $position, "ganZhi": get($chart, keyOf($position))},
              <String, dynamic>{
                "kind": "stem",
                "position": $position,
                "stem": get(get($chart, keyOf($position)), keyOf(0)),
              },
              <String, dynamic>{
                "kind": "branch",
                "position": $position,
                "branch": get(get($chart, keyOf($position)), keyOf(1)),
              },
              <String, dynamic>{
                "kind": "pillar_xun",
                "position": $position,
                "head": invoke(lunarUtil, "getXun", <dynamic>[get($chart, keyOf($position))]),
              },
              <String, dynamic>{
                "kind": "day_stem_phase",
                "position": $position,
                "phase": callFn(v2_charts_baziStemPhase, <dynamic>[
                  get(get($chart, "day"), keyOf(0)),
                  get(get($chart, keyOf($position)), keyOf(1)),
                ]),
              },
              <String, dynamic>{
                "kind": "stem_ten_god",
                "position": $position,
                "tenGod": get(get(get($chart, "tenGods"), keyOf($position)), "heavenlyStem"),
              },
              ...valuesOf(
                (truth(get(get(lunarUtil, "NAYIN"), keyOf(get($chart, keyOf($position)))))
                    ? <dynamic>[
                        <String, dynamic>{
                          "kind": "pillar_nayin",
                          "position": $position,
                          "name": get(get(lunarUtil, "NAYIN"), keyOf(get($chart, keyOf($position)))),
                        },
                      ]
                    : <dynamic>[]),
              ),
              ...valuesOf(
                invoke(get(get(get($chart, "tenGods"), keyOf($position)), "hiddenStems"), "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp14 = arg(argv, 0);
                    dynamic $stem = get(temp14, "stem");
                    dynamic $tenGod = get(temp14, "tenGod");
                    return <String, dynamic>{
                      "kind": "hidden_ten_god",
                      "position": $position,
                      "stem": $stem,
                      "tenGod": $tenGod,
                    };
                  },
                ]),
              ),
              ...valuesOf(
                invoke(get(get(get($chart, "tenGods"), keyOf($position)), "hiddenStems"), "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp15 = arg(argv, 0);
                    dynamic $tenGod = get(temp15, "tenGod");
                    return <String, dynamic>{"kind": "branch_ten_god", "position": $position, "tenGod": $tenGod};
                  },
                ]),
              ),
              <String, dynamic>{
                "kind": "branch_main_ten_god",
                "position": $position,
                "tenGod": get(
                  get(get(get(get($chart, "tenGods"), keyOf($position)), "hiddenStems"), keyOf(0)),
                  "tenGod",
                ),
              },
              ...valuesOf(
                invoke(get(get($chart, "shenSha"), keyOf($position)), "map", <dynamic>[
                  (dynamic self, List argv) {
                    final temp16 = arg(argv, 0);
                    dynamic $name = get(temp16, "name");
                    return <String, dynamic>{"kind": "shen_sha", "position": $position, "name": $name};
                  },
                ]),
              ),
            ];
          },
        ]),
      ),
    ];
  },
  "ziwei": (dynamic self, List argv) {
    dynamic $chart = arg(argv, 0);
    return <dynamic>[
      <String, dynamic>{"kind": "natal_gender", "gender": get($chart, "gender")},
      <String, dynamic>{"kind": "natal_year_stem", "stem": get(get($chart, "yearPillar"), keyOf(0))},
      <String, dynamic>{"kind": "natal_year_branch", "branch": get(get($chart, "yearPillar"), keyOf(1))},
      ...valuesOf(
        (truth(get($chart, "yearNaYin"))
            ? <dynamic>[
                <String, dynamic>{
                  "kind": "natal_year_nayin_element",
                  "element": invoke(get($chart, "yearNaYin"), "slice", <dynamic>[(-1)]),
                },
              ]
            : <dynamic>[]),
      ),
      <String, dynamic>{"kind": "natal_ziwei_bureau", "bureau": get($chart, "fiveElementsClass")},
      ...valuesOf(
        invoke(
          invoke(get($chart, "palaces"), "filter", <dynamic>[
            (dynamic self, List argv) {
              final temp18 = arg(argv, 0);
              dynamic $name = get(temp18, "name");
              dynamic $changsheng12 = get(temp18, "changsheng12");
              return both(($name == "命宫"), () => $changsheng12);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              final temp17 = arg(argv, 0);
              dynamic $changsheng12 = get(temp17, "changsheng12");
              return <String, dynamic>{"kind": "natal_ziwei_life_phase", "phase": $changsheng12};
            },
          ],
        ),
      ),
      <String, dynamic>{
        "kind": "natal_lunar_month",
        "month": get(get(get($chart, "rawDates"), "lunarDate"), "lunarMonth"),
        "leap": get(get(get($chart, "rawDates"), "lunarDate"), "isLeap"),
      },
      ...valuesOf(
        (truth(invoke(numberFn, "isInteger", <dynamic>[get($chart, "natalHourIndex")]))
            ? <dynamic>[
                <String, dynamic>{
                  "kind": "ziwei_daozang_input",
                  "yearBranch": get(get($chart, "yearPillar"), keyOf(1)),
                  "month": get(get(get($chart, "rawDates"), "lunarDate"), "lunarMonth"),
                  "day": get(get(get($chart, "rawDates"), "lunarDate"), "lunarDay"),
                  "hour": get($chart, "natalHourIndex"),
                  "leap": get(get(get($chart, "rawDates"), "lunarDate"), "isLeap"),
                },
                <String, dynamic>{
                  "kind": "natal_ziwei_hour",
                  "branch": get(v2_charts_branches, keyOf(get($chart, "natalHourIndex"))),
                },
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth(get($chart, "natalTimeBand"))
            ? <dynamic>[
                <String, dynamic>{
                  "kind": "natal_ziwei_time_band",
                  "branch": get(v2_charts_branches, keyOf(get($chart, "natalHourIndex"))),
                  "band": get($chart, "natalTimeBand"),
                },
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        invoke(get($chart, "palaces"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp19 = arg(argv, 0);
            dynamic $anchor = get(temp19, "name");
            dynamic $earthlyBranch = get(temp19, "earthlyBranch");
            return invoke(get($chart, "palaces"), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp20 = arg(argv, 0);
                dynamic $target = get(temp20, "name");
                dynamic $other = get(temp20, "earthlyBranch");
                dynamic $distance = remainder(
                  plus(
                    (invoke(v2_charts_branches, "indexOf", <dynamic>[$other]) -
                        invoke(v2_charts_branches, "indexOf", <dynamic>[$earthlyBranch])),
                    12,
                  ),
                  12,
                );
                dynamic $relation = (truth(($distance == 6))
                    ? "opposite"
                    : ((truth(($distance == 4)) || truth(($distance == 8)))
                          ? "trine"
                          : ((truth(($distance == 1)) || truth(($distance == 11))) ? "adjacent" : null)));
                return (truth($relation)
                    ? <dynamic>[
                        <String, dynamic>{
                          "kind": "palace_relation",
                          "anchor": $anchor,
                          "target": $target,
                          "relation": $relation,
                        },
                      ]
                    : <dynamic>[]);
                return absent;
              },
            ]);
          },
        ]),
      ),
      ...valuesOf(
        invoke(get($chart, "palaces"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp21 = arg(argv, 0);
            dynamic $palace = get(temp21, "name");
            dynamic $earthlyBranch = get(temp21, "earthlyBranch");
            dynamic $majorStars = get(temp21, "majorStars");
            dynamic $minorStars = get(temp21, "minorStars");
            dynamic $adjectiveStars = get(temp21, "adjectiveStars");
            dynamic $isBodyPalace = get(temp21, "isBodyPalace");
            dynamic $boshi12 = get(temp21, "boshi12");
            dynamic $suiqian12 = get(temp21, "suiqian12");
            dynamic $jiangqian12 = get(temp21, "jiangqian12");
            dynamic $decadal = get(temp21, "decadal");
            return <dynamic>[
              <String, dynamic>{"kind": "palace_branch", "palace": $palace, "branch": $earthlyBranch},
              <String, dynamic>{
                "kind": "ziwei_decadal_range",
                "palace": $palace,
                "startAge": get(get($decadal, "range"), keyOf(0)),
                "endAge": get(get($decadal, "range"), keyOf(1)),
              },
              <String, dynamic>{"kind": "palace_main_count", "palace": $palace, "count": get($majorStars, "length")},
              <String, dynamic>{
                "kind": "palace_origin_star_count",
                "palace": $palace,
                "count": get(
                  construct(setFn, <dynamic>[
                    invoke(
                      invoke(
                        <dynamic>[...valuesOf($majorStars), ...valuesOf($minorStars), ...valuesOf($adjectiveStars)],
                        "filter",
                        <dynamic>[
                          (dynamic self, List argv) {
                            final temp23 = arg(argv, 0);
                            dynamic $scope = get(temp23, "scope");
                            return ($scope == "origin");
                          },
                        ],
                      ),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          final temp22 = arg(argv, 0);
                          dynamic $name = get(temp22, "name");
                          return $name;
                        },
                      ],
                    ),
                  ]),
                  "size",
                ),
              },
              ...valuesOf(
                (truth($boshi12)
                    ? <dynamic>[
                        <String, dynamic>{"kind": "palace_boshi_star", "palace": $palace, "star": $boshi12},
                      ]
                    : <dynamic>[]),
              ),
              ...valuesOf(
                (truth($suiqian12)
                    ? <dynamic>[
                        <String, dynamic>{"kind": "palace_suiqian_star", "palace": $palace, "star": $suiqian12},
                      ]
                    : <dynamic>[]),
              ),
              ...valuesOf(
                (truth($jiangqian12)
                    ? <dynamic>[
                        <String, dynamic>{"kind": "palace_jiangqian_star", "palace": $palace, "star": $jiangqian12},
                      ]
                    : <dynamic>[]),
              ),
              ...valuesOf(
                (truth($isBodyPalace)
                    ? <dynamic>[
                        <String, dynamic>{"kind": "body_palace", "palace": $palace},
                      ]
                    : <dynamic>[]),
              ),
              ...valuesOf(
                invoke(
                  <dynamic>[...valuesOf($majorStars), ...valuesOf($minorStars), ...valuesOf($adjectiveStars)],
                  "flatMap",
                  <dynamic>[
                    (dynamic self, List argv) {
                      final temp24 = arg(argv, 0);
                      dynamic $star = get(temp24, "name");
                      dynamic $scope = get(temp24, "scope");
                      dynamic $mutagen = get(temp24, "mutagen");
                      dynamic $brightness = get(temp24, "brightness");
                      return <dynamic>[
                        <String, dynamic>{"kind": "palace_star", "palace": $palace, "star": $star, "scope": $scope},
                        ...valuesOf(
                          (truth($mutagen)
                              ? <dynamic>[
                                  <String, dynamic>{
                                    "kind": "palace_mutagen",
                                    "palace": $palace,
                                    "change": $mutagen,
                                    "scope": $scope,
                                  },
                                ]
                              : <dynamic>[]),
                        ),
                        ...valuesOf(
                          (truth($mutagen)
                              ? <dynamic>[
                                  <String, dynamic>{
                                    "kind": "star_mutagen",
                                    "palace": $palace,
                                    "star": $star,
                                    "change": $mutagen,
                                    "scope": $scope,
                                  },
                                ]
                              : <dynamic>[]),
                        ),
                        ...valuesOf(
                          (truth($brightness)
                              ? <dynamic>[
                                  <String, dynamic>{
                                    "kind": "palace_brightness",
                                    "palace": $palace,
                                    "star": $star,
                                    "scope": $scope,
                                    "brightness": $brightness,
                                  },
                                ]
                              : <dynamic>[]),
                        ),
                      ];
                    },
                  ],
                ),
              ),
            ];
          },
        ]),
      ),
    ];
  },
  "western": (dynamic self, List argv) {
    dynamic $chart = arg(argv, 0);
    dynamic $facts = <dynamic>[
      <String, dynamic>{"kind": "western_zodiac", "zodiac": "tropical"},
      <String, dynamic>{"kind": "western_house_system", "houseSystem": "whole_sign"},
      ...valuesOf(
        (truth(invoke(numberFn, "isFinite", <dynamic>[get($chart, "ascendant")]))
            ? <dynamic>[
                <String, dynamic>{"kind": "western_geometry_ascendant", "longitude": get($chart, "ascendant")},
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth(invoke(numberFn, "isFinite", <dynamic>[get($chart, "midheaven")]))
            ? <dynamic>[
                <String, dynamic>{"kind": "western_geometry_midheaven", "longitude": get($chart, "midheaven")},
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth(invoke(numberFn, "isFinite", <dynamic>[get($chart, "trueNorthNodeLongitude")]))
            ? <dynamic>[
                <String, dynamic>{
                  "kind": "western_true_node_longitude",
                  "profile": v2_charts_trueLunarNodeProfile,
                  "longitude": get($chart, "trueNorthNodeLongitude"),
                },
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        invoke(fallback(get($chart, "fixedStarLongitudes"), () => <dynamic>[]), "map", <dynamic>[
          (dynamic self, List argv) {
            final temp25 = arg(argv, 0);
            dynamic $star = get(temp25, "star");
            dynamic $longitude = get(temp25, "longitude");
            return <String, dynamic>{
              "kind": "western_fixed_star_longitude",
              "profile": v6_western_fixed_stars_westernFixedStarProfile,
              "star": $star,
              "longitude": $longitude,
            };
          },
        ]),
      ),
      ...valuesOf(
        ((truth(invoke(numberFn, "isFinite", <dynamic>[get($chart, "trueObliquity")])) &&
                truth(get($chart, "regiomontanus")))
            ? <dynamic>[
                <String, dynamic>{"kind": "western_geometry_obliquity", "obliquity": get($chart, "trueObliquity")},
                ...valuesOf(
                  invoke(
                    invoke(get($chart, "positions"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        final temp27 = arg(argv, 0);
                        dynamic $planet = get(temp27, "planet");
                        dynamic $latitude = get(temp27, "latitude");
                        return both(
                          invoke(v6_western_fixed_stars_westernGeometryPlanets, "includes", <dynamic>[$planet]),
                          () => invoke(numberFn, "isFinite", <dynamic>[$latitude]),
                        );
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        final temp26 = arg(argv, 0);
                        dynamic $planet = get(temp26, "planet");
                        dynamic $latitude = get(temp26, "latitude");
                        return <String, dynamic>{
                          "kind": "western_geometry_planet_latitude",
                          "planet": $planet,
                          "latitude": $latitude,
                        };
                      },
                    ],
                  ),
                ),
                ...valuesOf(
                  invoke(
                    invoke(fallback(get($chart, "fixedStarLongitudes"), () => <dynamic>[]), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        final temp29 = arg(argv, 0);
                        dynamic $star = get(temp29, "star");
                        dynamic $latitude = get(temp29, "latitude");
                        return both(
                          invoke(v6_western_fixed_stars_westernAngularStars, "includes", <dynamic>[$star]),
                          () => invoke(numberFn, "isFinite", <dynamic>[$latitude]),
                        );
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        final temp28 = arg(argv, 0);
                        dynamic $star = get(temp28, "star");
                        dynamic $latitude = get(temp28, "latitude");
                        return <String, dynamic>{
                          "kind": "western_geometry_star_latitude",
                          "star": $star,
                          "latitude": $latitude,
                          "profile": v6_western_fixed_stars_westernFixedStarProfile,
                        };
                      },
                    ],
                  ),
                ),
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth((maybeGet(get($chart, "regiomontanus"), "rulesetVersion") == "regiomontanus-3d-v1"))
            ? <dynamic>[
                <String, dynamic>{"kind": "western_profile_system", "profile": "regiomontanus"},
                ...valuesOf(
                  invoke(get(get($chart, "regiomontanus"), "houses"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $longitude = arg(argv, 0);
                      dynamic $index = arg(argv, 1);
                      return <String, dynamic>{
                        "kind": "western_profile_house_sign",
                        "profile": "regiomontanus",
                        "house": plus($index, 1),
                        "sign": get(v2_charts_zodiacNames, keyOf(callFn(v2_charts_signIndex, <dynamic>[$longitude]))),
                      };
                    },
                  ]),
                ),
                ...valuesOf(
                  invoke(get(get($chart, "regiomontanus"), "houses"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $longitude = arg(argv, 0);
                      dynamic $index = arg(argv, 1);
                      return <String, dynamic>{
                        "kind": "western_profile_cusp_longitude",
                        "profile": "regiomontanus",
                        "house": plus($index, 1),
                        "longitude": $longitude,
                      };
                    },
                  ]),
                ),
                ...valuesOf(
                  invoke(get(get($chart, "regiomontanus"), "positions"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp30 = arg(argv, 0);
                      dynamic $planet = get(temp30, "planet");
                      dynamic $house = get(temp30, "house");
                      return <String, dynamic>{
                        "kind": "western_profile_planet_house",
                        "profile": "regiomontanus",
                        "planet": $planet,
                        "house": $house,
                      };
                    },
                  ]),
                ),
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth(get($chart, "sect"))
            ? <dynamic>[
                <String, dynamic>{"kind": "western_sect", "sect": get($chart, "sect")},
              ]
            : <dynamic>[]),
      ),
      <String, dynamic>{
        "kind": "angle_sign",
        "angle": "ascendant",
        "sign": get(v2_charts_zodiacNames, keyOf(callFn(v2_charts_signIndex, <dynamic>[get($chart, "ascendant")]))),
      },
      <String, dynamic>{
        "kind": "angle_sign",
        "angle": "mc",
        "sign": get(v2_charts_zodiacNames, keyOf(callFn(v2_charts_signIndex, <dynamic>[get($chart, "midheaven")]))),
      },
      <String, dynamic>{
        "kind": "angle_sign",
        "angle": "descendant",
        "sign": get(
          v2_charts_zodiacNames,
          keyOf(callFn(v2_charts_signIndex, <dynamic>[plus(get($chart, "ascendant"), 180)])),
        ),
      },
      ...valuesOf(
        invoke(get($chart, "houses"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $longitude = arg(argv, 0);
            dynamic $index = arg(argv, 1);
            return <String, dynamic>{
              "kind": "house_sign",
              "house": plus($index, 1),
              "sign": get(v2_charts_zodiacNames, keyOf(callFn(v2_charts_signIndex, <dynamic>[$longitude]))),
            };
          },
        ]),
      ),
      ...valuesOf(
        invoke(get($chart, "positions"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp31 = arg(argv, 0);
            dynamic $planet = get(temp31, "planet");
            dynamic $longitude = get(temp31, "longitude");
            dynamic $house = get(temp31, "house");
            return <dynamic>[
              <String, dynamic>{"kind": "planet_longitude", "planet": $planet, "longitude": $longitude},
              <String, dynamic>{
                "kind": "planet_sign",
                "planet": $planet,
                "sign": get(v2_charts_zodiacNames, keyOf(callFn(v2_charts_signIndex, <dynamic>[$longitude]))),
              },
              <String, dynamic>{"kind": "planet_house", "planet": $planet, "house": $house},
              ...valuesOf(
                (truth(
                      maybeGet(
                        maybeInvoke(get($chart, "motion"), "find", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $item = arg(argv, 0);
                            return (get($item, "planet") == $planet);
                          },
                        ]),
                        "motion",
                      ),
                    )
                    ? <dynamic>[
                        <String, dynamic>{
                          "kind": "planet_motion",
                          "planet": $planet,
                          "motion": get(
                            invoke(get($chart, "motion"), "find", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $item = arg(argv, 0);
                                return (get($item, "planet") == $planet);
                              },
                            ]),
                            "motion",
                          ),
                        },
                      ]
                    : <dynamic>[]),
              ),
              ...valuesOf(
                (truth(
                      invoke(numberFn, "isFinite", <dynamic>[
                        maybeGet(
                          maybeInvoke(get($chart, "motion"), "find", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $item = arg(argv, 0);
                              return (get($item, "planet") == $planet);
                            },
                          ]),
                          "signedDailyDegrees",
                        ),
                      ]),
                    )
                    ? <dynamic>[
                        <String, dynamic>{
                          "kind": "planet_daily_motion",
                          "planet": $planet,
                          "signedDegrees": get(
                            invoke(get($chart, "motion"), "find", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $item = arg(argv, 0);
                                return (get($item, "planet") == $planet);
                              },
                            ]),
                            "signedDailyDegrees",
                          ),
                        },
                      ]
                    : <dynamic>[]),
              ),
              ...valuesOf(
                ((truth(
                          invoke(
                            <dynamic>["Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn"],
                            "includes",
                            <dynamic>[$planet],
                          ),
                        ) &&
                        truth(
                          invoke(numberFn, "isFinite", <dynamic>[
                            maybeGet(
                              maybeInvoke(get($chart, "motion"), "find", <dynamic>[
                                (dynamic self, List argv) {
                                  dynamic $item = arg(argv, 0);
                                  return (get($item, "planet") == $planet);
                                },
                              ]),
                              "degreesPerDay",
                            ),
                          ]),
                        ))
                    ? <dynamic>[
                        <String, dynamic>{
                          "kind": "planet_hourly_motion",
                          "planet": $planet,
                          "signedDegrees":
                              (get(
                                invoke(get($chart, "motion"), "find", <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $item = arg(argv, 0);
                                    return (get($item, "planet") == $planet);
                                  },
                                ]),
                                "degreesPerDay",
                              ) /
                              24),
                        },
                      ]
                    : <dynamic>[]),
              ),
              ...valuesOf(
                ((truth(invoke(<dynamic>["Moon", "Mars"], "includes", <dynamic>[$planet])) &&
                        truth(
                          invoke(numberFn, "isFinite", <dynamic>[
                            maybeGet(
                              maybeInvoke(get($chart, "motion"), "find", <dynamic>[
                                (dynamic self, List argv) {
                                  dynamic $item = arg(argv, 0);
                                  return (get($item, "planet") == $planet);
                                },
                              ]),
                              "signedHourlyLatitudeDegrees",
                            ),
                          ]),
                        ))
                    ? <dynamic>[
                        <String, dynamic>{
                          "kind": "western_geometry_planet_latitude_motion",
                          "planet": $planet,
                          "signedDegrees": get(
                            invoke(get($chart, "motion"), "find", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $item = arg(argv, 0);
                                return (get($item, "planet") == $planet);
                              },
                            ]),
                            "signedHourlyLatitudeDegrees",
                          ),
                        },
                      ]
                    : <dynamic>[]),
              ),
            ];
          },
        ]),
      ),
      ...valuesOf(
        invoke(get($chart, "aspects"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp32 = arg(argv, 0);
            dynamic $first = get(temp32, "first");
            dynamic $second = get(temp32, "second");
            dynamic $aspect = get(temp32, "name");
            dynamic $orb = get(temp32, "orb");
            return <dynamic>[
              <String, dynamic>{"kind": "aspect", "first": $first, "second": $second, "aspect": $aspect},
              <String, dynamic>{
                "kind": "aspect_orb",
                "first": $first,
                "second": $second,
                "aspect": $aspect,
                "orb": $orb,
              },
            ];
          },
        ]),
      ),
    ];
    return <dynamic>[
      ...valuesOf($facts),
      ...valuesOf(callFn(v5_lilly_houses_lillyHouseFacts, <dynamic>[$facts])),
    ];
    return absent;
  },
};
dynamic v2_charts_trueNorthNode(dynamic self, List argv) {
  dynamic $time = arg(argv, 0);
  final temp33 = callFn(v3_astronomy_GeoMoonState, <dynamic>[$time]);
  dynamic $x = get(temp33, "x");
  dynamic $y = get(temp33, "y");
  dynamic $z = get(temp33, "z");
  dynamic $vx = get(temp33, "vx");
  dynamic $vy = get(temp33, "vy");
  dynamic $vz = get(temp33, "vz");
  dynamic $normal = callFn(v3_astronomy_RotateVector, <dynamic>[
    callFn(v3_astronomy_Rotation_EQJ_ECT, <dynamic>[$time]),
    construct(v3_astronomy_Vector, <dynamic>[
      (($y * $vz) - ($z * $vy)),
      (($z * $vx) - ($x * $vz)),
      (($x * $vy) - ($y * $vx)),
      $time,
    ]),
  ]);
  return callFn(v2_charts_normalize, <dynamic>[
    (orbitAtan2(get($normal, "x"), (-get($normal, "y"))) / v2_charts_radians),
  ]);
  return absent;
}

dynamic v2_charts_calculateWestern(dynamic self, List argv) {
  dynamic $instant = arg(argv, 0);
  dynamic $place = arg(argv, 1);
  dynamic $date = construct(dateFn, <dynamic>[$instant]);
  dynamic $time = callFn(v3_astronomy_MakeTime, <dynamic>[$date]);
  dynamic $rotation = callFn(v3_astronomy_Rotation_EQD_ECT, <dynamic>[$time]);
  dynamic $theta =
      (plus((callFn(v3_astronomy_SiderealTime, <dynamic>[$time]) * 15), get($place, "longitude")) * v2_charts_radians);
  dynamic $latitude = (get($place, "latitude") * v2_charts_radians);
  dynamic $rotate = (dynamic self, List argv) {
    dynamic $x = arg(argv, 0);
    dynamic $y = arg(argv, 1);
    dynamic $z = arg(argv, 2);
    return callFn(v3_astronomy_RotateVector, <dynamic>[
      $rotation,
      construct(v3_astronomy_Vector, <dynamic>[$x, $y, $z, $time]),
    ]);
  };
  dynamic $meridian = callFn($rotate, <dynamic>[orbitCos($theta), orbitSin($theta), 0]);
  dynamic $east = callFn($rotate, <dynamic>[(-orbitSin($theta)), orbitCos($theta), 0]);
  dynamic $zenith = callFn($rotate, <dynamic>[
    (orbitCos($latitude) * orbitCos($theta)),
    (orbitCos($latitude) * orbitSin($theta)),
    orbitSin($latitude),
  ]);
  dynamic $pole = callFn($rotate, <dynamic>[0, 0, 1]);
  dynamic $intersection(dynamic self, List argv) {
    dynamic $normal = arg(argv, 0);
    dynamic $toward = arg(argv, 1);
    dynamic $x = get($normal, "y");
    dynamic $y = (-get($normal, "x"));
    if (truth(relation(invoke(mathClass, "hypot", <dynamic>[$x, $y]), "<", 1e-10))) {
      throw construct(errorFn, <dynamic>["无法计算该地点的黄道轴线。"]);
    }
    dynamic $direction = plus(($x * get($toward, "x")), ($y * get($toward, "y")));
    return callFn(v2_charts_normalize, <dynamic>[
      plus((orbitAtan2($y, $x) / v2_charts_radians), (truth(relation($direction, "<", 0)) ? 180 : 0)),
    ]);
    return absent;
  }

  dynamic $ascendant = callFn($intersection, <dynamic>[$zenith, $east]);
  dynamic $midheaven = callFn($intersection, <dynamic>[$east, $meridian]);
  dynamic $positions = invoke(v2_charts_planets, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $planet = arg(argv, 0);
      dynamic $coordinates = (truth(($planet == "Sun"))
          ? callFn(v3_astronomy_SunPosition, <dynamic>[$time])
          : callFn(v3_astronomy_Ecliptic, <dynamic>[
              callFn(v3_astronomy_GeoVector, <dynamic>[get(v3_astronomy_Body, keyOf($planet)), $time, true]),
            ]));
      return <String, dynamic>{
        "planet": $planet,
        "label": get(v2_charts_planetNames, keyOf($planet)),
        "longitude": get($coordinates, "elon"),
        "latitude": get($coordinates, "elat"),
        "house": plus(
          remainder(
            plus(
              (callFn(v2_charts_signIndex, <dynamic>[get($coordinates, "elon")]) -
                  callFn(v2_charts_signIndex, <dynamic>[$ascendant])),
              12,
            ),
            12,
          ),
          1,
        ),
      };
      return absent;
    },
  ]);
  final temp34 = valuesOf($positions).toList();
  dynamic $sun = arg(temp34, 0);
  dynamic $motion = invoke(v2_charts_planets, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $planet = arg(argv, 0);
      dynamic $coordinatesAt = (dynamic self, List argv) {
        dynamic $offset = arg(argv, 0);
        return (truth(($planet == "Sun"))
            ? callFn(v3_astronomy_SunPosition, <dynamic>[
                callFn(v3_astronomy_MakeTime, <dynamic>[
                  construct(dateFn, <dynamic>[plus($instant, $offset)]),
                ]),
              ])
            : callFn(v3_astronomy_Ecliptic, <dynamic>[
                callFn(v3_astronomy_GeoVector, <dynamic>[
                  get(v3_astronomy_Body, keyOf($planet)),
                  callFn(v3_astronomy_MakeTime, <dynamic>[
                    construct(dateFn, <dynamic>[plus($instant, $offset)]),
                  ]),
                  true,
                ]),
              ]));
      };
      dynamic $before = callFn($coordinatesAt, <dynamic>[(-1800000)]);
      dynamic $after = callFn($coordinatesAt, <dynamic>[1800000]);
      dynamic $longitudeAt = (dynamic self, List argv) {
        dynamic $offset = arg(argv, 0);
        return get(callFn($coordinatesAt, <dynamic>[$offset]), "elon");
      };
      dynamic $speed =
          (callFn(v2_charts_normalize, <dynamic>[plus((get($after, "elon") - get($before, "elon")), 180)]) - 180);
      dynamic $signedDailyDegrees =
          (callFn(v2_charts_normalize, <dynamic>[
            plus((callFn($longitudeAt, <dynamic>[43200000]) - callFn($longitudeAt, <dynamic>[(-43200000)])), 180),
          ]) -
          180);
      return <String, dynamic>{
        "planet": $planet,
        "motion":
            (truth(relation(invoke(mathClass, "abs", <dynamic>[$speed]), "<", v2_charts_westernStationaryHourlyLimit))
            ? "stationary"
            : (truth(relation($speed, "<", 0)) ? "retrograde" : "direct")),
        "degreesPerDay": ($speed * 24),
        "signedDailyDegrees": $signedDailyDegrees,
        "signedHourlyLatitudeDegrees": (get($after, "elat") - get($before, "elat")),
      };
      return absent;
    },
  ]);
  dynamic $sunLongitude = (get($sun, "longitude") * v2_charts_radians);
  dynamic $sunLatitude = (get($sun, "latitude") * v2_charts_radians);
  dynamic $solarAltitudeSine = plus(
    plus(
      ((get($zenith, "x") * orbitCos($sunLatitude)) * orbitCos($sunLongitude)),
      ((get($zenith, "y") * orbitCos($sunLatitude)) * orbitSin($sunLongitude)),
    ),
    (get($zenith, "z") * orbitSin($sunLatitude)),
  );
  dynamic $regioCusps = callFn(v4_regiomontanus_regiomontanusCusps, <dynamic>[$theta, $latitude, $rotate]);
  dynamic $basis = <dynamic>[
    callFn($rotate, <dynamic>[1, 0, 0]),
    callFn($rotate, <dynamic>[0, 1, 0]),
    callFn($rotate, <dynamic>[0, 0, 1]),
  ];
  dynamic $regioPositions = (truth($regioCusps)
      ? invoke($positions, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp35 = arg(argv, 0);
            dynamic $planet = get(temp35, "planet");
            dynamic $longitude = get(temp35, "longitude");
            dynamic $planetLatitude = get(temp35, "latitude");
            dynamic $lon = ($longitude * v2_charts_radians);
            dynamic $lat = ($planetLatitude * v2_charts_radians);
            final temp36 = valuesOf(
              invoke($basis, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $axis = arg(argv, 0);
                  return plus(
                    plus(
                      ((get($axis, "x") * orbitCos($lat)) * orbitCos($lon)),
                      ((get($axis, "y") * orbitCos($lat)) * orbitSin($lon)),
                    ),
                    (get($axis, "z") * orbitSin($lat)),
                  );
                },
              ]),
            ).toList();
            dynamic $x = arg(temp36, 0);
            dynamic $y = arg(temp36, 1);
            dynamic $z = arg(temp36, 2);
            dynamic $house = callFn(v4_regiomontanus_regiomontanusHouse, <dynamic>[
              <String, dynamic>{"x": $x, "y": $y, "z": $z},
              $theta,
              $latitude,
            ]);
            return (truth(($house == null))
                ? <dynamic>[]
                : <dynamic>[
                    <String, dynamic>{"planet": $planet, "house": $house},
                  ]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $regiomontanus = ((truth($regioCusps) && truth((get($regioPositions, "length") == get($positions, "length"))))
      ? <String, dynamic>{"rulesetVersion": "regiomontanus-3d-v1", "houses": $regioCusps, "positions": $regioPositions}
      : absent);
  return <String, dynamic>{
    "julianDay": plus(get($time, "ut"), 2451545),
    "ascendant": $ascendant,
    "midheaven": $midheaven,
    "positions": $positions,
    "motion": $motion,
    "trueNorthNodeLongitude": callFn(v2_charts_trueNorthNode, <dynamic>[$time]),
    "fixedStarLongitudes": callFn(v6_western_fixed_stars_westernFixedStarLongitudes, <dynamic>[$time]),
    "trueObliquity": (orbitAtan2(get($pole, "y"), get($pole, "z")) / v2_charts_radians),
    ...fields(both($regiomontanus, () => <String, dynamic>{"regiomontanus": $regiomontanus})),
    "sect": (truth(relation($solarAltitudeSine, ">", 1e-10))
        ? "day"
        : (truth(relation($solarAltitudeSine, "<", (-1e-10))) ? "night" : null)),
    "houses": invoke(arrayFn, "from", <dynamic>[
      <String, dynamic>{"length": 12},
      (dynamic self, List argv) {
        dynamic $_ = arg(argv, 0);
        dynamic $index = arg(argv, 1);
        return (remainder(plus(callFn(v2_charts_signIndex, <dynamic>[$ascendant]), $index), 12) * 30);
      },
    ]),
    "aspects": invoke($positions, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $index = arg(argv, 1);
        return invoke(invoke($positions, "slice", <dynamic>[plus($index, 1)]), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            dynamic $separation = invoke(mathClass, "abs", <dynamic>[
              (callFn(v2_charts_normalize, <dynamic>[
                    plus((get($first, "longitude") - get($second, "longitude")), 180),
                  ]) -
                  180),
            ]);
            return invoke(
              invoke(v2_charts_aspects, "filter", <dynamic>[
                (dynamic self, List argv) {
                  final temp38 = valuesOf(arg(argv, 0)).toList();
                  dynamic $angle = arg(temp38, 0);
                  return relation(
                    invoke(mathClass, "abs", <dynamic>[($separation - $angle)]),
                    "<=",
                    v2_charts_aspectOrb,
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp37 = valuesOf(arg(argv, 0)).toList();
                  dynamic $angle = arg(temp37, 0);
                  dynamic $name = arg(temp37, 1);
                  return <String, dynamic>{
                    "first": get($first, "planet"),
                    "second": get($second, "planet"),
                    "name": $name,
                    "orb": invoke(mathClass, "abs", <dynamic>[($separation - $angle)]),
                  };
                },
              ],
            );
            return absent;
          },
        ]);
      },
    ]),
  };
  return absent;
}
