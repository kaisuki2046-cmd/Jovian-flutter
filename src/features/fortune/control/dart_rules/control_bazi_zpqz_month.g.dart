// GENERATED from src/features/fortune/control/bazi-zpqz-month.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v99_bazi_zpqz_month_positions = <dynamic>["year", "month", "day", "hour"];
dynamic v99_bazi_zpqz_month_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v99_bazi_zpqz_month_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v99_bazi_zpqz_month_valid = (dynamic self, List argv) {
  dynamic $p = arg(argv, 0);
  return both(
    both(
      both(
        both((kindOf($p) == "string"), () => (get($p, "length") == 2)),
        () => invoke(v99_bazi_zpqz_month_stems, "includes", <dynamic>[get($p, keyOf(0))]),
      ),
      () => invoke(v99_bazi_zpqz_month_branches, "includes", <dynamic>[get($p, keyOf(1))]),
    ),
    () =>
        (remainder(invoke(v99_bazi_zpqz_month_stems, "indexOf", <dynamic>[get($p, keyOf(0))]), 2) ==
        remainder(invoke(v99_bazi_zpqz_month_branches, "indexOf", <dynamic>[get($p, keyOf(1))]), 2)),
  );
};
dynamic v99_bazi_zpqz_month_zpqzMonthPolicy = <String, dynamic>{
  "profile": "zpqz-month-command-exposure-atomic-v1",
  "lu": "smth-volume3-explicit-stem-lu-table-coordinate-only",
  "blade": "zpqz-five-yang-only-lu-plus1-and-natal-month-not-other-columns",
  "jie": "month-main-qi-robbery-candidate-not-full-pattern-selection",
  "xin": "jia-you-month-native-exposure-separate-from-moving-stem-and-branch-roots",
  "gao": "printed-four-columns-and-two-conflicting-fire-luck-comments-kept-separate",
  "timing": "same-candidate-uniquely-confirmed-luck-stage-no-strength-score",
};
dynamic v99_bazi_zpqz_month_zpqzGaoColumns = <dynamic>["庚子", "甲申", "庚子", "甲申"];
dynamic v99_bazi_zpqz_month_liOfficerColumns = get(
  invoke(v100_bazi_zpqz_stems_zpqzPrintedStemCases, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "id") == "li-robbery-kill");
    },
  ]),
  "pillars",
);
dynamic v99_bazi_zpqz_month_shenMonthTiming(dynamic self, List argv) {
  dynamic $utc = arg(argv, 0);
  dynamic $birthAt = invoke(dateFn, "parse", <dynamic>[fallback($utc, () => "")]);
  if (!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$birthAt]))) {
    return absent;
  }
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$birthAt]);
  if (truth((get(invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]), keyOf(1)) != "申"))) {
    return absent;
  }
  dynamic $next = callFn(v28_fortune_preview_nextSolarBoundary, <dynamic>[$birthAt]);
  dynamic $termTable = invoke($lunar, "getJieQiTable", <dynamic>[]);
  dynamic $parse = (dynamic self, List argv) {
    dynamic $solar = arg(argv, 0);
    return invoke(dateFn, "parse", <dynamic>[
      plus(
        invoke(fallback(maybeInvoke($solar, "toYmdHms", <dynamic>[]), () => ""), "replace", <dynamic>[" ", "T"]),
        "+08:00",
      ),
    ]);
  };
  dynamic $start = callFn($parse, <dynamic>[get($termTable, keyOf("立秋"))]);
  dynamic $middle = callFn($parse, <dynamic>[get($termTable, keyOf("处暑"))]);
  if ((truth((get($next, "name") != "白露")) ||
      !((truth(relation($start, "<=", $birthAt)) && truth(relation($start, "<", $middle))) &&
          truth(relation($middle, "<", get($next, "time")))))) {
    return absent;
  }
  return <String, dynamic>{
    "start": invoke(construct(dateFn, <dynamic>[$start]), "toISOString", <dynamic>[]),
    "middle": invoke(construct(dateFn, <dynamic>[$middle]), "toISOString", <dynamic>[]),
    "end": invoke(construct(dateFn, <dynamic>[get($next, "time")]), "toISOString", <dynamic>[]),
    "afterChuShu": relation($birthAt, ">=", $middle),
  };
  return absent;
}

dynamic v99_bazi_zpqz_month_zpqzMonthPositions(dynamic self, List argv) {
  dynamic $dayMaster = arg(argv, 0);
  dynamic $monthBranch = arg(argv, 1);
  if ((((truth((get($dayMaster, "length") != 1)) ||
              !truth(invoke(v99_bazi_zpqz_month_stems, "includes", <dynamic>[$dayMaster]))) ||
          truth((get($monthBranch, "length") != 1))) ||
      !truth(invoke(v99_bazi_zpqz_month_branches, "includes", <dynamic>[$monthBranch])))) {
    throw construct(errorFn, <dynamic>["Invalid month command basis"]);
  }
  dynamic $luBranch = get("寅卯巳午巳午申酉亥子", keyOf(invoke(v99_bazi_zpqz_month_stems, "indexOf", <dynamic>[$dayMaster])));
  dynamic $dayYang = (remainder(invoke(v99_bazi_zpqz_month_stems, "indexOf", <dynamic>[$dayMaster]), 2) == 0);
  dynamic $bladeBranch = (truth($dayYang)
      ? get(
          v99_bazi_zpqz_month_branches,
          keyOf(remainder(plus(invoke(v99_bazi_zpqz_month_branches, "indexOf", <dynamic>[$luBranch]), 1), 12)),
        )
      : absent);
  return <String, dynamic>{
    "dayMaster": $dayMaster,
    "monthBranch": $monthBranch,
    "dayYang": $dayYang,
    "luBranch": $luBranch,
    "bladeBranch": $bladeBranch,
    "atLu": ($monthBranch == $luBranch),
    "atYangBlade": (truth(($bladeBranch == absent)) ? false : ($monthBranch == $bladeBranch)),
  };
  return absent;
}

