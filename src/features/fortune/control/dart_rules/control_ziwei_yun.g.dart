// GENERATED from src/features/fortune/control/ziwei-yun.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v66_ziwei_yun_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v66_ziwei_yun_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v66_ziwei_yun_names = <dynamic>["命宫", "父母", "福德", "田宅", "官禄", "仆役", "迁移", "疾厄", "财帛", "子女", "夫妻", "兄弟"];
dynamic v66_ziwei_yun_majorStars = <dynamic>[
  "紫微",
  "天机",
  "太阳",
  "武曲",
  "天同",
  "廉贞",
  "天府",
  "太阴",
  "贪狼",
  "巨门",
  "天相",
  "天梁",
  "七杀",
  "破军",
];
dynamic v66_ziwei_yun_wealthStars = <dynamic>["紫微", "天府", "武曲", "太阴", "禄存"];
dynamic v66_ziwei_yun_financePalaceStars = <dynamic>[
  ...valuesOf(v66_ziwei_yun_majorStars),
  "文昌",
  "文曲",
  "左辅",
  "右弼",
  "天魁",
  "天钺",
];
dynamic v66_ziwei_yun_financeShaStars = <dynamic>["天空", "地劫", "擎羊", "陀罗", "火星", "铃星"];
dynamic v66_ziwei_yun_transformationStars = <dynamic>[...valuesOf(v66_ziwei_yun_majorStars), "文昌", "文曲", "左辅", "右弼"];
dynamic v66_ziwei_yun_verifiedLeapStars = <dynamic>[
  ...valuesOf(v66_ziwei_yun_financePalaceStars),
  "禄存",
  "擎羊",
  "陀罗",
  "火星",
  "铃星",
  "地劫",
];
dynamic v66_ziwei_yun_mod = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  dynamic $length = defaultValue(arg(argv, 1), () => 12);
  return remainder(plus(remainder($n, $length), $length), $length);
};
dynamic v66_ziwei_yun_dayMs = 86400000;
dynamic v66_ziwei_yun_hourMs = 3600000;
dynamic v66_ziwei_yun_offset = (8 * v66_ziwei_yun_hourMs);
dynamic v66_ziwei_yun_validStem = (dynamic self, List argv) {
  dynamic $s = arg(argv, 0);
  return both((get($s, "length") == 1), () => invoke(v66_ziwei_yun_stems, "includes", <dynamic>[$s]));
};
dynamic v66_ziwei_yun_validBranch = (dynamic self, List argv) {
  dynamic $s = arg(argv, 0);
  return both((get($s, "length") == 1), () => invoke(v66_ziwei_yun_branches, "includes", <dynamic>[$s]));
};
dynamic v66_ziwei_yun_starNames = (dynamic self, List argv) {
  dynamic $p = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke(
          <dynamic>[
            ...valuesOf(get($p, "majorStars")),
            ...valuesOf(get($p, "minorStars")),
            ...valuesOf(get($p, "adjectiveStars")),
          ],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $s = arg(argv, 0);
              return callFn(stringFn, <dynamic>[get($s, "name")]);
            },
          ],
        ),
      ]),
    ),
  ];
};
dynamic v66_ziwei_yun_table = <dynamic>[
  <dynamic>["廉贞", "破军", "武曲", "太阳"],
  <dynamic>["天机", "天梁", "紫微", "太阴"],
  <dynamic>["天同", "天机", "文昌", "廉贞"],
  <dynamic>["太阴", "天同", "天机", "巨门"],
  <dynamic>["贪狼", "太阴", "右弼", "天机"],
  <dynamic>["武曲", "贪狼", "天梁", "文曲"],
  <dynamic>["太阳", "武曲", "天府", "天同"],
  <dynamic>["巨门", "太阳", "文曲", "文昌"],
  <dynamic>["天梁", "紫微", "左辅", "武曲"],
  <dynamic>["破军", "巨门", "太阴", "贪狼"],
];
dynamic v66_ziwei_yun_yunZiweiPolicy = <String, dynamic>{
  "profile": "yun-official-v3-lunar-sequence-v1",
  "table": "yun-geng-tianfu-ke-minor-lu-ji-v1",
  "nominalLeapBirthFinanceProfile": "yun-official-v3-nominal-leap-birth-month-finance-v1",
  "nominalLeapBirthLayerProof": "yun-verified-nominal-intercalary-star-layers-v1",
  "calendar": "lunar-new-year-and-lunar-month-first-day-civil-midnight",
  "monthStem": "five-tigers-named-lunar-month-repeat-in-leap-month-not-jie",
  "monthPalace": "doujun-plus-ordinal-including-whole-leap-month-no-half-month-split",
  "dayPalace": "lunar-month-palace-plus-lunar-day-minus-one",
  "dayClocks": "published-midnight-and-zi-start-daily-witnesses-v1",
  "timingStatus": "same-month-day-clock-comparison-month-boundary-and-birth-leap-unresolved",
  "natalBasis": "compatible-archive-geometry-checked-against-official-synthetic-example",
  "wealth": "explicit-source-star-set-plus-lu-and-palace-context-no-automatic-score",
  "dailyWealth": "named-wealth-or-local-month-day-lu-with-separate-same-recipient-month-day-ji",
  "dailyReading": "located-recipients-and-month-day-finance-seats-v1",
  "dailyFinanceRoles": "named-star-palace-and-lu-qualification-v1",
  "yearFinanceAxis": "annual-wealth-fortune-or-children-property-endpoints-with-year-and-month-contacts",
  "monthFinance": "same-seat-upper-support-and-independently-qualified-finance-star-v1",
  "monthFinanceArea": "located-finance-stars-and-separate-positive-taboo-sha-v1",
  "sunJiCase": "2014-ordinary-and-intercalary-ninth-months-with-the-same-verified-upper-limits",
  "financeSha": "published-six-sha-unique-archived-natal-placements",
  "propertySha": "yun-checked-natal-tianxing-qingyang-and-separate-dahao-v1",
};
dynamic v66_ziwei_yun_yunTransformations(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $minor = defaultValue(arg(argv, 1), () => false);
  if (!truth(callFn(v66_ziwei_yun_validStem, <dynamic>[$stem]))) {
    throw construct(errorFn, <dynamic>["Invalid Yun stem"]);
  }
  return invoke(
    get(v66_ziwei_yun_table, keyOf(invoke(v66_ziwei_yun_stems, "indexOf", <dynamic>[$stem]))),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        dynamic $i = arg(argv, 1);
        return ((truth($minor) && (truth(($i == 1)) || truth(($i == 2))))
            ? <dynamic>[]
            : <dynamic>[
                <String, dynamic>{
                  "star": $star,
                  "kind": get(<dynamic>["禄", "权", "科", "忌"], keyOf($i)),
                },
              ]);
      },
    ],
  );
  return absent;
}

dynamic v66_ziwei_yun_yunMonthPillar(dynamic self, List argv) {
  dynamic $year = arg(argv, 0);
  dynamic $month = arg(argv, 1);
  if ((((!truth(invoke(numberFn, "isInteger", <dynamic>[$year])) ||
              !truth(invoke(numberFn, "isInteger", <dynamic>[$month]))) ||
          truth(relation($month, "<", 1))) ||
      truth(relation($month, ">", 12)))) {
    throw construct(errorFn, <dynamic>["Invalid Yun lunar month"]);
  }
  dynamic $yearStem = callFn(v66_ziwei_yun_mod, <dynamic>[($year - 4), 10]);
  return plus(
    get(v66_ziwei_yun_stems, keyOf(remainder((plus(plus((remainder($yearStem, 5) * 2), 2), $month) - 1), 10))),
    get(v66_ziwei_yun_branches, keyOf(remainder(plus($month, 1), 12))),
  );
  return absent;
}

dynamic v66_ziwei_yun_yunLifeBranch(dynamic self, List argv) {
  dynamic $yearBranch = arg(argv, 0);
  dynamic $birthMonth = arg(argv, 1);
  dynamic $birthHour = arg(argv, 2);
  dynamic $monthOrdinal = arg(argv, 3);
  dynamic $lunarDay = defaultValue(arg(argv, 4), () => 1);
  if (((((((((((!truth(callFn(v66_ziwei_yun_validBranch, <dynamic>[$yearBranch])) ||
                                          !truth(callFn(v66_ziwei_yun_validBranch, <dynamic>[$birthHour]))) ||
                                      !truth(invoke(numberFn, "isInteger", <dynamic>[$birthMonth]))) ||
                                  truth(relation($birthMonth, "<", 1))) ||
                              truth(relation($birthMonth, ">", 12))) ||
                          !truth(invoke(numberFn, "isInteger", <dynamic>[$monthOrdinal]))) ||
                      truth(relation($monthOrdinal, "<", 0))) ||
                  truth(relation($monthOrdinal, ">", 12))) ||
              !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarDay]))) ||
          truth(relation($lunarDay, "<", 1))) ||
      truth(relation($lunarDay, ">", 30)))) {
    throw construct(errorFn, <dynamic>["Invalid Yun palace basis"]);
  }
  return get(
    v66_ziwei_yun_branches,
    keyOf(
      callFn(v66_ziwei_yun_mod, <dynamic>[
        (plus(
              plus(
                plus(
                  plus((invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[$yearBranch]) - $birthMonth), 1),
                  invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[$birthHour]),
                ),
                $monthOrdinal,
              ),
              $lunarDay,
            ) -
            1),
      ]),
    ),
  );
  return absent;
}

dynamic v66_ziwei_yun_yunPalaceName(dynamic self, List argv) {
  dynamic $lifeBranch = arg(argv, 0);
  dynamic $palaceBranch = arg(argv, 1);
  if ((!truth(callFn(v66_ziwei_yun_validBranch, <dynamic>[$lifeBranch])) ||
      !truth(callFn(v66_ziwei_yun_validBranch, <dynamic>[$palaceBranch])))) {
    throw construct(errorFn, <dynamic>["Invalid Yun palace branch"]);
  }
  return get(
    v66_ziwei_yun_names,
    keyOf(
      callFn(v66_ziwei_yun_mod, <dynamic>[
        (invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[$palaceBranch]) -
            invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[$lifeBranch])),
      ]),
    ),
  );
  return absent;
}

dynamic v66_ziwei_yun_agreesWithNominalLeapChart(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $hour = arg(argv, 1);
  dynamic $date = get(get($natal, "rawDates"), "lunarDate");
  dynamic $solar = both(
    (kindOf(get($natal, "solarDate")) == "string"),
    () => invoke(get($natal, "solarDate"), "match", <dynamic>[
      RegExp("^(\\d{4})-(\\d{1,2})-(\\d{1,2})\$", caseSensitive: true, unicode: false),
    ]),
  );
  if (((!truth($solar) || truth(($hour == "子"))) ||
      (truth((get($natal, "gender") != "男")) && truth((get($natal, "gender") != "女"))))) {
    return false;
  }
  dynamic $dateStr = plus(
    plus(plus(plus(get($solar, keyOf(1)), "-"), invoke(get($solar, keyOf(2)), "padStart", <dynamic>[2, "0"])), "-"),
    invoke(get($solar, keyOf(3)), "padStart", <dynamic>[2, "0"]),
  );
  dynamic $civilNoon = invoke(dateFn, "parse", <dynamic>[plus($dateStr, "T12:00:00+08:00")]);
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$civilNoon])) ||
      truth(
        (invoke(invoke(construct(dateFn, <dynamic>[$civilNoon]), "toISOString", <dynamic>[]), "slice", <dynamic>[
              0,
              10,
            ]) !=
            $dateStr),
      ))) {
    return false;
  }
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$civilNoon]);
  if (((truth((invoke($lunar, "getYear", <dynamic>[]) != get($date, "lunarYear"))) ||
          truth((invoke($lunar, "getMonth", <dynamic>[]) != (-get($date, "lunarMonth"))))) ||
      truth((invoke($lunar, "getDay", <dynamic>[]) != get($date, "lunarDay"))))) {
    return false;
  }
  dynamic $expected = invoke(
    invoke((ziweiAstro()), "withOptions", <dynamic>[
      <String, dynamic>{
        "dateStr": $dateStr,
        "timeIndex": invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[$hour]),
        "gender": get($natal, "gender"),
        "fixLeap": false,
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
  dynamic $archived = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return invoke(
        <dynamic>[
          ...valuesOf(get($palace, "majorStars")),
          ...valuesOf(get($palace, "minorStars")),
          ...valuesOf(get($palace, "adjectiveStars")),
        ],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            return get($star, "name");
          },
        ],
      );
    },
  ]);
  if (truth(
    invoke(v66_ziwei_yun_verifiedLeapStars, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return (get(
              invoke($archived, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $name = arg(argv, 0);
                  return ($name == $star);
                },
              ]),
              "length",
            ) !=
            1);
      },
    ]),
  )) {
    return false;
  }
  return invoke(get($expected, "palaces"), "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      dynamic $actual = invoke(get($natal, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return (get($seat, "earthlyBranch") == get($palace, "earthlyBranch"));
        },
      ]);
      return both(
        both(
          both(
            both(
              both(
                both(
                  both(
                    both(
                      (get($actual, "name") == get($palace, "name")),
                      () => (get($actual, "heavenlyStem") == get($palace, "heavenlyStem")),
                    ),
                    () => (get($actual, "isBodyPalace") == get($palace, "isBodyPalace")),
                  ),
                  () =>
                      (callFn(v66_ziwei_yun_mod, <dynamic>[get(get($actual, "ages"), keyOf(0))]) ==
                      callFn(v66_ziwei_yun_mod, <dynamic>[get(get($palace, "ages"), keyOf(0))])),
                ),
                () =>
                    (maybeGet(maybeGet(get($actual, "decadal"), "range"), keyOf(0)) ==
                    get(get(get($palace, "decadal"), "range"), keyOf(0))),
              ),
              () =>
                  (maybeGet(maybeGet(get($actual, "decadal"), "range"), keyOf(1)) ==
                  get(get(get($palace, "decadal"), "range"), keyOf(1))),
            ),
            () => (maybeGet(get($actual, "decadal"), "heavenlyStem") == get(get($palace, "decadal"), "heavenlyStem")),
          ),
          () => (maybeGet(get($actual, "decadal"), "earthlyBranch") == get(get($palace, "decadal"), "earthlyBranch")),
        ),
        () => invoke(
          <dynamic>["majorStars", "minorStars", "adjectiveStars"],
          "every",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $layer = arg(argv, 0);
              dynamic $actualStars = construct(setFn, <dynamic>[
                invoke(get($actual, keyOf($layer)), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $star = arg(argv, 0);
                    return get($star, "name");
                  },
                ]),
              ]);
              dynamic $expectedStars = construct(setFn, <dynamic>[
                invoke(get($palace, keyOf($layer)), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $star = arg(argv, 0);
                    return get($star, "name");
                  },
                ]),
              ]);
              return invoke(v66_ziwei_yun_verifiedLeapStars, "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $star = arg(argv, 0);
                  return (invoke($actualStars, "has", <dynamic>[$star]) ==
                      invoke($expectedStars, "has", <dynamic>[$star]));
                },
              ]);
              return absent;
            },
          ],
        ),
      );
      return absent;
    },
  ]);
  return absent;
}

