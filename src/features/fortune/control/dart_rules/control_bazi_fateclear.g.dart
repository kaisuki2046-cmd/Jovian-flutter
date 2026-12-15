// GENERATED from src/features/fortune/control/bazi-fateclear.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v83_bazi_fateclear_natalLayers = <dynamic>["year", "month", "day", "hour"];
dynamic v83_bazi_fateclear_natalTrineElements = <dynamic>[
  <String, dynamic>{"branches": "申子辰", "element": "水"},
  <String, dynamic>{"branches": "亥卯未", "element": "木"},
  <String, dynamic>{"branches": "寅午戌", "element": "火"},
  <String, dynamic>{"branches": "巳酉丑", "element": "金"},
];
dynamic v83_bazi_fateclear_fateClearBaziPolicy = <String, dynamic>{
  "profile": "fateclear-branch-and-example-v1",
  "monthlyClock": "beijing-instant-solar-term-month",
  "monthlyWindow": "fateclear-full-jie-month-midpoint-v1",
  "dailyClock": v84_bazi_apparent_solar_time_fateClearSolarDayPolicy,
  "balance": v85_bazi_fateclear_balance_fateClearBalancePolicy,
  "clashReview": "fateclear-direct-clash-role-and-combination-v1",
  "combinations": "separate-native-and-moving-branch-positions-no-rescue-inference",
  "examples": "published-civil-birth-and-pillars-with-confirmed-sex-specific-luck",
};
dynamic v83_bazi_fateclear_fateClearJieMonth(dynamic self, List argv) {
  dynamic $at = arg(argv, 0);
  dynamic $previous = invoke(callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$at]), "getPrevJie", <dynamic>[]);
  if (!truth($previous)) {
    return absent;
  }
  dynamic $start = invoke(dateFn, "parse", <dynamic>[
    plus(
      invoke(invoke(invoke($previous, "getSolar", <dynamic>[]), "toYmdHms", <dynamic>[]), "replace", <dynamic>[
        " ",
        "T",
      ]),
      "+08:00",
    ),
  ]);
  dynamic $next = callFn(v28_fortune_preview_nextSolarBoundary, <dynamic>[$at]);
  if (!truth(relation($start, "<=", $at))) {
    return absent;
  }
  dynamic $midpoint = plus($start, invoke(mathClass, "floor", <dynamic>[((get($next, "time") - $start) / 2)]));
  dynamic $representative = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$midpoint]);
  return <String, dynamic>{
    "profile": get(v83_bazi_fateclear_fateClearBaziPolicy, "monthlyWindow"),
    "start": $start,
    "end": get($next, "time"),
    "midpoint": $midpoint,
    "startTerm": invoke($previous, "getName", <dynamic>[]),
    "endTerm": get($next, "name"),
    "annualPillar": invoke($representative, "getYearInGanZhiExact", <dynamic>[]),
    "monthPillar": invoke($representative, "getMonthInGanZhiExact", <dynamic>[]),
  };
  return absent;
}

dynamic v83_bazi_fateclear_stemThemes = <String, dynamic>{
  "正财": "财星",
  "偏财": "财星",
  "正官": "官杀",
  "七杀": "官杀",
  "正印": "印星",
  "偏印": "印星",
  "食神": "食伤",
  "伤官": "食伤",
};
dynamic v83_bazi_fateclear_repeatedMonthStemTheme(dynamic self, List argv) {
  dynamic $dayMaster = arg(argv, 0);
  dynamic $current = arg(argv, 1);
  dynamic $stageStart = arg(argv, 2);
  dynamic $previous = callFn(v83_bazi_fateclear_fateClearJieMonth, <dynamic>[(get($current, "start") - 1)]);
  if ((((!truth($previous) || truth((get($previous, "end") != get($current, "start")))) ||
          truth((get($previous, "annualPillar") != get($current, "annualPillar")))) ||
      truth(relation(get($previous, "start"), "<", $stageStart)))) {
    return absent;
  }
  dynamic $god = get(
    callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($current, "monthPillar"), $dayMaster]),
    "tenGod",
  );
  dynamic $previousGod = get(
    callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($previous, "monthPillar"), $dayMaster]),
    "tenGod",
  );
  dynamic $theme = both($god, () => get(v83_bazi_fateclear_stemThemes, keyOf($god)));
  if (((truth($theme) && truth($previousGod)) &&
      truth(($theme == get(v83_bazi_fateclear_stemThemes, keyOf($previousGod)))))) {
    return <String, dynamic>{"theme": $theme, "previousMonthPillar": get($previous, "monthPillar")};
  }
  return absent;
}