dynamic v99_bazi_zpqz_month_baziZpqzMonthCommand(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  if ((truth(
        invoke(
          invoke(v99_bazi_zpqz_month_positions, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return either(($p != "hour"), () => $timeKnown);
            },
          ]),
          "some",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return (!truth(callFn(v99_bazi_zpqz_month_valid, <dynamic>[get($natal, keyOf($p))])));
            },
          ],
        ),
      ) ||
      !truth(callFn(v99_bazi_zpqz_month_valid, <dynamic>[$luckPillar])))) {
    throw construct(errorFn, <dynamic>["Invalid month command pillars"]);
  }
  dynamic $month = callFn(v99_bazi_zpqz_month_zpqzMonthPositions, <dynamic>[
    get(get($natal, "day"), keyOf(0)),
    get(get($natal, "month"), keyOf(1)),
  ]);
  dynamic $native = invoke(
    invoke(v99_bazi_zpqz_month_positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return either(($p != "hour"), () => $timeKnown);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return <String, dynamic>{
          "position": $position,
          ...fields(
            callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
              get($natal, keyOf($position)),
              get($month, "dayMaster"),
            ]),
          ),
        };
      },
    ],
  );
  dynamic $natalPillarSequence = (truth($timeKnown)
      ? invoke(
          invoke($native, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "pillar");
            },
          ]),
          "join",
          <dynamic>[""],
        )
      : absent);
  dynamic $luck = <String, dynamic>{
    "position": "decadal",
    ...fields(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, get($month, "dayMaster")])),
  };
  dynamic $exposed = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "position") != "day");
    },
  ]);
  dynamic $hidden = invoke($native, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return invoke(get($p, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{"position": get($p, "position"), "branch": get($p, "branch"), ...fields($row)};
        },
      ]);
    },
  ]);
  dynamic $seen = (dynamic self, List argv) {
    dynamic $yes = arg(argv, 0);
    return (truth($yes) ? true : (truth($timeKnown) ? false : absent));
  };
  dynamic $witness = (dynamic self, List argv) {
    dynamic $p = arg(argv, 0);
    return <String, dynamic>{
      "position": get($p, "position"),
      "pillar": get($p, "pillar"),
      "stem": get($p, "stem"),
      "branch": get($p, "branch"),
    };
  };
  dynamic $godWitness = (dynamic self, List argv) {
    dynamic $god = arg(argv, 0);
    dynamic $exposedRows = invoke($exposed, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "tenGod") == $god);
      },
    ]);
    dynamic $hiddenRows = invoke($hidden, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "tenGod") == $god);
      },
    ]);
    return <String, dynamic>{
      "god": $god,
      "exposed": callFn($seen, <dynamic>[(!!truth(get($exposedRows, "length")))]),
      "present": callFn($seen, <dynamic>[
        either((!!truth(get($exposedRows, "length"))), () => (!!truth(get($hiddenRows, "length")))),
      ]),
      "exposedPositions": invoke($exposedRows, "map", <dynamic>[$witness]),
      "hiddenPositions": $hiddenRows,
    };
    return absent;
  };
  dynamic $godWitnesses = invoke(<dynamic>["正官", "七杀", "食神", "伤官", "正财", "偏财"], "map", <dynamic>[$godWitness]);
  dynamic $xinExposedRows = invoke($exposed, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "stem") == "辛");
    },
  ]);
  dynamic $xinHiddenRows = invoke($hidden, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "stem") == "辛");
    },
  ]);
  dynamic $xinExposed = callFn($seen, <dynamic>[(!!truth(get($xinExposedRows, "length")))]);
  dynamic $xinHidden = callFn($seen, <dynamic>[(!!truth(get($xinHiddenRows, "length")))]);
  dynamic $roots = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    dynamic $element = get(
      callFn(v33_bazi_calculation_describeBaZiStem, <dynamic>[$stem, get($month, "dayMaster")]),
      "stemElement",
    );
    return invoke(
      <dynamic>[...valuesOf($native), $luck],
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          dynamic $members = invoke(get($p, "hiddenStems"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $h = arg(argv, 0);
              return (get($h, "element") == $element);
            },
          ]);
          return (truth(get($members, "length"))
              ? <dynamic>[
                  <String, dynamic>{
                    ...fields(callFn($witness, <dynamic>[$p])),
                    "exactStem": invoke($members, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $h = arg(argv, 0);
                        return (get($h, "stem") == $stem);
                      },
                    ]),
                    "stems": invoke($members, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $h = arg(argv, 0);
                        return get($h, "stem");
                      },
                    ]),
                  },
                ]
              : <dynamic>[]);
          return absent;
        },
      ],
    );
    return absent;
  };
  dynamic $jiaYouMonth = both((get($month, "dayMaster") == "甲"), () => (get($month, "monthBranch") == "酉"));
  dynamic $xinRoots = callFn($roots, <dynamic>["辛"]);
  dynamic $xinNewlyExposedByLuck =
      (((truth((get($luck, "stem") != "辛")) || truth(($xinExposed == true))) || truth(($xinHidden == false)))
      ? false
      : ((truth(($xinExposed == false)) && truth(($xinHidden == true))) ? true : absent));
  dynamic $nativeFireWitnesses = invoke($native, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return <dynamic>[
        ...valuesOf(
          (truth((get($p, "stemElement") == "火"))
              ? <dynamic>[
                  <String, dynamic>{
                    ...fields(callFn($witness, <dynamic>[$p])),
                    "kind": "透干",
                    "fireStem": get($p, "stem"),
                  },
                ]
              : <dynamic>[]),
        ),
        ...valuesOf(
          invoke(
            invoke(get($p, "hiddenStems"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $h = arg(argv, 0);
                return (get($h, "element") == "火");
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $h = arg(argv, 0);
                return <String, dynamic>{
                  ...fields(callFn($witness, <dynamic>[$p])),
                  "kind": "支藏",
                  "fireStem": get($h, "stem"),
                };
              },
            ],
          ),
        ),
      ];
    },
  ]);
  dynamic $fireAbsent = (truth(get($nativeFireWitnesses, "length")) ? false : (truth($timeKnown) ? true : absent));
  dynamic $monthPillar = get($native, keyOf(1));
  dynamic $monthMainQi = get(get($monthPillar, "hiddenStems"), keyOf(0));
  dynamic $mainQiJieCandidate = (maybeGet($monthMainQi, "tenGod") == "劫财");
  dynamic $monthLuJieCandidate = either(
    either(get($month, "atLu"), () => get($month, "atYangBlade")),
    () => $mainQiJieCandidate,
  );
  dynamic $isWealth = (dynamic self, List argv) {
    dynamic $god = arg(argv, 0);
    return either(($god == "正财"), () => ($god == "偏财"));
  };
  dynamic $isSeal = (dynamic self, List argv) {
    dynamic $god = arg(argv, 0);
    return either(($god == "正印"), () => ($god == "偏印"));
  };
  dynamic $isPeer = (dynamic self, List argv) {
    dynamic $god = arg(argv, 0);
    return either(($god == "比肩"), () => ($god == "劫财"));
  };
  dynamic $isAuthority = (dynamic self, List argv) {
    dynamic $god = arg(argv, 0);
    return either(($god == "正官"), () => ($god == "七杀"));
  };
  dynamic $luckMainQi = get(get($luck, "hiddenStems"), keyOf(0));
  dynamic $youOfficer =
      ((((truth($jiaYouMonth) && truth($timeKnown)) && truth((get($monthMainQi, "stem") == "辛"))) &&
          truth((get($monthMainQi, "tenGod") == "正官")))
      ? <String, dynamic>{
          ...fields(callFn($witness, <dynamic>[$monthPillar])),
          "stem": get($monthMainQi, "stem"),
          "god": get($monthMainQi, "tenGod"),
        }
      : absent);
  dynamic $youOfficerBranchRoot =
      (((truth($youOfficer) && truth(invoke(<dynamic>["申", "酉"], "includes", <dynamic>[get($luck, "branch")]))) &&
          truth((get($luckMainQi, "element") == get($monthMainQi, "element"))))
      ? <String, dynamic>{
          ...fields(callFn($witness, <dynamic>[$luck])),
          "stem": get($luckMainQi, "stem"),
          "god": get($luckMainQi, "tenGod"),
          "exactStem": (get($luckMainQi, "stem") == get($youOfficer, "stem")),
        }
      : absent);
  dynamic $youOfficerStemRoute = (!truth($youOfficer)
      ? absent
      : ((truth((get($luck, "stem") == "庚")) && truth((get($luck, "tenGod") == "七杀")))
            ? "geng-killer"
            : ((truth((get($luck, "stem") == "辛")) && truth((get($luck, "tenGod") == "正官")))
                  ? (truth(($xinNewlyExposedByLuck == true)) ? "xin-new-exposure" : "xin-repeat")
                  : absent)));
  dynamic $youOfficerRoutes = invoke(
    <dynamic>[both($youOfficerBranchRoot, () => "branch-root"), $youOfficerStemRoute],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $route = arg(argv, 0);
        return (kindOf($route) == "string");
      },
    ],
  );
  dynamic $youOfficerInteractions = ((truth($youOfficer) && truth(get($youOfficerRoutes, "length")))
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          invoke(
            <dynamic>[...valuesOf($native), $luck],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
              },
            ],
          ),
        ])
      : absent);
  dynamic $youOfficerPairs = fallback(maybeGet($youOfficerInteractions, "pairs"), () => <dynamic>[]);
  dynamic $columnWitness = (dynamic self, List argv) {
    dynamic $id = arg(argv, 0);
    return callFn($witness, <dynamic>[
      (truth(($id == "decadal"))
          ? $luck
          : invoke($native, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "position") == $id);
              },
            ])),
    ]);
  };
  dynamic $rootClashPairs = invoke($youOfficerPairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return (get($pair, "kind") == "六冲");
    },
  ]);
  dynamic $xinExactRootsClash = invoke($xinRoots, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $root = arg(argv, 0);
      return both(
        get($root, "exactStem"),
        () => invoke($rootClashPairs, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return invoke(get($pair, "members"), "includes", <dynamic>[get($root, "position")]);
          },
        ]),
      );
    },
  ]);
  dynamic $stemJoins = invoke($youOfficerPairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return (get($pair, "kind") == "天干五合");
    },
  ]);
  dynamic $movingStemJoins = invoke($stemJoins, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return invoke(get($pair, "members"), "includes", <dynamic>["decadal"]);
    },
  ]);
  dynamic $natalXinJoins = invoke($stemJoins, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return invoke($xinExposedRows, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($pair, "members"), "includes", <dynamic>[get($row, "position")]);
        },
      ]);
    },
  ]);
  dynamic $nativeGeng = invoke($exposed, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "stem") == "庚");
    },
  ]);
  dynamic $youOfficerClashes = invoke(
    invoke($rootClashPairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return either(
          invoke(get($pair, "members"), "includes", <dynamic>["month"]),
          () => both($youOfficerBranchRoot, () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"])),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke(get($pair, "members"), "map", <dynamic>[$columnWitness]);
      },
    ],
  );
  dynamic $xinFirstExposureUnopposed = (truth($timeKnown)
      ? both(
          both(
            both(($youOfficerStemRoute == "xin-new-exposure"), () => (!truth(get($nativeGeng, "length")))),
            () => (!truth($xinExactRootsClash)),
          ),
          () => (!truth($movingStemJoins)),
        )
      : absent);
  dynamic $liuJoinsOfficer =
      ((((truth((get($natal, "year") == "癸未")) && truth((get($natal, "month") == "辛酉"))) &&
              truth((get($natal, "day") == "甲申"))) &&
          truth((get($natal, "hour") == "丙寅")))
      ? invoke($youOfficerPairs, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both((get($pair, "kind") == "天干五合"), () => invoke(get($pair, "members"), "includes", <dynamic>["month"])),
              () => invoke(get($pair, "members"), "includes", <dynamic>["hour"]),
            );
          },
        ])
      : absent);
  dynamic $liuDayMetal = (truth($liuJoinsOfficer)
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "day"), () => (get($row, "stem") == "庚"));
          },
        ])
      : absent);
  dynamic $liuHourFire = (truth($liuJoinsOfficer)
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "hour"), () => (get($row, "stem") == "丙"));
          },
        ])
      : absent);
  dynamic $liuSourceOfficerStrength =
      ((((truth($liuJoinsOfficer) && truth($youOfficer)) && truth($liuDayMetal)) && truth($liuHourFire))
      ? <String, dynamic>{
          "monthOfficer": $youOfficer,
          "officerStem": callFn($witness, <dynamic>[$monthPillar]),
          "fireStem": callFn($columnWitness, <dynamic>["hour"]),
          "stemJoin": $liuJoinsOfficer,
          "between": callFn($columnWitness, <dynamic>["day"]),
          "dayMetal": $liuDayMetal,
          "hourFire": $liuHourFire,
        }
      : absent);
  dynamic $youOfficerUnopposedShenRoot = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[
          both(
            both(
              both(
                both(
                  both($xinExposed, () => (maybeGet($youOfficerBranchRoot, "branch") == "申")),
                  () => (!truth($liuSourceOfficerStrength)),
                ),
                () => (!truth($xinExactRootsClash)),
              ),
              () => (!truth($natalXinJoins)),
            ),
            () => (!truth(get($youOfficerClashes, "length"))),
          ),
        ])
      : absent);
  dynamic $youOfficerStemContactsClear = both(
    both(
      both(both($xinExposed, () => (!truth($liuSourceOfficerStrength))), () => (!truth($xinExactRootsClash))),
      () => (!truth($natalXinJoins)),
    ),
    () => (!truth($movingStemJoins)),
  );
  dynamic $youOfficerDistinctMovingStem =
      (((truth($youOfficerStemContactsClear) && !truth(get($nativeGeng, "length"))) &&
          (truth(($youOfficerStemRoute == "geng-killer")) || truth(($youOfficerStemRoute == "xin-repeat"))))
      ? $youOfficerStemRoute
      : absent);
  dynamic $youOfficerRepeatedXinWithNatalGeng = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[
          both(
            both($youOfficerStemContactsClear, () => get($nativeGeng, "length")),
            () => ($youOfficerStemRoute == "xin-repeat"),
          ),
        ])
      : absent);
  dynamic $youOfficerRepeatedGengWithNatalXin = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[
          both(
            both($youOfficerStemContactsClear, () => get($nativeGeng, "length")),
            () => ($youOfficerStemRoute == "geng-killer"),
          ),
        ])
      : absent);
  dynamic $yearMonthYiGengJoin = invoke($stemJoins, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return both(
        both((get($pair, "values") == "庚乙"), () => invoke(get($pair, "members"), "includes", <dynamic>["year"])),
        () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
      );
    },
  ]);
  dynamic $liSourceKillerJoin =
      (((truth(($youOfficerStemRoute == "xin-new-exposure")) && truth(($luckPillar == "辛卯"))) &&
          truth(
            invoke(v99_bazi_zpqz_month_positions, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $key = arg(argv, 0);
                dynamic $index = arg(argv, 1);
                return (get($natal, keyOf($key)) == get(v99_bazi_zpqz_month_liOfficerColumns, keyOf($index)));
              },
            ]),
          ))
      ? $yearMonthYiGengJoin
      : absent);
  dynamic $liSourceMonthClash = (truth($liSourceKillerJoin)
      ? invoke($rootClashPairs, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              invoke(get($pair, "members"), "includes", <dynamic>["month"]),
              () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
            );
          },
        ])
      : absent);
  dynamic $liSourceSeals = (truth($liSourceMonthClash)
      ? invoke($hidden, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    invoke(<dynamic>["day", "hour"], "includes", <dynamic>[get($row, "position")]),
                    () => (get($row, "stem") == "癸"),
                  ),
                  () => callFn($isSeal, <dynamic>[get($row, "tenGod")]),
                ),
                () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>["庚", get($row, "stem")]),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($month, "dayMaster")]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $liSourceXinExposureComparison =
      (((truth($liSourceKillerJoin) && truth($liSourceMonthClash)) && truth((get($liSourceSeals, "length") == 2)))
      ? <String, dynamic>{
          "natalKiller": callFn($columnWitness, <dynamic>["year"]),
          "partner": callFn($columnWitness, <dynamic>["month"]),
          "join": $liSourceKillerJoin,
          "natalSeals": $liSourceSeals,
          "monthClash": $liSourceMonthClash,
        }
      : absent);
  dynamic $namedFirstXin = both(
    ($youOfficerStemRoute == "xin-new-exposure"),
    () => (!truth(get($nativeGeng, "length"))),
  );
  dynamic $taishouSeal =
      (((truth($youOfficer) && truth(($natalPillarSequence == "乙未乙酉甲子丁卯"))) &&
          truth(invoke(<dynamic>["辛巳", "庚辰"], "includes", <dynamic>[$luckPillar])))
      ? invoke($hidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "day"), () => (get($row, "stem") == "癸")),
              () => callFn($isSeal, <dynamic>[get($row, "tenGod")]),
            );
          },
        ])
      : absent);
  dynamic $xiaolianMovingJoin =
      (((truth($namedFirstXin) && truth(($natalPillarSequence == "丙戌丁酉甲寅丁卯"))) && truth(($luckPillar == "辛丑")))
      ? invoke($stemJoins, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              invoke(get($pair, "members"), "includes", <dynamic>["year"]),
              () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
            );
          },
        ])
      : absent);
  dynamic $xiaolianLuckRoot = (truth($xiaolianMovingJoin)
      ? invoke($xinRoots, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == "decadal"), () => get($row, "exactStem"));
          },
        ])
      : absent);
  dynamic $xiaolianSourceMetalWater =
      (((((truth($youOfficer) && truth(($natalPillarSequence == "丙戌丁酉甲寅丁卯"))) && truth(($luckPillar == "庚子"))) &&
              truth(($youOfficerStemRoute == "geng-killer"))) &&
          truth((get($luckMainQi, "stem") == "癸")))
      ? <String, dynamic>{
          "officer": $youOfficer,
          "movingMetal": callFn($witness, <dynamic>[$luck]),
          "movingWater": <String, dynamic>{
            ...fields(callFn($witness, <dynamic>[$luck])),
            "stem": get($luckMainQi, "stem"),
            "god": get($luckMainQi, "tenGod"),
          },
          "nativeFire": invoke(
            invoke($exposed, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($youOfficer, "stem")]),
                  () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($luckMainQi, "stem"),
                    get($row, "stem"),
                  ]),
                );
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
        }
      : absent);
  dynamic $canzhengSourceOfficer =
      (((truth(($natalPillarSequence == "庚寅乙酉甲子丁卯")) && truth($yearMonthYiGengJoin)) &&
          truth(invoke(<dynamic>["庚寅", "辛卯"], "includes", <dynamic>[$luckPillar])))
      ? <String, dynamic>{
          "natalKiller": callFn($columnWitness, <dynamic>["year"]),
          "partner": callFn($columnWitness, <dynamic>["month"]),
          "hourHurt": callFn($columnWitness, <dynamic>["hour"]),
          "join": $yearMonthYiGengJoin,
          "monthClashes": invoke($rootClashPairs, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return invoke(get($pair, "members"), "includes", <dynamic>["month"]);
            },
          ]),
          "movingJoin": invoke($stemJoins, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
              );
            },
          ]),
        }
      : absent);
  dynamic $youOfficerNamedFirstXin = (((truth($taishouSeal) && truth($namedFirstXin)) && !truth($movingStemJoins))
      ? "taishou-use-officer"
      : (truth($xiaolianLuckRoot)
            ? "xiaolian-officer-overcontrolled"
            : (((truth($canzhengSourceOfficer) && truth(($youOfficerStemRoute == "xin-new-exposure"))) &&
                      !truth($movingStemJoins))
                  ? "canzheng-officer-killer-favourable"
                  : absent)));
  dynamic $namedFirstXinEvidence = (truth($youOfficerNamedFirstXin)
      ? <String, dynamic>{
          "source": $youOfficerNamedFirstXin,
          "daySeal": $taishouSeal,
          "movingOfficerRoot": $xiaolianLuckRoot,
          "movingJoin": $xiaolianMovingJoin,
          "natalFire": invoke(
            invoke($exposed, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "stemElement") == "火"),
                  () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), "辛"]),
                );
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
        }
      : absent);
  dynamic $youOfficerContext = ((truth($youOfficer) && truth(get($youOfficerRoutes, "length")))
      ? <String, dynamic>{
          "monthOfficer": $youOfficer,
          "branchRoot": $youOfficerBranchRoot,
          "movingStem": (truth($youOfficerStemRoute)
              ? <String, dynamic>{
                  ...fields(callFn($witness, <dynamic>[$luck])),
                  "god": get($luck, "tenGod"),
                  "route": $youOfficerStemRoute,
                }
              : absent),
          "nativeKillerExposures": invoke($nativeGeng, "map", <dynamic>[$witness]),
          "newExposureSeats": (truth(($xinNewlyExposedByLuck == true))
              ? invoke(
                  invoke($native, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return invoke(get($row, "hiddenStems"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $hidden = arg(argv, 0);
                          return (get($hidden, "stem") == "辛");
                        },
                      ]);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields(callFn($witness, <dynamic>[$row])),
                        "stem": "辛",
                      };
                    },
                  ],
                )
              : <dynamic>[]),
          "rootClashes": $youOfficerClashes,
          "liuSourceOfficerStrength": $liuSourceOfficerStrength,
          "liSourceXinExposureComparison": $liSourceXinExposureComparison,
          "namedFirstXinEvidence": $namedFirstXinEvidence,
          "canzhengSourceOfficer": $canzhengSourceOfficer,
          "xiaolianSourceMetalWater": $xiaolianSourceMetalWater,
          "taishouSourceDaySeal": $taishouSeal,
          "rootReview": invoke($xinRoots, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $root = arg(argv, 0);
              return <String, dynamic>{
                ...fields($root),
                "seat": (truth((get($root, "branch") == "酉"))
                    ? "xin-you-lu"
                    : (truth((get($root, "branch") == "丑"))
                          ? "metal-storehouse"
                          : (truth((get($root, "branch") == "戌")) ? "metal-residual" : "other-metal-root"))),
                "opposingColumns": invoke(
                  invoke($rootClashPairs, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return invoke(get($pair, "members"), "includes", <dynamic>[get($root, "position")]);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return callFn($columnWitness, <dynamic>[
                        invoke(get($pair, "members"), "find", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $id = arg(argv, 0);
                            return ($id != get($root, "position"));
                          },
                        ]),
                      ]);
                    },
                  ],
                ),
              };
            },
          ]),
          "exposureReview": invoke(
            invoke(
              <dynamic>[...valuesOf($exposed), $luck],
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return either((get($row, "stem") == "辛"), () => (get($row, "stem") == "庚"));
                },
              ],
            ),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{
                  ...fields(callFn($witness, <dynamic>[$row])),
                  "god": get($row, "tenGod"),
                  "combiningColumns": invoke(
                    invoke($youOfficerPairs, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pair = arg(argv, 0);
                        return both(
                          (get($pair, "kind") == "天干五合"),
                          () => invoke(get($pair, "members"), "includes", <dynamic>[get($row, "position")]),
                        );
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pair = arg(argv, 0);
                        return callFn($columnWitness, <dynamic>[
                          invoke(get($pair, "members"), "find", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $id = arg(argv, 0);
                              return ($id != get($row, "position"));
                            },
                          ]),
                        ]);
                      },
                    ],
                  ),
                };
              },
            ],
          ),
          "metalFormations": invoke(
            invoke(fallback(maybeGet($youOfficerInteractions, "groups"), () => <dynamic>[]), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $group = arg(argv, 0);
                return invoke(<dynamic>["巳酉丑", "申酉戌"], "includes", <dynamic>[get($group, "values")]);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $group = arg(argv, 0);
                return <String, dynamic>{
                  "kind": get($group, "kind"),
                  "branches": get($group, "values"),
                  "nativeComplete": invoke(get($group, "byBranch"), "every", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $members = arg(argv, 0);
                      return invoke($members, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $position = arg(argv, 0);
                          return ($position != "decadal");
                        },
                      ]);
                    },
                  ]),
                  "members": invoke(get($group, "byBranch"), "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $members = arg(argv, 0);
                      return invoke($members, "map", <dynamic>[$columnWitness]);
                    },
                  ]),
                };
              },
            ],
          ),
          "natalContacts": invoke(
            <dynamic>[
              ...valuesOf(
                invoke($exposed, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields(callFn($witness, <dynamic>[$row])),
                      "god": get($row, "tenGod"),
                      "kind": "透干",
                    };
                  },
                ]),
              ),
              ...valuesOf(
                invoke($hidden, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields(callFn($columnWitness, <dynamic>[get($row, "position")])),
                      "stem": get($row, "stem"),
                      "god": get($row, "tenGod"),
                      "kind": "支藏",
                    };
                  },
                ]),
              ),
            ],
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                if ((truth(callFn($isWealth, <dynamic>[get($row, "god")])) &&
                    truth(
                      callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get($row, "stem"),
                        get($youOfficer, "stem"),
                      ]),
                    ))) {
                  return <dynamic>[
                    <String, dynamic>{"source": $row, "relation": "生"},
                  ];
                }
                if (((truth((get($row, "god") == "食神")) || truth((get($row, "god") == "伤官"))) &&
                    truth(
                      callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                        get($row, "stem"),
                        get($youOfficer, "stem"),
                      ]),
                    ))) {
                  return <dynamic>[
                    <String, dynamic>{"source": $row, "relation": "克"},
                  ];
                }
                return <dynamic>[];
                return absent;
              },
            ],
          ),
        }
      : absent);
  dynamic $luckComponents = <dynamic>[
    <String, dynamic>{"stem": get($luck, "stem"), "god": get($luck, "tenGod"), "kind": "运干"},
    <String, dynamic>{"stem": get($luckMainQi, "stem"), "god": get($luckMainQi, "tenGod"), "kind": "运支首藏"},
  ];
  dynamic $otherLuckComponents = invoke(invoke(get($luck, "hiddenStems"), "slice", <dynamic>[1]), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{"stem": get($row, "stem"), "god": get($row, "tenGod"), "kind": "运支余藏"};
    },
  ]);
  dynamic $luckWealth = invoke($luckComponents, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn($isWealth, <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $monthPeers = invoke($hidden, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "position") == "month"), () => callFn($isPeer, <dynamic>[get($row, "tenGod")]));
    },
  ]);
  dynamic $isOutput = (dynamic self, List argv) {
    dynamic $god = arg(argv, 0);
    return either(($god == "食神"), () => ($god == "伤官"));
  };
  dynamic $movingOutput = invoke($luckComponents, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn($isOutput, <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $componentsFrom = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return invoke($rows, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <dynamic>[
          ...valuesOf(
            invoke(get($row, "exposedPositions"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $value = arg(argv, 0);
                return <String, dynamic>{...fields($value), "god": get($row, "god"), "kind": "明透"};
              },
            ]),
          ),
          ...valuesOf(
            invoke(get($row, "hiddenPositions"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $value = arg(argv, 0);
                return <String, dynamic>{...fields($value), "god": get($row, "god"), "kind": "支藏"};
              },
            ]),
          ),
        ];
      },
    ]);
  };
  dynamic $natalComponents = (dynamic self, List argv) {
    dynamic $include = arg(argv, 0);
    return callFn($componentsFrom, <dynamic>[
      invoke($godWitnesses, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn($include, <dynamic>[get($row, "god")]);
        },
      ]),
    ]);
  };
  dynamic $natalOutputs = callFn($natalComponents, <dynamic>[$isOutput]);
  dynamic $wealthBridges = (dynamic self, List argv) {
    dynamic $arrivals = arg(argv, 0);
    return invoke($monthPeers, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $peer = arg(argv, 0);
        return invoke(
          invoke($natalOutputs, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $output = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($peer, "stem"), get($output, "stem")]);
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $output = arg(argv, 0);
              return invoke(
                invoke($arrivals, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $money = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($output, "stem"),
                      get($money, "stem"),
                    ]);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $movingWealth = arg(argv, 0);
                    return <String, dynamic>{"peer": $peer, "output": $output, "movingWealth": $movingWealth};
                  },
                ],
              );
            },
          ],
        );
      },
    ]);
  };
  dynamic $bridgePaths = (truth($monthLuJieCandidate) ? callFn($wealthBridges, <dynamic>[$luckWealth]) : <dynamic>[]);
  dynamic $bladeSecondaryBridges = (truth(get($month, "atYangBlade"))
      ? callFn($wealthBridges, <dynamic>[
          invoke($otherLuckComponents, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($isWealth, <dynamic>[get($row, "god")]);
            },
          ]),
        ])
      : <dynamic>[]);
  dynamic $wealthBridge = (truth(get($bridgePaths, "length"))
      ? <String, dynamic>{
          "monthPeers": $monthPeers,
          "natalOutputs": $natalOutputs,
          "luckWealth": $luckWealth,
          "paths": $bridgePaths,
        }
      : absent);
  dynamic $nativeWealthRoots = ((truth(get($bridgePaths, "length")) || truth(get($bladeSecondaryBridges, "length")))
      ? invoke(callFn($natalComponents, <dynamic>[$isWealth]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $wealth = arg(argv, 0);
            return <String, dynamic>{
              "wealth": $wealth,
              "rootPositions": invoke(callFn($roots, <dynamic>[get($wealth, "stem")]), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return (get($root, "position") != "decadal");
                },
              ]),
            };
          },
        ])
      : <dynamic>[]);
  dynamic $withNativeWealth = (dynamic self, List argv) {
    dynamic $paths = arg(argv, 0);
    return invoke($paths, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return invoke(
          invoke($nativeWealthRoots, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get(get($path, "output"), "stem"),
                get(get($row, "wealth"), "stem"),
              ]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{...fields($path), ...fields($row)};
            },
          ],
        );
      },
    ]);
  };
  dynamic $nativeWealthBridgePaths = callFn($withNativeWealth, <dynamic>[$bridgePaths]);
  dynamic $bladeWealthPaths = (truth(get($month, "atYangBlade"))
      ? invoke(
          <dynamic>[
            ...valuesOf($nativeWealthBridgePaths),
            ...valuesOf(callFn($withNativeWealth, <dynamic>[$bladeSecondaryBridges])),
          ],
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return both(
                both(
                  (get(get($path, "peer"), "tenGod") == "劫财"),
                  () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get(get($path, "peer"), "stem"),
                    get(get($path, "wealth"), "stem"),
                  ]),
                ),
                () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get(get($path, "peer"), "stem"),
                  get(get($path, "movingWealth"), "stem"),
                ]),
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $monthBlade = ((truth(get($month, "atYangBlade")) && truth($timeKnown))
      ? invoke($monthPeers, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "tenGod") == "劫财");
          },
        ])
      : absent);
  dynamic $natalForRelations = invoke($native, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
    },
  ]);
  dynamic $bladeInteractions = (truth($monthBlade)
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          <dynamic>[
            ...valuesOf($natalForRelations),
            <String, dynamic>{"id": "decadal", "pillar": $luckPillar},
          ],
        ])
      : absent);
  dynamic $bladePairs = fallback(maybeGet($bladeInteractions, "pairs"), () => <dynamic>[]);
  dynamic $bladeClashes = invoke($bladePairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return (get($pair, "kind") == "六冲");
    },
  ]);
  dynamic $bladeAuthorityPaths = (truth($monthBlade)
      ? invoke(
          invoke(callFn($natalComponents, <dynamic>[$isAuthority]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $target = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                get($target, "stem"),
                get($monthBlade, "stem"),
              ]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $authority = arg(argv, 0);
              return <String, dynamic>{
                "blade": $monthBlade,
                "authority": $authority,
                "authorityRoots": invoke(callFn($roots, <dynamic>[get($authority, "stem")]), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "position") != "decadal");
                  },
                ]),
                "movingWealth": invoke($luckWealth, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($row, "stem"),
                      get($authority, "stem"),
                    ]);
                  },
                ]),
                "movingPeer": invoke($luckComponents, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($isPeer, <dynamic>[get($row, "god")]);
                  },
                ]),
                "movingSeal": invoke($luckComponents, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both(
                        callFn($isSeal, <dynamic>[get($row, "god")]),
                        () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                          get($authority, "stem"),
                          get($row, "stem"),
                        ]),
                      ),
                      () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get($row, "stem"),
                        get($monthBlade, "stem"),
                      ]),
                    );
                  },
                ]),
                "movingOutput": (truth((get($authority, "god") == "七杀"))
                    ? invoke($movingOutput, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                            get($row, "stem"),
                            get($authority, "stem"),
                          ]);
                        },
                      ])
                    : <dynamic>[]),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $exposedBlades = (truth($monthBlade)
      ? invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == get($monthBlade, "stem"));
          },
        ])
      : <dynamic>[]);
  dynamic $exposedBlade = (truth((get($exposedBlades, "length") == 1))
      ? callFn($witness, <dynamic>[get($exposedBlades, keyOf(0))])
      : absent);
  dynamic $exposedKillers = (truth($exposedBlade)
      ? invoke($exposed, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "tenGod") == "七杀");
          },
        ])
      : <dynamic>[]);
  dynamic $exposedKiller = (truth((get($exposedKillers, "length") == 1))
      ? callFn($witness, <dynamic>[get($exposedKillers, keyOf(0))])
      : absent);
  dynamic $bladeKiller = (truth($exposedKiller)
      ? invoke($bladeAuthorityPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            final temp1 = arg(argv, 0);
            dynamic $authority = get(temp1, "authority");
            return both(
              (get($authority, "kind") == "明透"),
              () => (get($authority, "position") == get($exposedKiller, "position")),
            );
          },
        ])
      : absent);
  dynamic $bladeKillerJoin =
      ((((truth($exposedBlade) && truth($exposedKiller)) && truth($bladeKiller)) &&
          truth(
            invoke(
              get(
                callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                  invoke(
                    <dynamic>[$exposedBlade, $exposedKiller],
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
                      },
                    ],
                  ),
                ]),
                "pairs",
              ),
              "some",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return (get($pair, "kind") == "天干五合");
                },
              ],
            ),
          ))
      ? <String, dynamic>{
          "blade": get($bladeKiller, "blade"),
          "exposedBlade": $exposedBlade,
          "killer": get($bladeKiller, "authority"),
        }
      : absent);
  dynamic $onlyJoinedKiller = (dynamic self, List argv) {
    dynamic $paths = arg(argv, 0);
    return both(
      relation(get($paths, "length"), ">", 0),
      () => invoke($paths, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return (get($path, "authority") == maybeGet($bladeKillerJoin, "killer"));
        },
      ]),
    );
  };
  dynamic $monthLu = ((truth(get($month, "atLu")) && truth($timeKnown))
      ? invoke($monthPeers, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == get($month, "dayMaster"));
          },
        ])
      : absent);
  dynamic $luOfficerTargets = ((truth($monthLu) && truth(get($movingOutput, "length")))
      ? invoke(
          invoke(
            callFn($natalComponents, <dynamic>[
              (dynamic self, List argv) {
                dynamic $god = arg(argv, 0);
                return ($god == "正官");
              },
            ]),
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $authority = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($authority, "stem"),
                  get($monthLu, "stem"),
                ]);
              },
            ],
          ),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $authority = arg(argv, 0);
              return <String, dynamic>{
                "route": "建禄",
                "seat": $monthLu,
                "authority": $authority,
                "authorityRoots": invoke(callFn($roots, <dynamic>[get($authority, "stem")]), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "position") != "decadal");
                  },
                ]),
                "outputs": invoke($movingOutput, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($authority, "stem"),
                    ]);
                  },
                ]),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $bladeTargets = invoke($bladeAuthorityPaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return relation(get(get($path, "movingOutput"), "length"), ">", 0);
    },
  ]);
  dynamic $bladeWealthTargets = invoke($bladeAuthorityPaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return relation(get(get($path, "movingWealth"), "length"), ">", 0);
    },
  ]);
  dynamic $authorityOutputTargets = <dynamic>[
    ...valuesOf(
      invoke($bladeTargets, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return <String, dynamic>{
            "route": "阳刃",
            "seat": get($path, "blade"),
            "authority": get($path, "authority"),
            "authorityRoots": get($path, "authorityRoots"),
            "outputs": get($path, "movingOutput"),
          };
        },
      ]),
    ),
    ...valuesOf($luOfficerTargets),
  ];
  dynamic $originalSeals = (truth(get($authorityOutputTargets, "length"))
      ? callFn($componentsFrom, <dynamic>[
          invoke(<dynamic>["正印", "偏印"], "map", <dynamic>[$godWitness]),
        ])
      : <dynamic>[]);
  dynamic $movingSeals = invoke($luckComponents, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn($isSeal, <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $movingSecondarySeals = invoke($otherLuckComponents, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn($isSeal, <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $authorityOutputPaths = invoke($authorityOutputTargets, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $outputs = get(temp2, "outputs");
      dynamic $target = omit(temp2, ["outputs"]);
      return invoke($outputs, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $output = arg(argv, 0);
          return <String, dynamic>{
            ...fields($target),
            "output": $output,
            "originalSealsCheckingOutput": invoke($originalSeals, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($row, "stem"),
                  get($output, "stem"),
                ]);
              },
            ]),
            "movingSealsCheckingOutput": invoke(
              (truth((get($target, "route") == "阳刃"))
                  ? <dynamic>[...valuesOf($movingSeals), ...valuesOf($movingSecondarySeals)]
                  : $movingSeals),
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($row, "stem"),
                    get($output, "stem"),
                  ]);
                },
              ],
            ),
          };
        },
      ]);
    },
  ]);
  dynamic $rootedExposedBladeAuthority = (dynamic self, List argv) {
    dynamic $path = arg(argv, 0);
    return both(
      both(
        (get(get($path, "authority"), "kind") == "明透"),
        () => (get($path, "authority") != maybeGet($bladeKillerJoin, "killer")),
      ),
      () => invoke(get($path, "authorityRoots"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $root = arg(argv, 0);
          return get($root, "exactStem");
        },
      ]),
    );
  };
  dynamic $fourGrowthRootClashes = invoke($bladeClashes, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return invoke(RegExp("[寅申巳亥]", caseSensitive: true, unicode: true), "test", <dynamic>[get($pair, "values")]);
    },
  ]);
  dynamic $hasUnopposedBladeRoot = (dynamic self, List argv) {
    dynamic $path = arg(argv, 0);
    return both(
      callFn($rootedExposedBladeAuthority, <dynamic>[$path]),
      () => invoke(get($path, "authorityRoots"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $root = arg(argv, 0);
          return both(
            get($root, "exactStem"),
            () => (!truth(
              invoke($fourGrowthRootClashes, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return invoke(get($pair, "members"), "includes", <dynamic>[get($root, "position")]);
                },
              ]),
            )),
          );
        },
      ]),
    );
  };
  dynamic $unopposedBladeOutputPaths = invoke($authorityOutputPaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return both(
        both(
          both((get($path, "route") == "阳刃"), () => callFn($hasUnopposedBladeRoot, <dynamic>[$path])),
          () => (get(get($path, "originalSealsCheckingOutput"), "length") == 0),
        ),
        () => (get(get($path, "movingSealsCheckingOutput"), "length") == 0),
      );
    },
  ]);
  dynamic $hasRootedBladeKillerUnderUnopposedOutput = invoke($unopposedBladeOutputPaths, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return (get(get($path, "output"), "kind") == "运干");
    },
  ]);
  dynamic $hasBladeKillerWithUnopposedBranchOutput = callFn($seen, <dynamic>[
    invoke($unopposedBladeOutputPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          both(
            (get(get($path, "output"), "kind") == "运支首藏"),
            () => (!truth(
              invoke($bladeClashes, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return either(
                    invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                    () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                  );
                },
              ]),
            )),
          ),
          () => (!truth(
            invoke($bladePairs, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  (get($pair, "kind") == "天干五合"),
                  () => invoke(get($pair, "members"), "includes", <dynamic>[get(get($path, "authority"), "position")]),
                );
              },
            ]),
          )),
        );
      },
    ]),
  ]);
  dynamic $strongBladeSourceChart = ($natalPillarSequence == "丙寅甲午丙申壬辰");
  dynamic $yueBladeAuthority = (truth(($natalPillarSequence == "癸未乙卯甲子己巳"))
      ? invoke($bladeAuthorityPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    (get(get($path, "blade"), "stem") == "乙"),
                    () => (get(get($path, "authority"), "position") == "hour"),
                  ),
                  () => (get(get($path, "authority"), "kind") == "支藏"),
                ),
                () => (get(get($path, "authority"), "stem") == "庚"),
              ),
              () => (get(get($path, "authority"), "god") == "七杀"),
            );
          },
        ])
      : absent);
  dynamic $yueNatalSeals = (truth(maybeGet(maybeGet($yueBladeAuthority, "movingWealth"), "length"))
      ? callFn($componentsFrom, <dynamic>[
          invoke(<dynamic>["正印", "偏印"], "map", <dynamic>[$godWitness]),
        ])
      : <dynamic>[]);
  dynamic $bladeYueSourceComparison = (truth($yueBladeAuthority)
      ? <String, dynamic>{
          ...fields($yueBladeAuthority),
          "wealthControlsSeals": invoke(get($yueBladeAuthority, "movingWealth"), "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $wealth = arg(argv, 0);
              return invoke(
                invoke($yueNatalSeals, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $seal = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($wealth, "stem"),
                      get($seal, "stem"),
                    ]);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $seal = arg(argv, 0);
                    return <String, dynamic>{"wealth": $wealth, "seal": $seal};
                  },
                ],
              );
            },
          ]),
          "outputWithOriginalSeal": invoke($authorityOutputPaths, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return both(
                (get($path, "authority") == get($yueBladeAuthority, "authority")),
                () => relation(get(get($path, "originalSealsCheckingOutput"), "length"), ">", 0),
              );
            },
          ]),
          "movingWoodTrine": maybeInvoke(maybeGet($bladeInteractions, "groups"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return both(
                both((get($group, "kind") == "三合"), () => (get($group, "values") == "亥卯未")),
                () => invoke(get($group, "byBranch"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $positions = arg(argv, 0);
                    return invoke($positions, "includes", <dynamic>["decadal"]);
                  },
                ]),
              );
            },
          ]),
          "movingClashAtKiller": invoke($bladeClashes, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                () => invoke(get($pair, "members"), "includes", <dynamic>["hour"]),
              );
            },
          ]),
        }
      : absent);
  dynamic $qianlongSourceShape = ($natalPillarSequence == "辛卯丁酉庚午丙子");
  dynamic $qianlongKiller = (truth($qianlongSourceShape)
      ? invoke($bladeAuthorityPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            final temp3 = arg(argv, 0);
            dynamic $authority = get(temp3, "authority");
            dynamic $blade = get(temp3, "blade");
            return both(
              both(
                both((get($blade, "stem") == "辛"), () => (get($authority, "position") == "hour")),
                () => (get($authority, "stem") == "丙"),
              ),
              () => (get($authority, "kind") == "明透"),
            );
          },
        ])
      : absent);
  dynamic $qianlongOfficer = both(
    $qianlongKiller,
    () => invoke($bladeAuthorityPaths, "find", <dynamic>[
      (dynamic self, List argv) {
        final temp4 = arg(argv, 0);
        dynamic $authority = get(temp4, "authority");
        return both(
          both((get($authority, "position") == "month"), () => (get($authority, "kind") == "明透")),
          () => (get($authority, "stem") == "丁"),
        );
      },
    ]),
  );
  dynamic $qianlongWoodClash = both(
    $qianlongOfficer,
    () => invoke($bladeClashes, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          invoke(get($pair, "members"), "includes", <dynamic>["year"]),
          () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
        );
      },
    ]),
  );
  dynamic $qianlongFireClash = both(
    $qianlongOfficer,
    () => invoke($bladeClashes, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          invoke(get($pair, "members"), "includes", <dynamic>["day"]),
          () => invoke(get($pair, "members"), "includes", <dynamic>["hour"]),
        );
      },
    ]),
  );
  dynamic $bladeQianlongSourceComparison =
      (((((((truth($qianlongKiller) && truth($qianlongOfficer)) && truth($qianlongWoodClash)) &&
                      truth($qianlongFireClash)) &&
                  truth((maybeGet($exposedBlade, "position") == "year"))) &&
              truth((get($exposedBlade, "stem") == "辛"))) &&
          truth(
            callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
              get(get($qianlongOfficer, "authority"), "stem"),
              get($exposedBlade, "stem"),
            ]),
          ))
      ? <String, dynamic>{
          "blade": get($qianlongKiller, "blade"),
          "exposedRobbery": $exposedBlade,
          "officer": get($qianlongOfficer, "authority"),
          "killer": get($qianlongKiller, "authority"),
          "woodClash": $qianlongWoodClash,
          "fireClash": $qianlongFireClash,
          "movingPeer": get($qianlongKiller, "movingPeer"),
          "movingSeal": get($qianlongKiller, "movingSeal"),
          "movingWealth": <dynamic>[
            ...valuesOf(
              construct(setFn, <dynamic>[
                <dynamic>[
                  ...valuesOf(get($qianlongKiller, "movingWealth")),
                  ...valuesOf(get($qianlongOfficer, "movingWealth")),
                ],
              ]),
            ),
          ],
        }
      : absent);
  dynamic $hasReviewedStrongBladeWealthPath = callFn($seen, <dynamic>[
    both(
      both($strongBladeSourceChart, () => invoke(<dynamic>["丙申", "丁酉"], "includes", <dynamic>[$luckPillar])),
      () => invoke($bladeWealthTargets, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return both(
            both(
              both(
                both(
                  both(
                    callFn($rootedExposedBladeAuthority, <dynamic>[$path]),
                    () => (get(get($path, "blade"), "stem") == "丁"),
                  ),
                  () => (get(get($path, "authority"), "position") == "hour"),
                ),
                () => (get(get($path, "authority"), "stem") == "壬"),
              ),
              () => invoke(get($path, "authorityRoots"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return both((get($root, "position") == "day"), () => get($root, "exactStem"));
                },
              ]),
            ),
            () => invoke(get($path, "movingWealth"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "kind") == "运支首藏");
              },
            ]),
          );
        },
      ]),
    ),
  ]);
  dynamic $hasRootedBladeAuthorityFromBranchWealth = either(
    ($hasReviewedStrongBladeWealthPath == true),
    () => invoke($bladeWealthTargets, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          callFn($hasUnopposedBladeRoot, <dynamic>[$path]),
          () => invoke(get($path, "movingWealth"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "运支首藏");
            },
          ]),
        );
      },
    ]),
  );
  dynamic $hasBladeAuthorityFromSupportedStemWealth = callFn($seen, <dynamic>[
    both(
      both(
        both(
          (!truth(callFn($isWealth, <dynamic>[maybeGet($luckMainQi, "tenGod")]))),
          () =>
              callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[maybeGet($luckMainQi, "stem"), get($luck, "stem")]),
        ),
        () => (!truth(
          invoke($bladeClashes, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return either(
                invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
              );
            },
          ]),
        )),
      ),
      () => invoke($bladeWealthTargets, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return both(
            both(
              callFn($hasUnopposedBladeRoot, <dynamic>[$path]),
              () => invoke(get($path, "movingWealth"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "kind") == "运干");
                },
              ]),
            ),
            () => (!truth(
              invoke($bladePairs, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return both(
                    (get($pair, "kind") == "天干五合"),
                    () => either(
                      invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                      () => invoke(get($pair, "members"), "includes", <dynamic>[
                        get(get($path, "authority"), "position"),
                      ]),
                    ),
                  );
                },
              ]),
            )),
          );
        },
      ]),
    ),
  ]);
  dynamic $officers = invoke($exposed, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "tenGod") == "正官");
    },
  ]);
  dynamic $killers = invoke($exposed, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "tenGod") == "七杀");
    },
  ]);
  dynamic $hasExposedAuthority = both(
    relation(get($officers, "length"), ">", 0),
    () => relation(get($killers, "length"), ">", 0),
  );
  dynamic $bladeSealNamedNotStrong = ($natalPillarSequence == "辛丑甲午丙申壬辰");
  dynamic $namedBladeOutputPaths =
      ((truth($bladeSealNamedNotStrong) && truth(invoke(<dynamic>["己丑", "戊子"], "includes", <dynamic>[$luckPillar])))
      ? invoke($authorityOutputPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both((get($path, "route") == "阳刃"), () => (get(get($path, "authority"), "position") == "hour")),
                  () => (get(get($path, "authority"), "kind") == "明透"),
                ),
                () => (get(get($path, "authority"), "stem") == "壬"),
              ),
              () => invoke(get($path, "originalSealsCheckingOutput"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return both(
                    both((get($seal, "position") == "month"), () => (get($seal, "kind") == "明透")),
                    () => (get($seal, "stem") == "甲"),
                  );
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $bladeKillerSourceComparison = (truth(get($namedBladeOutputPaths, "length"))
      ? <String, dynamic>{
          "paths": $namedBladeOutputPaths,
          "monthClash": (truth((get($luck, "branch") == "子"))
              ? invoke(
                  get(
                    callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                      <dynamic>[
                        ...valuesOf($natalForRelations),
                        <String, dynamic>{"id": "decadal", "pillar": $luckPillar},
                      ],
                    ]),
                    "pairs",
                  ),
                  "find",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        both(
                          (get($pair, "kind") == "六冲"),
                          () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                        ),
                        () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                      );
                    },
                  ],
                )
              : absent),
        }
      : absent);
  dynamic $hasPrintedBladeStageMonthClash = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[maybeGet($bladeKillerSourceComparison, "monthClash")]),
  ]);
  dynamic $printedBladeAuthority = (truth($bladeSealNamedNotStrong)
      ? invoke($bladeAuthorityPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    (get(get($path, "authority"), "position") == "hour"),
                    () => (get(get($path, "authority"), "kind") == "明透"),
                  ),
                  () => (get(get($path, "authority"), "stem") == "壬"),
                ),
                () => (get(get($path, "blade"), "stem") == "丁"),
              ),
              () => invoke(get($path, "authorityRoots"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return both(
                    both((get($root, "position") == "day"), () => (get($root, "branch") == "申")),
                    () => get($root, "exactStem"),
                  );
                },
              ]),
            );
          },
        ])
      : absent);
  dynamic $printedBladeSeal = both(
    $printedBladeAuthority,
    () => invoke(
      callFn($componentsFrom, <dynamic>[
        invoke(<dynamic>["正印", "偏印"], "map", <dynamic>[$godWitness]),
      ]),
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            both(
              both(
                both((get($row, "position") == "month"), () => (get($row, "kind") == "明透")),
                () => (get($row, "stem") == "甲"),
              ),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                get(get($printedBladeAuthority, "authority"), "stem"),
                get($row, "stem"),
              ]),
            ),
            () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
              get($row, "stem"),
              get(get($printedBladeAuthority, "blade"), "stem"),
            ]),
          );
        },
      ],
    ),
  );
  dynamic $printedBladeLuck = ((truth($printedBladeAuthority) && truth($printedBladeSeal))
      ? <String, dynamic>{
          "authority": (truth(invoke(<dynamic>["癸巳", "壬辰"], "includes", <dynamic>[$luckPillar]))
              ? invoke($luckComponents, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      callFn($isAuthority, <dynamic>[get($row, "god")]),
                      () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get($row, "stem"),
                        get($printedBladeSeal, "stem"),
                      ]),
                    );
                  },
                ])
              : <dynamic>[]),
          "unrootedWealth":
              ((truth(invoke(<dynamic>["辛卯", "庚寅"], "includes", <dynamic>[$luckPillar])) &&
                  !truth(
                    invoke(get($luck, "hiddenStems"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "element") == get($luck, "stemElement"));
                      },
                    ]),
                  ))
              ? invoke(get($printedBladeAuthority, "movingWealth"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "kind") == "运干");
                  },
                ])
              : <dynamic>[]),
          "outputsCheckedBySeal": (truth(($luckPillar == "己丑"))
              ? invoke(
                  invoke($namedBladeOutputPaths, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $path = arg(argv, 0);
                      return both(
                        (get(get($path, "authority"), "position") ==
                            get(get($printedBladeAuthority, "authority"), "position")),
                        () =>
                            (get(get($path, "authority"), "stem") ==
                            get(get($printedBladeAuthority, "authority"), "stem")),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $path = arg(argv, 0);
                      return get($path, "output");
                    },
                  ],
                )
              : <dynamic>[]),
        }
      : absent);
  dynamic $bladePrintedSupportRoute = (truth(maybeGet(maybeGet($printedBladeLuck, "authority"), "length"))
      ? "incoming-authority-to-seal"
      : (truth(maybeGet(maybeGet($printedBladeLuck, "unrootedWealth"), "length"))
            ? "unrooted-wealth-to-killer-to-seal"
            : (truth(maybeGet(maybeGet($printedBladeLuck, "outputsCheckedBySeal"), "length"))
                  ? "seal-checks-incoming-output"
                  : absent)));
  dynamic $bladePrintedSupport =
      ((((truth($bladePrintedSupportRoute) && truth($printedBladeAuthority)) && truth($printedBladeSeal)) &&
          truth($printedBladeLuck))
      ? <String, dynamic>{
          "route": $bladePrintedSupportRoute,
          "killer": get($printedBladeAuthority, "authority"),
          "killerRoots": get($printedBladeAuthority, "authorityRoots"),
          "seal": $printedBladeSeal,
          "blade": get($printedBladeAuthority, "blade"),
          ...fields($printedBladeLuck),
        }
      : absent);
  dynamic $pressuredHiddenOfficer = (truth(($natalPillarSequence == "戊子戊午丙辰戊戌"))
      ? invoke($bladeAuthorityPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                (get(get($path, "authority"), "position") == "year"),
                () => (get(get($path, "authority"), "kind") == "支藏"),
              ),
              () => (get(get($path, "authority"), "stem") == "癸"),
            );
          },
        ])
      : absent);
  dynamic $bladeFoodPressure = (truth($pressuredHiddenOfficer)
      ? invoke($natalOutputs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "kind") == "明透"), () => (get($row, "stem") == "戊")),
              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                get($row, "stem"),
                get(get($pressuredHiddenOfficer, "authority"), "stem"),
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $bladeFoodReliefComparison =
      ((truth($pressuredHiddenOfficer) && truth((get($bladeFoodPressure, "length") == 3)))
      ? <String, dynamic>{
          "officer": get($pressuredHiddenOfficer, "authority"),
          "blade": get($pressuredHiddenOfficer, "blade"),
          "outputs": $bladeFoodPressure,
          "sealsCheckingOutput": invoke($luckComponents, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both(
                  callFn($isSeal, <dynamic>[get($row, "god")]),
                  () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                    get($row, "stem"),
                    get(get($pressuredHiddenOfficer, "blade"), "stem"),
                  ]),
                ),
                () => invoke($bladeFoodPressure, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $output = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($output, "stem"),
                    ]);
                  },
                ]),
              );
            },
          ]),
        }
      : absent);
  dynamic $clearingJoin = (truth(($natalPillarSequence == "丙戌丁酉庚申壬午"))
      ? invoke($bladePairs, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return both(
              both((get($pair, "kind") == "天干五合"), () => invoke(get($pair, "members"), "includes", <dynamic>["month"])),
              () => invoke(get($pair, "members"), "includes", <dynamic>["hour"]),
            );
          },
        ])
      : absent);
  dynamic $clearingBladePath = both(
    $clearingJoin,
    () => invoke($bladeAuthorityPaths, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          both(
            (get(get($path, "authority"), "kind") == "明透"),
            () => (get(get($path, "authority"), "position") == "year"),
          ),
          () => (get(get($path, "authority"), "stem") == "丙"),
        );
      },
    ]),
  );
  dynamic $clearingOfficer = both(
    $clearingBladePath,
    () => invoke(callFn($natalComponents, <dynamic>[$isAuthority]), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "kind") == "明透"), () => (get($row, "position") == "month")),
          () => (get($row, "stem") == "丁"),
        );
      },
    ]),
  );
  dynamic $clearingHelper = both(
    $clearingBladePath,
    () => invoke($natalOutputs, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "kind") == "明透"), () => (get($row, "position") == "hour")),
          () => (get($row, "stem") == "壬"),
        );
      },
    ]),
  );
  dynamic $clearingOutput =
      ((truth($clearingBladePath) && truth(invoke(<dynamic>["壬寅", "癸卯"], "includes", <dynamic>[$luckPillar])))
      ? invoke(get($clearingBladePath, "movingOutput"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "kind") == "运干");
          },
        ])
      : absent);
  dynamic $clearingWealth = ((truth($clearingOutput) && truth($clearingBladePath))
      ? invoke(get($clearingBladePath, "movingWealth"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "kind") == "运支首藏");
          },
        ])
      : absent);
  dynamic $clearingSeal =
      ((truth($clearingHelper) && truth(invoke(<dynamic>["戊戌", "己亥"], "includes", <dynamic>[$luckPillar])))
      ? invoke($movingSeals, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "kind") == "运干"),
              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                get($row, "stem"),
                get($clearingHelper, "stem"),
              ]),
            );
          },
        ])
      : absent);
  dynamic $bladeClearingSourceComparison =
      (((((truth($clearingJoin) && truth($clearingBladePath)) && truth($clearingOfficer)) && truth($clearingHelper)) &&
          (truth($clearingOutput) || truth($clearingSeal)))
      ? <String, dynamic>{
          "authority": get($clearingBladePath, "authority"),
          "blade": get($clearingBladePath, "blade"),
          "officer": $clearingOfficer,
          "helper": $clearingHelper,
          "join": $clearingJoin,
          "output": $clearingOutput,
          "wealth": $clearingWealth,
          "seal": $clearingSeal,
        }
      : absent);
  dynamic $heshenWealthPaths = ((truth(($natalPillarSequence == "庚午乙酉庚午壬午")) && truth(($luckPillar == "庚寅")))
      ? invoke($bladeAuthorityPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both((get(get($path, "blade"), "stem") == "辛"), () => (get(get($path, "authority"), "kind") == "支藏")),
                  () => (get(get($path, "authority"), "stem") == "丁"),
                ),
                () => (get(get($path, "authority"), "branch") == "午"),
              ),
              () => invoke(get($path, "movingWealth"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both((get($row, "kind") == "运支首藏"), () => (get($row, "stem") == "甲"));
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $bladeWealthSourceComparison = (truth(get($heshenWealthPaths, "length"))
      ? <String, dynamic>{
          "paths": $heshenWealthPaths,
          "movingYin": callFn($witness, <dynamic>[$luck]),
          "natalWu": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "branch") == "午");
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
        }
      : absent);
  dynamic $jiaBladeGeng =
      ((truth(($natalPillarSequence == "甲寅庚午戊申甲寅")) &&
          truth(invoke(<dynamic>["壬申", "癸酉"], "includes", <dynamic>[$luckPillar])))
      ? invoke($natalOutputs, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "month"), () => (get($row, "kind") == "明透")),
              () => (get($row, "stem") == "庚"),
            );
          },
        ])
      : absent);
  dynamic $jiaBladeOutputPaths = (truth($jiaBladeGeng)
      ? invoke($authorityOutputPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both((get($path, "route") == "阳刃"), () => (get(get($path, "authority"), "kind") == "明透")),
                    () => (get(get($path, "authority"), "stem") == "甲"),
                  ),
                  () => invoke(
                    <dynamic>["year", "hour"],
                    "includes",
                    <dynamic>[get(get($path, "authority"), "position")],
                  ),
                ),
                () => (get(get($path, "output"), "kind") == "运支首藏"),
              ),
              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                get($jiaBladeGeng, "stem"),
                get(get($path, "authority"), "stem"),
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $bladeKillerJiaComparison = ((truth($jiaBladeGeng) && truth(get($jiaBladeOutputPaths, "length")))
      ? <String, dynamic>{
          "paths": $jiaBladeOutputPaths,
          "originalMetal": $jiaBladeGeng,
          "moving": callFn($witness, <dynamic>[$luck]),
          "movingWater": invoke($luckComponents, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get($row, "kind") == "运干"),
                () => invoke(<dynamic>["壬", "癸"], "includes", <dynamic>[get($row, "stem")]),
              );
            },
          ]),
          "natalFireMembers": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either((get($row, "position") == "year"), () => (get($row, "position") == "month"));
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "monthFireSeal": invoke($hidden, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "position") == "month"), () => (get($row, "stem") == "丁")),
                () => callFn($isSeal, <dynamic>[get($row, "tenGod")]),
              );
            },
          ]),
          "natalShenWater": invoke($hidden, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "position") == "day"), () => (get($row, "branch") == "申")),
                () => (get($row, "stem") == "壬"),
              );
            },
          ]),
          "shenClashes": invoke(
            get(
              callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                <dynamic>[
                  ...valuesOf($natalForRelations),
                  <String, dynamic>{"id": "decadal", "pillar": $luckPillar},
                ],
              ]),
              "pairs",
            ),
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  (get($pair, "kind") == "六冲"),
                  () => invoke(get($pair, "members"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $position = arg(argv, 0);
                      return either(($position == "day"), () => ($position == "decadal"));
                    },
                  ]),
                );
              },
            ],
          ),
        }
      : absent);
  dynamic $bladeKillerNamedNotStrong = either(
    $bladeSealNamedNotStrong,
    () => callFn(booleanFn, <dynamic>[$bladeKillerJiaComparison]),
  );
  dynamic $muBladeOfficer = (truth(($natalPillarSequence == "甲午癸酉庚寅戊寅"))
      ? invoke($bladeAuthorityPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  (get(get($path, "authority"), "position") == "year"),
                  () => (get(get($path, "authority"), "kind") == "支藏"),
                ),
                () => (get(get($path, "authority"), "stem") == "丁"),
              ),
              () => (get(get($path, "blade"), "stem") == "辛"),
            );
          },
        ])
      : absent);
  dynamic $muBladeOutput = (truth($muBladeOfficer)
      ? invoke($authorityOutputPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both((get($path, "route") == "阳刃"), () => (get(get($path, "authority"), "stem") == "丙")),
              () => invoke(<dynamic>["day", "hour"], "includes", <dynamic>[get(get($path, "authority"), "position")]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $bladeKillerMuOfficerComparison = ((truth($muBladeOfficer) && truth(get($muBladeOutput, "length")))
      ? <String, dynamic>{
          "authority": get($muBladeOfficer, "authority"),
          "blade": get($muBladeOfficer, "blade"),
          "outputPaths": $muBladeOutput,
          "officerPressure": invoke($movingOutput, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $output = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                get($output, "stem"),
                get(get($muBladeOfficer, "authority"), "stem"),
              ]);
            },
          ]),
          "officerClash": invoke($bladeClashes, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                () => invoke(get($pair, "members"), "includes", <dynamic>[
                  get(get($muBladeOfficer, "authority"), "position"),
                ]),
              );
            },
          ]),
        }
      : absent);
  dynamic $jinOfficerCase = both(
    ($natalPillarSequence == "庚戌戊子癸酉癸亥"),
    () => invoke(<dynamic>["庚寅", "辛卯", "壬辰"], "includes", <dynamic>[$luckPillar]),
  );
  dynamic $liOfficerCase = both(
    ($natalPillarSequence == "丁酉丙午丁巳壬寅"),
    () => invoke(<dynamic>["己亥", "戊戌"], "includes", <dynamic>[$luckPillar]),
  );
  dynamic $luOfficerSourceRoute = (truth($jinOfficerCase)
      ? "jin-printed-protection"
      : (truth($liOfficerCase) ? (truth(($luckPillar == "己亥")) ? "li-ji-hai-neutral" : "li-wu-xu-pressure") : absent));
  dynamic $luOfficerSourcePaths = (truth($luOfficerSourceRoute)
      ? invoke($authorityOutputPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both((get($path, "route") == "建禄"), () => (get(get($path, "authority"), "kind") == "明透")),
              () => (truth($jinOfficerCase)
                  ? both(
                      both(
                        (get(get($path, "authority"), "position") == "month"),
                        () => (get(get($path, "authority"), "stem") == "戊"),
                      ),
                      () => invoke(get($path, "originalSealsCheckingOutput"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $seal = arg(argv, 0);
                          return both(
                            both((get($seal, "position") == "year"), () => (get($seal, "kind") == "明透")),
                            () => (get($seal, "stem") == "庚"),
                          );
                        },
                      ]),
                    )
                  : both(
                      (get(get($path, "authority"), "position") == "hour"),
                      () => (get(get($path, "authority"), "stem") == "壬"),
                    )),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $liOfficer = (truth($liOfficerCase) ? maybeGet(get($luOfficerSourcePaths, keyOf(0)), "authority") : absent);
  dynamic $luOfficerSourceComparison = (truth($luOfficerSourceRoute)
      ? <String, dynamic>{
          "route": $luOfficerSourceRoute,
          "paths": $luOfficerSourcePaths,
          "wealthToOfficer": (truth($liOfficer)
              ? <String, dynamic>{
                  "officer": $liOfficer,
                  "sources": invoke(callFn($natalComponents, <dynamic>[$isWealth]), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        both(
                          (get($row, "kind") == "支藏"),
                          () => either(
                            both((get($row, "position") == "year"), () => (get($row, "branch") == "酉")),
                            () => both((get($row, "position") == "day"), () => (get($row, "branch") == "巳")),
                          ),
                        ),
                        () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                          get($row, "stem"),
                          get($liOfficer, "stem"),
                        ]),
                      );
                    },
                  ]),
                }
              : absent),
        }
      : absent);
  dynamic $luOfficerSourceExcludesRisk = callFn(booleanFn, <dynamic>[
    both(
      maybeGet(maybeGet($luOfficerSourceComparison, "paths"), "length"),
      () => either($jinOfficerCase, () => ($luckPillar == "己亥")),
    ),
  ]);
  dynamic $namedLuOfficerRisk = both(
    ($luOfficerSourceRoute == "li-wu-xu-pressure"),
    () => invoke($luOfficerSourcePaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both((get(get($path, "output"), "kind") == "运干"), () => (get(get($path, "output"), "stem") == "戊"));
      },
    ]),
  );
  dynamic $bladeWealthExample =
      ((truth(($natalPillarSequence == "甲申丙子壬寅辛亥")) && truth(get($bladeWealthPaths, "length")))
      ? <String, dynamic>{
          "yinHai": invoke(
            get(callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$natalForRelations]), "pairs"),
            "find",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  both((get($pair, "kind") == "六合"), () => invoke(get($pair, "members"), "includes", <dynamic>["day"])),
                  () => invoke(get($pair, "members"), "includes", <dynamic>["hour"]),
                );
              },
            ],
          ),
          "shenZiChen": invoke(
            <dynamic>[...valuesOf("申子辰")],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $branch = arg(argv, 0);
                return <String, dynamic>{
                  "branch": $branch,
                  "positions": invoke(
                    invoke($native, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "branch") == $branch);
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "position");
                      },
                    ],
                  ),
                };
              },
            ],
          ),
        }
      : absent);
  dynamic $wuSourcePaths = (truth(($natalPillarSequence == "戊子戊午戊戌戊午"))
      ? invoke($bladeWealthPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return relation(get(get($path, "rootPositions"), "length"), ">", 0);
          },
        ])
      : <dynamic>[]);
  dynamic $wuSourceBridge =
      ((truth(get($wuSourcePaths, "length")) &&
          truth(
            invoke($wuSourcePaths, "every", <dynamic>[
              (dynamic self, List argv) {
                final temp5 = arg(argv, 0);
                dynamic $output = get(temp5, "output");
                dynamic $wealth = get(temp5, "wealth");
                return both(
                  both(
                    both(
                      both(
                        both(
                          both((get($output, "position") == "day"), () => (get($output, "branch") == "戌")),
                          () => (get($output, "stem") == "辛"),
                        ),
                        () => (get($output, "kind") == "支藏"),
                      ),
                      () => (get($wealth, "position") == "year"),
                    ),
                    () => (get($wealth, "branch") == "子"),
                  ),
                  () => (get($wealth, "stem") == "癸"),
                );
              },
            ]),
          ))
      ? get($wuSourcePaths, keyOf(0))
      : absent);
  dynamic $bladeWealthBridgeSourceComparison = (truth($wuSourceBridge)
      ? <String, dynamic>{
          "output": get($wuSourceBridge, "output"),
          "wealth": get($wuSourceBridge, "wealth"),
          "natalBranches": invoke($native, "map", <dynamic>[$witness]),
        }
      : absent);
  dynamic $nativePairs = ((truth($monthLuJieCandidate) && truth($hasExposedAuthority))
      ? invoke(
          get(callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$natalForRelations]), "pairs"),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get($pair, "kind") == "天干五合"),
                () => (!truth(invoke(get($pair, "members"), "includes", <dynamic>["day"]))),
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $luJieLuck = <dynamic>[...valuesOf($luckComponents), ...valuesOf($otherLuckComponents)];
  dynamic $peerLuck = invoke($luJieLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "god") == "比肩"), () => (get($row, "stem") == get($month, "dayMaster")));
    },
  ]);
  dynamic $luJieWealth = invoke($luJieLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn($isWealth, <dynamic>[get($row, "god")]);
    },
  ]);
  dynamic $sealsSupportingDay = invoke($luJieLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        callFn($isSeal, <dynamic>[get($row, "god")]),
        () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($month, "dayMaster")]),
      );
    },
  ]);
  dynamic $luJiePressure = invoke($luJieLuck, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        callFn($isAuthority, <dynamic>[get($row, "god")]),
        () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($month, "dayMaster")]),
      );
    },
  ]);
  dynamic $luJieAuthorityPaths = ((truth($monthLuJieCandidate) && truth($hasExposedAuthority))
      ? invoke($killers, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $killer = arg(argv, 0);
            dynamic $combinations = invoke(
              invoke($nativePairs, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return invoke(get($pair, "members"), "includes", <dynamic>[get($killer, "position")]);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $pair = arg(argv, 0);
                  return <String, dynamic>{
                    "pair": $pair,
                    "helper": callFn($witness, <dynamic>[
                      invoke($exposed, "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return both(
                            (get($row, "position") != get($killer, "position")),
                            () => invoke(get($pair, "members"), "includes", <dynamic>[get($row, "position")]),
                          );
                        },
                      ]),
                    ]),
                  };
                },
              ],
            );
            dynamic $controls = invoke($natalOutputs, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($row, "stem"),
                  get($killer, "stem"),
                ]);
              },
            ]);
            if ((!truth(get($combinations, "length")) && !truth(get($controls, "length")))) {
              return <dynamic>[];
            }
            dynamic $killerRoots = callFn($roots, <dynamic>[get($killer, "stem")]);
            dynamic $outputLuck = invoke($luJieLuck, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  callFn($isOutput, <dynamic>[get($row, "god")]),
                  () =>
                      callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($killer, "stem")]),
                );
              },
            ]);
            return invoke($officers, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $officer = arg(argv, 0);
                return <String, dynamic>{
                  "killer": callFn($witness, <dynamic>[$killer]),
                  "officer": callFn($witness, <dynamic>[$officer]),
                  "combinations": $combinations,
                  "controls": $controls,
                  "killerRoots": $killerRoots,
                  "outputLuck": $outputLuck,
                  "peerLuck": $peerLuck,
                  "sealsSupportingDay": $sealsSupportingDay,
                  "sealsCheckingOutput": invoke($controls, "flatMap", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $output = arg(argv, 0);
                      return invoke(
                        invoke($luJieLuck, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return both(
                              callFn($isSeal, <dynamic>[get($row, "god")]),
                              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                get($row, "stem"),
                                get($output, "stem"),
                              ]),
                            );
                          },
                        ]),
                        "map",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $seal = arg(argv, 0);
                            return <String, dynamic>{"output": $output, "seal": $seal};
                          },
                        ],
                      );
                    },
                  ]),
                  "outputAlsoChecksOfficer": invoke($outputLuck, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                        get($row, "stem"),
                        get($officer, "stem"),
                      ]);
                    },
                  ]),
                  "wealthFeedsKiller": invoke($luJieWealth, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get($row, "stem"),
                        get($killer, "stem"),
                      ]);
                    },
                  ]),
                  "wealthFeedsOfficer": invoke($luJieWealth, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get($row, "stem"),
                        get($officer, "stem"),
                      ]);
                    },
                  ]),
                  "authorityPressure": $luJiePressure,
                };
              },
            ]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $namedSealChecksFood = both(
    both(($natalPillarSequence == "辛亥庚寅甲申丙寅"), () => ($luckPillar == "戊子")),
    () => invoke($luJieAuthorityPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          both((get(get($path, "killer"), "position") == "month"), () => (get(get($path, "killer"), "stem") == "庚")),
          () => invoke(get($path, "sealsCheckingOutput"), "some", <dynamic>[
            (dynamic self, List argv) {
              final temp6 = arg(argv, 0);
              dynamic $output = get(temp6, "output");
              dynamic $seal = get(temp6, "seal");
              return both(
                both(
                  both(
                    both((get($output, "position") == "hour"), () => (get($output, "kind") == "明透")),
                    () => (get($output, "stem") == "丙"),
                  ),
                  () => (get($seal, "kind") == "运支首藏"),
                ),
                () => (get($seal, "stem") == "癸"),
              );
            },
          ]),
        );
      },
    ]),
  );
  dynamic $luJieAuthorityMatched = invoke($luJieAuthorityPaths, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return either(
        either(
          either(
            either(
              either(
                either(get(get($path, "outputLuck"), "length"), () => get(get($path, "peerLuck"), "length")),
                () => get(get($path, "sealsSupportingDay"), "length"),
              ),
              () => get(get($path, "sealsCheckingOutput"), "length"),
            ),
            () => get(get($path, "wealthFeedsKiller"), "length"),
          ),
          () => get(get($path, "wealthFeedsOfficer"), "length"),
        ),
        () => get(get($path, "authorityPressure"), "length"),
      );
    },
  ]);
  dynamic $luJieOutputPaths = (truth($monthLuJieCandidate)
      ? invoke($natalOutputs, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $output = arg(argv, 0);
            dynamic $feedingPeers = invoke($monthPeers, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($output, "stem")]);
              },
            ]);
            if (!truth(get($feedingPeers, "length"))) {
              return <dynamic>[];
            }
            dynamic $outputRoots = invoke(callFn($roots, <dynamic>[get($output, "stem")]), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return (get($root, "position") != "decadal");
              },
            ]);
            dynamic $movingSeal = invoke($luJieLuck, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both(
                    callFn($isSeal, <dynamic>[get($row, "god")]),
                    () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($output, "stem"),
                    ]),
                  ),
                  () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                    get($row, "stem"),
                    get($month, "dayMaster"),
                  ]),
                );
              },
            ]);
            dynamic $movingWealth = invoke($luJieWealth, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($output, "stem"), get($row, "stem")]);
              },
            ]);
            dynamic $movingAuthority = invoke($luJieLuck, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both(
                    either(
                      (get($row, "god") == "七杀"),
                      () => both((get($row, "god") == "正官"), () => (get($row, "kind") == "运干")),
                    ),
                    () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($month, "dayMaster"),
                    ]),
                  ),
                  () =>
                      callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($output, "stem"), get($row, "stem")]),
                );
              },
            ]);
            return <dynamic>[
              <String, dynamic>{
                "output": $output,
                "feedingPeers": $feedingPeers,
                "outputRoots": $outputRoots,
                "movingSeal": $movingSeal,
                "movingWealth": $movingWealth,
                "movingAuthority": $movingAuthority,
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $zhangOutputCase = ($natalPillarSequence == "甲子丙寅甲子丙寅");
  dynamic $metalWaterOutputCase = ($natalPillarSequence == "癸卯庚申庚子庚辰");
  dynamic $zhangOutputCaseEvidence = (truth($zhangOutputCase)
      ? <String, dynamic>{
          "natalZiSeals": invoke($hidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both((get($row, "branch") == "子"), () => (get($row, "stem") == "癸")),
                () => callFn($isSeal, <dynamic>[get($row, "tenGod")]),
              );
            },
          ]),
          "natalFoodRoots": invoke(callFn($roots, <dynamic>["丙"]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "position") != "decadal"), () => get($row, "exactStem"));
            },
          ]),
          "gengKiller": both(
            ($luckPillar == "庚午"),
            () => invoke($luJieOutputPaths, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return invoke(get($path, "movingAuthority"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both((get($row, "kind") == "运干"), () => (get($row, "stem") == "庚"));
                  },
                ]);
              },
            ]),
          ),
          "gengRoots": (truth(($luckPillar == "庚午")) ? callFn($roots, <dynamic>["庚"]) : <dynamic>[]),
          "xinOutputPairs": (truth(($luckPillar == "辛未"))
              ? invoke(
                  get(
                    callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                      <dynamic>[
                        ...valuesOf($natalForRelations),
                        <String, dynamic>{"id": "decadal", "pillar": $luckPillar},
                      ],
                    ]),
                    "pairs",
                  ),
                  "filter",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        both(
                          (get($pair, "kind") == "天干五合"),
                          () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                        ),
                        () => invoke($luJieOutputPaths, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $path = arg(argv, 0);
                            return both(
                              both(
                                (get(get($path, "output"), "kind") == "明透"),
                                () => (get(get($path, "output"), "stem") == "丙"),
                              ),
                              () => invoke(get($pair, "members"), "includes", <dynamic>[
                                get(get($path, "output"), "position"),
                              ]),
                            );
                          },
                        ]),
                      );
                    },
                  ],
                )
              : <dynamic>[]),
          "renShenAuthoritySeal": both(
            ($luckPillar == "壬申"),
            () => invoke($luJieOutputPaths, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return both(
                  invoke(get($path, "movingSeal"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both((get($row, "kind") == "运干"), () => (get($row, "stem") == "壬"));
                    },
                  ]),
                  () => invoke(get($path, "movingAuthority"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both((get($row, "kind") == "运支首藏"), () => (get($row, "stem") == "庚"));
                    },
                  ]),
                );
              },
            ]),
          ),
        }
      : absent);
  dynamic $metalWaterOutputCaseEvidence = ((truth($metalWaterOutputCase) && truth(($fireAbsent == true)))
      ? <String, dynamic>{
          "waterGroup": invoke(
            get(callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$natalForRelations]), "groups"),
            "find",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $group = arg(argv, 0);
                return both((get($group, "kind") == "三合"), () => (get($group, "values") == "申子辰"));
              },
            ],
          ),
          "natalWealthLinks": invoke(
            invoke($luJieOutputPaths, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return (get(get($path, "output"), "kind") == "明透");
              },
            ]),
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $path = arg(argv, 0);
                return invoke(
                  invoke(callFn($natalComponents, <dynamic>[$isWealth]), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $wealth = arg(argv, 0);
                      return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get(get($path, "output"), "stem"),
                        get($wealth, "stem"),
                      ]);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $wealth = arg(argv, 0);
                      return <String, dynamic>{"output": get($path, "output"), "wealth": $wealth};
                    },
                  ],
                );
              },
            ],
          ),
          "fireAuthority": invoke($luJiePressure, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((get($row, "stem") == "丙"), () => (get($row, "stem") == "丁"));
            },
          ]),
        }
      : absent);
  dynamic $metalWaterSealRelief =
      (((truth(($luckPillar == "己未")) && truth(maybeGet($metalWaterOutputCaseEvidence, "waterGroup"))) &&
          truth(get(get($metalWaterOutputCaseEvidence, "natalWealthLinks"), "length")))
      ? invoke($luJieOutputPaths, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp7 = arg(argv, 0);
            dynamic $output = get(temp7, "output");
            dynamic $movingSeal = get(temp7, "movingSeal");
            return (((truth((get($output, "position") == "year")) && truth((get($output, "kind") == "明透"))) &&
                    truth((get($output, "stem") == "癸")))
                ? invoke(
                    invoke($movingSeal, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $seal = arg(argv, 0);
                        return both((get($seal, "stem") == "己"), () => (get($seal, "kind") != "运支余藏"));
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $seal = arg(argv, 0);
                        return <String, dynamic>{"output": $output, "seal": $seal};
                      },
                    ],
                  )
                : <dynamic>[]);
          },
        ])
      : <dynamic>[]);
  dynamic $namedZhangOutput = either(
    both(
      (maybeGet($zhangOutputCaseEvidence, "gengKiller") == true),
      () => (get(get($zhangOutputCaseEvidence, "gengRoots"), "length") == 0),
    ),
    () => callFn(booleanFn, <dynamic>[maybeGet(maybeGet($zhangOutputCaseEvidence, "xinOutputPairs"), "length")]),
  );
  dynamic $namedFireAuthority = both(
    both(
      both(
        ($luckPillar == "丁巳"),
        () => callFn(booleanFn, <dynamic>[maybeGet($metalWaterOutputCaseEvidence, "waterGroup")]),
      ),
      () =>
          (maybeInvoke(maybeGet($metalWaterOutputCaseEvidence, "fireAuthority"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "kind") == "运干"), () => (get($row, "stem") == "丁"));
            },
          ]) ==
          true),
    ),
    () => invoke(get($metalWaterOutputCaseEvidence, "fireAuthority"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "kind") == "运支首藏"), () => (get($row, "stem") == "丙"));
      },
    ]),
  );
  dynamic $luJieOutputMatched = either(
    either($namedZhangOutput, () => $namedFireAuthority),
    () => invoke($luJieOutputPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return relation(get(get($path, "movingSeal"), "length"), ">", 0);
      },
    ]),
  );
  dynamic $has = (dynamic self, List argv) {
    dynamic $god = arg(argv, 0);
    return get(
      invoke($godWitnesses, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "god") == $god);
        },
      ]),
      "present",
    );
  };
  dynamic $any = (dynamic self, List argv) {
    dynamic $gods = arg(argv, 0);
    return (truth(
          invoke($gods, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $god = arg(argv, 0);
              return (callFn($has, <dynamic>[$god]) == true);
            },
          ]),
        )
        ? true
        : (truth($timeKnown) ? false : absent));
  };
  dynamic $natalZiShen = invoke(
    <dynamic>["子", "申"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $branch = arg(argv, 0);
        return <String, dynamic>{
          "branch": $branch,
          "positions": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return (get($p, "branch") == $branch);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $p = arg(argv, 0);
                return get($p, "position");
              },
            ],
          ),
        };
      },
    ],
  );
  dynamic $hasZiShen =
      (truth(
        invoke($natalZiShen, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "positions"), "length");
          },
        ]),
      )
      ? true
      : (truth($timeKnown) ? false : absent));
  dynamic $gaoSameColumns = (truth($timeKnown)
      ? invoke(v99_bazi_zpqz_month_positions, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            dynamic $i = arg(argv, 1);
            return (get($natal, keyOf($position)) == get(v99_bazi_zpqz_month_zpqzGaoColumns, keyOf($i)));
          },
        ])
      : absent);
  dynamic $gaoBase = both(
    both(
      both((get($month, "dayMaster") == "庚"), () => (get($month, "monthBranch") == "申")),
      () => ($hasZiShen == true),
    ),
    () => ($fireAbsent == true),
  );
  dynamic $gaoContext = (truth($gaoBase)
      ? <String, dynamic>{
          "birthTiming": callFn(v99_bazi_zpqz_month_shenMonthTiming, <dynamic>[get($natal, "utc")]),
          "waterSeats": invoke(
            <dynamic>["子", "申", "辰"],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $branch = arg(argv, 0);
                return <String, dynamic>{
                  "branch": $branch,
                  "positions": invoke(
                    invoke($native, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "branch") == $branch);
                      },
                    ]),
                    "map",
                    <dynamic>[$witness],
                  ),
                };
              },
            ],
          ),
          "shenMetalAndWater": invoke($hidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get($row, "branch") == "申"),
                () => invoke(<dynamic>["庚", "壬"], "includes", <dynamic>[get($row, "stem")]),
              );
            },
          ]),
          "ziWater": invoke($hidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "branch") == "子"), () => (get($row, "stem") == "癸"));
            },
          ]),
          "fireAuthority": invoke($luckComponents, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                both(
                  invoke(<dynamic>["丙", "丁"], "includes", <dynamic>[get($row, "stem")]),
                  () => callFn($isAuthority, <dynamic>[get($row, "god")]),
                ),
                () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($row, "stem"),
                  get($month, "dayMaster"),
                ]),
              );
            },
          ]),
          "minorFire": invoke(invoke(get($luck, "hiddenStems"), "slice", <dynamic>[1]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "element") == "火"), () => callFn($isAuthority, <dynamic>[get($row, "tenGod")]));
            },
          ]),
          "metalAndWater": invoke($luckComponents, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(<dynamic>["庚", "辛", "壬", "癸"], "includes", <dynamic>[get($row, "stem")]);
            },
          ]),
          "soil": invoke($luckComponents, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(<dynamic>["戊", "己"], "includes", <dynamic>[get($row, "stem")]);
            },
          ]),
        }
      : absent);
  dynamic $gaoSoilReturns = (truth(maybeGet(maybeGet($gaoContext, "soil"), "length"))
      ? invoke(
          invoke($exposed, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == "甲");
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $wood = arg(argv, 0);
              return invoke(
                invoke(get($gaoContext, "soil"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $soil = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($wood, "stem"),
                      get($soil, "stem"),
                    ]);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $soil = arg(argv, 0);
                    return <String, dynamic>{
                      "wood": callFn($witness, <dynamic>[$wood]),
                      "soil": $soil,
                      "woodRoots": invoke(callFn($roots, <dynamic>[get($wood, "stem")]), "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "position") != "decadal");
                        },
                      ]),
                      "combinesMovingStem": both(
                        (get($soil, "kind") == "运干"),
                        () => invoke(
                          get(
                            callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                              invoke(
                                <dynamic>[
                                  callFn($witness, <dynamic>[$wood]),
                                  callFn($witness, <dynamic>[$luck]),
                                ],
                                "map",
                                <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $row = arg(argv, 0);
                                    return <String, dynamic>{
                                      "id": get($row, "position"),
                                      "pillar": get($row, "pillar"),
                                    };
                                  },
                                ],
                              ),
                            ]),
                            "pairs",
                          ),
                          "some",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return (get($row, "kind") == "天干五合");
                            },
                          ],
                        ),
                      ),
                    };
                  },
                ],
              );
            },
          ],
        )
      : <dynamic>[]);
  return <String, dynamic>{
    "profile": get(v99_bazi_zpqz_month_zpqzMonthPolicy, "profile"),
    "timeKnown": $timeKnown,
    ...fields($month),
    "natalPillars": invoke($native, "map", <dynamic>[$witness]),
    "natalPillarSequence": $natalPillarSequence,
    "monthMainQi": maybeGet($monthMainQi, "stem"),
    "monthMainQiGod": maybeGet($monthMainQi, "tenGod"),
    "mainQiJieCandidate": $mainQiJieCandidate,
    "monthLuJieCandidate": $monthLuJieCandidate,
    "wealthBridge": $wealthBridge,
    "wealthBridgeCandidate":
        (((!truth($monthLuJieCandidate) || !truth(get($monthPeers, "length"))) || !truth(get($luckWealth, "length")))
        ? false
        : callFn($seen, <dynamic>[(!!truth($wealthBridge))])),
    "nativeWealthBridgePaths": $nativeWealthBridgePaths,
    "hasNativeWealthBridge": relation(get($nativeWealthBridgePaths, "length"), ">", 0),
    "bladeWealthMatched": invoke($bladeWealthPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return relation(get(get($path, "rootPositions"), "length"), ">", 0);
      },
    ]),
    "bladeWealthPaths": $bladeWealthPaths,
    "bladeWealthExample": $bladeWealthExample,
    "bladeWealthBridgeSourceComparison": $bladeWealthBridgeSourceComparison,
    "bladeWealthSourceExcludesBridge": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[$bladeWealthBridgeSourceComparison])
        : absent),
    "bladeAuthorityPaths": $bladeAuthorityPaths,
    "hasBladeAuthorityWealth": relation(get($bladeWealthTargets, "length"), ">", 0),
    "hasRootedBladeAuthorityFromBranchWealth": $hasRootedBladeAuthorityFromBranchWealth,
    "hasBladeAuthorityFromSupportedStemWealth": $hasBladeAuthorityFromSupportedStemWealth,
    "bladeFourGrowthRootClashes": invoke($fourGrowthRootClashes, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke($bladeAuthorityPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return invoke(get($path, "authorityRoots"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return both(
                  get($root, "exactStem"),
                  () => invoke(get($pair, "members"), "includes", <dynamic>[get($root, "position")]),
                );
              },
            ]);
          },
        ]);
      },
    ]),
    "hasBladeKillerWithUnopposedBranchOutput": $hasBladeKillerWithUnopposedBranchOutput,
    "hasReviewedStrongBladeWealthPath": $hasReviewedStrongBladeWealthPath,
    "bladeKillerJoin": $bladeKillerJoin,
    "bladeAuthorityWealthOnlyJoinedKiller": (truth($timeKnown)
        ? callFn($onlyJoinedKiller, <dynamic>[$bladeWealthTargets])
        : absent),
    "bladeOutputOnlyJoinedKiller": (truth($timeKnown) ? callFn($onlyJoinedKiller, <dynamic>[$bladeTargets]) : absent),
    "bladeWealthSourceComparison": $bladeWealthSourceComparison,
    "bladeWealthSourceExcludesBenefit": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[
        either(
          either($bladeWealthSourceComparison, () => $bladeSealNamedNotStrong),
          () => maybeGet($bladeClearingSourceComparison, "wealth"),
        ),
      ]),
    ]),
    "hasBladeAuthoritySupport": invoke($bladeAuthorityPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either(
          relation(get(get($row, "movingPeer"), "length"), ">", 0),
          () => relation(get(get($row, "movingSeal"), "length"), ">", 0),
        );
      },
    ]),
    "bladePrintedSupport": $bladePrintedSupport,
    "bladePrintedSupportRoute": $bladePrintedSupportRoute,
    "bladeFoodReliefComparison": $bladeFoodReliefComparison,
    "bladeSupportStrongSource": (truth($timeKnown) ? $strongBladeSourceChart : absent),
    "bladeSupportDifferentRationale": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[
        either(
          either(
            either($bladeFoodReliefComparison, () => $strongBladeSourceChart),
            () => maybeGet($bladeClearingSourceComparison, "seal"),
          ),
          () => $bladeYueSourceComparison,
        ),
      ]),
    ]),
    "bladeYueSourceComparison": $bladeYueSourceComparison,
    "bladeQianlongSourceComparison": $bladeQianlongSourceComparison,
    "hasQianlongSourceBladeSupport": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[
        both(
          $bladeQianlongSourceComparison,
          () => either(
            get(get($bladeQianlongSourceComparison, "movingPeer"), "length"),
            () => get(get($bladeQianlongSourceComparison, "movingSeal"), "length"),
          ),
        ),
      ]),
    ]),
    "qianlongSourceBladeWealthNotSuitable": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[maybeGet(maybeGet($bladeQianlongSourceComparison, "movingWealth"), "length")]),
    ]),
    "authorityOutputPaths": $authorityOutputPaths,
    "bladeKillerNamedNotStrong": $bladeKillerNamedNotStrong,
    "bladeKillerSourceComparison": $bladeKillerSourceComparison,
    "hasPrintedBladeStageMonthClash": $hasPrintedBladeStageMonthClash,
    "bladeKillerJiaComparison": $bladeKillerJiaComparison,
    "bladeKillerMuOfficerComparison": $bladeKillerMuOfficerComparison,
    "bladeKillerSourceUsesOfficer": (truth($timeKnown) ? callFn(booleanFn, <dynamic>[$muBladeOfficer]) : absent),
    "bladeClearingSourceComparison": $bladeClearingSourceComparison,
    "bladeKillerSourceAllowsRestraint": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[maybeGet($bladeClearingSourceComparison, "output")]),
    ]),
    "hasBladeKillerOutput": invoke($authorityOutputPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "route") == "阳刃");
      },
    ]),
    "hasRootedBladeKillerUnderUnopposedOutput": $hasRootedBladeKillerUnderUnopposedOutput,
    "luOfficerSourceComparison": $luOfficerSourceComparison,
    "luOfficerSourceExcludesRisk": $luOfficerSourceExcludesRisk,
    "namedLuOfficerRisk": $namedLuOfficerRisk,
    "hasLuOfficerOutput": invoke($authorityOutputPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "route") == "建禄");
      },
    ]),
    "luJieAuthorityMatched": $luJieAuthorityMatched,
    "luJieAuthorityPaths": $luJieAuthorityPaths,
    "namedSealChecksFood": $namedSealChecksFood,
    "luJieOutputMatched": $luJieOutputMatched,
    "luJieOutputPaths": $luJieOutputPaths,
    "zhangOutputCaseEvidence": $zhangOutputCaseEvidence,
    "metalWaterOutputCaseEvidence": $metalWaterOutputCaseEvidence,
    "metalWaterSealRelief": $metalWaterSealRelief,
    "metalWaterSealReliefMatched": relation(get($metalWaterSealRelief, "length"), ">", 0),
    "monthHidesPeer": invoke(
      get(
        invoke($native, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return (get($p, "position") == "month");
          },
        ]),
        "hiddenStems",
      ),
      "some",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $h = arg(argv, 0);
          return (get($h, "tenGod") == "比肩");
        },
      ],
    ),
    "monthJieIdentityVerified": false,
    "fullPatternVerified": false,
    "godWitnesses": $godWitnesses,
    "hasOfficer": callFn($has, <dynamic>["正官"]),
    "hasKiller": callFn($has, <dynamic>["七杀"]),
    "hasOfficerOrKiller": callFn($any, <dynamic>[
      <dynamic>["正官", "七杀"],
    ]),
    "hasFoodHurt": callFn($any, <dynamic>[
      <dynamic>["食神", "伤官"],
    ]),
    "exposedOfficerAndKiller": callFn($seen, <dynamic>[$hasExposedAuthority]),
    "jiaYouMonth": $jiaYouMonth,
    "xinExposed": $xinExposed,
    "xinHidden": $xinHidden,
    "youOfficerRoutes": $youOfficerRoutes,
    "youOfficerContext": $youOfficerContext,
    "xinFirstExposureUnopposed": $xinFirstExposureUnopposed,
    "youOfficerUnopposedShenRoot": $youOfficerUnopposedShenRoot,
    "youOfficerDistinctMovingStem": $youOfficerDistinctMovingStem,
    "youOfficerRepeatedXinWithNatalGeng": $youOfficerRepeatedXinWithNatalGeng,
    "youOfficerRepeatedGengWithNatalXin": $youOfficerRepeatedGengWithNatalXin,
    "youOfficerNamedFirstXin": $youOfficerNamedFirstXin,
    "youOfficerSourceBenefitsMetal": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[
            either(
              either(
                either($taishouSeal, () => $xiaolianLuckRoot),
                () => maybeGet(maybeGet($xiaolianSourceMetalWater, "nativeFire"), "length"),
              ),
              () => $canzhengSourceOfficer,
            ),
          ])
        : absent),
    "youOfficerSourceExcludesNewClearExposure": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[$liSourceXinExposureComparison])
        : absent),
    "liuSourceOfficerStrong": (truth($timeKnown) ? callFn(booleanFn, <dynamic>[$liuSourceOfficerStrength]) : absent),
    "xinExposedPositions": invoke($xinExposedRows, "map", <dynamic>[$witness]),
    "xinHiddenPositions": $xinHiddenRows,
    "xinNewlyExposedByLuck": $xinNewlyExposedByLuck,
    "xinRoots": $xinRoots,
    "dayMasterRoots": callFn($roots, <dynamic>[get($month, "dayMaster")]),
    "luckPillar": $luckPillar,
    "luckStem": get($luck, "stem"),
    "luckBranch": get($luck, "branch"),
    "luckTenGod": get($luck, "tenGod"),
    "luckHiddenStems": get($luck, "hiddenStems"),
    "luckBranchMainQi": maybeGet($luckMainQi, "stem"),
    "luckBranchMainQiGod": maybeGet($luckMainQi, "tenGod"),
    "luckFireStem": (get($luck, "stemElement") == "火"),
    "luckFireBranch": invoke("巳午", "includes", <dynamic>[get($luck, "branch")]),
    "fireMovementCandidate": either(
      (get($luck, "stemElement") == "火"),
      () => invoke("巳午", "includes", <dynamic>[get($luck, "branch")]),
    ),
    "nativeFireWitnesses": $nativeFireWitnesses,
    "fireAbsent": $fireAbsent,
    "natalZiShen": $natalZiShen,
    "hasZiShen": $hasZiShen,
    "gaoSameColumns": $gaoSameColumns,
    "gaoContext": $gaoContext,
    "gaoSoilReturns": $gaoSoilReturns,
    "hasGaoFireAuthority": callFn(booleanFn, <dynamic>[maybeGet(maybeGet($gaoContext, "fireAuthority"), "length")]),
    "gaoPrintedColumns": <dynamic>[...valuesOf(v99_bazi_zpqz_month_zpqzGaoColumns)],
    "gaoFireCommentConflict": true,
    "strengthVerified": false,
    "transformationVerified": false,
  };
  return absent;
}