dynamic v66_ziwei_yun_readNatal(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $date = maybeGet(get($natal, "rawDates"), "lunarDate");
  dynamic $chinese = maybeGet(get($natal, "rawDates"), "chineseDate");
  if ((((((((((((((!truth($date) || !truth(invoke(numberFn, "isInteger", <dynamic>[get($date, "lunarYear")]))) ||
                                                  !truth(
                                                    invoke(numberFn, "isInteger", <dynamic>[get($date, "lunarMonth")]),
                                                  )) ||
                                              truth(relation(get($date, "lunarMonth"), "<", 1))) ||
                                          truth(relation(get($date, "lunarMonth"), ">", 12))) ||
                                      !truth(invoke(numberFn, "isInteger", <dynamic>[get($date, "lunarDay")]))) ||
                                  truth(relation(get($date, "lunarDay"), "<", 1))) ||
                              truth(relation(get($date, "lunarDay"), ">", 30))) ||
                          truth((kindOf(get($date, "isLeap")) != "boolean"))) ||
                      !truth(invoke(arrayFn, "isArray", <dynamic>[get($natal, "palaces")]))) ||
                  truth((get(get($natal, "palaces"), "length") != 12))) ||
              truth(
                (get(
                      construct(setFn, <dynamic>[
                        invoke(get($natal, "palaces"), "map", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $p = arg(argv, 0);
                            return get($p, "index");
                          },
                        ]),
                      ]),
                      "size",
                    ) !=
                    12),
              )) ||
          truth(
            (get(
                  construct(setFn, <dynamic>[
                    invoke(get($natal, "palaces"), "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return get($p, "earthlyBranch");
                      },
                    ]),
                  ]),
                  "size",
                ) !=
                12),
          )) ||
      truth(
        invoke(get($natal, "palaces"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return either(
              either(
                either(
                  either(
                    (!truth(invoke(numberFn, "isInteger", <dynamic>[get($p, "index")]))),
                    () => relation(get($p, "index"), "<", 0),
                  ),
                  () => relation(get($p, "index"), ">", 11),
                ),
                () =>
                    (get(
                      v66_ziwei_yun_branches,
                      keyOf(callFn(v66_ziwei_yun_mod, <dynamic>[plus(get($p, "index"), 2)])),
                    ) !=
                    get($p, "earthlyBranch")),
              ),
              () => (!truth(
                invoke(
                  <dynamic>[get($p, "majorStars"), get($p, "minorStars"), get($p, "adjectiveStars"), get($p, "ages")],
                  "every",
                  <dynamic>[get(arrayFn, "isArray")],
                ),
              )),
            );
          },
        ]),
      ))) {
    return absent;
  }
  dynamic $hour = maybeGet(maybeGet($chinese, "hourly"), keyOf(1));
  dynamic $birthStem = maybeGet(maybeGet($chinese, "yearly"), keyOf(0));
  if (((((!truth($hour) || !truth($birthStem)) || !truth(callFn(v66_ziwei_yun_validBranch, <dynamic>[$hour]))) ||
          !truth(callFn(v66_ziwei_yun_validStem, <dynamic>[$birthStem]))) ||
      truth(
        (get(v66_ziwei_yun_stems, keyOf(callFn(v66_ziwei_yun_mod, <dynamic>[(get($date, "lunarYear") - 4), 10]))) !=
            $birthStem),
      ))) {
    return absent;
  }
  dynamic $life = get(
    v66_ziwei_yun_branches,
    keyOf(
      callFn(v66_ziwei_yun_mod, <dynamic>[
        ((plus(2, get($date, "lunarMonth")) - 1) - invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[$hour])),
      ]),
    ),
  );
  if (truth(
    invoke(get($natal, "palaces"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (callFn(v66_ziwei_yun_yunPalaceName, <dynamic>[$life, get($p, "earthlyBranch")]) != get($p, "name"));
      },
    ]),
  )) {
    return absent;
  }
  dynamic $required = <dynamic>[...valuesOf(v66_ziwei_yun_transformationStars), "禄存", "擎羊", "陀罗", "地劫"];
  if ((truth(
        invoke($required, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            return (get(
                  invoke(
                    invoke(get($natal, "palaces"), "flatMap", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $p = arg(argv, 0);
                        return <dynamic>[
                          ...valuesOf(get($p, "majorStars")),
                          ...valuesOf(get($p, "minorStars")),
                          ...valuesOf(get($p, "adjectiveStars")),
                        ];
                      },
                    ]),
                    "filter",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $s = arg(argv, 0);
                        return (get($s, "name") == $star);
                      },
                    ],
                  ),
                  "length",
                ) !=
                1);
          },
        ]),
      ) ||
      truth(
        invoke(get($natal, "palaces"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return (!truth(callFn(v66_ziwei_yun_validStem, <dynamic>[get($p, "heavenlyStem")])));
          },
        ]),
      ))) {
    return absent;
  }
  if ((truth(
        invoke(get($natal, "palaces"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return either(
              (!truth(get(get($p, "ages"), "length"))),
              () => invoke(get($p, "ages"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $age = arg(argv, 0);
                  return either(
                    either((!truth(invoke(numberFn, "isInteger", <dynamic>[$age]))), () => relation($age, "<", 1)),
                    () => (callFn(v66_ziwei_yun_mod, <dynamic>[($age - get(get($p, "ages"), keyOf(0)))]) != 0),
                  );
                },
              ]),
            );
          },
        ]),
      ) ||
      truth(
        (get(
              construct(setFn, <dynamic>[
                invoke(get($natal, "palaces"), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $p = arg(argv, 0);
                    return callFn(v66_ziwei_yun_mod, <dynamic>[get(get($p, "ages"), keyOf(0))]);
                  },
                ]),
              ]),
              "size",
            ) !=
            12),
      ))) {
    return absent;
  }
  if ((truth(get($date, "isLeap")) &&
      !truth(callFn(v66_ziwei_yun_agreesWithNominalLeapChart, <dynamic>[$natal, $hour])))) {
    return absent;
  }
  return <String, dynamic>{
    "birthYear": get($date, "lunarYear"),
    "birthMonth": get($date, "lunarMonth"),
    "birthHour": $hour,
    "birthStem": $birthStem,
    "leap": get($date, "isLeap"),
  };
  return absent;
}

dynamic v66_ziwei_yun_lunarCalendar = lunarLibrary;
dynamic v66_ziwei_yun_yunFinancePalaceScopes(dynamic self, List argv) {
  dynamic $frame = arg(argv, 0);
  dynamic $palace = arg(argv, 1);
  return <dynamic>[
    ...valuesOf((truth((get($palace, "natalName") == "财帛")) ? <dynamic>["natal"] : <dynamic>[])),
    ...valuesOf(
      ((truth(get($frame, "decadeLifeBranch")) &&
              truth(
                (callFn(v66_ziwei_yun_yunPalaceName, <dynamic>[
                      get($frame, "decadeLifeBranch"),
                      get($palace, "branch"),
                    ]) ==
                    "财帛"),
              ))
          ? <dynamic>["decadal"]
          : <dynamic>[]),
    ),
    ...valuesOf((truth((get($palace, "yearlyName") == "财帛")) ? <dynamic>["yearly"] : <dynamic>[])),
    ...valuesOf((truth((get($palace, "monthlyName") == "财帛")) ? <dynamic>["monthly"] : <dynamic>[])),
    ...valuesOf((truth((get($palace, "dailyName") == "财帛")) ? <dynamic>["daily"] : <dynamic>[])),
  ];
  return absent;
}

dynamic v66_ziwei_yun_yunSunJiCaseWindow(dynamic self, List argv) {
  dynamic $lunarYear = 2014;
  final temp1 = valuesOf(
    invoke(
      <dynamic>[9, (-9), 10],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $month = arg(argv, 0);
          return invoke(dateFn, "parse", <dynamic>[
            plus(
              invoke(
                invoke(
                  invoke(get(v66_ziwei_yun_lunarCalendar, "Lunar"), "fromYmd", <dynamic>[$lunarYear, $month, 1]),
                  "getSolar",
                  <dynamic>[],
                ),
                "toYmd",
                <dynamic>[],
              ),
              "T00:00:00+08:00",
            ),
          ]);
        },
      ],
    ),
  ).toList();
  dynamic $start = arg(temp1, 0);
  dynamic $transition = arg(temp1, 1);
  dynamic $end = arg(temp1, 2);
  return <String, dynamic>{"lunarYear": $lunarYear, "start": $start, "transition": $transition, "end": $end};
  return absent;
}

dynamic v66_ziwei_yun_yunSunJiCaseEvidence(dynamic self, List argv) {
  dynamic $rows = arg(argv, 0);
  dynamic $window = arg(argv, 1);
  final temp2 = valuesOf($rows).toList();
  dynamic $ordinary = arg(temp2, 0);
  dynamic $intercalary = arg(temp2, 1);
  if (((((((((((((((((truth((get($rows, "length") != 2)) || !truth($ordinary)) || !truth($intercalary)) ||
                                                          truth(get($ordinary, "leap"))) ||
                                                      !truth(get($intercalary, "leap"))) ||
                                                  truth(
                                                    invoke($rows, "some", <dynamic>[
                                                      (dynamic self, List argv) {
                                                        dynamic $row = arg(argv, 0);
                                                        return (get($row, "profile") !=
                                                            get(v66_ziwei_yun_yunZiweiPolicy, "profile"));
                                                      },
                                                    ]),
                                                  )) ||
                                              truth((get($ordinary, "start") != get($window, "start")))) ||
                                          truth((get($ordinary, "end") != get($window, "transition")))) ||
                                      truth((get($intercalary, "start") != get($window, "transition")))) ||
                                  truth((get($intercalary, "end") != get($window, "end")))) ||
                              truth((get($ordinary, "yearBranch") != get($intercalary, "yearBranch")))) ||
                          truth((get($ordinary, "yearStem") != get($intercalary, "yearStem")))) ||
                      truth((get($ordinary, "decadeLifeBranch") != get($intercalary, "decadeLifeBranch")))) ||
                  truth((get($ordinary, "decadeStem") != get($intercalary, "decadeStem")))) ||
              truth((get($ordinary, "minorLifeBranch") != get($intercalary, "minorLifeBranch")))) ||
          truth((get($ordinary, "minorStem") != get($intercalary, "minorStem")))) ||
      !truth(
        invoke($rows, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                both(
                  both((get($row, "scope") == "monthly"), () => (get($row, "lunarYear") == get($window, "lunarYear"))),
                  () => (get($row, "lunarMonth") == 9),
                ),
                () => (get($row, "decadeLifeBranch") != absent),
              ),
              () =>
                  (callFn(v66_ziwei_yun_yunPalaceName, <dynamic>[
                    get($row, "decadeLifeBranch"),
                    get($row, "yearBranch"),
                  ]) ==
                  "官禄"),
            );
          },
        ]),
      ))) {
    return absent;
  }
  dynamic $upperScopes = <dynamic>["decadal", "yearly", "minor"];
  dynamic $occurrence(dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    dynamic $sourceScope = arg(argv, 1);
    dynamic $sourceStem = get(<String, dynamic>{
      "decadal": get($row, "decadeStem"),
      "yearly": get($row, "yearStem"),
      "minor": get($row, "minorStem"),
      "monthly": get(get($row, "monthPillar"), keyOf(0)),
    }, keyOf($sourceScope));
    dynamic $contacts = invoke(get($row, "contacts"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return both(
          both((get($contact, "sourceScope") == $sourceScope), () => (get($contact, "star") == "太阳")),
          () => (get($contact, "kind") == "忌"),
        );
      },
    ]);
    if ((((!truth($sourceStem) || truth((get($contacts, "length") != 1))) ||
            truth((get(get($contacts, keyOf(0)), "sourceStem") != $sourceStem))) ||
        truth((get(get($contacts, keyOf(0)), "branch") != get($row, "yearBranch"))))) {
      return absent;
    }
    return <String, dynamic>{
      "sourceScope": $sourceScope,
      "sourceStem": $sourceStem,
      "star": "太阳",
      "branch": get($row, "yearBranch"),
    };
    return absent;
  }

  dynamic $upper = invoke($upperScopes, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $scope = arg(argv, 0);
      dynamic $first = callFn($occurrence, <dynamic>[$ordinary, $scope]);
      dynamic $second = callFn($occurrence, <dynamic>[$intercalary, $scope]);
      return (((truth($first) && truth($second)) && truth((get($first, "sourceStem") == get($second, "sourceStem"))))
          ? <dynamic>[$first]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $months = invoke($rows, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $monthly = callFn($occurrence, <dynamic>[$row, "monthly"]);
      if ((((!truth($monthly) || truth((get($row, "financeMonthEnd") == absent))) ||
              truth(relation(get($row, "financeMonthEnd"), "<=", get($row, "start")))) ||
          truth(relation(get($row, "financeMonthEnd"), ">=", get($row, "end"))))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{
          "start": invoke(construct(dateFn, <dynamic>[get($row, "start")]), "toISOString", <dynamic>[]),
          "end": invoke(construct(dateFn, <dynamic>[get($row, "end")]), "toISOString", <dynamic>[]),
          "matchedEnd": invoke(construct(dateFn, <dynamic>[get($row, "financeMonthEnd")]), "toISOString", <dynamic>[]),
          "leap": get($row, "leap"),
          "monthPillar": get($row, "monthPillar"),
          "monthLifeBranch": get($row, "monthLifeBranch"),
          "scopes": <dynamic>[...valuesOf($upperScopes), "monthly"],
          "monthly": $monthly,
        },
      ];
      return absent;
    },
  ]);
  if ((truth((get($upper, "length") != get($upperScopes, "length"))) ||
      truth((get($months, "length") != get($rows, "length"))))) {
    return absent;
  }
  return <String, dynamic>{
    "lunarYear": get($window, "lunarYear"),
    "yearLifeBranch": get($ordinary, "yearBranch"),
    "upper": $upper,
    "months": $months,
    "occurrenceCount": plus(get($upper, "length"), get($months, "length")),
  };
  return absent;
}