dynamic v83_bazi_fateclear_monthlyExamples = <dynamic>[
  <String, dynamic>{
    "id": "strong_ji_renzi_jiachen",
    "birth": "1959-11-02T17:15:00.000Z",
    "apparentBirth": "1959-11-03T01:16:00Z",
    "genderBasis": "男",
    "pillars": <dynamic>["己亥", "甲戌", "己丑", "乙丑"],
    "year": "壬子",
    "month": "甲辰",
    "strength": "身强",
    "useful": "木",
    "supportive": <dynamic>["水", "金"],
    "adverse": <dynamic>["土"],
  },
  <String, dynamic>{
    "id": "weak_jia_jisi_bingyin",
    "birth": "1979-05-17T10:45:00.000Z",
    "apparentBirth": "1979-05-17T18:34:00Z",
    "genderBasis": "女",
    "pillars": <dynamic>["己未", "己巳", "甲申", "癸酉"],
    "year": "己巳",
    "month": "丙寅",
    "strength": "身弱",
    "useful": "水",
    "supportive": <dynamic>["木"],
    "adverse": <dynamic>["火", "土"],
  },
];
dynamic v83_bazi_fateclear_dailyExamples = <dynamic>[
  <String, dynamic>{
    "id": "strong_gui_bingshen",
    "birth": "1973-09-24T01:45:00.000Z",
    "apparentBirth": "1973-09-24T09:39:00Z",
    "genderBasis": "男",
    "luck": "庚申",
    "date": "1983-09-05",
    "day": "丙申",
    "pillars": <dynamic>["癸丑", "辛酉", "癸亥", "丁巳"],
    "strength": "身强",
    "useful": "火",
    "supportive": <dynamic>["木", "土"],
    "adverse": <dynamic>["水"],
  },
  <String, dynamic>{
    "id": "weak_gui_gengchen",
    "birth": "1980-03-10T22:30:00.000Z",
    "apparentBirth": "1980-03-11T06:05:00Z",
    "genderBasis": "女",
    "luck": "戊寅",
    "date": "1986-02-05",
    "day": "庚辰",
    "pillars": <dynamic>["庚申", "己卯", "癸未", "乙卯"],
    "strength": "身弱",
    "useful": "金",
    "supportive": <dynamic>["水"],
    "adverse": <dynamic>["木", "土"],
  },
];
dynamic v83_bazi_fateclear_balanceExamples = <dynamic>[
  <String, dynamic>{
    "birth": "1961-07-18T18:30:00.000Z",
    "apparentBirth": "1961-07-19T02:09:00Z",
    "genderBasis": "女",
    "pillars": <dynamic>["辛丑", "乙未", "癸丑", "癸丑"],
    "strength": "身弱",
    "useful": "金",
    "supportive": <dynamic>["水"],
    "adverse": <dynamic>["火", "土"],
  },
  <String, dynamic>{
    "birth": "1989-03-19T06:15:00.000Z",
    "apparentBirth": "1989-03-19T13:52:00Z",
    "genderBasis": "男",
    "pillars": <dynamic>["己巳", "丁卯", "戊寅", "己未"],
    "strength": "身强",
    "useful": "水",
    "supportive": <dynamic>["木", "金"],
    "adverse": <dynamic>["土"],
    "neutral": <dynamic>["火"],
  },
  <String, dynamic>{
    "birth": "1973-06-13T10:30:00.000Z",
    "apparentBirth": "1973-06-13T18:15:00Z",
    "genderBasis": "女",
    "pillars": <dynamic>["癸丑", "戊午", "庚辰", "乙酉"],
    "strength": "身强",
    "useful": "水",
    "supportive": <dynamic>["木", "火"],
    "adverse": <dynamic>["土", "金"],
  },
  <String, dynamic>{
    "birth": "1989-05-21T00:00:00.000Z",
    "apparentBirth": "1989-05-21T07:49:00Z",
    "genderBasis": "男",
    "pillars": <dynamic>["己巳", "己巳", "辛巳", "壬辰"],
    "strength": "中和",
    "useful": "水",
    "supportive": <dynamic>["土", "金"],
    "adverse": <dynamic>["木"],
  },
  <String, dynamic>{
    "birth": "1957-03-15T06:30:00.000Z",
    "apparentBirth": "1957-03-15T14:06:30Z",
    "genderBasis": "女",
    "pillars": <dynamic>["丁酉", "癸卯", "丙戌", "乙未"],
    "strength": "身强",
    "useful": "水",
    "supportive": <dynamic>["金"],
    "adverse": <dynamic>["木", "火"],
  },
  <String, dynamic>{
    "birth": "1994-10-09T22:00:00.000Z",
    "apparentBirth": "1994-10-10T05:58:23Z",
    "genderBasis": "女",
    "pillars": <dynamic>["甲戌", "甲戌", "己巳", "丁卯"],
    "strength": "身强",
    "useful": "水",
    "supportive": <dynamic>["木", "金"],
    "adverse": <dynamic>["土"],
  },
  <String, dynamic>{
    "birth": "1964-10-21T17:15:00.000Z",
    "apparentBirth": "1964-10-22T01:16:00Z",
    "genderBasis": "男",
    "pillars": <dynamic>["甲辰", "甲戌", "甲辰", "乙丑"],
    "strength": "身弱",
    "useful": "木",
    "supportive": <dynamic>["水", "金"],
    "adverse": <dynamic>["土"],
  },
  <String, dynamic>{
    "birth": "1963-05-12T07:45:00.000Z",
    "apparentBirth": "1963-05-12T15:34:17Z",
    "genderBasis": "男",
    "pillars": <dynamic>["癸卯", "丁巳", "乙卯", "甲申"],
    "strength": "身弱",
    "useful": "水",
    "supportive": <dynamic>["木"],
    "adverse": <dynamic>["土", "火"],
  },
  <String, dynamic>{
    "birth": "2004-08-22T04:00:00.000Z",
    "apparentBirth": "2004-08-22T11:43:00Z",
    "genderBasis": "女",
    "pillars": <dynamic>["甲申", "壬申", "癸酉", "戊午"],
    "strength": "身强",
    "useful": "火",
    "supportive": <dynamic>["土", "木"],
    "adverse": <dynamic>["金", "水"],
  },
  <String, dynamic>{
    "birth": "2002-02-02T09:15:00.000Z",
    "apparentBirth": "2002-02-02T16:46:00Z",
    "genderBasis": "男",
    "pillars": <dynamic>["辛巳", "辛丑", "辛丑", "丙申"],
    "strength": "身强",
    "useful": "火",
    "supportive": <dynamic>["水", "木"],
    "adverse": <dynamic>["土", "金"],
  },
  <String, dynamic>{
    "birth": "1966-01-08T23:00:00.000Z",
    "apparentBirth": "1966-01-09T06:38:46Z",
    "genderBasis": "女",
    "pillars": <dynamic>["乙巳", "己丑", "戊辰", "乙卯"],
    "strength": "身弱",
    "useful": "火",
    "supportive": <dynamic>["土"],
    "adverse": <dynamic>["水", "木"],
  },
  <String, dynamic>{
    "birth": "1978-07-22T21:15:00.000Z",
    "apparentBirth": "1978-07-23T04:54:13Z",
    "genderBasis": "男",
    "pillars": <dynamic>["戊午", "己未", "丙戌", "庚寅"],
    "strength": "身强",
    "useful": "金",
    "supportive": <dynamic>["水", "土"],
    "adverse": <dynamic>["火", "木"],
  },
  <String, dynamic>{
    "birth": "1987-11-23T06:30:00.000Z",
    "apparentBirth": "1987-11-23T14:29:23Z",
    "genderBasis": "女",
    "pillars": <dynamic>["丁卯", "辛亥", "丙子", "乙未"],
    "strength": "身弱",
    "useful": "木",
    "supportive": <dynamic>["火"],
    "adverse": <dynamic>["土", "金"],
  },
  <String, dynamic>{
    "birth": "1990-06-02T09:45:00.000Z",
    "apparentBirth": "1990-06-02T17:32:00Z",
    "genderBasis": "女",
    "pillars": <dynamic>["庚午", "辛巳", "戊戌", "辛酉"],
    "strength": "身弱",
    "useful": "火",
    "supportive": <dynamic>["土", "木"],
    "adverse": <dynamic>["金"],
  },
];
dynamic v83_bazi_fateclear_fateClearSolarBirth(dynamic self, List argv) {
  dynamic $utc = arg(argv, 0);
  dynamic $longitude = arg(argv, 1);
  dynamic $apparentBornAt = callFn(v84_bazi_apparent_solar_time_apparentSolarEpoch, <dynamic>[
    invoke(dateFn, "parse", <dynamic>[$utc]),
    $longitude,
  ]);
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtCivilClock, <dynamic>[$apparentBornAt]);
  return <String, dynamic>{
    "utc": $utc,
    "apparentBornAt": $apparentBornAt,
    "year": invoke($lunar, "getYearInGanZhiExact", <dynamic>[]),
    "month": invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]),
    "day": invoke($lunar, "getDayInGanZhiExact", <dynamic>[]),
    "hour": invoke($lunar, "getTimeInGanZhi", <dynamic>[]),
  };
  return absent;
}

