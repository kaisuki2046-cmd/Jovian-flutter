// GENERATED from src/features/fortune/control/bazi-smth-month-cases.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v94_bazi_smth_month_cases_lunar = lunarLibrary;
dynamic v94_bazi_smth_month_cases_natalPositions = <dynamic>["year", "month", "day", "hour"];
dynamic v94_bazi_smth_month_cases_virtuePillars = <dynamic>["甲寅", "丙辰", "戊辰", "庚辰", "壬戌"];
dynamic v94_bazi_smth_month_cases_smthMonthCasePolicy = <String, dynamic>{
  "profile": "smth-volume-six-monthly-cases-v1",
  "clashProfile": "smth-tai-sui-jia-wu-month-v1",
  "fireProfile": "smth-fire-assembly-jia-xu-month-v1",
  "calendar": "beijing-li-chun-and-jie-month-with-separate-lunar-fourth-candidate",
};
dynamic v94_bazi_smth_month_cases_nativePillars(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  return invoke(v94_bazi_smth_month_cases_natalPositions, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return <String, dynamic>{"id": plus("natal:", $layer), "pillar": get($natal, keyOf($layer))};
    },
  ]);
  return absent;
}

dynamic v94_bazi_smth_month_cases_smthTaiSuiClashMonth(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $month = arg(argv, 2);
  dynamic $luck = arg(argv, 3);
  dynamic $base = <String, dynamic>{"profile": get(v94_bazi_smth_month_cases_smthMonthCasePolicy, "clashProfile")};
  if ((((((truth((get($natal, "year") != "己丑")) || truth((get($natal, "month") != "乙亥"))) ||
                  truth((get($natal, "day") != "壬申"))) ||
              truth((get($natal, "hour") != "乙巳"))) ||
          truth(($year != "丙寅"))) ||
      truth(($month != "甲午")))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  if (!truth($luck)) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": absent};
  }
  if (truth((get($luck, "pillar") != "辛未"))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  dynamic $upper = <dynamic>[
    ...valuesOf(callFn(v94_bazi_smth_month_cases_nativePillars, <dynamic>[$natal])),
    <String, dynamic>{"id": "decadal", "pillar": get($luck, "pillar")},
    <String, dynamic>{"id": "flow:year", "pillar": $year},
  ];
  dynamic $upperRelations = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$upper]);
  dynamic $punishment = invoke(get($upperRelations, "groups"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "kind") == "三刑"), () => (get($row, "values") == "寅巳申"));
    },
  ]);
  dynamic $dayToYear = invoke(get($upperRelations, "pairs"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        invoke(get($row, "members"), "includes", <dynamic>["natal:day"]),
        () => invoke(get($row, "members"), "includes", <dynamic>["flow:year"]),
      );
    },
  ]);
  dynamic $dayStemControlsYear = invoke(get($upperRelations, "elemental"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          both((get($row, "part") == "stem"), () => (get($row, "from") == "natal:day")),
          () => (get($row, "to") == "flow:year"),
        ),
        () => (get($row, "kind") == "前克后"),
      );
    },
  ]);
  dynamic $dayBranchControlsYear = invoke(get($upperRelations, "elemental"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          both((get($row, "part") == "branch"), () => (get($row, "from") == "natal:day")),
          () => (get($row, "to") == "flow:year"),
        ),
        () => (get($row, "kind") == "前克后"),
      );
    },
  ]);
  dynamic $luckYearStemCombine = invoke(get($upperRelations, "pairs"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "kind") == "天干五合"), () => invoke(get($row, "members"), "includes", <dynamic>["decadal"])),
        () => invoke(get($row, "members"), "includes", <dynamic>["flow:year"]),
      );
    },
  ]);
  dynamic $yinHaiCombine = invoke(get($upperRelations, "pairs"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "kind") == "六合"), () => invoke(get($row, "members"), "includes", <dynamic>["natal:month"])),
        () => invoke(get($row, "members"), "includes", <dynamic>["flow:year"]),
      );
    },
  ]);
  dynamic $woodMembers = invoke($upper, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke("亥卯未", "includes", <dynamic>[get(get($row, "pillar"), keyOf(1))]);
    },
  ]);
  dynamic $luckWoodOutput = invoke(
    get(
      callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
        get($luck, "pillar"),
        get(get($natal, "day"), keyOf(0)),
      ]),
      "hiddenStems",
    ),
    "find",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "element") == "木"), () => (get($row, "tenGod") == "伤官"));
      },
    ],
  );
  dynamic $withMonth = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[
      ...valuesOf($upper),
      <String, dynamic>{"id": "flow:month", "pillar": $month},
    ],
  ]);
  dynamic $fireMeeting = invoke(get($withMonth, "groups"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "kind") == "三会"), () => (get($row, "values") == "巳午未"));
    },
  ]);
  dynamic $mainQi = get(
    get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$month]), "hiddenStems"),
    keyOf(0),
  );
  return <String, dynamic>{
    ...fields($base),
    "natalYear": get($natal, "year"),
    "year": $year,
    "month": $month,
    "luck": get($luck, "pillar"),
    "punishment": maybeGet($punishment, "byBranch"),
    "dayStemControlsYear": $dayStemControlsYear,
    "dayBranchControlsYear": $dayBranchControlsYear,
    "luckYearStemCombine": $luckYearStemCombine,
    "yinHaiCombine": $yinHaiCombine,
    "woodMembers": $woodMembers,
    "luckWoodOutput": both(
      $luckWoodOutput,
      () => <String, dynamic>{
        "branch": get(get($luck, "pillar"), keyOf(1)),
        "stem": get($luckWoodOutput, "stem"),
        "tenGod": get($luckWoodOutput, "tenGod"),
      },
    ),
    "fireMeeting": maybeGet($fireMeeting, "byBranch"),
    "monthMainQi": maybeGet($mainQi, "stem"),
    "stageStart": invoke(construct(dateFn, <dynamic>[get($luck, "start")]), "toISOString", <dynamic>[]),
    "stageEnd": invoke(construct(dateFn, <dynamic>[get($luck, "end")]), "toISOString", <dynamic>[]),
    "matchesPublishedGeometry": both(
      both(
        both(
          both(
            both(
              both(
                both(
                  both(
                    both($dayStemControlsYear, () => $dayBranchControlsYear),
                    () => invoke($dayToYear, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "kind") == "六冲");
                      },
                    ]),
                  ),
                  () =>
                      (maybeInvoke(maybeGet(maybeGet($punishment, "byBranch"), keyOf(0)), "includes", <dynamic>[
                        "flow:year",
                      ]) ==
                      true),
                ),
                () => invoke(get(get($punishment, "byBranch"), keyOf(1)), "includes", <dynamic>["natal:hour"]),
              ),
              () => invoke(get(get($punishment, "byBranch"), keyOf(2)), "includes", <dynamic>["natal:day"]),
            ),
            () => $luckYearStemCombine,
          ),
          () => $yinHaiCombine,
        ),
        () => (!!truth($luckWoodOutput)),
      ),
      () =>
          (maybeInvoke(maybeGet(maybeGet($fireMeeting, "byBranch"), keyOf(1)), "includes", <dynamic>["flow:month"]) ==
          true),
    ),
  };
  return absent;
}