dynamic v66_ziwei_yun_buildYunZiweiWindow(dynamic self, List argv) {
  dynamic $window = arg(argv, 0);
  dynamic $period = arg(argv, 1);
  dynamic $natal = arg(argv, 2);
  dynamic $decades = arg(argv, 3);
  if ((((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "start")])) ||
              !truth(invoke(numberFn, "isSafeInteger", <dynamic>[get($window, "end")]))) ||
          truth(relation(get($window, "start"), ">=", get($window, "end")))) ||
      truth(relation((get($window, "end") - get($window, "start")), ">", (368 * v66_ziwei_yun_dayMs))))) {
    throw construct(errorFn, <dynamic>["Invalid Yun window"]);
  }
  dynamic $birth = callFn(v66_ziwei_yun_readNatal, <dynamic>[$natal]);
  if (!truth($birth)) {
    return <String, dynamic>{
      "status": "unavailable",
      "warnings": <dynamic>["紫微雲缺少可核验的生月、十二宫、小限年龄或唯一星位依据"],
      "rows": <dynamic>[],
    };
  }
  if ((truth(get($birth, "leap")) && truth(($period != "month")))) {
    return <String, dynamic>{
      "status": "unavailable",
      "warnings": <dynamic>["紫微雲名义闰生月暂仅核验月财章节"],
      "rows": <dynamic>[],
    };
  }
  dynamic $profile = (truth(get($birth, "leap"))
      ? get(v66_ziwei_yun_yunZiweiPolicy, "nominalLeapBirthFinanceProfile")
      : get(v66_ziwei_yun_yunZiweiPolicy, "profile"));
  dynamic $birthMonthEvidence = (truth(get($birth, "leap"))
      ? <String, dynamic>{
          "birthMonthBasis": "nominal-intercalary-month",
          "birthLunarMonth": get($birth, "birthMonth"),
          "birthMonthLayerProof": get(v66_ziwei_yun_yunZiweiPolicy, "nominalLeapBirthLayerProof"),
        }
      : absent);
  dynamic $placementsByName = construct(mapFn, <dynamic>[]);
  for (final loop3 in valuesOf(get($natal, "palaces"))) {
    dynamic $palace = loop3;
    {
      for (final loop4 in valuesOf(<dynamic>[
        ...valuesOf(get($palace, "majorStars")),
        ...valuesOf(get($palace, "minorStars")),
        ...valuesOf(get($palace, "adjectiveStars")),
      ])) {
        dynamic $star = loop4;
        {
          dynamic $name = callFn(stringFn, <dynamic>[get($star, "name")]);
          if ((truth(get($birth, "leap")) && truth(($name == "天空")))) {
            continue;
          }
          if (!truth(invoke($placementsByName, "has", <dynamic>[$name]))) {
            invoke($placementsByName, "set", <dynamic>[$name, <dynamic>[]]);
          }
          invoke(invoke($placementsByName, "get", <dynamic>[$name]), "push", <dynamic>[get($palace, "earthlyBranch")]);
        }
      }
    }
  }
  dynamic $starPlacements = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return fallback(invoke($placementsByName, "get", <dynamic>[$star]), () => <dynamic>[]);
  };
  dynamic $native = (((truth(($period == "month")) || truth(($period == "day"))) && !truth(get($birth, "leap")))
      ? callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal])
      : absent);
  dynamic $verifiedMajors = (truth((maybeGet($native, "status") == "ready"))
      ? get(
          callFn(v29_ziwei_birth_major_anchor_quanshuBirthAnchoredMajorPositions, <dynamic>[
            $natal,
            get(callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $native]), "verifiedLifeBureau"),
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return maybeGet(
                invoke(get($natal, "palaces"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $palace = arg(argv, 0);
                    return invoke(get($palace, "majorStars"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "name") == $star);
                      },
                    ]);
                  },
                ]),
                "earthlyBranch",
              );
            },
          ]),
          "positions",
        )
      : absent);
  dynamic $uniqueFinancePalaceStars = construct(setFn, <dynamic>[
    invoke(v66_ziwei_yun_financePalaceStars, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return (get(callFn($starPlacements, <dynamic>[$star]), "length") == 1);
      },
    ]),
  ]);
  dynamic $verifiedArchiveStar = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $layer = arg(argv, 1);
    dynamic $expectedBranch = arg(argv, 2);
    dynamic $places = callFn($starPlacements, <dynamic>[$star]);
    return (((truth((get($places, "length") == 1)) &&
                (truth(($expectedBranch == absent)) || truth((get($places, keyOf(0)) == $expectedBranch)))) &&
            truth(
              maybeInvoke(
                maybeGet(
                  invoke(get($natal, "palaces"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $palace = arg(argv, 0);
                      return (get($palace, "earthlyBranch") == get($places, keyOf(0)));
                    },
                  ]),
                  keyOf($layer),
                ),
                "some",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "name") == $star);
                  },
                ],
              ),
            ))
        ? $places
        : <dynamic>[]);
    return absent;
  };
  dynamic $financeShaLocations = invoke(v66_ziwei_yun_financeShaStars, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return <String, dynamic>{
        "star": $star,
        "places": callFn($verifiedArchiveStar, <dynamic>[
          $star,
          (truth(($star == "天空")) ? "adjectiveStars" : "minorStars"),
        ]),
      };
    },
  ]);
  dynamic $financeSha = invoke($financeShaLocations, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp5 = arg(argv, 0);
      dynamic $star = get(temp5, "star");
      dynamic $places = get(temp5, "places");
      return (truth((get($places, "length") == 1))
          ? <dynamic>[
              <String, dynamic>{"star": $star, "branch": get($places, keyOf(0))},
            ]
          : <dynamic>[]);
    },
  ]);
  dynamic $missingFinanceSha = invoke(
    invoke($financeShaLocations, "filter", <dynamic>[
      (dynamic self, List argv) {
        final temp7 = arg(argv, 0);
        dynamic $places = get(temp7, "places");
        return (!truth(get($places, "length")));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp6 = arg(argv, 0);
        dynamic $star = get(temp6, "star");
        return <String, dynamic>{"star": $star, "layer": "natal"};
      },
    ],
  );
  dynamic $boshiHao = callFn(v44_ziwei_kongjie_limits_quanshuVerifiedBoshiPosition, <dynamic>[
    $natal,
    get($birth, "birthStem"),
    "大耗",
  ]);
  dynamic $suiqianHao = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return (get($palace, "suiqian12") == "大耗");
    },
  ]);
  dynamic $expectedSuiqianHao = get(
    v66_ziwei_yun_branches,
    keyOf(callFn(v66_ziwei_yun_mod, <dynamic>[plus((get($birth, "birthYear") - 4), 6)])),
  );
  dynamic $expectedTianxing = get(
    v66_ziwei_yun_branches,
    keyOf(callFn(v66_ziwei_yun_mod, <dynamic>[(plus(9, get($birth, "birthMonth")) - 1)])),
  );
  final temp8 = callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[get($birth, "birthStem")]);
  dynamic $qingyangBranch = get(temp8, "qingyangBranch");
  dynamic $lucunBranch = get(temp8, "lucunBranch");
  final temp9 = valuesOf(
    (truth(($period == "day"))
        ? callFn($verifiedArchiveStar, <dynamic>["禄存", "minorStars", $lucunBranch])
        : <dynamic>[]),
  ).toList();
  dynamic $verifiedLucunBranch = arg(temp9, 0);
  dynamic $voids = ((truth(($period == "month")) && truth((maybeGet($native, "status") == "ready")))
      ? callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal])
      : absent);
  dynamic $verifiedDiJieBranch = (truth(maybeGet($voids, "ready"))
      ? get($voids, "robberyBranch")
      : ((truth($voids) && truth(hasKey($voids, "verifiedRobberyBranch")))
            ? get($voids, "verifiedRobberyBranch")
            : absent));
  dynamic $propertyShaLocations = <dynamic>[
    <String, dynamic>{
      "star": "天刑",
      "layer": "natal",
      "places": callFn($verifiedArchiveStar, <dynamic>["天刑", "adjectiveStars", $expectedTianxing]),
    },
    <String, dynamic>{
      "star": "擎羊",
      "layer": "natal",
      "places": callFn($verifiedArchiveStar, <dynamic>["擎羊", "minorStars", $qingyangBranch]),
    },
    <String, dynamic>{
      "star": "大耗",
      "layer": "boshi",
      "places": (truth($boshiHao) ? <dynamic>[$boshiHao] : <dynamic>[]),
    },
    <String, dynamic>{
      "star": "大耗",
      "layer": "suiqian",
      "places":
          ((truth((get($suiqianHao, "length") == 1)) &&
              truth((get(get($suiqianHao, keyOf(0)), "earthlyBranch") == $expectedSuiqianHao)))
          ? <dynamic>[$expectedSuiqianHao]
          : <dynamic>[]),
    },
  ];
  dynamic $propertySha = invoke($propertyShaLocations, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp10 = arg(argv, 0);
      dynamic $star = get(temp10, "star");
      dynamic $layer = get(temp10, "layer");
      dynamic $places = get(temp10, "places");
      return (truth((get($places, "length") == 1))
          ? <dynamic>[
              <String, dynamic>{"star": $star, "layer": $layer, "branch": get($places, keyOf(0))},
            ]
          : <dynamic>[]);
    },
  ]);
  dynamic $missingPropertySha = invoke(
    invoke($propertyShaLocations, "filter", <dynamic>[
      (dynamic self, List argv) {
        final temp12 = arg(argv, 0);
        dynamic $places = get(temp12, "places");
        return (get($places, "length") != 1);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp11 = arg(argv, 0);
        dynamic $star = get(temp11, "star");
        dynamic $layer = get(temp11, "layer");
        return <String, dynamic>{"star": $star, "layer": $layer};
      },
    ],
  );
  dynamic $scopes = (truth(($period == "year"))
      ? <dynamic>[]
      : (truth(($period == "month")) ? <dynamic>["monthly"] : <dynamic>["monthly", "daily"]));
  dynamic $cuts = construct(setFn, <dynamic>[
    <dynamic>[get($window, "start"), get($window, "end")],
  ]);
  dynamic $hasDayScope = invoke($scopes, "includes", <dynamic>["daily"]);
  {
    dynamic $at = plus(
      ((invoke(mathClass, "floor", <dynamic>[
                (plus(get($window, "start"), v66_ziwei_yun_offset) / v66_ziwei_yun_dayMs),
              ]) *
              v66_ziwei_yun_dayMs) -
          v66_ziwei_yun_offset),
      v66_ziwei_yun_dayMs,
    );
    for (
      ;
      truth(relation($at, "<", plus(get($window, "end"), v66_ziwei_yun_hourMs)));
      ($at = plus($at, v66_ziwei_yun_dayMs))
    ) {
      if (truth(relation($at, "<", get($window, "end")))) {
        invoke($cuts, "add", <dynamic>[$at]);
      }
      if (((truth($hasDayScope) && truth(relation(get($window, "start"), "<", ($at - v66_ziwei_yun_hourMs)))) &&
          truth(relation(($at - v66_ziwei_yun_hourMs), "<", get($window, "end"))))) {
        invoke($cuts, "add", <dynamic>[($at - v66_ziwei_yun_hourMs)]);
      }
    }
  }
  for (final loop13 in valuesOf($decades)) {
    dynamic $decade = loop13;
    {
      for (final loop14 in valuesOf(<dynamic>[get($decade, "start"), get($decade, "end")])) {
        dynamic $at = loop14;
        {
          if ((truth(relation(get($window, "start"), "<", $at)) && truth(relation($at, "<", get($window, "end"))))) {
            invoke($cuts, "add", <dynamic>[$at]);
          }
        }
      }
    }
  }
  dynamic $points = invoke(
    <dynamic>[...valuesOf($cuts)],
    "sort",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        dynamic $b = arg(argv, 1);
        return ($a - $b);
      },
    ],
  );
  dynamic $frames = construct(mapFn, <dynamic>[
    invoke($scopes, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $scope = arg(argv, 0);
        return <dynamic>[$scope, <dynamic>[]];
      },
    ]),
  ]);
  dynamic $months = construct(mapFn, <dynamic>[]);
  dynamic $financeMonthEnds = construct(mapFn, <dynamic>[]);
  {
    dynamic $i = 1;
    for (; truth(relation($i, "<", get($points, "length"))); ($i++)) {
      dynamic $start = get($points, keyOf(($i - 1)));
      dynamic $end = get($points, keyOf($i));
      dynamic $civil = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$start]);
      dynamic $withinZiDifference = both(
        $hasDayScope,
        () => relation(
          callFn(v66_ziwei_yun_mod, <dynamic>[plus($start, v66_ziwei_yun_offset), v66_ziwei_yun_dayMs]),
          ">=",
          (v66_ziwei_yun_dayMs - v66_ziwei_yun_hourMs),
        ),
      );
      dynamic $next = (truth($withinZiDifference)
          ? callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[plus($start, v66_ziwei_yun_hourMs)])
          : absent);
      dynamic $decade = invoke($decades, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $d = arg(argv, 0);
          return both(
            both(
              both(relation(get($d, "start"), "<=", $start), () => relation($end, "<=", get($d, "end"))),
              () => callFn(v66_ziwei_yun_validStem, <dynamic>[get($d, "stem")]),
            ),
            () => callFn(v66_ziwei_yun_validBranch, <dynamic>[get($d, "branch")]),
          );
        },
      ]);
      dynamic $dayMonthBasisAgreed = either(
        (!truth($next)),
        () => both(
          (invoke($civil, "getYear", <dynamic>[]) == invoke($next, "getYear", <dynamic>[])),
          () => (invoke($civil, "getMonth", <dynamic>[]) == invoke($next, "getMonth", <dynamic>[])),
        ),
      );
      dynamic $dailyFrames = (truth($next)
          ? <dynamic>[
              <String, dynamic>{"lunar": $civil, "clock": "civil-midnight"},
              <String, dynamic>{"lunar": $next, "clock": "zi-start"},
            ]
          : <dynamic>[
              <String, dynamic>{"lunar": $civil, "clock": "agreed"},
            ]);
      for (final loop15 in valuesOf($scopes)) {
        dynamic $scope = loop15;
        {
          for (final loop16 in valuesOf(
            (truth(($scope == "monthly"))
                ? <dynamic>[
                    <String, dynamic>{"lunar": $civil, "clock": absent},
                  ]
                : $dailyFrames),
          )) {
            final temp17 = loop16;
            dynamic $lunar = get(temp17, "lunar");
            dynamic $clock = get(temp17, "clock");
            {
              dynamic $year = invoke($lunar, "getYear", <dynamic>[]);
              dynamic $signedMonth = invoke($lunar, "getMonth", <dynamic>[]);
              dynamic $day = invoke($lunar, "getDay", <dynamic>[]);
              dynamic $age = plus(($year - get($birth, "birthYear")), 1);
              if (truth(relation($age, "<", 1))) {
                continue;
              }
              dynamic $yearMonths = fallback(
                invoke($months, "get", <dynamic>[$year]),
                () => invoke(
                  invoke(
                    invoke(get(v66_ziwei_yun_lunarCalendar, "LunarYear"), "fromYear", <dynamic>[$year]),
                    "getMonthsInYear",
                    <dynamic>[],
                  ),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $m = arg(argv, 0);
                      return invoke($m, "getMonth", <dynamic>[]);
                    },
                  ],
                ),
              );
              invoke($months, "set", <dynamic>[$year, $yearMonths]);
              dynamic $ordinal = invoke($yearMonths, "indexOf", <dynamic>[$signedMonth]);
              if (truth(relation($ordinal, "<", 0))) {
                throw construct(errorFn, <dynamic>["Missing source lunar month"]);
              }
              dynamic $minor = invoke(get($natal, "palaces"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return invoke(get($p, "ages"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $n = arg(argv, 0);
                      return (callFn(v66_ziwei_yun_mod, <dynamic>[($n - $age)]) == 0);
                    },
                  ]);
                },
              ]);
              if ((truth((get($minor, "length") != 1)) ||
                  !truth(callFn(v66_ziwei_yun_validStem, <dynamic>[get(get($minor, keyOf(0)), "heavenlyStem")])))) {
                throw construct(errorFn, <dynamic>["Missing unique source minor limit"]);
              }
              dynamic $yearBranch = get(
                v66_ziwei_yun_branches,
                keyOf(callFn(v66_ziwei_yun_mod, <dynamic>[($year - 4)])),
              );
              dynamic $yearStem = get(
                v66_ziwei_yun_stems,
                keyOf(callFn(v66_ziwei_yun_mod, <dynamic>[($year - 4), 10])),
              );
              dynamic $monthPillar = callFn(v66_ziwei_yun_yunMonthPillar, <dynamic>[
                $year,
                invoke(mathClass, "abs", <dynamic>[$signedMonth]),
              ]);
              dynamic $monthLife = callFn(v66_ziwei_yun_yunLifeBranch, <dynamic>[
                $yearBranch,
                get($birth, "birthMonth"),
                get($birth, "birthHour"),
                $ordinal,
              ]);
              dynamic $financeMonthEnd = absent;
              if (truth(($scope == "monthly"))) {
                dynamic $monthKey = plus(plus($year, ":"), $signedMonth);
                ($financeMonthEnd = invoke($financeMonthEnds, "get", <dynamic>[$monthKey]));
                if (truth(($financeMonthEnd == absent))) {
                  dynamic $nextMonth = get($yearMonths, keyOf(plus($ordinal, 1)));
                  dynamic $nextMonthDate = invoke(
                    invoke(
                      invoke(get(v66_ziwei_yun_lunarCalendar, "Lunar"), "fromYmd", <dynamic>[
                        (truth(($nextMonth == absent)) ? plus($year, 1) : $year),
                        fallback($nextMonth, () => 1),
                        1,
                      ]),
                      "getSolar",
                      <dynamic>[],
                    ),
                    "toYmd",
                    <dynamic>[],
                  );
                  ($financeMonthEnd =
                      (invoke(dateFn, "parse", <dynamic>[plus($nextMonthDate, "T00:00:00+08:00")]) -
                      v66_ziwei_yun_hourMs));
                  invoke($financeMonthEnds, "set", <dynamic>[$monthKey, $financeMonthEnd]);
                }
              }
              dynamic $frame = <String, dynamic>{
                "start": $start,
                "end": $end,
                "scope": $scope,
                "lunarYear": $year,
                "lunarMonth": invoke(mathClass, "abs", <dynamic>[$signedMonth]),
                "leap": relation($signedMonth, "<", 0),
                "monthOrdinal": $ordinal,
                "monthPillar": $monthPillar,
                "yearBranch": $yearBranch,
                "yearStem": $yearStem,
                "monthLifeBranch": $monthLife,
                "lifeBranch": (truth(($scope == "monthly"))
                    ? $monthLife
                    : callFn(v66_ziwei_yun_yunLifeBranch, <dynamic>[
                        $yearBranch,
                        get($birth, "birthMonth"),
                        get($birth, "birthHour"),
                        $ordinal,
                        $day,
                      ])),
                "sourceStem": (truth(($scope == "monthly"))
                    ? get($monthPillar, keyOf(0))
                    : get(invoke($lunar, "getDayInGanZhiExact2", <dynamic>[]), keyOf(0))),
                ...fields(
                  (truth($clock)
                      ? <String, dynamic>{
                          "lunarDay": $day,
                          "sourceDayClock": $clock,
                          "dayMonthBasisAgreed": $dayMonthBasisAgreed,
                        }
                      : <String, dynamic>{}),
                ),
                "nominalAge": $age,
                "minorLifeBranch": get(get($minor, keyOf(0)), "earthlyBranch"),
                "minorStem": get(get($minor, keyOf(0)), "heavenlyStem"),
                "financeMonthEnd": $financeMonthEnd,
                ...fields(
                  (truth((get($decade, "length") == 1))
                      ? <String, dynamic>{
                          "decadeLifeBranch": get(get($decade, keyOf(0)), "branch"),
                          "decadeStem": get(get($decade, keyOf(0)), "stem"),
                        }
                      : <String, dynamic>{}),
                ),
              };
              dynamic $rows = invoke($frames, "get", <dynamic>[$scope]);
              dynamic $previous = invoke($rows, "at", <dynamic>[(-1)]);
              dynamic $identity = (dynamic self, List argv) {
                final temp18 = arg(argv, 0);
                dynamic $_start = get(temp18, "start");
                dynamic $_end = get(temp18, "end");
                dynamic $rest = omit(temp18, ["start", "end"]);
                return invoke(jsonClass, "stringify", <dynamic>[$rest]);
              };
              if (((truth($previous) && truth((get($previous, "end") == $start))) &&
                  truth((callFn($identity, <dynamic>[$previous]) == callFn($identity, <dynamic>[$frame]))))) {
                put($previous, "end", $end);
              } else {
                invoke($rows, "push", <dynamic>[$frame]);
              }
            }
          }
        }
      }
    }
  }
  dynamic $rows = invoke(
    invoke(<dynamic>[...valuesOf(invoke($frames, "values", <dynamic>[]))], "flat", <dynamic>[]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $frame = arg(argv, 0);
        dynamic $sourceStems = <dynamic>[
          <String, dynamic>{"sourceScope": "natal", "sourceStem": get($birth, "birthStem")},
          ...valuesOf(
            (truth(get($frame, "decadeStem"))
                ? <dynamic>[
                    <String, dynamic>{"sourceScope": "decadal", "sourceStem": get($frame, "decadeStem")},
                  ]
                : <dynamic>[]),
          ),
          <String, dynamic>{"sourceScope": "yearly", "sourceStem": get($frame, "yearStem")},
          <String, dynamic>{"sourceScope": "minor", "sourceStem": get($frame, "minorStem")},
          <String, dynamic>{"sourceScope": "monthly", "sourceStem": get(get($frame, "monthPillar"), keyOf(0))},
          ...valuesOf(
            (truth((get($frame, "scope") == "daily"))
                ? <dynamic>[
                    <String, dynamic>{"sourceScope": "daily", "sourceStem": get($frame, "sourceStem")},
                  ]
                : <dynamic>[]),
          ),
        ];
        dynamic $contacts = invoke($sourceStems, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $source = arg(argv, 0);
            return invoke(
              callFn(v66_ziwei_yun_yunTransformations, <dynamic>[
                get($source, "sourceStem"),
                (get($source, "sourceScope") == "minor"),
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $t = arg(argv, 0);
                  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $p = arg(argv, 0);
                      return invoke(callFn(v66_ziwei_yun_starNames, <dynamic>[$p]), "includes", <dynamic>[
                        get($t, "star"),
                      ]);
                    },
                  ]);
                  return <String, dynamic>{
                    ...fields($source),
                    ...fields($t),
                    "branch": get($palace, "earthlyBranch"),
                    "palaceIndex": get($palace, "index"),
                  };
                  return absent;
                },
              ],
            );
          },
        ]);
        dynamic $palaces = invoke(get($natal, "palaces"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            dynamic $localStarNames = (truth(get($birth, "leap"))
                ? invoke(callFn(v66_ziwei_yun_starNames, <dynamic>[$p]), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $name = arg(argv, 0);
                      return ($name != "天空");
                    },
                  ])
                : callFn(v66_ziwei_yun_starNames, <dynamic>[$p]));
            dynamic $localContacts = invoke($contacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return (get($c, "branch") == get($p, "earthlyBranch"));
              },
            ]);
            dynamic $surroundingBranches = invoke(
              <dynamic>[0, 4, 6, 8],
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $d = arg(argv, 0);
                  return get(
                    v66_ziwei_yun_branches,
                    keyOf(
                      callFn(v66_ziwei_yun_mod, <dynamic>[
                        plus(invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[get($p, "earthlyBranch")]), $d),
                      ]),
                    ),
                  );
                },
              ],
            );
            dynamic $surroundingContacts = invoke($contacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return invoke($surroundingBranches, "includes", <dynamic>[get($c, "branch")]);
              },
            ]);
            dynamic $surroundingYearMonthJi = invoke($surroundingContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return both(
                  (get($c, "kind") == "忌"),
                  () => invoke(<dynamic>["yearly", "monthly"], "includes", <dynamic>[get($c, "sourceScope")]),
                );
              },
            ]);
            dynamic $surroundingWealthJi = invoke($surroundingYearMonthJi, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return invoke(v66_ziwei_yun_wealthStars, "includes", <dynamic>[get($c, "star")]);
              },
            ]);
            dynamic $localFinanceShaStars = invoke(
              invoke($financeSha, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $placement = arg(argv, 0);
                  return (get($placement, "branch") == get($p, "earthlyBranch"));
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $placement = arg(argv, 0);
                  return get($placement, "star");
                },
              ],
            );
            dynamic $surroundingFinanceSha = invoke($financeSha, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $placement = arg(argv, 0);
                return invoke($surroundingBranches, "includes", <dynamic>[get($placement, "branch")]);
              },
            ]);
            dynamic $yearlyName = callFn(v66_ziwei_yun_yunPalaceName, <dynamic>[
              get($frame, "yearBranch"),
              get($p, "earthlyBranch"),
            ]);
            dynamic $monthlyName = callFn(v66_ziwei_yun_yunPalaceName, <dynamic>[
              get($frame, "monthLifeBranch"),
              get($p, "earthlyBranch"),
            ]);
            dynamic $dailyName = (truth((get($frame, "scope") == "daily"))
                ? callFn(v66_ziwei_yun_yunPalaceName, <dynamic>[get($frame, "lifeBranch"), get($p, "earthlyBranch")])
                : absent);
            dynamic $natalWealth = (get($p, "name") == "财帛");
            dynamic $monthWealth = ($monthlyName == "财帛");
            dynamic $localWealthStars = invoke($localStarNames, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return invoke(v66_ziwei_yun_wealthStars, "includes", <dynamic>[$s]);
              },
            ]);
            dynamic $localLuScopes = <dynamic>[
              ...valuesOf(
                construct(setFn, <dynamic>[
                  invoke(
                    invoke($localContacts, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $c = arg(argv, 0);
                        return (get($c, "kind") == "禄");
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $c = arg(argv, 0);
                        return get($c, "sourceScope");
                      },
                    ],
                  ),
                ]),
              ),
            ];
            dynamic $localUpperWealthJi = (truth((get($frame, "scope") == "monthly"))
                ? invoke($localContacts, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $c = arg(argv, 0);
                      return both(
                        both(
                          (get($c, "kind") == "忌"),
                          () => either((get($c, "sourceScope") == "yearly"), () => (get($c, "sourceScope") == "minor")),
                        ),
                        () => invoke($localWealthStars, "includes", <dynamic>[get($c, "star")]),
                      );
                    },
                  ])
                : absent);
            dynamic $localUpperClearWealthStars = both(
              $localUpperWealthJi,
              () => invoke($localWealthStars, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $star = arg(argv, 0);
                  return (!truth(
                    invoke($localUpperWealthJi, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $c = arg(argv, 0);
                        return (get($c, "star") == $star);
                      },
                    ]),
                  ));
                },
              ]),
            );
            dynamic $dayFinanceContacts = invoke($localContacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return either((get($c, "sourceScope") == "monthly"), () => (get($c, "sourceScope") == "daily"));
              },
            ]);
            dynamic $localDailyFinanceStars = (truth((get($frame, "scope") == "daily"))
                ? invoke($localStarNames, "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $star = arg(argv, 0);
                      dynamic $intrinsic = invoke($localWealthStars, "includes", <dynamic>[$star]);
                      dynamic $transfers = invoke($dayFinanceContacts, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return (get($c, "star") == $star);
                        },
                      ]);
                      dynamic $luScopes = invoke(
                        invoke($transfers, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $c = arg(argv, 0);
                            return (get($c, "kind") == "禄");
                          },
                        ]),
                        "map",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $c = arg(argv, 0);
                            return get($c, "sourceScope");
                          },
                        ],
                      );
                      dynamic $jiScopes = invoke(
                        invoke($transfers, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $c = arg(argv, 0);
                            return (get($c, "kind") == "忌");
                          },
                        ]),
                        "map",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $c = arg(argv, 0);
                            return get($c, "sourceScope");
                          },
                        ],
                      );
                      return ((truth($intrinsic) || truth(get($luScopes, "length")))
                          ? <dynamic>[
                              <String, dynamic>{
                                "star": $star,
                                "intrinsic": $intrinsic,
                                "luScopes": $luScopes,
                                "jiScopes": $jiScopes,
                              },
                            ]
                          : <dynamic>[]);
                      return absent;
                    },
                  ])
                : absent);
            dynamic $atYearWealthPropertyAxis = invoke(
              <dynamic>["财帛", "福德", "子女", "田宅"],
              "includes",
              <dynamic>[$yearlyName],
            );
            dynamic $yearAxisEvidence =
                (((truth((get($frame, "scope") == "monthly")) &&
                        truth((get($p, "earthlyBranch") == get($frame, "lifeBranch")))) &&
                    truth($atYearWealthPropertyAxis))
                ? invoke(
                    <dynamic>[
                      get($p, "earthlyBranch"),
                      get(
                        v66_ziwei_yun_branches,
                        keyOf(
                          callFn(v66_ziwei_yun_mod, <dynamic>[
                            plus(invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[get($p, "earthlyBranch")]), 6),
                          ]),
                        ),
                      ),
                    ],
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $branch = arg(argv, 0);
                        dynamic $seat = invoke(get($natal, "palaces"), "find", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "earthlyBranch") == $branch);
                          },
                        ]);
                        dynamic $transfers = invoke($contacts, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $c = arg(argv, 0);
                            return both(
                              (get($c, "branch") == $branch),
                              () => either(
                                (get($c, "sourceScope") == "yearly"),
                                () => (get($c, "sourceScope") == "monthly"),
                              ),
                            );
                          },
                        ]);
                        return <String, dynamic>{
                          "branch": $branch,
                          "yearlyName": callFn(v66_ziwei_yun_yunPalaceName, <dynamic>[
                            get($frame, "yearBranch"),
                            $branch,
                          ]),
                          "wealth": invoke(callFn(v66_ziwei_yun_starNames, <dynamic>[$seat]), "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $star = arg(argv, 0);
                              return invoke(v66_ziwei_yun_wealthStars, "includes", <dynamic>[$star]);
                            },
                          ]),
                          "transfers": $transfers,
                          "sha": invoke(
                            invoke($financeSha, "filter", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return (get($row, "branch") == $branch);
                              },
                            ]),
                            "map",
                            <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return get($row, "star");
                              },
                            ],
                          ),
                        };
                        return absent;
                      },
                    ],
                  )
                : absent);
            dynamic $tokens = (dynamic self, List argv) {
              dynamic $cs = arg(argv, 0);
              return invoke($cs, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $c = arg(argv, 0);
                  return plus(plus(plus(plus(get($c, "sourceScope"), ":"), get($c, "kind")), ":"), get($c, "star"));
                },
              ]);
            };
            return <String, dynamic>{
              "palaceIndex": get($p, "index"),
              "branch": get($p, "earthlyBranch"),
              "natalName": get($p, "name"),
              "yearlyName": $yearlyName,
              "monthlyName": $monthlyName,
              "dailyName": $dailyName,
              "flowName": (truth((get($frame, "scope") == "monthly")) ? $monthlyName : $dailyName),
              "localStarNames": $localStarNames,
              "localWealthStars": $localWealthStars,
              "localFinancePalaceStars": invoke($localStarNames, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $star = arg(argv, 0);
                  return invoke($uniqueFinancePalaceStars, "has", <dynamic>[$star]);
                },
              ]),
              "localWealthCount": get($localWealthStars, "length"),
              "localUpperWealthJi": $localUpperWealthJi,
              "localUpperClearWealthStars": $localUpperClearWealthStars,
              "localUpperClearWealthCount": maybeGet($localUpperClearWealthStars, "length"),
              "localDailyFinanceStars": $localDailyFinanceStars,
              "localDailyFinanceWealth": maybeInvoke($localDailyFinanceStars, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get(get($row, "jiScopes"), "length") == 0);
                },
              ]),
              "localFinanceShaStars": $localFinanceShaStars,
              "surroundingFinanceSha": $surroundingFinanceSha,
              "surroundingFinanceShaCount": get($surroundingFinanceSha, "length"),
              "surroundingYearMonthJiBranchCount": get(
                construct(setFn, <dynamic>[
                  invoke($surroundingYearMonthJi, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $contact = arg(argv, 0);
                      return get($contact, "branch");
                    },
                  ]),
                ]),
                "size",
              ),
              "surroundingWealthJi": $surroundingWealthJi,
              "surroundingWealthJiCount": get($surroundingWealthJi, "length"),
              "surroundingWealthCount": invoke(
                invoke(get($natal, "palaces"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $p = arg(argv, 0);
                    return invoke($surroundingBranches, "includes", <dynamic>[get($p, "earthlyBranch")]);
                  },
                ]),
                "reduce",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $n = arg(argv, 0);
                    dynamic $p = arg(argv, 1);
                    return plus(
                      $n,
                      get(
                        invoke(callFn(v66_ziwei_yun_starNames, <dynamic>[$p]), "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $s = arg(argv, 0);
                            return invoke(v66_ziwei_yun_wealthStars, "includes", <dynamic>[$s]);
                          },
                        ]),
                        "length",
                      ),
                    );
                  },
                  0,
                ],
              ),
              "atWealth": either(
                $natalWealth,
                () => (truth((get($frame, "scope") == "daily")) ? $monthWealth : ($yearlyName == "财帛")),
              ),
              "atProperty": either(
                (get($p, "name") == "田宅"),
                () => (truth((get($frame, "scope") == "daily")) ? ($monthlyName == "田宅") : ($yearlyName == "田宅")),
              ),
              "dayOrNatalWealth": either((get($p, "name") == "财帛"), () => ($dailyName == "财帛")),
              "dayOrNatalProperty": either((get($p, "name") == "田宅"), () => ($dailyName == "田宅")),
              "isDayWealth": ($dailyName == "财帛"),
              "atYearWealthPropertyAxis": $atYearWealthPropertyAxis,
              "yearAxisEvidence": $yearAxisEvidence,
              "yearAxisPositiveScopes": both(
                $yearAxisEvidence,
                () => <dynamic>[
                  ...valuesOf(
                    construct(setFn, <dynamic>[
                      invoke($yearAxisEvidence, "flatMap", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return invoke(
                            invoke(get($row, "transfers"), "filter", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $c = arg(argv, 0);
                                return (get($c, "kind") != "忌");
                              },
                            ]),
                            "map",
                            <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $c = arg(argv, 0);
                                return get($c, "sourceScope");
                              },
                            ],
                          );
                        },
                      ]),
                    ]),
                  ),
                ],
              ),
              "yearAxisWealthCount": maybeInvoke($yearAxisEvidence, "reduce", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $count = arg(argv, 0);
                  dynamic $row = arg(argv, 1);
                  return plus($count, get(get($row, "wealth"), "length"));
                },
                0,
              ]),
              "hasLuCun": invoke($localStarNames, "includes", <dynamic>["禄存"]),
              "hasDiJie": invoke($localStarNames, "includes", <dynamic>["地劫"]),
              "localTransformations": callFn($tokens, <dynamic>[$localContacts]),
              "surroundingTransformations": callFn($tokens, <dynamic>[$surroundingContacts]),
              "localLuScopes": $localLuScopes,
              "localPositiveScopes": <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    invoke(
                      invoke($localContacts, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return (get($c, "kind") != "忌");
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return get($c, "sourceScope");
                        },
                      ],
                    ),
                  ]),
                ),
              ],
              "localJiScopes": <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    invoke(
                      invoke($localContacts, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return (get($c, "kind") == "忌");
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return get($c, "sourceScope");
                        },
                      ],
                    ),
                  ]),
                ),
              ],
              "surroundingPositiveScopes": <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    invoke(
                      invoke($surroundingContacts, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return (get($c, "kind") != "忌");
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return get($c, "sourceScope");
                        },
                      ],
                    ),
                  ]),
                ),
              ],
              "surroundingJiScopes": <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    invoke(
                      invoke($surroundingContacts, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return (get($c, "kind") == "忌");
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $c = arg(argv, 0);
                          return get($c, "sourceScope");
                        },
                      ],
                    ),
                  ]),
                ),
              ],
            };
            return absent;
          },
        ]);
        dynamic $dayWealth = invoke($palaces, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $palace = arg(argv, 0);
            return (get($palace, "dailyName") == "财帛");
          },
        ]);
        dynamic $financePalaces = (truth((get($frame, "scope") == "daily"))
            ? invoke($palaces, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $palace = arg(argv, 0);
                  return <String, dynamic>{
                    ...fields($palace),
                    "dailyFinanceAxisSide":
                        (((truth((get($palace, "dailyName") == "财帛")) && truth((get($palace, "natalName") == "财帛"))) &&
                            truth(get($palace, "localDailyFinanceWealth")))
                        ? "overlaid_wealth"
                        : (((truth((get($palace, "dailyName") == "福德")) &&
                                      truth(get($palace, "localDailyFinanceWealth"))) &&
                                  truth((maybeGet($dayWealth, "localDailyFinanceWealth") == false)))
                              ? "fortune_only"
                              : "neither")),
                  };
                },
              ])
            : $palaces);
        return <String, dynamic>{
          ...fields($frame),
          "profile": $profile,
          ...fields($birthMonthEvidence),
          "tableVersion": get(v66_ziwei_yun_yunZiweiPolicy, "table"),
          "sourceTimingStatus": get(v66_ziwei_yun_yunZiweiPolicy, "timingStatus"),
          "allLayersReady": callFn(booleanFn, <dynamic>[get($frame, "decadeStem")]),
          "palaces": $financePalaces,
          "yearlyAtDecadeCareer": (truth(get($frame, "decadeLifeBranch"))
              ? (callFn(v66_ziwei_yun_yunPalaceName, <dynamic>[
                      get($frame, "decadeLifeBranch"),
                      get($frame, "yearBranch"),
                    ]) ==
                    "官禄")
              : absent),
          "sunJiScopesAtYearLife": invoke(
            invoke($contacts, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return both(
                  both((get($c, "star") == "太阳"), () => (get($c, "kind") == "忌")),
                  () => (get($c, "branch") == get($frame, "yearBranch")),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $c = arg(argv, 0);
                return get($c, "sourceScope");
              },
            ],
          ),
          "contacts": invoke($contacts, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $c = arg(argv, 0);
              final temp19 = invoke($palaces, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return (get($p, "branch") == get($c, "branch"));
                },
              ]);
              dynamic $_wealthJi = get(temp19, "surroundingWealthJi");
              dynamic $_financeSha = get(temp19, "surroundingFinanceSha");
              dynamic $palace = omit(temp19, ["surroundingWealthJi", "surroundingFinanceSha"]);
              dynamic $intrinsicWealthStar = invoke(v66_ziwei_yun_wealthStars, "includes", <dynamic>[get($c, "star")]);
              dynamic $isJi = (get($c, "kind") == "忌");
              dynamic $monthlyFinanceSupport =
                  ((((truth((get($frame, "scope") == "monthly")) && truth((get($palace, "flowName") == "命宫"))) &&
                          (truth(get($palace, "atWealth")) || truth(get($palace, "atProperty")))) &&
                      ((truth((get($c, "sourceScope") == "yearly")) && !truth($isJi)) ||
                          (truth((get($c, "sourceScope") == "minor")) && truth((get($c, "kind") == "禄")))))
                  ? invoke(get($palace, "localStarNames"), "flatMap", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $star = arg(argv, 0);
                        dynamic $intrinsic = invoke(v66_ziwei_yun_wealthStars, "includes", <dynamic>[$star]);
                        dynamic $wealthPalaceScopes = (truth(invoke($uniqueFinancePalaceStars, "has", <dynamic>[$star]))
                            ? callFn(v66_ziwei_yun_yunFinancePalaceScopes, <dynamic>[$frame, $palace])
                            : <dynamic>[]);
                        dynamic $changes = invoke($contacts, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $change = arg(argv, 0);
                            return both(
                              both(
                                (get($change, "branch") == get($c, "branch")),
                                () => (get($change, "star") == $star),
                              ),
                              () => (get($change, "sourceScope") != "monthly"),
                            );
                          },
                        ]);
                        dynamic $luScopes = invoke(
                          invoke($changes, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $change = arg(argv, 0);
                              return both((get($change, "kind") == "禄"), () => ($change != $c));
                            },
                          ]),
                          "map",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $change = arg(argv, 0);
                              return get($change, "sourceScope");
                            },
                          ],
                        );
                        dynamic $hasUpperJi = invoke($changes, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $change = arg(argv, 0);
                            return both(
                              (get($change, "kind") == "忌"),
                              () => either(
                                (get($change, "sourceScope") == "yearly"),
                                () => (get($change, "sourceScope") == "minor"),
                              ),
                            );
                          },
                        ]);
                        return ((!truth($hasUpperJi) &&
                                ((truth($intrinsic) || truth(get($wealthPalaceScopes, "length"))) ||
                                    truth(get($luScopes, "length"))))
                            ? <dynamic>[
                                <String, dynamic>{
                                  "star": $star,
                                  "intrinsic": $intrinsic,
                                  "wealthPalaceScopes": $wealthPalaceScopes,
                                  "luScopes": $luScopes,
                                },
                              ]
                            : <dynamic>[]);
                        return absent;
                      },
                    ])
                  : absent);
              dynamic $upperPropertyJi = both(
                both(
                  both(
                    both((get($frame, "scope") == "monthly"), () => $isJi),
                    () => (get($palace, "flowName") == "命宫"),
                  ),
                  () => get($palace, "atProperty"),
                ),
                () => either((get($c, "sourceScope") == "yearly"), () => (get($c, "sourceScope") == "minor")),
              );
              dynamic $jumenPropertyJi = both(
                both(
                  both(
                    both((get($frame, "scope") == "monthly"), () => (get($c, "sourceScope") == "monthly")),
                    () => $isJi,
                  ),
                  () => (get($c, "star") == "巨门"),
                ),
                () => either((get($palace, "natalName") == "田宅"), () => (get($palace, "monthlyName") == "田宅")),
              );
              dynamic $propertyShaContacts = (truth($jumenPropertyJi)
                  ? invoke($propertySha, "flatMap", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $placement = arg(argv, 0);
                        dynamic $difference = callFn(v66_ziwei_yun_mod, <dynamic>[
                          (invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[get($placement, "branch")]) -
                              invoke(v66_ziwei_yun_branches, "indexOf", <dynamic>[get($c, "branch")])),
                        ]);
                        dynamic $relation = (truth(($difference == 0))
                            ? "同宫"
                            : (truth(($difference == 6))
                                  ? "对宫"
                                  : ((truth(($difference == 4)) || truth(($difference == 8))) ? "三合" : absent)));
                        return (truth($relation)
                            ? <dynamic>[
                                <String, dynamic>{...fields($placement), "relation": $relation},
                              ]
                            : <dynamic>[]);
                        return absent;
                      },
                    ])
                  : absent);
              dynamic $shaWitnesses = (truth($upperPropertyJi)
                  ? invoke(
                      invoke($financeSha, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "branch") == get($c, "branch"));
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return <String, dynamic>{...fields($row), "layer": "natal", "relation": "同宫"};
                        },
                      ],
                    )
                  : $propertyShaContacts);
              dynamic $missingShaPlacements = (truth($upperPropertyJi) ? $missingFinanceSha : $missingPropertySha);
              dynamic $jumenMonthlyPropertyShaSameSeat = absent;
              if (truth($jumenPropertyJi)) {
                ($jumenMonthlyPropertyShaSameSeat = false);
                if (truth((get($palace, "monthlyName") == "田宅"))) {
                  dynamic $sameSeat = construct(setFn, <dynamic>[
                    maybeInvoke(
                      maybeInvoke($propertyShaContacts, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $placement = arg(argv, 0);
                          return (get($placement, "relation") == "同宫");
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          final temp20 = arg(argv, 0);
                          dynamic $star = get(temp20, "star");
                          return $star;
                        },
                      ],
                    ),
                  ]);
                  dynamic $unlocated = construct(setFn, <dynamic>[
                    invoke($missingPropertySha, "map", <dynamic>[
                      (dynamic self, List argv) {
                        final temp21 = arg(argv, 0);
                        dynamic $star = get(temp21, "star");
                        return $star;
                      },
                    ]),
                  ]);
                  dynamic $requiredStars = <dynamic>["天刑", "擎羊", "大耗"];
                  if (truth(
                    invoke($requiredStars, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $star = arg(argv, 0);
                        return invoke($sameSeat, "has", <dynamic>[$star]);
                      },
                    ]),
                  )) {
                    ($jumenMonthlyPropertyShaSameSeat = true);
                  } else {
                    if (truth(
                      invoke($requiredStars, "every", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $star = arg(argv, 0);
                          return either(
                            invoke($sameSeat, "has", <dynamic>[$star]),
                            () => invoke($unlocated, "has", <dynamic>[$star]),
                          );
                        },
                      ]),
                    )) {
                      ($jumenMonthlyPropertyShaSameSeat = absent);
                    }
                  }
                }
              }
              dynamic $jumenOverlaidPropertyShaSameSeat = (truth($jumenPropertyJi)
                  ? both((get($palace, "natalName") == "田宅"), () => $jumenMonthlyPropertyShaSameSeat)
                  : absent);
              dynamic $monthlyPropertyContact = both(
                $shaWitnesses,
                () => <String, dynamic>{
                  "propertyReading": (truth($upperPropertyJi) ? "upper-taboo" : "jumen-taboo"),
                  "propertyScopes": <dynamic>[
                    ...valuesOf((truth((get($palace, "natalName") == "田宅")) ? <dynamic>["natal"] : <dynamic>[])),
                    ...valuesOf(
                      ((truth($upperPropertyJi) && truth((get($palace, "yearlyName") == "田宅")))
                          ? <dynamic>["yearly"]
                          : <dynamic>[]),
                    ),
                    ...valuesOf(
                      ((truth($jumenPropertyJi) && truth((get($palace, "monthlyName") == "田宅")))
                          ? <dynamic>["monthly"]
                          : <dynamic>[]),
                    ),
                  ],
                  "shaWitnesses": $shaWitnesses,
                  "missingShaPlacements": $missingShaPlacements,
                  "jumenMonthlyPropertyShaSameSeat": $jumenMonthlyPropertyShaSameSeat,
                  "jumenOverlaidPropertyShaSameSeat": $jumenOverlaidPropertyShaSameSeat,
                  ...fields(
                    both(
                      $jumenPropertyJi,
                      () => <String, dynamic>{
                        "propertyShaPlacementProof": get(v66_ziwei_yun_yunZiweiPolicy, "propertySha"),
                      },
                    ),
                  ),
                  "shaWitnessCount":
                      ((truth(relation(get($shaWitnesses, "length"), ">", 0)) ||
                          !truth(get($missingShaPlacements, "length")))
                      ? get(
                          construct(setFn, <dynamic>[
                            invoke($shaWitnesses, "map", <dynamic>[
                              (dynamic self, List argv) {
                                final temp22 = arg(argv, 0);
                                dynamic $star = get(temp22, "star");
                                return $star;
                              },
                            ]),
                          ]),
                          "size",
                        )
                      : absent),
                  "recipientFinance": (truth($upperPropertyJi)
                      ? <String, dynamic>{
                          "intrinsic": $intrinsicWealthStar,
                          "wealthPalaceScopes":
                              (truth(
                                invoke(get($palace, "localFinancePalaceStars"), "includes", <dynamic>[get($c, "star")]),
                              )
                              ? callFn(v66_ziwei_yun_yunFinancePalaceScopes, <dynamic>[$frame, $palace])
                              : <dynamic>[]),
                          "luScopes": invoke(
                            invoke($contacts, "filter", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return both(
                                  both(
                                    (get($row, "branch") == get($c, "branch")),
                                    () => (get($row, "star") == get($c, "star")),
                                  ),
                                  () => (get($row, "kind") == "禄"),
                                );
                              },
                            ]),
                            "map",
                            <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return get($row, "sourceScope");
                              },
                            ],
                          ),
                        }
                      : absent),
                },
              );
              return <String, dynamic>{
                ...fields($palace),
                ...fields($c),
                "intrinsicWealthStar": $intrinsicWealthStar,
                "wealthByLu": (get($c, "kind") == "禄"),
                "monthlyFinanceSupport": $monthlyFinanceSupport,
                "verifiedMajorSeat":
                    (truth((maybeInvoke($verifiedMajors, "get", <dynamic>[get($c, "star")]) == get($c, "branch")))
                    ? true
                    : absent),
                "verifiedDiJieAtSeat": (truth(($verifiedDiJieBranch == get($c, "branch"))) ? true : absent),
                "verifiedNatalLucunAtSeat": (truth(($verifiedLucunBranch == absent))
                    ? absent
                    : ($verifiedLucunBranch == get($c, "branch"))),
                "monthlyPropertyContact": $monthlyPropertyContact,
                "dailyFinanceRecipientClear": (truth((get($c, "sourceScope") == "daily"))
                    ? maybeInvoke(get($palace, "localDailyFinanceStars"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return both(
                            (get($row, "star") == get($c, "star")),
                            () => (get(get($row, "jiScopes"), "length") == 0),
                          );
                        },
                      ])
                    : absent),
                "isJi": $isJi,
                "intrinsicWealthJi": both($isJi, () => $intrinsicWealthStar),
                "propertyShaContacts": $propertyShaContacts,
                "propertyShaContactCount": maybeGet($propertyShaContacts, "length"),
              };
              return absent;
            },
          ]),
        };
        return absent;
      },
    ],
  );
  dynamic $warning = (truth(get($birth, "leap")) ? "紫微雲闰生月按名义月核验月财；天空来源位置仍待核" : "紫微雲同月流日按两种日界核对；跨农历月、年和其他闰生月口径仍待同源核验");
  return <String, dynamic>{
    "status": "ready",
    "warnings": (truth(get($rows, "length")) ? <dynamic>[$warning] : <dynamic>[]),
    "rows": $rows,
  };
  return absent;
}