dynamic v83_bazi_fateclear_matchesPublishedClock(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $row = arg(argv, 1);
  return both(
    (get($natal, "apparentBornAt") != absent),
    () => relation(
      invoke(mathClass, "abs", <dynamic>[
        (get($natal, "apparentBornAt") - invoke(dateFn, "parse", <dynamic>[get($row, "apparentBirth")])),
      ]),
      "<=",
      90000,
    ),
  );
  return absent;
}

dynamic v83_bazi_fateclear_matchesPublishedBirth(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $row = arg(argv, 1);
  dynamic $requireSolarClock = defaultValue(arg(argv, 2), () => true);
  return both(
    both(
      (invoke(dateFn, "parse", <dynamic>[get($row, "birth")]) ==
          invoke(dateFn, "parse", <dynamic>[get($natal, "utc")])),
      () => invoke(v83_bazi_fateclear_natalLayers, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $layer = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return (get($natal, keyOf($layer)) == get(get($row, "pillars"), keyOf($index)));
        },
      ]),
    ),
    () => either(
      callFn(v83_bazi_fateclear_matchesPublishedClock, <dynamic>[$natal, $row]),
      () => both((!truth($requireSolarClock)), () => (get($natal, "apparentBornAt") == absent)),
    ),
  );
  return absent;
}

dynamic v83_bazi_fateclear_fateClearElementDirection(dynamic self, List argv) {
  final temp1 = arg(argv, 0);
  dynamic $sourceReading = get(temp1, "sourceReading");
  dynamic $baseBalance = get(temp1, "baseBalance");
  dynamic $element = arg(argv, 1);
  if (!truth($element)) {
    return absent;
  }
  if (truth($sourceReading)) {
    if (truth(($element == get($sourceReading, "useful")))) {
      return "useful";
    }
    if (truth(
      invoke(get($sourceReading, "supportive"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $value = arg(argv, 0);
          return ($value == $element);
        },
      ]),
    )) {
      return "supportive";
    }
    if (truth(
      invoke(get($sourceReading, "adverse"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $value = arg(argv, 0);
          return ($value == $element);
        },
      ]),
    )) {
      return "adverse";
    }
    if (truth(maybeInvoke(get($sourceReading, "neutral"), "includes", <dynamic>[$element]))) {
      return "neutral";
    }
    return "unlisted";
  }
  if (truth(maybeInvoke(maybeGet($baseBalance, "aligned"), "includes", <dynamic>[$element]))) {
    return "aligns_with_balance";
  }
  if (truth(maybeInvoke(maybeGet($baseBalance, "opposed"), "includes", <dynamic>[$element]))) {
    if (truth((get($baseBalance, "primaryClimate") == $element))) {
      return "climate_review";
    }
    return (truth(
          invoke(get(get($baseBalance, "tongGuan"), "routes"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $route = arg(argv, 0);
              return (get($route, "bridge") == $element);
            },
          ]),
        )
        ? "tong_guan_review"
        : "opposes_balance");
  }
  return absent;
  return absent;
}