dynamic v94_bazi_smth_month_cases_smthFireAssemblyMonth(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $month = arg(argv, 2);
  dynamic $luck = arg(argv, 3);
  dynamic $base = <String, dynamic>{"profile": get(v94_bazi_smth_month_cases_smthMonthCasePolicy, "fireProfile")};
  if ((((((truth((get($natal, "year") != "壬午")) || truth((get($natal, "month") != "癸丑"))) ||
                  truth((get($natal, "day") != "庚寅"))) ||
              truth((get($natal, "hour") != "丙戌"))) ||
          truth(($year != "甲戌"))) ||
      truth(($month != "甲戌")))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  dynamic $native = callFn(v94_bazi_smth_month_cases_nativePillars, <dynamic>[$natal]);
  dynamic $isFire = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return both((get($row, "kind") == "三合"), () => (get($row, "values") == "寅午戌"));
  };
  dynamic $natalFire = invoke(
    get(callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$native]), "groups"),
    "find",
    <dynamic>[$isFire],
  );
  if (!truth($natalFire)) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  if (!truth($luck)) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": absent};
  }
  if (truth((get($luck, "pillar") != "戊午"))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  dynamic $columns = <dynamic>[
    ...valuesOf($native),
    <String, dynamic>{"id": "decadal", "pillar": get($luck, "pillar")},
    <String, dynamic>{"id": "flow:year", "pillar": $year},
    <String, dynamic>{"id": "flow:month", "pillar": $month},
  ];
  final temp1 = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$columns]);
  dynamic $groups = get(temp1, "groups");
  dynamic $pairs = get(temp1, "pairs");
  dynamic $withFlowsFire = invoke($groups, "find", <dynamic>[$isFire]);
  dynamic $wuGui = invoke($pairs, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "kind") == "天干五合"), () => invoke(get($row, "members"), "includes", <dynamic>["decadal"])),
        () => invoke(get($row, "members"), "includes", <dynamic>["natal:month"]),
      );
    },
  ]);
  dynamic $stems = invoke(
    invoke($columns, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(<dynamic>["壬", "癸"], "includes", <dynamic>[get(get($row, "pillar"), keyOf(0))]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{"id": get($row, "id"), "stem": get(get($row, "pillar"), keyOf(0))};
      },
    ],
  );
  dynamic $hidden = invoke($columns, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(
        invoke(
          get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($row, "pillar")]), "hiddenStems"),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $stem = arg(argv, 0);
              return (get($stem, "element") == "水");
            },
          ],
        ),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $stem = arg(argv, 0);
            return <String, dynamic>{
              "id": get($row, "id"),
              "branch": get(get($row, "pillar"), keyOf(1)),
              "stem": get($stem, "stem"),
            };
          },
        ],
      );
    },
  ]);
  dynamic $natalSiPositions = invoke(
    invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get(get($row, "pillar"), keyOf(1)) == "巳");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "id");
      },
    ],
  );
  return <String, dynamic>{
    ...fields($base),
    "year": $year,
    "month": $month,
    "luck": get($luck, "pillar"),
    "natalMonth": get($natal, "month"),
    "natalFire": get($natalFire, "byBranch"),
    "withFlowsFire": maybeGet($withFlowsFire, "byBranch"),
    "wuGui": $wuGui,
    "waterStems": $stems,
    "waterHiddenStems": $hidden,
    "natalSiPositions": $natalSiPositions,
    "natalFireSeason": invoke("寅午戌", "includes", <dynamic>[get(get($natal, "month"), keyOf(1))]),
    "flowFireSeason": invoke("寅午戌", "includes", <dynamic>[get($month, keyOf(1))]),
    "stageStart": invoke(construct(dateFn, <dynamic>[get($luck, "start")]), "toISOString", <dynamic>[]),
    "stageEnd": invoke(construct(dateFn, <dynamic>[get($luck, "end")]), "toISOString", <dynamic>[]),
    "matchesPublishedGeometry": both(
      both(
        $wuGui,
        () =>
            (maybeInvoke(maybeGet(maybeGet($withFlowsFire, "byBranch"), keyOf(2)), "includes", <dynamic>[
              "flow:year",
            ]) ==
            true),
      ),
      () => invoke(get(get($withFlowsFire, "byBranch"), keyOf(2)), "includes", <dynamic>["flow:month"]),
    ),
  };
  return absent;
}