dynamic v66_ziwei_yun_yunFinanceRoles(dynamic self, List argv) {
  dynamic $row = arg(argv, 0);
  dynamic $palace = arg(argv, 1);
  dynamic $localContacts = arg(argv, 2);
  return invoke(get($palace, "localStarNames"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $intrinsic = invoke(get($palace, "localWealthStars"), "includes", <dynamic>[$star]);
      dynamic $wealthPalaceScopes =
          (truth(invoke(get($palace, "localFinancePalaceStars"), "includes", <dynamic>[$star]))
          ? callFn(v66_ziwei_yun_yunFinancePalaceScopes, <dynamic>[$row, $palace])
          : <dynamic>[]);
      dynamic $sameStar = invoke($localContacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (get($contact, "star") == $star);
        },
      ]);
      dynamic $luScopes = invoke(
        invoke($sameStar, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return (get($contact, "kind") == "禄");
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return get($contact, "sourceScope");
          },
        ],
      );
      dynamic $jiScopes = invoke(
        invoke($sameStar, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return (get($contact, "kind") == "忌");
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return get($contact, "sourceScope");
          },
        ],
      );
      return (((truth($intrinsic) || truth(get($wealthPalaceScopes, "length"))) || truth(get($luScopes, "length")))
          ? <dynamic>[
              <String, dynamic>{
                "star": $star,
                "intrinsic": $intrinsic,
                "wealthPalaceScopes": $wealthPalaceScopes,
                "luScopes": $luScopes,
                "jiScopes": $jiScopes,
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return absent;
}

dynamic v66_ziwei_yun_yunMonthlyFinanceAreas(dynamic self, List argv) {
  dynamic $row = arg(argv, 0);
  if (truth((get($row, "scope") != "monthly"))) {
    return <dynamic>[];
  }
  dynamic $life = invoke(get($row, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return (get($palace, "branch") == get($row, "lifeBranch"));
    },
  ]);
  dynamic $lifeArea = invoke(get($row, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return invoke(<dynamic>["命宫", "官禄", "财帛", "迁移"], "includes", <dynamic>[get($palace, "monthlyName")]);
    },
  ]);
  dynamic $areas = <dynamic>[
    <String, dynamic>{
      "area": "life-area",
      "palaces": $lifeArea,
      "upperScopes": <dynamic>["yearly", "minor"],
    },
  ];
  if (truth(get($life, "atYearWealthPropertyAxis"))) {
    dynamic $axis = get($life, "yearAxisEvidence");
    invoke($areas, "push", <dynamic>[
      <String, dynamic>{
        "area": "year-axis",
        "palaces": invoke($axis, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seat = arg(argv, 0);
            return invoke(get($row, "palaces"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $palace = arg(argv, 0);
                return (get($palace, "branch") == get($seat, "branch"));
              },
            ]);
          },
        ]),
        "upperScopes": <dynamic>["yearly"],
      },
    ]);
  }
  dynamic $completeShaLocations =
      (get(
        construct(setFn, <dynamic>[
          invoke(get($row, "palaces"), "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $palace = arg(argv, 0);
              return get($palace, "localFinanceShaStars");
            },
          ]),
        ]),
        "size",
      ) ==
      get(v66_ziwei_yun_financeShaStars, "length"));
  dynamic $locatedTabooScopes = construct(setFn, <dynamic>[
    invoke(
      invoke(get($row, "contacts"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (get($contact, "kind") == "忌");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return get($contact, "sourceScope");
        },
      ],
    ),
  ]);
  dynamic $distinct = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return get(
      construct(setFn, <dynamic>[
        invoke($rows, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return plus(
              plus(plus(plus(get($contact, "sourceScope"), ":"), get($contact, "star")), ":"),
              get($contact, "kind"),
            );
          },
        ]),
      ]),
      "size",
    );
  };
  return invoke($areas, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp23 = arg(argv, 0);
      dynamic $area = get(temp23, "area");
      dynamic $palaces = get(temp23, "palaces");
      dynamic $upperScopes = get(temp23, "upperScopes");
      dynamic $scopes = <dynamic>[...valuesOf($upperScopes), "monthly"];
      dynamic $positions = invoke($palaces, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          final temp24 = $palace;
          dynamic $branch = get(temp24, "branch");
          dynamic $monthlyName = get(temp24, "monthlyName");
          dynamic $yearlyName = get(temp24, "yearlyName");
          dynamic $sha = get(temp24, "localFinanceShaStars");
          dynamic $allContacts = invoke(
            invoke(get($row, "contacts"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return (get($contact, "branch") == $branch);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp25 = arg(argv, 0);
                dynamic $star = get(temp25, "star");
                dynamic $sourceScope = get(temp25, "sourceScope");
                dynamic $sourceStem = get(temp25, "sourceStem");
                dynamic $kind = get(temp25, "kind");
                return <String, dynamic>{
                  "star": $star,
                  "sourceScope": $sourceScope,
                  "sourceStem": $sourceStem,
                  "kind": $kind,
                };
              },
            ],
          );
          dynamic $transfers = invoke($allContacts, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return invoke($scopes, "includes", <dynamic>[get($contact, "sourceScope")]);
            },
          ]);
          dynamic $minorContacts = (truth(($area == "year-axis"))
              ? invoke($allContacts, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return (get($contact, "sourceScope") == "minor");
                  },
                ])
              : absent);
          dynamic $finance = callFn(v66_ziwei_yun_yunFinanceRoles, <dynamic>[
            $row,
            $palace,
            (truth($minorContacts)
                ? invoke($allContacts, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $contact = arg(argv, 0);
                      return (get($contact, "sourceScope") != "minor");
                    },
                  ])
                : $allContacts),
          ]);
          return <String, dynamic>{
            "branch": $branch,
            "monthlyName": $monthlyName,
            "yearlyName": $yearlyName,
            "transfers": $transfers,
            "finance": $finance,
            "sha": $sha,
            "minorContacts": $minorContacts,
          };
          return absent;
        },
      ]);
      dynamic $positives = invoke($positions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return invoke(get($seat, "transfers"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (get($contact, "kind") != "忌");
            },
          ]);
        },
      ]);
      dynamic $taboos = invoke($positions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return invoke(get($seat, "transfers"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (get($contact, "kind") == "忌");
            },
          ]);
        },
      ]);
      dynamic $favorableFinanceContacts = invoke($positions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return invoke(get($seat, "transfers"), "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              dynamic $financeRole = invoke(get($seat, "finance"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $role = arg(argv, 0);
                  return (get($role, "star") == get($contact, "star"));
                },
              ]);
              return ((truth((get($contact, "kind") != "忌")) && truth($financeRole))
                  ? <dynamic>[
                      <String, dynamic>{
                        ...fields($contact),
                        "branch": get($seat, "branch"),
                        "financeRole": $financeRole,
                      },
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ]);
        },
      ]);
      dynamic $clearFinanceSupport = invoke($favorableFinanceContacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (!truth(
            invoke(get(get($contact, "financeRole"), "jiScopes"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $scope = arg(argv, 0);
                return invoke($scopes, "includes", <dynamic>[$scope]);
              },
            ]),
          ));
        },
      ]);
      dynamic $clearFinanceSupportSeatCount = get(
        construct(setFn, <dynamic>[
          invoke($clearFinanceSupport, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return get($contact, "branch");
            },
          ]),
        ]),
        "size",
      );
      dynamic $lifeSeatFinanceSupport = (truth(($area == "year-axis"))
          ? invoke($clearFinanceSupport, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return (get($contact, "branch") == get($life, "branch"));
              },
            ])
          : <dynamic>[]);
      dynamic $yearAxisLifeSeatFinanceSupportCandidate = both(
        both(
          both(($area == "year-axis"), () => ($clearFinanceSupportSeatCount == 1)),
          () => relation(
            get(
              construct(setFn, <dynamic>[
                invoke($lifeSeatFinanceSupport, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return get($contact, "star");
                  },
                ]),
              ]),
              "size",
            ),
            ">=",
            2,
          ),
        ),
        () => invoke(
          <dynamic>["yearly", "monthly"],
          "every",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $scope = arg(argv, 0);
              return relation(
                get(
                  construct(setFn, <dynamic>[
                    invoke(
                      invoke($lifeSeatFinanceSupport, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $contact = arg(argv, 0);
                          return (get($contact, "sourceScope") == $scope);
                        },
                      ]),
                      "map",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $contact = arg(argv, 0);
                          return get($contact, "kind");
                        },
                      ],
                    ),
                  ]),
                  "size",
                ),
                ">=",
                2,
              );
            },
          ],
        ),
      );
      dynamic $yearAxisLifeSeatFinanceSupportWitness = (truth($yearAxisLifeSeatFinanceSupportCandidate)
          ? <String, dynamic>{
              "branch": get($life, "branch"),
              "contacts": invoke($lifeSeatFinanceSupport, "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp26 = arg(argv, 0);
                  dynamic $star = get(temp26, "star");
                  dynamic $sourceScope = get(temp26, "sourceScope");
                  dynamic $sourceStem = get(temp26, "sourceStem");
                  dynamic $kind = get(temp26, "kind");
                  return <String, dynamic>{
                    "star": $star,
                    "sourceScope": $sourceScope,
                    "sourceStem": $sourceStem,
                    "kind": $kind,
                  };
                },
              ]),
            }
          : absent);
      dynamic $annualPositiveKinds = construct(setFn, <dynamic>[
        invoke(
          invoke($positives, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (get($contact, "sourceScope") == "yearly");
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return get($contact, "kind");
            },
          ],
        ),
      ]);
      dynamic $annualQuanKeWithMinorLu = both(
        both(
          both(
            both(($area == "life-area"), () => (get($annualPositiveKinds, "size") == 2)),
            () => invoke($annualPositiveKinds, "has", <dynamic>["权"]),
          ),
          () => invoke($annualPositiveKinds, "has", <dynamic>["科"]),
        ),
        () => invoke($positives, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return both((get($contact, "sourceScope") == "minor"), () => (get($contact, "kind") == "禄"));
          },
        ]),
      );
      dynamic $tabooShaSameSeat = invoke($positions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          dynamic $taboo = invoke(get($seat, "transfers"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (get($contact, "kind") == "忌");
            },
          ]);
          return ((truth(get($taboo, "length")) && truth(get(get($seat, "sha"), "length")))
              ? <dynamic>[
                  <String, dynamic>{"branch": get($seat, "branch"), "taboo": $taboo, "sha": get($seat, "sha")},
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
      dynamic $affectedFinance = invoke($positions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return invoke(
            invoke(get($seat, "transfers"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return both(
                  both(
                    (get($contact, "kind") == "忌"),
                    () => invoke(<dynamic>["yearly", "monthly"], "includes", <dynamic>[get($contact, "sourceScope")]),
                  ),
                  () => invoke(get($seat, "finance"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $role = arg(argv, 0);
                      return (get($role, "star") == get($contact, "star"));
                    },
                  ]),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return <String, dynamic>{...fields($contact), "branch": get($seat, "branch")};
              },
            ],
          );
        },
      ]);
      dynamic $financeCount = get(
        construct(setFn, <dynamic>[
          invoke($positions, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $seat = arg(argv, 0);
              return invoke(get($seat, "finance"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $role = arg(argv, 0);
                  return get($role, "star");
                },
              ]);
            },
          ]),
        ]),
        "size",
      );
      dynamic $unaffectedFinance = invoke($positions, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $seat = arg(argv, 0);
          return invoke(
            invoke(get($seat, "finance"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $role = arg(argv, 0);
                return (!truth(
                  invoke(get($role, "jiScopes"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $scope = arg(argv, 0);
                      return invoke($scopes, "includes", <dynamic>[$scope]);
                    },
                  ]),
                ));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $role = arg(argv, 0);
                return get($role, "star");
              },
            ],
          );
        },
      ]);
      dynamic $recordedShaCount = get(
        construct(setFn, <dynamic>[
          invoke($positions, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $seat = arg(argv, 0);
              return get($seat, "sha");
            },
          ]),
        ]),
        "size",
      );
      dynamic $shaCount = ((truth(relation($recordedShaCount, ">", 0)) || truth($completeShaLocations))
          ? $recordedShaCount
          : absent);
      dynamic $allRelevantTaboosLocated = invoke($scopes, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $scope = arg(argv, 0);
          return invoke($locatedTabooScopes, "has", <dynamic>[$scope]);
        },
      ]);
      dynamic $completeTabooAndShaLocations = both($completeShaLocations, () => $allRelevantTaboosLocated);
      dynamic $hasTaboo = relation(get($taboos, "length"), ">", 0);
      dynamic $hasSha = relation($recordedShaCount, ">", 0);
      dynamic $separatedTabooAndSha = (truth(get($tabooShaSameSeat, "length"))
          ? false
          : (truth($completeTabooAndShaLocations) ? both($hasTaboo, () => $hasSha) : absent));
      dynamic $onlyTabooOrOnlySha = ((truth($hasTaboo) && truth($hasSha))
          ? false
          : (truth($completeTabooAndShaLocations) ? either($hasTaboo, () => $hasSha) : absent));
      dynamic $yearAxisTabooShaSeats = (truth(($area == "year-axis"))
          ? invoke($positions, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $seat = arg(argv, 0);
                dynamic $monthTaboo = invoke(get($seat, "transfers"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return both((get($contact, "kind") == "忌"), () => (get($contact, "sourceScope") == "monthly"));
                  },
                ]);
                if ((!truth($monthTaboo) || !truth(get(get($seat, "sha"), "length")))) {
                  return <dynamic>[];
                }
                dynamic $upperTaboos = invoke(
                  <dynamic>[
                    ...valuesOf(
                      invoke(get($seat, "transfers"), "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $contact = arg(argv, 0);
                          return (get($contact, "sourceScope") == "yearly");
                        },
                      ]),
                    ),
                    ...valuesOf(fallback(get($seat, "minorContacts"), () => <dynamic>[])),
                  ],
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $contact = arg(argv, 0);
                      return (get($contact, "kind") == "忌");
                    },
                  ],
                );
                return <dynamic>[
                  <String, dynamic>{
                    "branch": get($seat, "branch"),
                    "yearlyName": get($seat, "yearlyName"),
                    "monthTaboo": $monthTaboo,
                    "upperTaboos": $upperTaboos,
                    "sha": get($seat, "sha"),
                  },
                ];
                return absent;
              },
            ])
          : absent);
      dynamic $axisTabooWitnesses = (dynamic self, List argv) {
        dynamic $sameRecipient = arg(argv, 0);
        return maybeInvoke($yearAxisTabooShaSeats, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seat = arg(argv, 0);
            dynamic $upperTaboos = invoke(get($seat, "upperTaboos"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return ((get($contact, "star") == get(get($seat, "monthTaboo"), "star")) == $sameRecipient);
              },
            ]);
            return (truth(get($upperTaboos, "length"))
                ? <dynamic>[
                    <String, dynamic>{...fields($seat), "upperTaboos": $upperTaboos},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ]);
      };
      dynamic $yearAxisTabooShaWitnesses = callFn($axisTabooWitnesses, <dynamic>[false]);
      dynamic $yearAxisRepeatedTabooShaWitnesses = callFn($axisTabooWitnesses, <dynamic>[true]);
      dynamic $yearAxisTabooShaComplete = both(
        both(($area == "year-axis"), () => $completeShaLocations),
        () => invoke(
          <dynamic>["yearly", "minor", "monthly"],
          "every",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $scope = arg(argv, 0);
              return invoke($locatedTabooScopes, "has", <dynamic>[$scope]);
            },
          ],
        ),
      );
      dynamic $yearAxisTabooShaCandidate = (truth(maybeGet($yearAxisTabooShaWitnesses, "length"))
          ? true
          : (truth($yearAxisTabooShaComplete) ? false : absent));
      dynamic $yearAxisRepeatedTabooShaCandidate = (truth(maybeGet($yearAxisRepeatedTabooShaWitnesses, "length"))
          ? true
          : (truth($yearAxisTabooShaComplete) ? false : absent));
      dynamic $investmentExamples =
          ((truth(($area == "life-area")) &&
              truth((get($row, "profile") == get(v66_ziwei_yun_yunZiweiPolicy, "profile"))))
          ? callFn((dynamic self, List argv) {
              dynamic $lifeSeat = invoke($positions, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seat = arg(argv, 0);
                  return (get($seat, "monthlyName") == "命宫");
                },
              ]);
              dynamic $wealthSeat = invoke($positions, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seat = arg(argv, 0);
                  return (get($seat, "monthlyName") == "财帛");
                },
              ]);
              dynamic $dijieSeats = invoke(get($row, "palaces"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seat = arg(argv, 0);
                  return invoke(get($seat, "localFinanceShaStars"), "includes", <dynamic>["地劫"]);
                },
              ]);
              dynamic $lifeDijie = (truth((get($dijieSeats, "length") == 1))
                  ? (get(get($dijieSeats, keyOf(0)), "branch") == get($lifeSeat, "branch"))
                  : absent);
              dynamic $annualJiStar = get(
                invoke(callFn(v66_ziwei_yun_yunTransformations, <dynamic>[get($row, "yearStem")]), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return (get($contact, "kind") == "忌");
                  },
                ]),
                "star",
              );
              dynamic $annualJiSeats = invoke(get($row, "palaces"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seat = arg(argv, 0);
                  return invoke(get($seat, "localStarNames"), "includes", <dynamic>[$annualJiStar]);
                },
              ]);
              dynamic $annualJiContacts = invoke(get($row, "contacts"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return both((get($contact, "sourceScope") == "yearly"), () => (get($contact, "kind") == "忌"));
                },
              ]);
              dynamic $annualJiLocated = both(
                both(
                  both(
                    both((get($annualJiSeats, "length") == 1), () => (get($annualJiContacts, "length") == 1)),
                    () => (get(get($annualJiContacts, keyOf(0)), "sourceStem") == get($row, "yearStem")),
                  ),
                  () => (get(get($annualJiContacts, keyOf(0)), "star") == $annualJiStar),
                ),
                () => (get(get($annualJiContacts, keyOf(0)), "branch") == get(get($annualJiSeats, keyOf(0)), "branch")),
              );
              dynamic $lifeAnnualFinanceJi = invoke($affectedFinance, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return both(
                    (get($contact, "branch") == get($lifeSeat, "branch")),
                    () => (get($contact, "sourceScope") == "yearly"),
                  );
                },
              ]);
              dynamic $wealthSeatSupport = invoke($favorableFinanceContacts, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return both(
                    (get($contact, "branch") == get($wealthSeat, "branch")),
                    () => either(
                      (get($contact, "sourceScope") == "yearly"),
                      () => (get($contact, "sourceScope") == "monthly"),
                    ),
                  );
                },
              ]);
              dynamic $wealthSeatLucun = invoke(get($wealthSeat, "finance"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $role = arg(argv, 0);
                  return both((get($role, "star") == "禄存"), () => get($role, "intrinsic"));
                },
              ]);
              dynamic $branches = construct(setFn, <dynamic>[
                invoke($positions, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $seat = arg(argv, 0);
                    return get($seat, "branch");
                  },
                ]),
              ]);
              dynamic $areaTaboos = invoke(
                invoke(get($row, "contacts"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $contact = arg(argv, 0);
                    return both(
                      (get($contact, "kind") == "忌"),
                      () => invoke($branches, "has", <dynamic>[get($contact, "branch")]),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    final temp27 = arg(argv, 0);
                    dynamic $star = get(temp27, "star");
                    dynamic $sourceScope = get(temp27, "sourceScope");
                    dynamic $sourceStem = get(temp27, "sourceStem");
                    dynamic $kind = get(temp27, "kind");
                    dynamic $branch = get(temp27, "branch");
                    return <String, dynamic>{
                      "star": $star,
                      "sourceScope": $sourceScope,
                      "sourceStem": $sourceStem,
                      "kind": $kind,
                      "branch": $branch,
                    };
                  },
                ],
              );
              dynamic $noNamedTabooOrSha = ((truth(get($areaTaboos, "length")) || truth($recordedShaCount))
                  ? false
                  : ((truth(get($row, "allLayersReady")) && truth($completeShaLocations)) ? true : absent));
              dynamic $companionFinance = <dynamic>[
                ...valuesOf(
                  construct(setFn, <dynamic>[
                    invoke($positions, "flatMap", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $seat = arg(argv, 0);
                        return invoke(
                          invoke(get($seat, "finance"), "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $role = arg(argv, 0);
                              return (get($role, "star") != "禄存");
                            },
                          ]),
                          "map",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $role = arg(argv, 0);
                              return get($role, "star");
                            },
                          ],
                        );
                      },
                    ]),
                  ]),
                ),
              ];
              return <String, dynamic>{
                "lifeBranch": get($lifeSeat, "branch"),
                "lifeDijie": $lifeDijie,
                "lifeAnnualFinanceJi": $lifeAnnualFinanceJi,
                "annualJiLocated": $annualJiLocated,
                "wealthBranch": get($wealthSeat, "branch"),
                "wealthSeatSupport": $wealthSeatSupport,
                "wealthSeatLucun": $wealthSeatLucun,
                "wealthSupportWithUnobstructedLife":
                    ((truth(($lifeDijie == true)) ||
                        (truth($annualJiLocated) && truth(get($lifeAnnualFinanceJi, "length"))))
                    ? false
                    : ((truth(($lifeDijie == absent)) || !truth($annualJiLocated))
                          ? absent
                          : relation(get($wealthSeatSupport, "length"), ">", 0))),
                "areaTaboos": $areaTaboos,
                "companionFinance": $companionFinance,
                "noNamedTabooOrSha": $noNamedTabooOrSha,
                "clearAreaWithWealthLucun": ((!truth($wealthSeatLucun) || !truth(get($companionFinance, "length")))
                    ? false
                    : $noNamedTabooOrSha),
              };
              return absent;
            }, <dynamic>[])
          : absent);
      dynamic $birthMonthEvidence = (truth(get($row, "birthMonthBasis"))
          ? <String, dynamic>{
              "birthMonthBasis": get($row, "birthMonthBasis"),
              "birthLunarMonth": get($row, "birthLunarMonth"),
              "birthMonthLayerProof": get($row, "birthMonthLayerProof"),
              "unverifiedShaLocations": <dynamic>["天空"],
            }
          : absent);
      return <String, dynamic>{
        "area": $area,
        "readingProfile": get(v66_ziwei_yun_yunZiweiPolicy, "monthFinanceArea"),
        ...fields($birthMonthEvidence),
        "branch": get($life, "branch"),
        "positions": $positions,
        "affectedFinance": $affectedFinance,
        "favorableFinanceContacts": $favorableFinanceContacts,
        "tabooShaSameSeat": $tabooShaSameSeat,
        "separatedTabooAndSha": $separatedTabooAndSha,
        "onlyTabooOrOnlySha": $onlyTabooOrOnlySha,
        "yearAxisLifeSeatFinanceSupportCandidate": $yearAxisLifeSeatFinanceSupportCandidate,
        "yearAxisLifeSeatFinanceSupportWitness": $yearAxisLifeSeatFinanceSupportWitness,
        "yearAxisTabooShaCandidate": $yearAxisTabooShaCandidate,
        "yearAxisTabooShaWitnesses": $yearAxisTabooShaWitnesses,
        "yearAxisRepeatedTabooShaCandidate": $yearAxisRepeatedTabooShaCandidate,
        "yearAxisRepeatedTabooShaWitnesses": $yearAxisRepeatedTabooShaWitnesses,
        "investmentExamples": $investmentExamples,
        "monthWealthSupportWithUnobstructedLife": maybeGet($investmentExamples, "wealthSupportWithUnobstructedLife"),
        "monthWealthLucunWithClearArea": maybeGet($investmentExamples, "clearAreaWithWealthLucun"),
        "positiveScopes": <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              invoke($positives, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return get($contact, "sourceScope");
                },
              ]),
            ]),
          ),
        ],
        "tabooScopes": <dynamic>[
          ...valuesOf(
            construct(setFn, <dynamic>[
              invoke($taboos, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return get($contact, "sourceScope");
                },
              ]),
            ]),
          ),
        ],
        "annualPositiveKindCount": get($annualPositiveKinds, "size"),
        "annualQuanKeWithMinorLu": $annualQuanKeWithMinorLu,
        "monthlyPositiveKindCount": get(
          construct(setFn, <dynamic>[
            invoke(
              invoke($positives, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return (get($contact, "sourceScope") == "monthly");
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return get($contact, "kind");
                },
              ],
            ),
          ]),
          "size",
        ),
        "clearFinanceSupportStarCount": get(
          construct(setFn, <dynamic>[
            invoke($clearFinanceSupport, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return get($contact, "star");
              },
            ]),
          ]),
          "size",
        ),
        "clearFinanceSupportSeatCount": $clearFinanceSupportSeatCount,
        "positiveContactCount": callFn($distinct, <dynamic>[$positives]),
        "tabooContactCount": callFn($distinct, <dynamic>[$taboos]),
        "shaCount": $shaCount,
        "completeShaLocations": $completeShaLocations,
        "financeCount": $financeCount,
        "clearFinanceCount": get(construct(setFn, <dynamic>[$unaffectedFinance]), "size"),
        "affectedFinanceCount": get(
          construct(setFn, <dynamic>[
            invoke($affectedFinance, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return get($contact, "star");
              },
            ]),
          ]),
          "size",
        ),
        "noRecordedTabooOrSha": ((truth($hasTaboo) || truth($hasSha))
            ? false
            : (truth($completeTabooAndShaLocations) ? true : absent)),
      };
      return absent;
    },
  ]);
  return absent;
}