dynamic v83_bazi_fateclear_requiresRoleReview = (dynamic self, List argv) {
  dynamic $role = arg(argv, 0);
  return either(($role == "tong_guan_review"), () => ($role == "climate_review"));
};
dynamic v83_bazi_fateclear_isPublishedRole = (dynamic self, List argv) {
  dynamic $role = arg(argv, 0);
  return either(
    either(either(($role == "useful"), () => ($role == "supportive")), () => ($role == "adverse")),
    () => ($role == "neutral"),
  );
};
dynamic v83_bazi_fateclear_fateClearBranchContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $layer = arg(argv, 2);
  dynamic $movingPillar = arg(argv, 3);
  dynamic $reading = arg(argv, 4);
  dynamic $dayMaster = get(get($natal, "day"), keyOf(0));
  dynamic $native = invoke(
    invoke(v83_bazi_fateclear_natalLayers, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $id = arg(argv, 0);
        return either(($id != "hour"), () => $timeKnown);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $id = arg(argv, 0);
        return <String, dynamic>{"id": $id, "pillar": get($natal, keyOf($id))};
      },
    ],
  );
  dynamic $moving = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$movingPillar, $dayMaster]);
  final temp2 = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[
      ...valuesOf($native),
      <String, dynamic>{"id": "flow", "pillar": $movingPillar},
    ],
  ]);
  dynamic $pairs = get(temp2, "pairs");
  dynamic $groups = get(temp2, "groups");
  dynamic $combinations = invoke(
    invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return (get($pair, "kind") == "六合");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          ...fields($pair),
          "origin": (truth(invoke(get($pair, "members"), "includes", <dynamic>["flow"])) ? "flow" : "natal"),
        };
      },
    ],
  );
  dynamic $oppositions = invoke($pairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return (get($pair, "kind") == "六冲");
    },
  ]);
  dynamic $dayClashedByMonth = both(
    ($layer == "month"),
    () => invoke($oppositions, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          invoke(get($pair, "members"), "includes", <dynamic>["day"]),
          () => invoke(get($pair, "members"), "includes", <dynamic>["flow"]),
        );
      },
    ]),
  );
  dynamic $upperPeriods = (truth($dayClashedByMonth)
      ? invoke(fallback(maybeGet($reading, "direction"), () => <dynamic>[]), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $period = arg(argv, 0);
            return invoke(<dynamic>["annual", "decadal"], "includes", <dynamic>[get($period, "layer")]);
          },
        ])
      : <dynamic>[]);
  dynamic $upperOppositions = (truth(get($upperPeriods, "length"))
      ? invoke(
          get(
            callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
              <dynamic>[
                ...valuesOf($native),
                ...valuesOf(
                  invoke($upperPeriods, "map", <dynamic>[
                    (dynamic self, List argv) {
                      final temp3 = arg(argv, 0);
                      dynamic $id = get(temp3, "layer");
                      dynamic $pillar = get(temp3, "pillar");
                      return <String, dynamic>{"id": $id, "pillar": $pillar};
                    },
                  ]),
                ),
              ],
            ]),
            "pairs",
          ),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return (get($pair, "kind") == "六冲");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $trines = invoke($groups, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return (get($group, "kind") == "三合");
    },
  ]);
  dynamic $direction = (dynamic self, List argv) {
    dynamic $element = arg(argv, 0);
    return (((truth($reading) && truth($timeKnown)) &&
            (truth(get($reading, "sourceReading")) || truth((get($reading, "balanceDirectionReady") == true))))
        ? callFn(v83_bazi_fateclear_fateClearElementDirection, <dynamic>[$reading, $element])
        : absent);
  };
  dynamic $movingBranchDirection = callFn($direction, <dynamic>[
    maybeGet(get(get($moving, "hiddenStems"), keyOf(0)), "element"),
  ]);
  dynamic $clashes = invoke(
    invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $column = arg(argv, 0);
        return invoke($oppositions, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              invoke(get($pair, "members"), "includes", <dynamic>["flow"]),
              () => invoke(get($pair, "members"), "includes", <dynamic>[get($column, "id")]),
            );
          },
        ]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $column = arg(argv, 0);
        dynamic $detail = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
          get($column, "pillar"),
          $dayMaster,
        ]);
        dynamic $natalCombinations = invoke(
          invoke($combinations, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get($pair, "origin") == "natal"),
                () => invoke(get($pair, "members"), "includes", <dynamic>[get($column, "id")]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              dynamic $partner = invoke(v83_bazi_fateclear_natalLayers, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $id = arg(argv, 0);
                  return both(
                    ($id != get($column, "id")),
                    () => invoke(get($pair, "members"), "includes", <dynamic>[$id]),
                  );
                },
              ]);
              dynamic $partnerMain = get(
                get(
                  callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, keyOf($partner)), $dayMaster]),
                  "hiddenStems",
                ),
                keyOf(0),
              );
              return <String, dynamic>{
                ...fields($pair),
                "partner": $partner,
                "partnerDirection": callFn($direction, <dynamic>[maybeGet($partnerMain, "element")]),
                "adjacent":
                    (invoke(mathClass, "abs", <dynamic>[
                      (invoke(v83_bazi_fateclear_natalLayers, "indexOf", <dynamic>[$partner]) -
                          invoke(v83_bazi_fateclear_natalLayers, "indexOf", <dynamic>[get($column, "id")])),
                    ]) ==
                    1),
                "opposingColumns": invoke(
                  invoke($oppositions, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return invoke(get($row, "members"), "includes", <dynamic>[$partner]);
                    },
                  ]),
                  "flatMap",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return invoke(get($row, "members"), "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $id = arg(argv, 0);
                          return ($id != $partner);
                        },
                      ]);
                    },
                  ],
                ),
                "upperOppositions": (truth((get($column, "id") == "day"))
                    ? invoke($upperPeriods, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $period = arg(argv, 0);
                          return invoke($upperOppositions, "some", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return both(
                                invoke(get($row, "members"), "includes", <dynamic>[$partner]),
                                () => invoke(get($row, "members"), "includes", <dynamic>[get($period, "layer")]),
                              );
                            },
                          ]);
                        },
                      ])
                    : <dynamic>[]),
              };
              return absent;
            },
          ],
        );
        return <String, dynamic>{
          ...fields($column),
          "branch": get($detail, "branch"),
          "mainQi": get(get($detail, "hiddenStems"), keyOf(0)),
          "element": get($detail, "branchElement"),
          "branchDirection": callFn($direction, <dynamic>[
            maybeGet(get(get($detail, "hiddenStems"), keyOf(0)), "element"),
          ]),
          "natalCombinations": $natalCombinations,
          "hasDirectNatalCombination": (truth(get($natalCombinations, "length"))
              ? true
              : (truth($timeKnown) ? false : absent)),
          "natalTrines": invoke(
            invoke($trines, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $group = arg(argv, 0);
                return both(
                  invoke(get($group, "byBranch"), "every", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $ids = arg(argv, 0);
                      return invoke($ids, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $id = arg(argv, 0);
                          return ($id != "flow");
                        },
                      ]);
                    },
                  ]),
                  () => invoke(get($group, "byBranch"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $ids = arg(argv, 0);
                      return invoke($ids, "includes", <dynamic>[get($column, "id")]);
                    },
                  ]),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $group = arg(argv, 0);
                return <String, dynamic>{
                  "branches": get($group, "values"),
                  "positions": invoke(get($group, "byBranch"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $ids = arg(argv, 0);
                      return invoke($ids, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $id = arg(argv, 0);
                          return ($id != "flow");
                        },
                      ]);
                    },
                  ]),
                };
              },
            ],
          ),
        };
        return absent;
      },
    ],
  );
  dynamic $clashReviewed = (dynamic self, List argv) {
    dynamic $id = arg(argv, 0);
    dynamic $target = invoke($clashes, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $column = arg(argv, 0);
        return (get($column, "id") == $id);
      },
    ]);
    if (!truth($target)) {
      return false;
    }
    dynamic $role = (truth(($layer == "month")) ? $movingBranchDirection : get($target, "branchDirection"));
    return ((((truth($role) && truth(($role != "unlisted"))) &&
                !truth(callFn(v83_bazi_fateclear_requiresRoleReview, <dynamic>[$role]))) &&
            truth((get($target, "hasDirectNatalCombination") != absent)))
        ? true
        : absent);
    return absent;
  };
  dynamic $monthlyDayClash = (truth(($layer == "month"))
      ? invoke($clashes, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $column = arg(argv, 0);
            return (get($column, "id") == "day");
          },
        ])
      : absent);
  dynamic $monthDayClashGeometryVerified =
      (((truth(($layer == "month")) && truth($timeKnown)) && truth((get($natal, "apparentBornAt") != absent)))
      ? true
      : absent);
  dynamic $monthDayClashNatalCombinationsChecked = ((truth($monthDayClashGeometryVerified) && truth($monthlyDayClash))
      ? true
      : absent);
  dynamic $natalTrine = ((truth($monthlyDayClash) && truth($timeKnown))
      ? invoke(v83_bazi_fateclear_natalTrineElements, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get($row, "branches"), "includes", <dynamic>[get($monthlyDayClash, "branch")]);
          },
        ])
      : absent);
  dynamic $natalTrineMembers = (truth($natalTrine)
      ? invoke(
          <dynamic>[...valuesOf(get($natalTrine, "branches"))],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $branch = arg(argv, 0);
              return <String, dynamic>{
                "branch": $branch,
                "positions": invoke(
                  invoke($native, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $column = arg(argv, 0);
                      return (get(get($column, "pillar"), keyOf(1)) == $branch);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $column = arg(argv, 0);
                      return get($column, "id");
                    },
                  ],
                ),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $missingTrineMembers = invoke($natalTrineMembers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (!truth(get(get($row, "positions"), "length")));
    },
  ]);
  dynamic $relatedNatalHalfTrine = ((truth($natalTrine) && truth((get($missingTrineMembers, "length") == 1)))
      ? <String, dynamic>{
          "fullGroup": get($natalTrine, "branches"),
          "element": get($natalTrine, "element"),
          "missingBranch": get(get($missingTrineMembers, keyOf(0)), "branch"),
          "hasCentralBranch": relation(get(get(get($natalTrineMembers, keyOf(1)), "positions"), "length"), ">", 0),
          "members": invoke($natalTrineMembers, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get(get($row, "positions"), "length");
            },
          ]),
          "direction": callFn($direction, <dynamic>[get($natalTrine, "element")]),
        }
      : absent);
  dynamic $calculatedEarth = (maybeGet($reading, "monthlyUsefulnessBasis") == "calculated-earth-transformation");
  dynamic $checkedIncomingDirection =
      (((truth(maybeGet($reading, "publishedReadingVerified")) || truth($calculatedEarth)) &&
          truth(callFn(v83_bazi_fateclear_isPublishedRole, <dynamic>[$movingBranchDirection])))
      ? $movingBranchDirection
      : absent);
  dynamic $natalCombination = (truth((maybeGet(maybeGet($monthlyDayClash, "natalCombinations"), "length") == 1))
      ? get(get($monthlyDayClash, "natalCombinations"), keyOf(0))
      : absent);
  dynamic $checkedAdjacentCombination =
      (((((((((((truth($monthDayClashGeometryVerified) && truth($checkedIncomingDirection)) &&
                                          truth((get($upperPeriods, "length") == 2))) &&
                                      truth($monthlyDayClash)) &&
                                  truth(
                                    callFn(v83_bazi_fateclear_isPublishedRole, <dynamic>[
                                      get($monthlyDayClash, "branchDirection"),
                                    ]),
                                  )) &&
                              truth(maybeGet($natalCombination, "adjacent"))) &&
                          truth(
                            callFn(v83_bazi_fateclear_isPublishedRole, <dynamic>[
                              get($natalCombination, "partnerDirection"),
                            ]),
                          )) &&
                      !truth(get(get($natalCombination, "opposingColumns"), "length"))) &&
                  !truth(get(get($natalCombination, "upperOppositions"), "length"))) &&
              !truth(
                invoke($oppositions, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return both(
                      invoke(get($pair, "members"), "includes", <dynamic>["day"]),
                      () => (!truth(invoke(get($pair, "members"), "includes", <dynamic>["flow"]))),
                    );
                  },
                ]),
              )) &&
          !truth(
            invoke($upperOppositions, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return invoke(get($pair, "members"), "includes", <dynamic>["day"]);
              },
            ]),
          ))
      ? <String, dynamic>{...fields($natalCombination), "dayDirection": get($monthlyDayClash, "branchDirection")}
      : absent);
  dynamic $natalTrineWithDay = maybeInvoke(maybeGet($monthlyDayClash, "natalTrines"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return (get($group, "branches") == maybeGet($natalTrine, "branches"));
    },
  ]);
  dynamic $natalTrineDirection = callFn($direction, <dynamic>[maybeGet($natalTrine, "element")]);
  dynamic $groupPositions = construct(setFn, <dynamic>[
    invoke($natalTrineMembers, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $member = arg(argv, 0);
        return get($member, "positions");
      },
    ]),
  ]);
  dynamic $incomingOpposedPositions = construct(setFn, <dynamic>[
    invoke(
      invoke($native, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $column = arg(argv, 0);
          return (get(get($column, "pillar"), keyOf(1)) == maybeGet($monthlyDayClash, "branch"));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $column = arg(argv, 0);
          return get($column, "id");
        },
      ],
    ),
  ]);
  dynamic $hasCompetingGroupOpposition = invoke(
    <dynamic>[...valuesOf($oppositions), ...valuesOf($upperOppositions)],
    "some",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          invoke(get($pair, "members"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $member = arg(argv, 0);
              return invoke($groupPositions, "has", <dynamic>[$member]);
            },
          ]),
          () =>
              (!(truth(invoke(get($pair, "members"), "includes", <dynamic>["flow"])) &&
                  truth(
                    invoke(get($pair, "members"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $member = arg(argv, 0);
                        return invoke($incomingOpposedPositions, "has", <dynamic>[$member]);
                      },
                    ]),
                  ))),
        );
      },
    ],
  );
  dynamic $publishedGroupDayDirection =
      (((((((truth($monthDayClashGeometryVerified) && truth(maybeGet($reading, "publishedReadingVerified"))) &&
                          truth($checkedIncomingDirection)) &&
                      truth((get($upperPeriods, "length") == 2))) &&
                  truth(callFn(v83_bazi_fateclear_isPublishedRole, <dynamic>[$natalTrineDirection]))) &&
              !truth($hasCompetingGroupOpposition)) &&
          truth(callFn(v83_bazi_fateclear_isPublishedRole, <dynamic>[maybeGet($monthlyDayClash, "branchDirection")])))
      ? maybeGet($monthlyDayClash, "branchDirection")
      : absent);
  dynamic $publishedNatalTrine =
      (((truth($publishedGroupDayDirection) && truth($natalTrine)) && truth($natalTrineWithDay))
      ? <String, dynamic>{
          ...fields($natalTrineWithDay),
          "element": get($natalTrine, "element"),
          "direction": $natalTrineDirection,
          "dayDirection": $publishedGroupDayDirection,
        }
      : absent);
  dynamic $publishedNatalHalfTrine =
      (((((truth($publishedGroupDayDirection) && truth($relatedNatalHalfTrine)) &&
                  !truth(get($relatedNatalHalfTrine, "hasCentralBranch"))) &&
              truth((get($moving, "branch") != get($relatedNatalHalfTrine, "missingBranch")))) &&
          !truth(
            invoke($upperPeriods, "some", <dynamic>[
              (dynamic self, List argv) {
                final temp4 = arg(argv, 0);
                dynamic $pillar = get(temp4, "pillar");
                return (get($pillar, keyOf(1)) == get($relatedNatalHalfTrine, "missingBranch"));
              },
            ]),
          ))
      ? <String, dynamic>{...fields($relatedNatalHalfTrine), "dayDirection": $publishedGroupDayDirection}
      : absent);
  dynamic $monthDayClashReview = both(
    $monthlyDayClash,
    () => <String, dynamic>{
      "natalDay": get($monthlyDayClash, "pillar"),
      "hasRelatedNatalSixCombination": get($monthlyDayClash, "hasDirectNatalCombination"),
      "relatedNatalTrines": get($monthlyDayClash, "natalTrines"),
      "relatedNatalHalfTrine": $relatedNatalHalfTrine,
      "relatedNatalMeetings": invoke(
        invoke($groups, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return both(
              both(
                (get($group, "kind") == "三会"),
                () => invoke(get($group, "byBranch"), "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $ids = arg(argv, 0);
                    return invoke($ids, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $id = arg(argv, 0);
                        return ($id != "flow");
                      },
                    ]);
                  },
                ]),
              ),
              () => invoke(get($group, "byBranch"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $ids = arg(argv, 0);
                  return invoke($ids, "includes", <dynamic>["day"]);
                },
              ]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return <String, dynamic>{
              "branches": get($group, "values"),
              "positions": invoke(get($group, "byBranch"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $ids = arg(argv, 0);
                  return invoke($ids, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $id = arg(argv, 0);
                      return ($id != "flow");
                    },
                  ]);
                },
              ]),
            };
          },
        ],
      ),
      "publishedIncomingDirection": (truth(maybeGet($reading, "publishedReadingVerified"))
          ? $checkedIncomingDirection
          : absent),
      "publishedAdjacentCombination": (truth(maybeGet($reading, "publishedReadingVerified"))
          ? $checkedAdjacentCombination
          : absent),
      "publishedNatalTrine": $publishedNatalTrine,
      "publishedNatalHalfTrine": $publishedNatalHalfTrine,
      "calculatedEarthIncomingDirection": (truth($calculatedEarth) ? $checkedIncomingDirection : absent),
      "calculatedEarthAdjacentCombination": (truth($calculatedEarth) ? $checkedAdjacentCombination : absent),
    },
  );
  dynamic $publishedMonthDayClashReviewed =
      ((truth($monthDayClashGeometryVerified) && truth(maybeGet($monthDayClashReview, "publishedIncomingDirection")))
      ? true
      : absent);
  dynamic $monthDayClashNoNatalCombination = ((truth($monthDayClashGeometryVerified) && truth($monthDayClashReview))
      ? both(
          both(
            both(
              (get($monthDayClashReview, "hasRelatedNatalSixCombination") == false),
              () => (get(get($monthDayClashReview, "relatedNatalTrines"), "length") == 0),
            ),
            () => (!truth(get($monthDayClashReview, "relatedNatalHalfTrine"))),
          ),
          () => (get(get($monthDayClashReview, "relatedNatalMeetings"), "length") == 0),
        )
      : absent);
  return <String, dynamic>{
    "profile": get(v83_bazi_fateclear_fateClearBaziPolicy, "profile"),
    "layer": $layer,
    "clock": (truth(($layer == "month"))
        ? get(v83_bazi_fateclear_fateClearBaziPolicy, "monthlyClock")
        : get(v83_bazi_fateclear_fateClearBaziPolicy, "dailyClock")),
    "timeKnown": $timeKnown,
    "dayMaster": $dayMaster,
    "movingPillar": $movingPillar,
    "movingBranch": get($moving, "branch"),
    "movingElement": get($moving, "branchElement"),
    "movingStemTenGod": get($moving, "tenGod"),
    "movingMainQi": get(get($moving, "hiddenStems"), keyOf(0)),
    "clashes": $clashes,
    "clashedColumns": invoke($clashes, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $column = arg(argv, 0);
        return get($column, "id");
      },
    ]),
    "clashReviewProfile": get(v83_bazi_fateclear_fateClearBaziPolicy, "clashReview"),
    "movingBranchDirection": $movingBranchDirection,
    "dayClashReviewed": callFn($clashReviewed, <dynamic>["day"]),
    "yearClashReviewed": callFn($clashReviewed, <dynamic>["year"]),
    "monthDayClashGeometryVerified": $monthDayClashGeometryVerified,
    "monthDayClashNatalCombinationsChecked": $monthDayClashNatalCombinationsChecked,
    "monthDayClashReview": $monthDayClashReview,
    "publishedMonthDayClashReviewed": $publishedMonthDayClashReviewed,
    "publishedMonthDayClashAdjacentCombination": (truth(maybeGet($monthDayClashReview, "publishedAdjacentCombination"))
        ? true
        : absent),
    "publishedMonthDayClashNatalTrine": (truth($publishedNatalTrine) ? true : absent),
    "publishedMonthDayClashNatalHalfTrine": (truth($publishedNatalHalfTrine) ? true : absent),
    "calculatedEarthMonthDayClashReviewed":
        ((truth($monthDayClashGeometryVerified) &&
            truth(maybeGet($monthDayClashReview, "calculatedEarthIncomingDirection")))
        ? true
        : absent),
    "calculatedEarthMonthDayClashAdjacentCombination":
        (truth(maybeGet($monthDayClashReview, "calculatedEarthAdjacentCombination")) ? true : absent),
    "monthDayClashNoNatalCombination": $monthDayClashNoNatalCombination,
    "movingCombinations": invoke($combinations, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return (get($pair, "origin") == "flow");
      },
    ]),
    "movingTrines": invoke(
      invoke($trines, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return invoke(get($group, "byBranch"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $ids = arg(argv, 0);
              return invoke($ids, "includes", <dynamic>["flow"]);
            },
          ]);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return <String, dynamic>{"branches": get($group, "values"), "positions": get($group, "byBranch")};
        },
      ],
    ),
  };
  return absent;
}

