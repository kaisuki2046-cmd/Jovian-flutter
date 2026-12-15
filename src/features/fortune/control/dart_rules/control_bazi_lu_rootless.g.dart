// GENERATED from src/features/fortune/control/bazi-lu-rootless.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v92_bazi_lu_rootless_luRootlessDayPolicy = <String, dynamic>{
  "profile": "lu-rootless-case-56-v1",
  "dayClock": get(v37_bazi_source_context_baziSourceContextPolicy, "dayClock"),
  "birthDate": "1957-02-19",
  "sourceDate": "1997-09-02",
  "stemYears": 5,
};
dynamic v92_bazi_lu_rootless_sourceDayStart = invoke(dateFn, "parse", <dynamic>[
  plus(get(v92_bazi_lu_rootless_luRootlessDayPolicy, "sourceDate"), "T00:00:00+08:00"),
]);
dynamic v92_bazi_lu_rootless_luRootlessDayRange(dynamic self, List argv) {
  dynamic $range = arg(argv, 0);
  return callFn(v37_bazi_source_context_luPublishedDayRange, <dynamic>[$range, v92_bazi_lu_rootless_sourceDayStart]);
  return absent;
}

dynamic v92_bazi_lu_rootless_luRootlessDayCase(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $birthTimeZone = arg(argv, 1);
  dynamic $year = arg(argv, 2);
  dynamic $month = arg(argv, 3);
  dynamic $day = arg(argv, 4);
  dynamic $luck = arg(argv, 5);
  final temp1 = v92_bazi_lu_rootless_luRootlessDayPolicy;
  dynamic $profile = get(temp1, "profile");
  dynamic $dayClock = get(temp1, "dayClock");
  dynamic $sourceDate = get(temp1, "sourceDate");
  dynamic $base = <String, dynamic>{"profile": $profile, "dayClock": $dayClock, "sourceDate": $sourceDate};
  if (((((((truth((get($natal, "year") != "丁酉")) || truth((get($natal, "month") != "壬寅"))) ||
                      truth((get($natal, "day") != "壬戌"))) ||
                  truth((get($natal, "hour") != "壬寅"))) ||
              truth(($year != "丁丑"))) ||
          truth(($month != "戊申"))) ||
      truth(($day != "丁未")))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  dynamic $birthDate = invoke(
    invoke(
      construct(dateFn, <dynamic>[
        callFn(v20_period_window_civilClockEpoch, <dynamic>[
          invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
          $birthTimeZone,
        ]),
      ]),
      "toISOString",
      <dynamic>[],
    ),
    "slice",
    <dynamic>[0, 10],
  );
  if (truth(($birthDate != get(v92_bazi_lu_rootless_luRootlessDayPolicy, "birthDate")))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  if (!truth($luck)) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": absent};
  }
  if (truth((get($luck, "pillar") != "戊戌"))) {
    return <String, dynamic>{...fields($base), "matchesPublishedGeometry": false};
  }
  dynamic $branchHalf = construct(dateFn, <dynamic>[get($luck, "start")]);
  invoke($branchHalf, "setUTCFullYear", <dynamic>[
    plus(
      invoke($branchHalf, "getUTCFullYear", <dynamic>[]),
      get(v92_bazi_lu_rootless_luRootlessDayPolicy, "stemYears"),
    ),
  ]);
  dynamic $sourceBranchHalf = both(
    relation(invoke($branchHalf, "getTime", <dynamic>[]), "<=", v92_bazi_lu_rootless_sourceDayStart),
    () => relation(v92_bazi_lu_rootless_sourceDayStart, "<", get($luck, "end")),
  );
  dynamic $native = invoke(
    <dynamic>["year", "month", "day", "hour"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return <String, dynamic>{"id": plus("natal:", $layer), "pillar": get($natal, keyOf($layer))};
      },
    ],
  );
  dynamic $moving = <dynamic>[
    <String, dynamic>{"id": "decadal", "pillar": get($luck, "pillar")},
    <String, dynamic>{"id": "flow:year", "pillar": $year},
    <String, dynamic>{"id": "flow:month", "pillar": $month},
    <String, dynamic>{"id": "flow:day", "pillar": $day},
  ];
  final temp2 = callFn(v93_bazi_conditions_baziNatalConditions, <dynamic>[$natal, true]);
  dynamic $stemConditions = get(temp2, "stemConditions");
  dynamic $root = invoke($stemConditions, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "stem") == "壬");
    },
  ]);
  dynamic $renStemPositions = invoke(
    invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get(get($row, "pillar"), keyOf(0)) == "壬");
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
  dynamic $mainQi = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return invoke($rows, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $id = get(temp3, "id");
        dynamic $pillar = get(temp3, "pillar");
        final temp4 = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
          $pillar,
          get(get($natal, "day"), keyOf(0)),
        ]);
        dynamic $hiddenStems = get(temp4, "hiddenStems");
        dynamic $tenGod = get(temp4, "tenGod");
        return <String, dynamic>{
          "id": $id,
          "pillar": $pillar,
          "tenGod": $tenGod,
          "mainQi": get($hiddenStems, keyOf(0)),
          "holdsWater": invoke($hiddenStems, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $stem = arg(argv, 0);
              return (get($stem, "element") == "水");
            },
          ]),
        };
        return absent;
      },
    ]);
  };
  final temp5 = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[...valuesOf($native), ...valuesOf($moving)],
  ]);
  dynamic $pairs = get(temp5, "pairs");
  dynamic $groups = get(temp5, "groups");
  dynamic $involves = (dynamic self, List argv) {
    dynamic $members = arg(argv, 0);
    dynamic $first = arg(argv, 1);
    dynamic $second = arg(argv, 2);
    return both(
      invoke($members, "includes", <dynamic>[$first]),
      () => invoke($members, "includes", <dynamic>[$second]),
    );
  };
  dynamic $contacts = (dynamic self, List argv) {
    dynamic $kind = arg(argv, 0);
    dynamic $branches = arg(argv, 1);
    return invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "kind") == $kind),
          () => either(
            (get($row, "values") == $branches),
            () => (get($row, "values") == plus(get($branches, keyOf(1)), get($branches, keyOf(0)))),
          ),
        );
      },
    ]);
  };
  dynamic $dingRen = invoke(callFn($contacts, <dynamic>["天干五合", "丁壬"]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "members"), "includes", <dynamic>["natal:day"]);
    },
  ]);
  dynamic $chouXu = invoke(callFn($contacts, <dynamic>["相刑", "丑戌"]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "members"), "includes", <dynamic>["flow:year"]);
    },
  ]);
  dynamic $youXu = invoke(callFn($contacts, <dynamic>["六害", "酉戌"]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "members"), "includes", <dynamic>["natal:year"]);
    },
  ]);
  dynamic $yinShen = invoke(callFn($contacts, <dynamic>["六冲", "寅申"]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "members"), "includes", <dynamic>["flow:month"]);
    },
  ]);
  dynamic $chouXuWei = invoke($groups, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "kind") == "三刑"), () => (get($row, "values") == "丑戌未"));
    },
  ]);
  return <String, dynamic>{
    ...fields($base),
    "natal": callFn($mainQi, <dynamic>[$native]),
    "moving": callFn($mainQi, <dynamic>[$moving]),
    "renStemPositions": $renStemPositions,
    "rootPositions": get($root, "rootPositions"),
    "dingRen": $dingRen,
    "chouXu": $chouXu,
    "youXu": $youXu,
    "yinShen": $yinShen,
    "chouXuWei": maybeGet($chouXuWei, "byBranch"),
    "archingColumns": <dynamic>[
      <dynamic>["natal:month", "natal:day"],
      <dynamic>["natal:day", "natal:hour"],
    ],
    "stageStart": invoke(construct(dateFn, <dynamic>[get($luck, "start")]), "toISOString", <dynamic>[]),
    "stageEnd": invoke(construct(dateFn, <dynamic>[get($luck, "end")]), "toISOString", <dynamic>[]),
    "branchHalfStartsAt": invoke($branchHalf, "toISOString", <dynamic>[]),
    "sourceBranchHalf": $sourceBranchHalf,
    "matchesPublishedGeometry": both(
      both(
        both(
          both(
            both(
              both(
                both(
                  both((get($root, "rooted") == false), () => (get($renStemPositions, "length") == 3)),
                  () => invoke(
                    <dynamic>["natal:year", "flow:year", "flow:day"],
                    "every",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $id = arg(argv, 0);
                        return invoke($dingRen, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return callFn($involves, <dynamic>[get($row, "members"), "natal:day", $id]);
                          },
                        ]);
                      },
                    ],
                  ),
                ),
                () => invoke($chouXu, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($involves, <dynamic>[get($row, "members"), "flow:year", "natal:day"]);
                  },
                ]),
              ),
              () => invoke($youXu, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn($involves, <dynamic>[get($row, "members"), "natal:year", "natal:day"]);
                },
              ]),
            ),
            () => invoke(
              <dynamic>["natal:month", "natal:hour"],
              "every",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $id = arg(argv, 0);
                  return invoke($yinShen, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return callFn($involves, <dynamic>[get($row, "members"), "flow:month", $id]);
                    },
                  ]);
                },
              ],
            ),
          ),
          () =>
              (maybeInvoke(maybeGet(maybeGet($chouXuWei, "byBranch"), keyOf(0)), "includes", <dynamic>["flow:year"]) ==
              true),
        ),
        () => invoke(get(get($chouXuWei, "byBranch"), keyOf(1)), "includes", <dynamic>["decadal"]),
      ),
      () => invoke(get(get($chouXuWei, "byBranch"), keyOf(2)), "includes", <dynamic>["flow:day"]),
    ),
  };
  return absent;
}