dynamic v66_ziwei_yun_yunDailyReadings(dynamic self, List argv) {
  dynamic $row = arg(argv, 0);
  if ((truth((get($row, "scope") != "daily")) || !truth(get($row, "dayMonthBasisAgreed")))) {
    return <dynamic>[];
  }
  dynamic $life = invoke(get($row, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return (get($palace, "branch") == get($row, "lifeBranch"));
    },
  ]);
  dynamic $monthLife = invoke(get($row, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return (get($palace, "branch") == get($row, "monthLifeBranch"));
    },
  ]);
  dynamic $contactsAt = (dynamic self, List argv) {
    dynamic $palace = arg(argv, 0);
    return invoke(
      invoke(get($row, "contacts"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return (get($contact, "branch") == get($palace, "branch"));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp28 = arg(argv, 0);
          dynamic $star = get(temp28, "star");
          dynamic $sourceScope = get(temp28, "sourceScope");
          dynamic $sourceStem = get(temp28, "sourceStem");
          dynamic $kind = get(temp28, "kind");
          return <String, dynamic>{
            "star": $star,
            "sourceScope": $sourceScope,
            "sourceStem": $sourceStem,
            "kind": $kind,
          };
        },
      ],
    );
  };
  dynamic $monthlyContext = <String, dynamic>{
    "branch": get($monthLife, "branch"),
    "natalName": get($monthLife, "natalName"),
    "yearlyName": get($monthLife, "yearlyName"),
    "stars": get($monthLife, "localStarNames"),
    "upperContacts": invoke(callFn($contactsAt, <dynamic>[$monthLife]), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return invoke(<dynamic>["yearly", "minor"], "includes", <dynamic>[get($contact, "sourceScope")]);
      },
    ]),
    "sha": get($monthLife, "localFinanceShaStars"),
  };
  dynamic $seatEvidence = (dynamic self, List argv) {
    dynamic $palace = arg(argv, 0);
    return <String, dynamic>{
      "branch": get($palace, "branch"),
      "palaceIndex": get($palace, "palaceIndex"),
      "natalName": get($palace, "natalName"),
      "yearlyName": get($palace, "yearlyName"),
      "monthlyName": get($palace, "monthlyName"),
      "dailyName": get($palace, "dailyName"),
      "localContacts": callFn($contactsAt, <dynamic>[$palace]),
      "localStars": get($palace, "localStarNames"),
      "localSha": get($palace, "localFinanceShaStars"),
      "monthlyContext": $monthlyContext,
      "readingProfile": get(v66_ziwei_yun_yunZiweiPolicy, "dailyReading"),
    };
  };
  dynamic $lifeSeat = callFn($seatEvidence, <dynamic>[$life]);
  dynamic $monthInfluences = invoke(
    invoke(get($lifeSeat, "localContacts"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return (get($contact, "sourceScope") == "monthly");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $contact = arg(argv, 0);
        return <String, dynamic>{
          ...fields($lifeSeat),
          "reading": "monthly-influence",
          "polarity": (truth((get($contact, "kind") == "忌")) ? "ji" : "positive"),
          "receivingContacts": <dynamic>[$contact],
          "financeScopes": <dynamic>[],
        };
      },
    ],
  );
  dynamic $lifeFinanceScopes = <dynamic>[
    ...valuesOf((truth((get($life, "natalName") == "财帛")) ? <dynamic>["natal"] : <dynamic>[])),
    ...valuesOf((truth((get($life, "monthlyName") == "财帛")) ? <dynamic>["monthly"] : <dynamic>[])),
  ];
  dynamic $combined = (truth(get($lifeFinanceScopes, "length"))
      ? invoke(
          <dynamic>["positive", "ji"],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $polarity = arg(argv, 0);
              dynamic $receivingContacts = invoke(get($lifeSeat, "localContacts"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return both(
                    invoke(<dynamic>["monthly", "daily"], "includes", <dynamic>[get($contact, "sourceScope")]),
                    () => ((get($contact, "kind") == "忌") == ($polarity == "ji")),
                  );
                },
              ]);
              return ((truth(
                        invoke($receivingContacts, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $contact = arg(argv, 0);
                            return (get($contact, "sourceScope") == "monthly");
                          },
                        ]),
                      ) &&
                      truth(
                        invoke($receivingContacts, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $contact = arg(argv, 0);
                            return (get($contact, "sourceScope") == "daily");
                          },
                        ]),
                      ))
                  ? <dynamic>[
                      <String, dynamic>{
                        ...fields($lifeSeat),
                        "reading": "finance-overlap",
                        "polarity": $polarity,
                        "receivingContacts": $receivingContacts,
                        "financeScopes": $lifeFinanceScopes,
                      },
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $dailyTransfers = invoke(
    invoke(get($row, "palaces"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        return get($palace, "dayOrNatalWealth");
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        dynamic $seat = callFn($seatEvidence, <dynamic>[$palace]);
        dynamic $financeScopes = <dynamic>[
          ...valuesOf((truth((get($palace, "natalName") == "财帛")) ? <dynamic>["natal"] : <dynamic>[])),
          ...valuesOf((truth((get($palace, "dailyName") == "财帛")) ? <dynamic>["daily"] : <dynamic>[])),
        ];
        return invoke(
          invoke(get($seat, "localContacts"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return (get($contact, "sourceScope") == "daily");
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $contact = arg(argv, 0);
              return <String, dynamic>{
                ...fields($seat),
                "reading": "daily-finance",
                "polarity": (truth((get($contact, "kind") == "忌")) ? "ji" : "positive"),
                "receivingContacts": <dynamic>[$contact],
                "financeScopes": $financeScopes,
              };
            },
          ],
        );
        return absent;
      },
    ],
  );
  dynamic $financeSlots = invoke(get($row, "palaces"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      dynamic $seat = callFn($seatEvidence, <dynamic>[$palace]);
      dynamic $localFinanceRoles = invoke(
        callFn(v66_ziwei_yun_yunFinanceRoles, <dynamic>[$row, $palace, get($seat, "localContacts")]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $role = arg(argv, 0);
            return <String, dynamic>{
              ...fields($role),
              "clearForDay": (!truth(
                invoke(get($role, "jiScopes"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $scope = arg(argv, 0);
                    return either(($scope == "monthly"), () => ($scope == "daily"));
                  },
                ]),
              )),
            };
          },
        ],
      );
      dynamic $dayMonthPositive = invoke(get($seat, "localContacts"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return both(
            (get($contact, "kind") != "忌"),
            () => either((get($contact, "sourceScope") == "monthly"), () => (get($contact, "sourceScope") == "daily")),
          );
        },
      ]);
      return <String, dynamic>{
        "palace": $palace,
        "seat": $seat,
        "localFinanceRoles": $localFinanceRoles,
        "dayMonthPositive": $dayMonthPositive,
        "hasClearFinance": invoke($localFinanceRoles, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $role = arg(argv, 0);
            return get($role, "clearForDay");
          },
        ]),
      };
      return absent;
    },
  ]);
  dynamic $financeLife = invoke($financeSlots, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $slot = arg(argv, 0);
      return (get(get($slot, "palace"), "branch") == get($life, "branch"));
    },
  ]);
  dynamic $monthLifePositive = invoke(get($financeLife, "dayMonthPositive"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $contact = arg(argv, 0);
      return (get($contact, "sourceScope") == "monthly");
    },
  ]);
  dynamic $dayFinanceAxis = invoke($financeSlots, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $slot = arg(argv, 0);
      return invoke(<dynamic>["财帛", "福德"], "includes", <dynamic>[get(get($slot, "palace"), "dailyName")]);
    },
  ]);
  dynamic $overlappingNatalWealth = invoke($dayFinanceAxis, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $slot = arg(argv, 0);
      return both(
        both(
          both(
            (get(get($slot, "palace"), "natalName") == "财帛"),
            () => (get(get($slot, "palace"), "dailyName") == "财帛"),
          ),
          () => get($slot, "hasClearFinance"),
        ),
        () => invoke(
          <dynamic>["monthly", "daily"],
          "every",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $scope = arg(argv, 0);
              return invoke(get($slot, "dayMonthPositive"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return (get($contact, "sourceScope") == $scope);
                },
              ]);
            },
          ],
        ),
      );
    },
  ]);
  dynamic $lifeSupport = <String, dynamic>{
    "branch": get($life, "branch"),
    "natalName": get($life, "natalName"),
    "monthlyName": get($life, "monthlyName"),
    "receivingContacts": $monthLifePositive,
    "financeRoles": get($financeLife, "localFinanceRoles"),
  };
  dynamic $lifeAndAxis = invoke($dayFinanceAxis, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp29 = arg(argv, 0);
      dynamic $palace = get(temp29, "palace");
      dynamic $seat = get(temp29, "seat");
      dynamic $localFinanceRoles = get(temp29, "localFinanceRoles");
      dynamic $dayMonthPositive = get(temp29, "dayMonthPositive");
      dynamic $hasClearFinance = get(temp29, "hasClearFinance");
      if ((!truth($hasClearFinance) || !truth(get($dayMonthPositive, "length")))) {
        return <dynamic>[];
      }
      dynamic $base = <String, dynamic>{
        ...fields($seat),
        "polarity": "positive",
        "receivingContacts": $dayMonthPositive,
        "localFinanceRoles": $localFinanceRoles,
        "dailyFinanceRoleProfile": get(v66_ziwei_yun_yunZiweiPolicy, "dailyFinanceRoles"),
        "lifeSupport": $lifeSupport,
      };
      dynamic $wuqu = both(
        (get($palace, "dailyName") == "财帛"),
        () => invoke($monthLifePositive, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return both((get($contact, "star") == "武曲"), () => (get($contact, "kind") == "禄"));
          },
        ]),
      );
      dynamic $both = invoke(
        <dynamic>["monthly", "daily"],
        "every",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $scope = arg(argv, 0);
            return invoke($dayMonthPositive, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $contact = arg(argv, 0);
                return (get($contact, "sourceScope") == $scope);
              },
            ]);
          },
        ],
      );
      return <dynamic>[
        ...valuesOf(
          (truth($wuqu)
              ? <dynamic>[
                  <String, dynamic>{...fields($base), "reading": "wuqu-life-and-wealth"},
                ]
              : <dynamic>[]),
        ),
        ...valuesOf(
          (((truth($both) && truth(get($financeLife, "hasClearFinance"))) && truth(get($monthLifePositive, "length")))
              ? <dynamic>[
                  <String, dynamic>{
                    ...fields($base),
                    "reading": "life-and-finance-axis",
                    "overlappingNatalWealth": $overlappingNatalWealth,
                  },
                ]
              : <dynamic>[]),
        ),
      ];
      return absent;
    },
  ]);
  dynamic $byRecipient = invoke($financeSlots, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp30 = arg(argv, 0);
      dynamic $palace = get(temp30, "palace");
      dynamic $seat = get(temp30, "seat");
      dynamic $localFinanceRoles = get(temp30, "localFinanceRoles");
      return invoke(get($seat, "localContacts"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          dynamic $financeRole = invoke($localFinanceRoles, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $role = arg(argv, 0);
              return (get($role, "star") == get($contact, "star"));
            },
          ]);
          dynamic $base = <String, dynamic>{
            ...fields($seat),
            "dailyFinanceRoleProfile": get(v66_ziwei_yun_yunZiweiPolicy, "dailyFinanceRoles"),
            "polarity": (truth((get($contact, "kind") == "忌")) ? "ji" : "positive"),
            "receivingContacts": <dynamic>[$contact],
            "financeRole": $financeRole,
            "localFinanceRoles": $localFinanceRoles,
          };
          if ((((truth((get($contact, "sourceScope") == "monthly")) && truth((get($contact, "kind") == "忌"))) &&
                  truth((get($palace, "branch") == get($life, "branch")))) &&
              truth(get($palace, "atProperty")))) {
            dynamic $hasMonthFinance = invoke($localFinanceRoles, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $role = arg(argv, 0);
                return either(
                  either(get($role, "intrinsic"), () => get(get($role, "wealthPalaceScopes"), "length")),
                  () => invoke(get($role, "luScopes"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $scope = arg(argv, 0);
                      return ($scope != "daily");
                    },
                  ]),
                );
              },
            ]);
            if ((truth($hasMonthFinance) || truth(get($palace, "hasDiJie")))) {
              return <dynamic>[
                <String, dynamic>{
                  ...fields($base),
                  "reading": "month-ji-at-property",
                  "financeBasis": (truth($hasMonthFinance) ? "companion" : "di-jie"),
                },
              ];
            }
          }
          if (truth((get($contact, "sourceScope") != "daily"))) {
            return <dynamic>[];
          }
          if (truth((get($contact, "kind") == "忌"))) {
            return ((truth((get($palace, "natalName") == "田宅")) &&
                    (truth($financeRole) || truth(get($palace, "hasDiJie"))))
                ? <dynamic>[
                    <String, dynamic>{
                      ...fields($base),
                      "reading": "day-ji-at-property",
                      "financeBasis": (truth($financeRole) ? "recipient" : "di-jie"),
                    },
                  ]
                : <dynamic>[]);
          }
          dynamic $friend = both((get($palace, "natalName") == "仆役"), () => (!truth(get($palace, "isDayWealth"))));
          dynamic $work = both((get($palace, "natalName") == "官禄"), () => (get($palace, "dailyName") == "迁移"));
          return <dynamic>[
            ...valuesOf(
              ((truth(get($palace, "dayOrNatalProperty")) &&
                      (truth(maybeGet($financeRole, "clearForDay")) || truth(get($palace, "hasLuCun"))))
                  ? <dynamic>[
                      <String, dynamic>{
                        ...fields($base),
                        "reading": "day-positive-at-property",
                        "financeBasis": (truth(maybeGet($financeRole, "clearForDay")) ? "recipient" : "lu-cun"),
                      },
                    ]
                  : <dynamic>[]),
            ),
            ...valuesOf(
              ((truth(maybeGet($financeRole, "clearForDay")) && (truth($friend) || truth($work)))
                  ? <dynamic>[
                      <String, dynamic>{
                        ...fields($base),
                        "reading": "day-positive-by-recipient",
                        "financeBasis": "recipient",
                      },
                    ]
                  : <dynamic>[]),
            ),
          ];
          return absent;
        },
      ]);
    },
  ]);
  return <dynamic>[
    ...valuesOf($monthInfluences),
    ...valuesOf($combined),
    ...valuesOf($dailyTransfers),
    ...valuesOf($lifeAndAxis),
    ...valuesOf($byRecipient),
  ];
  return absent;
}