dynamic v83_bazi_fateclear_fateClearMonthlyExample(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $year = arg(argv, 2);
  dynamic $month = arg(argv, 3);
  dynamic $luck = arg(argv, 4);
  if (!truth($timeKnown)) {
    return <String, dynamic>{};
  }
  dynamic $example = invoke(v83_bazi_fateclear_monthlyExamples, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "year") == $year), () => (get($row, "month") == $month)),
        () => callFn(v83_bazi_fateclear_matchesPublishedBirth, <dynamic>[$natal, $row, false]),
      );
    },
  ]);
  if (!truth($example)) {
    return <String, dynamic>{"exampleId": "other"};
  }
  if (!truth($luck)) {
    return <String, dynamic>{"exampleId": get($example, "id")};
  }
  if (truth((get($luck, "genderBasis") != get($example, "genderBasis")))) {
    return <String, dynamic>{"exampleId": "other"};
  }
  return <String, dynamic>{
    "exampleId": get($example, "id"),
    "exampleVerified": true,
    "exampleYear": $year,
    "exampleLuck": get($luck, "pillar"),
    "exampleReading": <String, dynamic>{
      "strength": get($example, "strength"),
      "useful": get($example, "useful"),
      "supportive": get($example, "supportive"),
      "adverse": get($example, "adverse"),
    },
  };
  return absent;
}