dynamic v94_bazi_smth_month_cases_smthDragonBackMonth(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $month = arg(argv, 2);
  dynamic $base = <String, dynamic>{"profile": get(v94_bazi_smth_month_cases_smthMonthCasePolicy, "profile")};
  if ((((((truth((get($natal, "year") != "己丑")) || truth((get($natal, "month") != "戊辰"))) ||
                  truth((get($natal, "day") != "壬辰"))) ||
              truth((get($natal, "hour") != "庚子"))) ||
          truth(($year != "戊辰"))) ||
      truth(($month != "乙卯")))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  dynamic $native = callFn(v94_bazi_smth_month_cases_nativePillars, <dynamic>[$natal]);
  dynamic $columns = <dynamic>[
    ...valuesOf($native),
    <String, dynamic>{"id": "flow:year", "pillar": $year},
    <String, dynamic>{"id": "flow:month", "pillar": $month},
  ];
  dynamic $positions = invoke($columns, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $id = get(temp2, "id");
      dynamic $pillar = get(temp2, "pillar");
      return <String, dynamic>{
        "id": $id,
        ...fields(
          callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$pillar, get(get($natal, "day"), keyOf(0))]),
        ),
      };
    },
  ]);
  dynamic $earthStems = invoke(
    invoke($positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "stemElement") == "土");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $id = get(temp3, "id");
        dynamic $stem = get(temp3, "stem");
        dynamic $tenGod = get(temp3, "tenGod");
        return <String, dynamic>{"id": $id, "stem": $stem, "tenGod": $tenGod};
      },
    ],
  );
  dynamic $earthMainQi = invoke(
    invoke($positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (maybeGet(get(get($row, "hiddenStems"), keyOf(0)), "element") == "土");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp4 = arg(argv, 0);
        dynamic $id = get(temp4, "id");
        dynamic $branch = get(temp4, "branch");
        final temp5 = valuesOf(get(temp4, "hiddenStems")).toList();
        dynamic $mainQi = arg(temp5, 0);
        return <String, dynamic>{
          "id": $id,
          "branch": $branch,
          "stem": get($mainQi, "stem"),
          "tenGod": get($mainQi, "tenGod"),
        };
      },
    ],
  );
  dynamic $natalWaterMembers = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["申", "子"], "includes", <dynamic>[get(get($row, "pillar"), keyOf(1))]);
    },
  ]);
  dynamic $monthTenGod = maybeGet(
    invoke($positions, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "id") == "flow:month");
      },
    ]),
    "tenGod",
  );
  return <String, dynamic>{
    ...fields($base),
    "native": $native,
    "year": $year,
    "month": $month,
    "earthStems": $earthStems,
    "earthMainQi": $earthMainQi,
    "natalWaterMembers": $natalWaterMembers,
    "monthTenGod": $monthTenGod,
    "matchesPublishedGeometry": invoke($earthStems, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "id") == "flow:year"), () => (get($row, "stem") == "戊")),
          () => (get($row, "tenGod") == "七杀"),
        );
      },
    ]),
  };
  return absent;
}