dynamic v83_bazi_fateclear_annualFrictionAtKeyColumns(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $luck = arg(argv, 2);
  dynamic $useful = arg(argv, 3);
  dynamic $native = invoke(v83_bazi_fateclear_natalLayers, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $id = arg(argv, 0);
      return <String, dynamic>{"id": $id, "pillar": get($natal, keyOf($id))};
    },
  ]);
  dynamic $roots = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp5 = arg(argv, 0);
      dynamic $pillar = get(temp5, "pillar");
      return invoke(
        get(
          callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$pillar, get(get($natal, "day"), keyOf(0))]),
          "hiddenStems",
        ),
        "some",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "element") == $useful);
          },
        ],
      );
    },
  ]);
  dynamic $keyColumns = construct(setFn, <dynamic>[
    <dynamic>[
      "month",
      "day",
      "decadal",
      ...valuesOf(
        invoke($roots, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "id");
          },
        ]),
      ),
    ],
  ]);
  dynamic $positions = <dynamic>[
    ...valuesOf($native),
    <String, dynamic>{"id": "decadal", "pillar": $luck},
    <String, dynamic>{"id": "annual", "pillar": $year},
  ];
  return invoke(
    invoke(get(callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$positions]), "pairs"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          invoke(<dynamic>["六冲", "相刑", "六害"], "includes", <dynamic>[get($row, "kind")]),
          () => invoke(get($row, "members"), "includes", <dynamic>["annual"]),
        );
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(
          invoke($positions, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return both(
                invoke(get($row, "members"), "includes", <dynamic>[get($position, "id")]),
                () => invoke($keyColumns, "has", <dynamic>[get($position, "id")]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return <String, dynamic>{...fields($position), "kind": get($row, "kind")};
            },
          ],
        );
      },
    ],
  );
  return absent;
}

dynamic v83_bazi_fateclear_fateClearPeriodReading(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $month = arg(argv, 2);
  dynamic $luck = arg(argv, 3);
  dynamic $day = arg(argv, 4);
  dynamic $layers = <dynamic>[
    <String, dynamic>{"layer": "annual", "pillar": $year},
    <String, dynamic>{"layer": "monthly", "pillar": $month},
    ...valuesOf(
      (truth($luck)
          ? <dynamic>[
              <String, dynamic>{"layer": "decadal", "pillar": get($luck, "pillar")},
            ]
          : <dynamic>[]),
    ),
    ...valuesOf(
      (truth($day)
          ? <dynamic>[
              <String, dynamic>{"layer": "daily", "pillar": get($day, "pillar")},
            ]
          : <dynamic>[]),
    ),
  ];
  dynamic $original = both(
    $luck,
    () => invoke(
      <dynamic>[...valuesOf(v83_bazi_fateclear_monthlyExamples), ...valuesOf(v83_bazi_fateclear_dailyExamples)],
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            (get($row, "genderBasis") == get($luck, "genderBasis")),
            () => callFn(v83_bazi_fateclear_matchesPublishedBirth, <dynamic>[$natal, $row, ($day != absent)]),
          );
        },
      ],
    ),
  );
  dynamic $balanceExample = both(
    $luck,
    () => invoke(v83_bazi_fateclear_balanceExamples, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "genderBasis") == get($luck, "genderBasis")),
          () => callFn(v83_bazi_fateclear_matchesPublishedBirth, <dynamic>[$natal, $row]),
        );
      },
    ]),
  );
  dynamic $profile = fallback($original, () => $balanceExample);
  dynamic $baseBalance = ((!truth($original) && truth((get($natal, "apparentBornAt") != absent)))
      ? callFn(v85_bazi_fateclear_balance_fateClearBaseBalance, <dynamic>[$natal])
      : absent);
  dynamic $sourceReading = (truth($profile)
      ? <String, dynamic>{
          "strength": get($profile, "strength"),
          "useful": get($profile, "useful"),
          "supportive": get($profile, "supportive"),
          "adverse": get($profile, "adverse"),
        }
      : ((truth($luck) && truth(maybeGet($baseBalance, "earthTransformation")))
            ? <String, dynamic>{
                "strength": "化土格",
                "useful": "土",
                "supportive": <dynamic>["火", "金"],
                "adverse": <dynamic>["木"],
                "earthTransformation": get($baseBalance, "earthTransformation"),
              }
            : absent));
  dynamic $neutral = ((truth($balanceExample) && truth(hasKey($balanceExample, "neutral")))
      ? get($balanceExample, "neutral")
      : absent);
  dynamic $reading = ((truth($sourceReading) && truth($neutral))
      ? <String, dynamic>{...fields($sourceReading), "neutral": $neutral}
      : $sourceReading);
  dynamic $tag = (dynamic self, List argv) {
    dynamic $element = arg(argv, 0);
    return callFn(v83_bazi_fateclear_fateClearElementDirection, <dynamic>[
      <String, dynamic>{"sourceReading": $reading, "baseBalance": $baseBalance},
      $element,
    ]);
  };
  dynamic $direction = invoke($layers, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp6 = arg(argv, 0);
      dynamic $layer = get(temp6, "layer");
      dynamic $pillar = get(temp6, "pillar");
      dynamic $p = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
        $pillar,
        get(get($natal, "day"), keyOf(0)),
      ]);
      dynamic $main = get(get($p, "hiddenStems"), keyOf(0));
      return <String, dynamic>{
        "layer": $layer,
        "pillar": $pillar,
        "stem": get($p, "stem"),
        "stemElement": get($p, "stemElement"),
        "stemDirection": callFn($tag, <dynamic>[get($p, "stemElement")]),
        "mainQi": maybeGet($main, "stem"),
        "mainElement": maybeGet($main, "element"),
        "mainDirection": callFn($tag, <dynamic>[maybeGet($main, "element")]),
      };
      return absent;
    },
  ]);
  final temp7 = valuesOf($direction).toList();
  dynamic $annual = arg(temp7, 0);
  dynamic $monthly = arg(temp7, 1);
  dynamic $daily = invoke($direction, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "layer") == "daily");
    },
  ]);
  dynamic $usefulSide = (dynamic self, List argv) {
    dynamic $role = arg(argv, 0);
    return either(($role == "useful"), () => ($role == "supportive"));
  };
  dynamic $supportiveYear = both(
    both($sourceReading, () => callFn($usefulSide, <dynamic>[get($annual, "stemDirection")])),
    () => callFn($usefulSide, <dynamic>[get($annual, "mainDirection")]),
  );
  dynamic $ordinaryDirection = both((maybeGet($baseBalance, "strength") != absent), () => ($luck != absent));
  dynamic $supportsBalance = (dynamic self, List argv) {
    dynamic $role = arg(argv, 0);
    return ($role == "aligns_with_balance");
  };
  dynamic $yearAlignedByBalance = both(
    both($ordinaryDirection, () => callFn($supportsBalance, <dynamic>[get($annual, "stemDirection")])),
    () => callFn($supportsBalance, <dynamic>[get($annual, "mainDirection")]),
  );
  dynamic $annualFriction =
      (((!truth($day) && truth($luck)) && (truth($supportiveYear) || truth($yearAlignedByBalance)))
      ? callFn(v83_bazi_fateclear_annualFrictionAtKeyColumns, <dynamic>[
          $natal,
          $year,
          get($luck, "pillar"),
          maybeGet($sourceReading, "useful"),
        ])
      : absent);
  dynamic $annualCoreClashes = maybeInvoke(
    maybeInvoke($annualFriction, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "kind") == "六冲");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp8 = arg(argv, 0);
        dynamic $id = get(temp8, "id");
        dynamic $pillar = get(temp8, "pillar");
        return <String, dynamic>{"id": $id, "pillar": $pillar};
      },
    ],
  );
  dynamic $annualCorePunishmentsAndHarms = maybeInvoke($annualFriction, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") != "六冲");
    },
  ]);
  dynamic $dailyUsefulnessBasis = (!truth($daily)
      ? absent
      : (truth($profile)
            ? "published-natal-reading"
            : (truth($sourceReading)
                  ? "calculated-earth-transformation"
                  : (truth($ordinaryDirection) ? "base-balance-candidate" : absent))));
  dynamic $publishedDaily = (truth(($dailyUsefulnessBasis == "published-natal-reading")) ? $daily : absent);
  dynamic $calculatedEarthDay = (truth(($dailyUsefulnessBasis == "calculated-earth-transformation")) ? $daily : absent);
  dynamic $knownOpposingSides = (dynamic self, List argv) {
    final temp9 = arg(argv, 0);
    dynamic $stemDirection = get(temp9, "stemDirection");
    dynamic $mainDirection = get(temp9, "mainDirection");
    return either(
      both(callFn($usefulSide, <dynamic>[$stemDirection]), () => ($mainDirection == "adverse")),
      () => both(($stemDirection == "adverse"), () => callFn($usefulSide, <dynamic>[$mainDirection])),
    );
  };
  dynamic $sourceDailyExample = both(
    $day,
    () => invoke(v83_bazi_fateclear_dailyExamples, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both(
            callFn(v83_bazi_fateclear_matchesPublishedBirth, <dynamic>[$natal, $row]),
            () => (get($row, "date") == get($day, "solarDate")),
          ),
          () => (get($row, "day") == get($day, "pillar")),
        );
      },
    ]),
  );
  dynamic $publishedReadingVerified =
      ((truth($profile) && truth(callFn(v83_bazi_fateclear_matchesPublishedClock, <dynamic>[$natal, $profile])))
      ? true
      : absent);
  dynamic $publishedMonth = ((!truth($day) && truth($publishedReadingVerified)) ? $monthly : absent);
  dynamic $monthlyUsefulnessBasis = (truth($day)
      ? absent
      : (truth($profile)
            ? (truth($publishedReadingVerified) ? "published-natal-reading" : "legacy-published-civil-match")
            : (truth($sourceReading)
                  ? "calculated-earth-transformation"
                  : (truth($ordinaryDirection) ? "base-balance-candidate" : absent))));
  dynamic $monthlyCalendarOnly = (truth($day)
      ? absent
      : both(
          ($monthlyUsefulnessBasis != "published-natal-reading"),
          () => ($monthlyUsefulnessBasis != "calculated-earth-transformation"),
        ));
  return <String, dynamic>{
    "direction": $direction,
    "archiveLuckConfirmed": (truth($luck) ? true : absent),
    "profileReadingReady": (truth($reading) ? true : absent),
    "baseBalance": $baseBalance,
    "sourceReading": $reading,
    "publishedReadingVerified": $publishedReadingVerified,
    "monthlyUsefulnessBasis": $monthlyUsefulnessBasis,
    "monthlyCalendarOnly": $monthlyCalendarOnly,
    "balanceProfile": maybeGet($baseBalance, "profile"),
    "balanceClimateProfile": (truth($baseBalance)
        ? get(v85_bazi_fateclear_balance_fateClearBalancePolicy, "climate")
        : absent),
    "balanceDirectionReady": (truth($sourceReading) ? false : (truth($ordinaryDirection) ? true : absent)),
    "yearAlignedMonthOpposedByBalance": (truth($sourceReading)
        ? false
        : (((truth($ordinaryDirection) && !truth(maybeGet($annualFriction, "length"))) &&
                  !truth(
                    invoke(
                      <dynamic>[
                        get($annual, "stemDirection"),
                        get($annual, "mainDirection"),
                        get($monthly, "stemDirection"),
                      ],
                      "some",
                      <dynamic>[v83_bazi_fateclear_requiresRoleReview],
                    ),
                  ))
              ? both($yearAlignedByBalance, () => (get($monthly, "stemDirection") == "opposes_balance"))
              : absent)),
    "dayStemAlignedByBalance": (truth($sourceReading)
        ? false
        : (((truth($ordinaryDirection) && truth($daily)) &&
                  !truth(callFn(v83_bazi_fateclear_requiresRoleReview, <dynamic>[get($daily, "stemDirection")])))
              ? callFn($supportsBalance, <dynamic>[get($daily, "stemDirection")])
              : absent)),
    "dayStemBranchOpposedByBalance": (truth($sourceReading)
        ? false
        : (((truth($ordinaryDirection) && truth($daily)) &&
                  !truth(
                    invoke(
                      <dynamic>[get($daily, "stemDirection"), get($daily, "mainDirection")],
                      "some",
                      <dynamic>[v83_bazi_fateclear_requiresRoleReview],
                    ),
                  ))
              ? either(
                  both(
                    callFn($supportsBalance, <dynamic>[get($daily, "stemDirection")]),
                    () => (get($daily, "mainDirection") == "opposes_balance"),
                  ),
                  () => both(
                    (get($daily, "stemDirection") == "opposes_balance"),
                    () => callFn($supportsBalance, <dynamic>[get($daily, "mainDirection")]),
                  ),
                )
              : absent)),
    "annualCoreClashes": $annualCoreClashes,
    "annualCorePunishmentsAndHarms": $annualCorePunishmentsAndHarms,
    "yearFavourableCandidate": (truth(maybeGet($annualFriction, "length")) ? absent : $supportiveYear),
    "monthUsefulYearOther": (truth($sourceReading)
        ? both((get($monthly, "stemDirection") == "useful"), () => (get($annual, "stemDirection") != "useful"))
        : absent),
    "publishedMonthStemDirection": maybeGet($publishedMonth, "stemDirection"),
    "publishedMonthMainDirection": maybeGet($publishedMonth, "mainDirection"),
    "sameAnnualAndMonthlyStemElement": (!truth($day)
        ? (get($annual, "stemElement") == get($monthly, "stemElement"))
        : absent),
    "monthStemAdverse": (truth($sourceReading) ? (get($monthly, "stemDirection") == "adverse") : absent),
    "dailyUsefulnessBasis": $dailyUsefulnessBasis,
    "publishedDayStemDirection": maybeGet($publishedDaily, "stemDirection"),
    "publishedDayMainDirection": maybeGet($publishedDaily, "mainDirection"),
    "sameAnnualAndDailyStemElement": (truth($daily)
        ? (get($annual, "stemElement") == get($daily, "stemElement"))
        : absent),
    "dayStemSupportive": (truth($publishedDaily)
        ? callFn($usefulSide, <dynamic>[get($publishedDaily, "stemDirection")])
        : absent),
    "dayStemBranchOpposed": (truth($publishedDaily) ? callFn($knownOpposingSides, <dynamic>[$publishedDaily]) : absent),
    "calculatedEarthDayStemSupportive": (truth($calculatedEarthDay)
        ? callFn($usefulSide, <dynamic>[get($calculatedEarthDay, "stemDirection")])
        : absent),
    "calculatedEarthDayStemBranchOpposed": (truth($calculatedEarthDay)
        ? callFn($knownOpposingSides, <dynamic>[$calculatedEarthDay])
        : absent),
    "dayUsefulYearOther": (truth($publishedDaily)
        ? both((get($publishedDaily, "stemDirection") == "useful"), () => (get($annual, "stemDirection") != "useful"))
        : absent),
    "dailyCaseId": (truth($day) ? fallback(maybeGet($sourceDailyExample, "id"), () => "other") : absent),
    "dailyCaseVerified": ((truth($sourceDailyExample) && truth($luck))
        ? both(
            (get($sourceDailyExample, "genderBasis") == get($luck, "genderBasis")),
            () => (get($sourceDailyExample, "luck") == get($luck, "pillar")),
          )
        : ((truth($day) && !truth($sourceDailyExample)) ? false : absent)),
  };
  return absent;
}