dynamic v94_bazi_smth_month_cases_smthDayVirtueMonth(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $month = arg(argv, 2);
  dynamic $range = arg(argv, 3);
  dynamic $luck = arg(argv, 4);
  dynamic $birthTimeZone = arg(argv, 5);
  if (((((truth((get($natal, "year") != "庚辰")) || truth((get($natal, "month") != "己卯"))) ||
              truth((get($natal, "day") != "戊辰"))) ||
          truth((get($natal, "hour") != "甲寅"))) ||
      truth(($year != "丁巳")))) {
    return <dynamic>[];
  }
  dynamic $localLunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[get($range, "start")]);
  dynamic $lunarYear = invoke($localLunar, "getYear", <dynamic>[]);
  dynamic $lunarStart = invoke(dateFn, "parse", <dynamic>[
    plus(
      invoke(
        invoke(
          invoke(get(v94_bazi_smth_month_cases_lunar, "Lunar"), "fromYmd", <dynamic>[$lunarYear, 4, 1]),
          "getSolar",
          <dynamic>[],
        ),
        "toYmd",
        <dynamic>[],
      ),
      "T00:00:00+08:00",
    ),
  ]);
  dynamic $lunarEnd = plus(
    $lunarStart,
    (invoke(
          invoke(
            invoke(get(v94_bazi_smth_month_cases_lunar, "LunarYear"), "fromYear", <dynamic>[$lunarYear]),
            "getMonth",
            <dynamic>[4],
          ),
          "getDayCount",
          <dynamic>[],
        ) *
        86400000),
  );
  dynamic $windows = invoke(
    <dynamic>[
      ...valuesOf(
        (truth(($month == "乙巳"))
            ? <dynamic>[
                <String, dynamic>{...fields($range), "monthBasis": "jie-si-month"},
              ]
            : <dynamic>[]),
      ),
      <String, dynamic>{
        "start": invoke(mathClass, "max", <dynamic>[get($range, "start"), $lunarStart]),
        "end": invoke(mathClass, "min", <dynamic>[get($range, "end"), $lunarEnd]),
        "monthBasis": "regular-lunar-fourth",
      },
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $window = arg(argv, 0);
        return relation(get($window, "start"), "<", get($window, "end"));
      },
    ],
  );
  if (!truth(get($windows, "length"))) {
    return <dynamic>[];
  }
  dynamic $sourceAge = callFn(v81_bazi_school_schoolLuckEntryAges, <dynamic>[
    invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
    get(get($windows, keyOf(0)), "start"),
    $birthTimeZone,
  ]);
  dynamic $sourceAge38 = both(
    both($sourceAge, () => (get($sourceAge, "liChunOrdinal") == 38)),
    () => (get($sourceAge, "lunarOrdinal") == 38),
  );
  dynamic $native = callFn(v94_bazi_smth_month_cases_nativePillars, <dynamic>[$natal]);
  dynamic $dayVirtuePositions = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(v94_bazi_smth_month_cases_virtuePillars, "includes", <dynamic>[get($row, "pillar")]);
    },
  ]);
  dynamic $dayStem = get(get($natal, "day"), keyOf(0));
  dynamic $bladeBranch = get(callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$dayStem]), "bladeBranch");
  dynamic $moving = (truth((maybeGet($luck, "pillar") == "壬午"))
      ? callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($luck, "pillar"), $dayStem])
      : absent);
  dynamic $movingBladePeer = maybeInvoke(maybeGet($moving, "hiddenStems"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "tenGod") == "劫财");
    },
  ]);
  dynamic $sourceLuckWealthBlade =
      ((((truth($moving) && truth((get($moving, "branch") == $bladeBranch))) &&
              truth((get($moving, "tenGod") == "偏财"))) &&
          truth($movingBladePeer))
      ? <String, dynamic>{
          "wealthStem": get($moving, "stem"),
          "wealthGod": get($moving, "tenGod"),
          "bladeBranch": $bladeBranch,
          "bladePeerStem": get($movingBladePeer, "stem"),
          "bladePeerGod": get($movingBladePeer, "tenGod"),
        }
      : absent);
  dynamic $compared = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[
      ...valuesOf($native),
      <String, dynamic>{"id": "flow:year", "pillar": $year},
    ],
  ]);
  dynamic $yearHourPunishment = invoke(get($compared, "pairs"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "kind") == "相刑"), () => invoke(get($row, "members"), "includes", <dynamic>["natal:hour"])),
        () => invoke(get($row, "members"), "includes", <dynamic>["flow:year"]),
      );
    },
  ]);
  dynamic $yearStemControlsHour = invoke(get($compared, "elemental"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          both((get($row, "part") == "stem"), () => (get($row, "from") == "natal:year")),
          () => (get($row, "to") == "natal:hour"),
        ),
        () => (get($row, "kind") == "前克后"),
      );
    },
  ]);
  dynamic $matchesPublishedGeometry = (truth($luck)
      ? both(
          both(
            both(callFn(booleanFn, <dynamic>[$sourceLuckWealthBlade]), () => (get($dayVirtuePositions, "length") == 3)),
            () => $yearHourPunishment,
          ),
          () => $yearStemControlsHour,
        )
      : absent);
  return invoke($windows, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp6 = arg(argv, 0);
      dynamic $start = get(temp6, "start");
      dynamic $end = get(temp6, "end");
      dynamic $monthBasis = get(temp6, "monthBasis");
      return <String, dynamic>{
        "start": $start,
        "end": $end,
        "payload": <String, dynamic>{
          "profile": get(v94_bazi_smth_month_cases_smthMonthCasePolicy, "profile"),
          "monthBasis": $monthBasis,
          "dayVirtuePositions": $dayVirtuePositions,
          "bladeBranch": $bladeBranch,
          "sourceLuckWealthBlade": $sourceLuckWealthBlade,
          "yearHourPunishment": $yearHourPunishment,
          "yearStemControlsHour": $yearStemControlsHour,
          "year": $year,
          "month": $month,
          "sourceAge": $sourceAge,
          "sourceAge38": $sourceAge38,
          "luck": maybeGet($luck, "pillar"),
          "stageStart": both(
            $luck,
            () => invoke(construct(dateFn, <dynamic>[get($luck, "start")]), "toISOString", <dynamic>[]),
          ),
          "stageEnd": both(
            $luck,
            () => invoke(construct(dateFn, <dynamic>[get($luck, "end")]), "toISOString", <dynamic>[]),
          ),
          "matchesPublishedGeometry": $matchesPublishedGeometry,
        },
      };
    },
  ]);
  return absent;
}
