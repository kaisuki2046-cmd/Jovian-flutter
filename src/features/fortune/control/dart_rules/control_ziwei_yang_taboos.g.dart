// GENERATED from src/features/fortune/control/ziwei-yang-taboos.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v103_ziwei_yang_taboos_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v103_ziwei_yang_taboos_mod = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  return remainder(plus(remainder($n, 12), 12), 12);
};
dynamic v103_ziwei_yang_taboos_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v103_ziwei_yang_taboos_natalPalaceNames = <dynamic>[
  "命宫",
  "兄弟",
  "夫妻",
  "子女",
  "财帛",
  "疾厄",
  "迁移",
  "仆役",
  "官禄",
  "田宅",
  "福德",
  "父母",
];
dynamic v103_ziwei_yang_taboos_relation = (dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  dynamic $distance = callFn(v103_ziwei_yang_taboos_mod, <dynamic>[
    (invoke(v103_ziwei_yang_taboos_branches, "indexOf", <dynamic>[$to]) -
        invoke(v103_ziwei_yang_taboos_branches, "indexOf", <dynamic>[$from])),
  ]);
  return (truth(($distance == 0))
      ? "守"
      : (truth(($distance == 6))
            ? "冲"
            : (truth(invoke(<dynamic>[4, 8], "includes", <dynamic>[$distance]))
                  ? "三合"
                  : (truth(invoke(<dynamic>[1, 11], "includes", <dynamic>[$distance])) ? "邻宫" : "其他"))));
  return absent;
};
dynamic v103_ziwei_yang_taboos_all = (dynamic self, List argv) {
  dynamic $states = arg(argv, 0);
  return (truth(invoke($states, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($states, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v103_ziwei_yang_taboos_any = (dynamic self, List argv) {
  dynamic $states = arg(argv, 0);
  return (truth(invoke($states, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($states, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v103_ziwei_yang_taboos_quanshuYangTabooPolicy = <String, dynamic>{
  "profile": "quanshu-yang-strength-birth-taboo-v1",
  "yang": "source-birth-stem-placement-and-explicit-volume2-tomb-and-fallen-seats",
  "activeLimits": "same-fragment-net-opposition-and-fallen-yang-with-a-separate-named-co-occupant",
  "guardSupport": "actual-yang-guard-with-separate-tomb-birth-tomb-life-and-named-helpers",
  "mingXingAn": "quanshu-nanyangtang-yang-jumen-limit-v1",
  "fallenYangJi": "source-birth-stem-ji-at-fallen-yang-with-actual-limit-guard-or-opposition",
  "fallenYangLimitProof": "quanshu-fallen-yang-verified-limit-witnesses-v1",
  "repeatedYang": "source-year-stem-yang-and-natal-yang-cooccupied-by-tai-sui-and-an-actual-limit",
  "netWeakLife": "all-verified-life-palace-major-stars-explicitly-fallen-in-volume-three",
  "netIdleLife": "edition-specific-idle-or-fallen-life-majors-without-stronger-volume-three-grades",
  "printedTaboo": "named-natal-support-three-separate-sha-seats-and-a-printed-birth-taboo-witness",
  "natalTabooHelp": "seated-luminaries-source-lucun-and-source-birth-stem-lu-quan-ke-at-life-body-or-career",
  "namedTaboo": "printed-native-stars-guard-active-annual-or-limit-seats-with-tomb-qualification-and-three-sha-layers",
  "weakLimits": "archive-table-weak-palace-or-source-fallen-major-with-separately-supported-strong-palace",
  "weakLimitPlacement": "quanshu-weak-limit-actual-seats-and-star-layers-v1",
  "weakLimitNatalPalaceNameProof": "quanshu-natal-palace-name-order-v1",
  "strongDignity": "explicit-volume3-temple-or-prosperous-support-with-real-life-palace-contact",
  "majors": "unique-compatible-archive-source-volume3-cells-not-whole-chart-strength",
  "strength": "volume2-male-female-palace-name-tables-kept-separate-not-person-classification",
  "taboo": "volume3-twelve-birth-branches-prose-verse-and-contact-gaps-separated",
  "interpretation": "four-tomb-birth-branch-is-candidate-only-no-automatic-rescue-or-disaster",
  "calendar": "native-lunar-new-year-and-civil-midnight",
};
dynamic v103_ziwei_yang_taboos_quanshuBirthTabooCandidates(dynamic self, List argv) {
  dynamic $birthBranch = arg(argv, 0);
  if ((truth((get($birthBranch, "length") != 1)) ||
      !truth(invoke(v103_ziwei_yang_taboos_branches, "includes", <dynamic>[$birthBranch])))) {
    throw construct(errorFn, <dynamic>["Invalid source taboo birth branch"]);
  }
  dynamic $tables = <String, dynamic>{
    "子": <String, dynamic>{
      "prose": "寅申",
      "verse": "寅申",
      "annual": "",
      "pairs": <dynamic>["子午"],
      "stars": <dynamic>[],
    },
    "丑": <String, dynamic>{
      "prose": "丑午",
      "verse": "丑午",
      "annual": "",
      "pairs": <dynamic>[],
      "stars": <dynamic>["七杀"],
    },
    "寅": <String, dynamic>{
      "prose": "巳亥",
      "verse": "巳亥",
      "annual": "",
      "pairs": <dynamic>["卯酉", "寅申"],
      "stars": <dynamic>[],
    },
    "卯": <String, dynamic>{
      "prose": "巳亥",
      "verse": "巳亥",
      "annual": "",
      "pairs": <dynamic>["卯酉", "寅申"],
      "stars": <dynamic>[],
    },
    "辰": <String, dynamic>{
      "prose": "辰戌",
      "verse": "辰",
      "annual": "辰",
      "limit": "辰戌",
      "pairs": <dynamic>[],
      "stars": <dynamic>[],
    },
    "巳": <String, dynamic>{
      "prose": "巳",
      "verse": "巳",
      "annual": "巳",
      "limit": "巳",
      "pairs": <dynamic>[],
      "stars": <dynamic>[],
    },
    "午": <String, dynamic>{
      "prose": "丑午",
      "verse": "丑午",
      "annual": "",
      "pairs": <dynamic>[],
      "stars": <dynamic>["七杀"],
    },
    "未": <String, dynamic>{
      "prose": "酉戌",
      "verse": "亥酉",
      "annual": "",
      "pairs": <dynamic>[],
      "stars": <dynamic>["擎羊"],
      "tombYang": true,
    },
    "申": <String, dynamic>{
      "prose": "",
      "verse": "",
      "annual": "寅",
      "pairs": <dynamic>[],
      "stars": <dynamic>["铃星", "火星"],
    },
    "酉": <String, dynamic>{
      "prose": "卯",
      "verse": "",
      "annual": "卯",
      "limit": "卯",
      "pairs": <dynamic>[],
      "stars": <dynamic>["擎羊", "陀罗"],
    },
    "戌": <String, dynamic>{
      "prose": "戌辰",
      "verse": "巳",
      "annual": "",
      "limit": "戌辰",
      "pairs": <dynamic>["辰戌"],
      "stars": <dynamic>["擎羊", "陀罗"],
    },
    "亥": <String, dynamic>{
      "prose": "",
      "verse": "巳",
      "annual": "",
      "pairs": <dynamic>[],
      "stars": <dynamic>["擎羊", "陀罗"],
    },
  };
  dynamic $row = get($tables, keyOf($birthBranch));
  return <String, dynamic>{
    "birthBranch": $birthBranch,
    "proseBranches": <dynamic>[...valuesOf(get($row, "prose"))],
    "verseBranches": <dynamic>[...valuesOf(get($row, "verse"))],
    "explicitAnnualBranches": <dynamic>[...valuesOf(get($row, "annual"))],
    "explicitLimitBranches": <dynamic>[...valuesOf(fallback(get($row, "limit"), () => ""))],
    "oppositionPairs": invoke(get($row, "pairs"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <dynamic>[...valuesOf($pair)];
      },
    ]),
    "namedStars": get($row, "stars"),
    "requiresTombYang": (get($row, "tombYang") == true),
    "weiProseVerseConflict": ($birthBranch == "未"),
    "completeTabooDefinitionVerified": false,
  };
  return absent;
}

dynamic v103_ziwei_yang_taboos_quanshuPalaceNameGroups(dynamic self, List argv) {
  dynamic $name = arg(argv, 0);
  dynamic $maleStrong = <dynamic>["财帛", "官禄", "福德", "迁移", "田宅"];
  dynamic $maleWeak = <dynamic>["子女", "仆役", "兄弟", "父母"];
  dynamic $femaleStrong = <dynamic>["夫妻", "子女", "财帛", "田宅", "福德"];
  if (!truth(invoke(v103_ziwei_yang_taboos_natalPalaceNames, "includes", <dynamic>[$name]))) {
    throw construct(errorFn, <dynamic>["Invalid compatible palace name"]);
  }
  return <String, dynamic>{
    "name": $name,
    "maleTable": (truth(invoke($maleStrong, "includes", <dynamic>[$name]))
        ? "强宫"
        : (truth(invoke($maleWeak, "includes", <dynamic>[$name])) ? "弱宫" : absent)),
    "femaleTable": (truth(invoke($femaleStrong, "includes", <dynamic>[$name])) ? "强宫" : "弱宫"),
  };
  return absent;
}

dynamic v103_ziwei_yang_taboos_quanshuYangTabooCondition(dynamic self, List argv) {
  dynamic $args = argv.skip(0).toList();
  final temp1 = valuesOf($args).toList();
  dynamic $natal = arg(temp1, 0);
  dynamic $palaceIndex = arg(temp1, 1);
  dynamic $annualIndex = arg(temp1, 2);
  dynamic $lunarYear = arg(temp1, 3);
  dynamic $scope = arg(temp1, 4);
  dynamic $decadalIndex = arg(temp1, 5);
  dynamic $minorIndex = arg(temp1, 6);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $focus = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $palaceIndex);
    },
  ]);
  dynamic $annual = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $annualIndex);
    },
  ]);
  dynamic $decadal = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $decadalIndex);
    },
  ]);
  dynamic $minor = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "index") == $minorIndex);
    },
  ]);
  if (((((((((truth((get($basis, "status") != "ready")) || !truth($focus)) || !truth($annual)) ||
                          !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear]))) ||
                      truth(relation($lunarYear, "<", 1))) ||
                  truth(relation($lunarYear, ">", 9998))) ||
              truth(relation(get($basis, "birthYear"), "<", 1))) ||
          truth(relation(get($basis, "birthYear"), ">", $lunarYear))) ||
      !truth(invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[$scope])))) {
    return <String, dynamic>{"ready": false, "reason": "unavailable_yang_taboo_basis"};
  }
  dynamic $birthYearBranch = get(
    v103_ziwei_yang_taboos_branches,
    keyOf(callFn(v103_ziwei_yang_taboos_mod, <dynamic>[(get($basis, "birthYear") - 4)])),
  );
  dynamic $annualBranch = get(
    v103_ziwei_yang_taboos_branches,
    keyOf(callFn(v103_ziwei_yang_taboos_mod, <dynamic>[($lunarYear - 4)])),
  );
  if (((((((truth((get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) != $birthYearBranch)) ||
                          truth((get($annual, "earthlyBranch") != $annualBranch))) ||
                      (truth(($decadalIndex != absent)) && !truth($decadal))) ||
                  (truth(($minorIndex != absent)) && !truth($minor))) ||
              (truth(($scope == "yearly")) && truth(($palaceIndex != $annualIndex)))) ||
          (truth(($scope == "decadal")) && truth(($palaceIndex != $decadalIndex)))) ||
      (truth(($scope == "minor")) && truth(($palaceIndex != $minorIndex))))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_yang_taboo_geometry"};
  }
  dynamic $native = callFn(v40_ziwei_body_limits_readQuanshuBodyNatal, <dynamic>[$natal]);
  dynamic $support = callFn(v35_ziwei_source_support_readQuanshuSupportNatal, <dynamic>[$natal]);
  dynamic $firebell = callFn(v41_ziwei_firebell_quanshuFireBellCondition, <dynamic>[...valuesOf($args)]);
  dynamic $at = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "focusRelation": callFn(v103_ziwei_yang_taboos_relation, <dynamic>[get($focus, "earthlyBranch"), $branch]),
      "lifeRelation": callFn(v103_ziwei_yang_taboos_relation, <dynamic>[get($basis, "lifeBranch"), $branch]),
      "bodyRelation": (truth(get($native, "ready"))
          ? callFn(v103_ziwei_yang_taboos_relation, <dynamic>[get($native, "bodyBranch"), $branch])
          : absent),
    };
  };
  dynamic $gradeRows = (truth(get($native, "ready"))
      ? invoke(get($native, "mainPositions"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[get($row, "star"), get($row, "branch")]),
              ...fields(callFn($at, <dynamic>[get($row, "branch")])),
            };
          },
        ])
      : absent);
  dynamic $lifeMajorStars = maybeInvoke($gradeRows, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "lifeRelation") == "守");
    },
  ]);
  dynamic $lifeMajorGradeState = (!truth($lifeMajorStars)
      ? "unverified"
      : (!truth(get($lifeMajorStars, "length"))
            ? "empty"
            : (truth(
                    invoke($lifeMajorStars, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "grade") == absent);
                      },
                    ]),
                  )
                  ? "unverified"
                  : (truth(
                          invoke($lifeMajorStars, "every", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return (get($row, "grade") == "陷");
                            },
                          ]),
                        )
                        ? "all-fallen"
                        : "other-grades"))));
  dynamic $lifeMajorIdleEvidence = maybeInvoke($lifeMajorStars, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $star = get(temp2, "star");
      dynamic $branch = get(temp2, "branch");
      dynamic $grade = get(temp2, "grade");
      return <String, dynamic>{
        "star": $star,
        "branch": $branch,
        "grade": $grade,
        ...fields(callFn(v30_ziwei_quanshu_quanshuIdlePalace, <dynamic>[$star, $branch])),
      };
    },
  ]);
  dynamic $idleLifeCandidate = (dynamic self, List argv) {
    dynamic $edition = arg(argv, 0);
    if (!truth($lifeMajorIdleEvidence)) {
      return absent;
    }
    dynamic $idleOnly = invoke($lifeMajorIdleEvidence, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return ((truth((get($row, "grade") == absent)) || truth((get($row, "grade") == "平")))
            ? get($row, keyOf($edition))
            : false);
      },
    ]);
    return callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        callFn(v103_ziwei_yang_taboos_any, <dynamic>[$idleOnly]),
        ...valuesOf(
          invoke($lifeMajorIdleEvidence, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              dynamic $i = arg(argv, 1);
              return (truth((get($row, "grade") == "陷")) ? true : get($idleOnly, keyOf($i)));
            },
          ]),
        ),
      ],
    ]);
    return absent;
  };
  dynamic $taboo = callFn(v103_ziwei_yang_taboos_quanshuBirthTabooCandidates, <dynamic>[$birthYearBranch]);
  dynamic $yangBranch = get($basis, "qingyangBranch");
  dynamic $yangAtTomb = invoke("辰戌丑未", "includes", <dynamic>[$yangBranch]);
  dynamic $birthBranchInTombsCandidate = invoke("辰戌丑未", "includes", <dynamic>[$birthYearBranch]);
  dynamic $yangFallen = invoke("子午卯酉", "includes", <dynamic>[$yangBranch]);
  dynamic $scopeRelations = invoke(
    <dynamic>[
      <String, dynamic>{"scope": "yearly", "palace": $annual},
      <String, dynamic>{"scope": "decadal", "palace": $decadal},
      <String, dynamic>{"scope": "minor", "palace": $minor},
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth(get($row, "palace"))
            ? <dynamic>[
                <String, dynamic>{
                  "scope": get($row, "scope"),
                  "branch": get(get($row, "palace"), "earthlyBranch"),
                  "natalName": get(get($row, "palace"), "name"),
                  ...fields(callFn($at, <dynamic>[get(get($row, "palace"), "earthlyBranch")])),
                  "yangRelation": callFn(v103_ziwei_yang_taboos_relation, <dynamic>[
                    get(get($row, "palace"), "earthlyBranch"),
                    $yangBranch,
                  ]),
                  "proseCandidate": invoke(get($taboo, "proseBranches"), "includes", <dynamic>[
                    get(get($row, "palace"), "earthlyBranch"),
                  ]),
                  "verseCandidate": invoke(get($taboo, "verseBranches"), "includes", <dynamic>[
                    get(get($row, "palace"), "earthlyBranch"),
                  ]),
                  "explicitAnnualCandidate": (truth((get($row, "scope") == "yearly"))
                      ? invoke(get($taboo, "explicitAnnualBranches"), "includes", <dynamic>[
                          get(get($row, "palace"), "earthlyBranch"),
                        ])
                      : absent),
                  "explicitLimitCandidate": (truth((get($row, "scope") == "yearly"))
                      ? absent
                      : invoke(get($taboo, "explicitLimitBranches"), "includes", <dynamic>[
                          get(get($row, "palace"), "earthlyBranch"),
                        ])),
                },
              ]
            : <dynamic>[]);
      },
    ],
  );
  dynamic $scopePairCandidates = invoke($scopeRelations, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return invoke(invoke($scopeRelations, "slice", <dynamic>[plus($i, 1)]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $second = arg(argv, 0);
          return <String, dynamic>{
            "firstScope": get($first, "scope"),
            "secondScope": get($second, "scope"),
            "firstBranch": get($first, "branch"),
            "secondBranch": get($second, "branch"),
            "opposite":
                (callFn(v103_ziwei_yang_taboos_relation, <dynamic>[get($first, "branch"), get($second, "branch")]) ==
                "冲"),
            "printedPairCandidate": invoke(get($taboo, "oppositionPairs"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  both(
                    invoke($pair, "includes", <dynamic>[get($first, "branch")]),
                    () => invoke($pair, "includes", <dynamic>[get($second, "branch")]),
                  ),
                  () => (get($first, "branch") != get($second, "branch")),
                );
              },
            ]),
          };
        },
      ]);
    },
  ]);
  dynamic $listedStars = invoke(
    invoke(
      <dynamic>[
        <String, dynamic>{"star": "擎羊", "branch": $yangBranch, "coordinateBasis": "source"},
        <String, dynamic>{"star": "陀罗", "branch": get($basis, "tuoluoBranch"), "coordinateBasis": "source"},
        ...valuesOf(
          fallback(
            maybeInvoke(
              maybeInvoke($gradeRows, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "star") == "七杀");
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <String, dynamic>{
                    "star": get($row, "star"),
                    "branch": get($row, "branch"),
                    "coordinateBasis": "compatible-major",
                  };
                },
              ],
            ),
            () => <dynamic>[],
          ),
        ),
        ...valuesOf(
          (truth(get($firebell, "ready"))
              ? invoke(get($firebell, "archivedFireBell"), "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return <String, dynamic>{...fields($row), "coordinateBasis": "product-hour"};
                  },
                ])
              : <dynamic>[]),
        ),
      ],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($taboo, "namedStars"), "includes", <dynamic>[get($row, "star")]);
        },
      ],
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          ...fields(callFn($at, <dynamic>[get($row, "branch")])),
        };
      },
    ],
  );
  dynamic $groups = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    try {
      return callFn(v103_ziwei_yang_taboos_quanshuPalaceNameGroups, <dynamic>[$name]);
    } catch (caughtError, caughtStack) {
      traceFailure(caughtError, caughtStack);
      {
        return absent;
      }
    }
    return absent;
  };
  dynamic $supportPositions = (truth(get($support, "ready"))
      ? invoke(
          invoke(get($support, "sourcePositions"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(
                <dynamic>["紫微", "天府", "文昌", "文曲", "左辅", "右弼", "魁钺组"],
                "includes",
                <dynamic>[get($row, "star")],
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                ...fields($row),
                ...fields(callFn($at, <dynamic>[get($row, "branch")])),
              };
            },
          ],
        )
      : absent);
  dynamic $yearlyEncounters = (dynamic self, List argv) {
    dynamic $decadalRelation = (truth($decadal)
        ? callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$yangBranch, get($decadal, "earthlyBranch")])
        : absent);
    dynamic $minorRelation = (truth($minor)
        ? callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$yangBranch, get($minor, "earthlyBranch")])
        : absent);
    dynamic $equals = (dynamic self, List argv) {
      dynamic $actual = arg(argv, 0);
      dynamic $expected = arg(argv, 1);
      return (truth(($actual == absent)) ? absent : ($actual == $expected));
    };
    dynamic $net = invoke("辰戌", "includes", <dynamic>[$yangBranch]);
    dynamic $limitOpposed = callFn(v103_ziwei_yang_taboos_any, <dynamic>[
      <dynamic>[
        callFn($equals, <dynamic>[$decadalRelation, "冲"]),
        callFn($equals, <dynamic>[$minorRelation, "冲"]),
      ],
    ]);
    dynamic $netOpposedLimit = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[$net, $limitOpposed],
    ]);
    dynamic $decadalGuard = callFn($equals, <dynamic>[$decadalRelation, "守"]);
    dynamic $minorGuard = callFn($equals, <dynamic>[$minorRelation, "守"]);
    dynamic $limitGuard = callFn(v103_ziwei_yang_taboos_any, <dynamic>[
      <dynamic>[$decadalGuard, $minorGuard],
    ]);
    dynamic $yangZiChangFuContacts = invoke(
      <dynamic>["紫微", "文昌", "天府"],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          dynamic $branch = maybeGet(
            maybeInvoke($supportPositions, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "star") == $star);
              },
            ]),
            "branch",
          );
          return <String, dynamic>{
            "star": $star,
            "branch": $branch,
            "relation": (truth($branch)
                ? callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$yangBranch, $branch])
                : absent),
          };
          return absent;
        },
      ],
    );
    dynamic $namedGuardSupport = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      invoke($yangZiChangFuContacts, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (truth((get($row, "relation") == absent))
              ? absent
              : invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[get($row, "relation")]));
        },
      ]),
    ]);
    dynamic $voids = callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal]);
    dynamic $positions = <dynamic>[
      <String, dynamic>{"star": "陀罗", "branch": get($basis, "tuoluoBranch")},
      ...valuesOf(
        invoke(
          <dynamic>["火星", "铃星"],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return <String, dynamic>{
                "star": plus("归档", $star),
                "branch": (truth(get($firebell, "ready"))
                    ? maybeGet(
                        invoke(get($firebell, "archivedFireBell"), "find", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "star") == $star);
                          },
                        ]),
                        "branch",
                      )
                    : absent),
              };
            },
          ],
        ),
      ),
      <String, dynamic>{"star": "古天空", "branch": (truth(get($voids, "ready")) ? get($voids, "skyBranch") : absent)},
      <String, dynamic>{"star": "地劫", "branch": (truth(get($voids, "ready")) ? get($voids, "robberyBranch") : absent)},
    ];
    dynamic $additionalSha = invoke($positions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": (truth(get($row, "branch"))
              ? callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$yangBranch, get($row, "branch")])
              : absent),
        };
      },
    ]);
    dynamic $fallenWithSha = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        $yangFallen,
        callFn(v103_ziwei_yang_taboos_any, <dynamic>[
          invoke($additionalSha, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($equals, <dynamic>[get($row, "relation"), "守"]);
            },
          ]),
        ]),
      ],
    ]);
    dynamic $mingFireBell = get(
      callFn(v31_ziwei_firebell_positions_quanshuFireBellAnchors, <dynamic>[$birthYearBranch]),
      "engineNamedAnchors",
    );
    dynamic $fallenYangMingFixedSha = invoke($mingFireBell, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$yangBranch, get($row, "branch")]),
        };
      },
    ]);
    dynamic $fallenWithMingFixedSha = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        $yangFallen,
        callFn(v103_ziwei_yang_taboos_any, <dynamic>[
          invoke($fallenYangMingFixedSha, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn($equals, <dynamic>[get($row, "relation"), "守"]);
            },
          ]),
        ]),
      ],
    ]);
    dynamic $career = invoke(get($natal, "palaces"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "name") == "官禄");
      },
    ]);
    dynamic $supportSeats = <dynamic>[
      <String, dynamic>{"label": "命宫", "branch": get($basis, "lifeBranch")},
      <String, dynamic>{"label": "身宫", "branch": (truth(get($native, "ready")) ? get($native, "bodyBranch") : absent)},
      <String, dynamic>{
        "label": "官禄",
        "branch": (truth((get($career, "length") == 1)) ? get(get($career, keyOf(0)), "earthlyBranch") : absent),
      },
    ];
    dynamic $helpersAtSeats = (dynamic self, List argv) {
      dynamic $rows = arg(argv, 0);
      return invoke($rows, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          if (!truth(get($row, "branch"))) {
            return <dynamic>[];
          }
          dynamic $labels = invoke(
            invoke($supportSeats, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $seat = arg(argv, 0);
                return (get($seat, "branch") == get($row, "branch"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $seat = arg(argv, 0);
                return get($seat, "label");
              },
            ],
          );
          return (truth(get($labels, "length"))
              ? <dynamic>[
                  <String, dynamic>{...fields($row), "branch": get($row, "branch"), "labels": $labels},
                ]
              : <dynamic>[]);
          return absent;
        },
      ]);
    };
    dynamic $natalHelpers = both(
      $supportPositions,
      () => callFn($helpersAtSeats, <dynamic>[
        invoke($supportPositions, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp3 = arg(argv, 0);
            dynamic $star = get(temp3, "star");
            dynamic $branch = get(temp3, "branch");
            return <String, dynamic>{"star": $star, "branch": $branch};
          },
        ]),
      ]),
    );
    dynamic $majorPosition = (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return maybeGet(
        maybeInvoke($gradeRows, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == $star);
          },
        ]),
        "branch",
      );
    };
    dynamic $natalTransforms = callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[get($basis, "birthStem")]);
    dynamic $transformPosition = (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return fallback(
        callFn($majorPosition, <dynamic>[$star]),
        () => maybeGet(
          maybeInvoke($supportPositions, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "star") == $star);
            },
          ]),
          "branch",
        ),
      );
    };
    final temp4 = get($natalTransforms, keyOf(3));
    dynamic $jiStar = get(temp4, "star");
    dynamic $jiBranch = callFn($transformPosition, <dynamic>[$jiStar]);
    dynamic $fallenYangNatalJi = <String, dynamic>{
      "stem": get($basis, "birthStem"),
      "star": $jiStar,
      "branch": $jiBranch,
      "relation": (truth($jiBranch)
          ? callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$yangBranch, $jiBranch])
          : absent),
    };
    dynamic $sourceMinor = callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
      $birthYearBranch,
      get($natal, "gender"),
      plus(($lunarYear - get($basis, "birthYear")), 1),
    ]);
    dynamic $verifiedMinor =
        ((truth($sourceMinor) && truth((maybeGet($minor, "earthlyBranch") == get($sourceMinor, "branch"))))
        ? true
        : absent);
    dynamic $verifiedMinorPalace = (truth(($verifiedMinor == true)) ? $minor : absent);
    dynamic $verifiedMinorRelation = (truth(($verifiedMinor == true)) ? $minorRelation : absent);
    dynamic $sourceDecadal = callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
      $natal,
      $basis,
      $decadal,
      $lunarYear,
    ]);
    dynamic $verifiedDecadalBranch = (truth((maybeGet($sourceDecadal, "verified") == true))
        ? get($sourceDecadal, "branch")
        : absent);
    dynamic $verifiedDecadalRelation = (truth($verifiedDecadalBranch) ? $decadalRelation : absent);
    dynamic $verifiedDecadalGuard = callFn($equals, <dynamic>[$verifiedDecadalRelation, "守"]);
    dynamic $verifiedMinorGuard = callFn($equals, <dynamic>[$verifiedMinorRelation, "守"]);
    dynamic $verifiedDecadalOpposed = callFn($equals, <dynamic>[$verifiedDecadalRelation, "冲"]);
    dynamic $verifiedMinorOpposed = callFn($equals, <dynamic>[$verifiedMinorRelation, "冲"]);
    dynamic $limitGuardAndOpposition = callFn(v103_ziwei_yang_taboos_any, <dynamic>[
      <dynamic>[
        callFn(v103_ziwei_yang_taboos_all, <dynamic>[
          <dynamic>[$verifiedDecadalGuard, $verifiedMinorOpposed],
        ]),
        callFn(v103_ziwei_yang_taboos_all, <dynamic>[
          <dynamic>[$verifiedDecadalOpposed, $verifiedMinorGuard],
        ]),
      ],
    ]);
    dynamic $verifiedLimitGuard = callFn(v103_ziwei_yang_taboos_any, <dynamic>[
      <dynamic>[$verifiedDecadalGuard, $verifiedMinorGuard],
    ]);
    dynamic $verifiedLimitOpposed = callFn(v103_ziwei_yang_taboos_any, <dynamic>[
      <dynamic>[$verifiedDecadalOpposed, $verifiedMinorOpposed],
    ]);
    dynamic $natalYangLayerVerified =
        (truth(
          maybeInvoke(
            maybeGet(
              invoke(get($natal, "palaces"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "earthlyBranch") == $yangBranch);
                },
              ]),
              "minorStars",
            ),
            "some",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "name") == "擎羊");
              },
            ],
          ),
        )
        ? true
        : absent);
    dynamic $mingBellSameSeat = invoke($fallenYangMingFixedSha, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "铃星");
      },
    ]);
    dynamic $fallenYangMingBellDoubleGuardCandidate = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        $yangFallen,
        $natalYangLayerVerified,
        callFn($equals, <dynamic>[maybeGet($mingBellSameSeat, "relation"), "守"]),
        $verifiedDecadalGuard,
        $verifiedMinorGuard,
      ],
    ]);
    dynamic $verifiedMajors = ((truth($yangFallen) && truth(($verifiedLimitGuard != false)))
        ? callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[$majorPosition])
        : absent);
    dynamic $tianfu = maybeInvoke($verifiedMajors, "get", <dynamic>["天府"]);
    dynamic $jumenBranch = maybeInvoke($verifiedMajors, "get", <dynamic>["巨门"]);
    dynamic $fallenYangMingJumenGuardCandidate = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        $yangFallen,
        $verifiedLimitGuard,
        (truth(($jumenBranch == absent)) ? absent : ($jumenBranch == $yangBranch)),
      ],
    ]);
    dynamic $fallenYangMingJumenWitness = (truth(($fallenYangMingJumenGuardCandidate == true))
        ? <String, dynamic>{
            "yangBranch": $yangBranch,
            "jumenBranch": $jumenBranch,
            "tianfuBranch": $tianfu,
            "guardScopes": <dynamic>[
              ...valuesOf((truth(($verifiedDecadalGuard == true)) ? <dynamic>["decadal"] : <dynamic>[])),
              ...valuesOf((truth(($verifiedMinorGuard == true)) ? <dynamic>["minor"] : <dynamic>[])),
            ],
          }
        : absent);
    dynamic $jielanFireBranch = (truth(get($firebell, "ready"))
        ? maybeGet(
            invoke(get($firebell, "jielanFireBell"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "star") == "火星");
              },
            ]),
            "branch",
          )
        : absent);
    dynamic $jielanFireRelation = (truth($jielanFireBranch)
        ? callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$yangBranch, $jielanFireBranch])
        : absent);
    dynamic $sourceVoidContacts = invoke($additionalSha, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either((get($row, "star") == "古天空"), () => (get($row, "star") == "地劫"));
      },
    ]);
    dynamic $fallenYangJielanFireJiCandidate = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        (get($basis, "birthStem") == "甲"),
        invoke("卯酉", "includes", <dynamic>[$yangBranch]),
        $limitGuardAndOpposition,
        callFn($equals, <dynamic>[$jielanFireRelation, "冲"]),
        callFn($equals, <dynamic>[get($fallenYangNatalJi, "relation"), "冲"]),
        ...valuesOf(
          invoke($sourceVoidContacts, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (truth((get($row, "relation") == absent))
                  ? absent
                  : invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[get($row, "relation")]));
            },
          ]),
        ),
      ],
    ]);
    dynamic $fallenYangJielanFireJiWitness = (truth(($fallenYangJielanFireJiCandidate == true))
        ? <String, dynamic>{
            "yangBranch": $yangBranch,
            "decadalBranch": maybeGet($decadal, "earthlyBranch"),
            "minorBranch": maybeGet($minor, "earthlyBranch"),
            "fire": <String, dynamic>{"star": "火星", "branch": $jielanFireBranch, "relation": $jielanFireRelation},
            "taboo": $fallenYangNatalJi,
            "voids": $sourceVoidContacts,
          }
        : absent);
    dynamic $annualStem = get(
      v103_ziwei_yang_taboos_stems,
      keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10)),
    );
    dynamic $annualYangBranch = get(
      callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]),
      "qingyangBranch",
    );
    dynamic $fallenYangAnnualYang = <String, dynamic>{
      "stem": $annualStem,
      "branch": $annualYangBranch,
      "relation": callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$yangBranch, $annualYangBranch]),
      "atTaiSui": ($annualYangBranch == $annualBranch),
    };
    dynamic $additionalPositions = <dynamic>[
      ...valuesOf(
        invoke(
          <dynamic>["太阳", "太阴"],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return <String, dynamic>{
                "star": $star,
                "branch": callFn($majorPosition, <dynamic>[$star]),
              };
            },
          ],
        ),
      ),
      <String, dynamic>{"star": "禄存", "branch": get($basis, "lucunBranch")},
      ...valuesOf(
        invoke(
          invoke($natalTransforms, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") != "忌");
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $star = get(temp5, "star");
              dynamic $kind = get(temp5, "kind");
              return <String, dynamic>{
                "star": $star,
                "transformation": $kind,
                "branch": callFn($transformPosition, <dynamic>[$star]),
              };
            },
          ],
        ),
      ),
    ];
    dynamic $natalAdditionalHelpers = callFn($helpersAtSeats, <dynamic>[$additionalPositions]);
    dynamic $shaPositions = <dynamic>[
      <String, dynamic>{"star": "本命擎羊", "branch": $yangBranch},
      ...valuesOf($positions),
    ];
    dynamic $shaAtScopes = (dynamic self, List argv) {
      dynamic $named = arg(argv, 0);
      return invoke(
        <dynamic>[
          <dynamic>["yearly", $annualBranch],
          <dynamic>["decadal", $verifiedDecadalBranch],
          <dynamic>["minor", maybeGet($verifiedMinorPalace, "earthlyBranch")],
        ],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            final temp6 = valuesOf(arg(argv, 0)).toList();
            dynamic $limitScope = arg(temp6, 0);
            dynamic $branch = arg(temp6, 1);
            return <String, dynamic>{
              "scope": $limitScope,
              "branch": $branch,
              "stars": (truth($branch)
                  ? invoke(
                      invoke($named, "filter", <dynamic>[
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
                    )
                  : <dynamic>[]),
              "present": callFn(v103_ziwei_yang_taboos_any, <dynamic>[
                invoke($named, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return ((truth($branch) && truth(get($row, "branch"))) ? (get($row, "branch") == $branch) : absent);
                  },
                ]),
              ]),
            };
          },
        ],
      );
    };
    dynamic $yearSha = callFn($shaAtScopes, <dynamic>[$shaPositions]);
    dynamic $verifiedScope = (dynamic self, List argv) {
      dynamic $scope = arg(argv, 0);
      return either(
        ($scope == "yearly"),
        () => (truth(($scope == "decadal")) ? ($verifiedDecadalBranch != absent) : ($verifiedMinor == true)),
      );
    };
    dynamic $matchingTabooSeats = invoke($scopeRelations, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          callFn($verifiedScope, <dynamic>[get($row, "scope")]),
          () => either(
            either(
              both(get($row, "proseCandidate"), () => get($row, "verseCandidate")),
              () => (get($row, "explicitAnnualCandidate") == true),
            ),
            () => (get($row, "explicitLimitCandidate") == true),
          ),
        );
      },
    ]);
    dynamic $matchingTabooPairs = invoke($scopePairCandidates, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both(get($row, "printedPairCandidate"), () => callFn($verifiedScope, <dynamic>[get($row, "firstScope")])),
          () => callFn($verifiedScope, <dynamic>[get($row, "secondScope")]),
        );
      },
    ]);
    dynamic $printedTaboo =
        ((truth(relation(get($matchingTabooSeats, "length"), ">", 0)) ||
            truth(relation(get($matchingTabooPairs, "length"), ">", 0)))
        ? true
        : (truth(
                invoke($yearSha, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "branch") == absent);
                  },
                ]),
              )
              ? absent
              : false));
    dynamic $natalSupport = ((!truth(get($native, "ready")) || truth((get($career, "length") != 1)))
        ? absent
        : ((truth(maybeGet($natalHelpers, "length")) || truth(get($natalAdditionalHelpers, "length")))
              ? true
              : ((truth(($natalHelpers == absent)) ||
                        truth(
                          invoke($additionalPositions, "some", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return (get($row, "branch") == absent);
                            },
                          ]),
                        ))
                    ? absent
                    : false)));
    dynamic $namedTabooGuards = invoke(
      (truth(($birthYearBranch == "丑")) ? <dynamic>[] : get($taboo, "namedStars")),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          dynamic $position = invoke($listedStars, "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "star") == $star);
            },
          ]);
          dynamic $branch = maybeGet($position, "branch");
          dynamic $inRequiredSeat = (!truth(get($taboo, "requiresTombYang"))
              ? true
              : (truth(($branch == absent)) ? absent : invoke("辰戌丑未", "includes", <dynamic>[$branch])));
          dynamic $scopes = invoke(
            invoke($yearSha, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both($branch, () => (get($row, "branch") == $branch));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "scope");
              },
            ],
          );
          dynamic $guarded = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
            <dynamic>[
              $inRequiredSeat,
              callFn(v103_ziwei_yang_taboos_any, <dynamic>[
                invoke($yearSha, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return ((truth($branch) && truth(get($row, "branch"))) ? (get($row, "branch") == $branch) : absent);
                  },
                ]),
              ]),
            ],
          ]);
          return <String, dynamic>{
            "star": $star,
            "branch": $branch,
            "coordinateBasis": maybeGet($position, "coordinateBasis"),
            "scopes": $scopes,
            "guarded": $guarded,
          };
          return absent;
        },
      ],
    );
    dynamic $namedSevenKill = invoke($namedTabooGuards, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "七杀");
      },
    ]);
    dynamic $namedRouteSha = invoke($yearSha, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        dynamic $namedSevenKillHere = (!truth($namedSevenKill)
            ? false
            : ((truth((get($row, "branch") == absent)) || truth((get($namedSevenKill, "branch") == absent)))
                  ? absent
                  : (get($row, "branch") == get($namedSevenKill, "branch"))));
        return callFn(v103_ziwei_yang_taboos_any, <dynamic>[
          <dynamic>[get($row, "present"), $namedSevenKillHere],
        ]);
        return absent;
      },
    ]);
    dynamic $namedTabooWithThreeShaCandidate = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        $natalSupport,
        (truth(get($namedTabooGuards, "length"))
            ? callFn(v103_ziwei_yang_taboos_all, <dynamic>[
                invoke($namedTabooGuards, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return get($row, "guarded");
                  },
                ]),
              ])
            : false),
        callFn(v103_ziwei_yang_taboos_all, <dynamic>[$namedRouteSha]),
      ],
    ]);
    dynamic $mingNamedTaboo = ($birthYearBranch == "申");
    dynamic $mingNamedTabooYearSha = (truth($mingNamedTaboo)
        ? callFn($shaAtScopes, <dynamic>[
            <dynamic>[
              ...valuesOf(
                invoke($shaPositions, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (!truth(invoke(get($row, "star"), "startsWith", <dynamic>["归档"])));
                  },
                ]),
              ),
              ...valuesOf($mingFireBell),
            ],
          ])
        : <dynamic>[]);
    dynamic $mingNamedTabooGuardStates = invoke($mingFireBell, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "scopes": invoke(
            invoke($mingNamedTabooYearSha, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $scope = arg(argv, 0);
                return (get($scope, "branch") == get($row, "branch"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $scope = arg(argv, 0);
                return get($scope, "scope");
              },
            ],
          ),
          "guarded": callFn(v103_ziwei_yang_taboos_any, <dynamic>[
            invoke($mingNamedTabooYearSha, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $scope = arg(argv, 0);
                return (truth((get($scope, "branch") == absent))
                    ? absent
                    : (get($scope, "branch") == get($row, "branch")));
              },
            ]),
          ]),
        };
      },
    ]);
    dynamic $namedMingFixedFireBellTabooCandidate = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        $mingNamedTaboo,
        $natalSupport,
        callFn(v103_ziwei_yang_taboos_all, <dynamic>[
          invoke($mingNamedTabooGuardStates, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "guarded");
            },
          ]),
        ]),
        callFn(v103_ziwei_yang_taboos_all, <dynamic>[
          invoke($mingNamedTabooYearSha, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "present");
            },
          ]),
        ]),
      ],
    ]);
    dynamic $namedShenTabooAtVerifiedThreeScopes = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        $namedMingFixedFireBellTabooCandidate,
        (truth((maybeGet($sourceDecadal, "verified") == true)) ? true : absent),
        $verifiedMinor,
      ],
    ]);
    dynamic $palaceTable = (truth((get($natal, "gender") == "男"))
        ? "maleTable"
        : (truth((get($natal, "gender") == "女")) ? "femaleTable" : absent));
    dynamic $verifiedNatalPalaceNames = construct(mapFn, <dynamic>[
      invoke(get($natal, "palaces"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $palace = arg(argv, 0);
          dynamic $name = get(
            v103_ziwei_yang_taboos_natalPalaceNames,
            keyOf(callFn(v103_ziwei_yang_taboos_mod, <dynamic>[(get($basis, "lifeIndex") - get($palace, "index"))])),
          );
          return (truth((get($palace, "name") == $name))
              ? <dynamic>[
                  <dynamic>[get($palace, "earthlyBranch"), $name],
                ]
              : <dynamic>[]);
          return absent;
        },
      ]),
    ]);
    dynamic $strengthMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        dynamic $branch = callFn($majorPosition, <dynamic>[$star]);
        return (truth(
              maybeInvoke(
                maybeGet(
                  invoke(get($natal, "palaces"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "earthlyBranch") == $branch);
                    },
                  ]),
                  "majorStars",
                ),
                "some",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "name") == $star);
                  },
                ],
              ),
            )
            ? $branch
            : absent);
        return absent;
      },
    ]);
    dynamic $strengthRoster = maybeInvoke($supportPositions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        dynamic $branch = (truth(invoke($strengthMajors, "has", <dynamic>[get($row, "star")]))
            ? invoke($strengthMajors, "get", <dynamic>[get($row, "star")])
            : ((truth((get($row, "star") == "魁钺组")) ||
                      truth(
                        maybeInvoke(
                          maybeGet(
                            invoke(get($natal, "palaces"), "find", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $palace = arg(argv, 0);
                                return (get($palace, "earthlyBranch") == get($row, "branch"));
                              },
                            ]),
                            "minorStars",
                          ),
                          "some",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $star = arg(argv, 0);
                              return (get($star, "name") == get($row, "star"));
                            },
                          ],
                        ),
                      ))
                  ? get($row, "branch")
                  : absent));
        return <String, dynamic>{...fields($row), "branch": $branch};
        return absent;
      },
    ]);
    dynamic $reachesLife = (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[get($row, "lifeRelation")]);
    };
    dynamic $strongSupportIncomplete = fallback(
      maybeInvoke($strengthRoster, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return either(
            (get($row, "branch") == absent),
            () => both(
              callFn($reachesLife, <dynamic>[$row]),
              () => (!truth(invoke($verifiedNatalPalaceNames, "has", <dynamic>[get($row, "branch")]))),
            ),
          );
        },
      ]),
      () => true,
    );
    dynamic $supportedStrongPalaces = maybeInvoke($strengthRoster, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        final temp7 = $row;
        dynamic $branch = get(temp7, "branch");
        dynamic $palace = both($branch, () => invoke($verifiedNatalPalaceNames, "get", <dynamic>[$branch]));
        if (((((!truth($branch) || !truth($palace)) || !truth($palaceTable)) ||
                truth((maybeGet(callFn($groups, <dynamic>[$palace]), keyOf($palaceTable)) != "强宫"))) ||
            !truth(callFn($reachesLife, <dynamic>[$row])))) {
          return <dynamic>[];
        }
        return <dynamic>[
          <String, dynamic>{
            "star": get($row, "star"),
            "branch": $branch,
            "palace": $palace,
            "lifeRelation": get($row, "lifeRelation"),
          },
        ];
        return absent;
      },
    ]);
    dynamic $strongPalaceSeen = (truth(maybeGet($supportedStrongPalaces, "length"))
        ? true
        : ((!truth($palaceTable) || truth($strongSupportIncomplete)) ? absent : false));
    dynamic $dignityCandidates = maybeInvoke(
      maybeInvoke($strengthRoster, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            invoke(<dynamic>["紫微", "天府", "文昌", "文曲"], "includes", <dynamic>[get($row, "star")]),
            () => invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[get($row, "lifeRelation")]),
          );
        },
      ]),
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          final temp8 = arg(argv, 0);
          dynamic $star = get(temp8, "star");
          dynamic $branch = get(temp8, "branch");
          dynamic $lifeRelation = get(temp8, "lifeRelation");
          return (truth(($branch == absent))
              ? <dynamic>[]
              : <dynamic>[
                  <String, dynamic>{
                    "star": $star,
                    "branch": $branch,
                    "lifeRelation": $lifeRelation,
                    "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, $branch]),
                  },
                ]);
        },
      ],
    );
    dynamic $strongDignitySupports = maybeInvoke($dignityCandidates, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either((get($row, "grade") == "庙"), () => (get($row, "grade") == "旺"));
      },
    ]);
    dynamic $strongDignitySeen = (truth(maybeGet($strongDignitySupports, "length"))
        ? true
        : (((!truth($dignityCandidates) ||
                      truth(
                        maybeInvoke($strengthRoster, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return both(
                              invoke(<dynamic>["紫微", "天府", "文昌", "文曲"], "includes", <dynamic>[get($row, "star")]),
                              () => (get($row, "branch") == absent),
                            );
                          },
                        ]),
                      )) ||
                  truth(
                    invoke($dignityCandidates, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "grade") == absent);
                      },
                    ]),
                  ))
              ? absent
              : false));
    dynamic $allMajorSeatsKnown = invoke(
      <dynamic>[...valuesOf(invoke($strengthMajors, "values", <dynamic>[]))],
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $branch = arg(argv, 0);
          return ($branch != absent);
        },
      ],
    );
    dynamic $verifiedDecadalPalace = (truth((maybeGet($sourceDecadal, "verified") == true)) ? $decadal : absent);
    dynamic $weakLimits = invoke(
      <dynamic>[
        <dynamic>["decadal", $verifiedDecadalPalace],
        <dynamic>["minor", $verifiedMinorPalace],
      ],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp9 = valuesOf(arg(argv, 0)).toList();
          dynamic $limitScope = arg(temp9, 0);
          dynamic $palace = arg(temp9, 1);
          dynamic $name = both(
            $palace,
            () => invoke($verifiedNatalPalaceNames, "get", <dynamic>[get($palace, "earthlyBranch")]),
          );
          dynamic $palaceGrade = ((truth($name) && truth($palaceTable))
              ? maybeGet(callFn($groups, <dynamic>[$name]), keyOf($palaceTable))
              : absent);
          dynamic $local = ((truth($palace) && truth($gradeRows))
              ? invoke($gradeRows, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      (get($row, "branch") == get($palace, "earthlyBranch")),
                      () => (invoke($strengthMajors, "get", <dynamic>[get($row, "star")]) == get($row, "branch")),
                    );
                  },
                ])
              : absent);
          dynamic $fallenMajors = maybeInvoke(
            maybeInvoke($local, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "grade") == "陷");
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "star");
              },
            ],
          );
          return <String, dynamic>{
            "scope": $limitScope,
            "branch": maybeGet($palace, "earthlyBranch"),
            "palace": $name,
            "palaceGrade": $palaceGrade,
            "weakPalace": (truth(($palaceGrade == absent)) ? absent : ($palaceGrade == "弱宫")),
            "fallenMajors": $fallenMajors,
            "hasFallenMajor": (truth(maybeGet($fallenMajors, "length"))
                ? true
                : (((!truth($allMajorSeatsKnown) || !truth($local)) ||
                          truth(
                            invoke($local, "some", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return (get($row, "grade") == absent);
                              },
                            ]),
                          ))
                      ? absent
                      : false)),
          };
          return absent;
        },
      ],
    );
    dynamic $migration = invoke(get($natal, "palaces"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        return (get($palace, "name") == "迁移");
      },
    ]);
    dynamic $migrationZiwei = maybeInvoke($strengthRoster, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "紫微");
      },
    ]);
    dynamic $migrationHasBrightZiwei = ((truth($migration) && truth(maybeGet($migrationZiwei, "branch")))
        ? both(
            both(
              (get($migrationZiwei, "branch") == get($migration, "earthlyBranch")),
              () => (get($migrationZiwei, "lifeRelation") == "冲"),
            ),
            () => invoke(
              <dynamic>["庙", "旺"],
              "includes",
              <dynamic>[
                fallback(
                  callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["紫微", get($migrationZiwei, "branch")]),
                  () => "",
                ),
              ],
            ),
          )
        : absent);
    dynamic $migrationAssistant = callFn(v103_ziwei_yang_taboos_any, <dynamic>[
      invoke(
        <dynamic>["左辅", "右弼"],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            dynamic $branch = maybeGet(
              maybeInvoke($strengthRoster, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "star") == $star);
                },
              ]),
              "branch",
            );
            return ((truth($branch) && truth($migration)) ? ($branch == get($migration, "earthlyBranch")) : absent);
            return absent;
          },
        ],
      ),
    ]);
    dynamic $fallenWeakLimit = callFn(v103_ziwei_yang_taboos_any, <dynamic>[
      invoke($weakLimits, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v103_ziwei_yang_taboos_all, <dynamic>[
            <dynamic>[get($row, "weakPalace"), get($row, "hasFallenMajor")],
          ]);
        },
      ]),
    ]);
    dynamic $strongMigrationWithFallenWeakLimit = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[($palaceTable == "maleTable"), $migrationHasBrightZiwei, $migrationAssistant, $fallenWeakLimit],
    ]);
    dynamic $careerBranch = maybeGet(
      invoke(
        <dynamic>[...valuesOf($verifiedNatalPalaceNames)],
        "find",
        <dynamic>[
          (dynamic self, List argv) {
            final temp10 = valuesOf(arg(argv, 0)).toList();
            dynamic $name = arg(temp10, 1);
            return ($name == "官禄");
          },
        ],
      ),
      keyOf(0),
    );
    dynamic $careerZiFu = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      invoke(
        <dynamic>["紫微", "天府"],
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            dynamic $branch = invoke($strengthMajors, "get", <dynamic>[$star]);
            dynamic $grade = both(
              $branch,
              () => callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, $branch]),
            );
            return (((truth(($branch == absent)) || truth(($careerBranch == absent))) || truth(($grade == absent)))
                ? absent
                : both(($branch == $careerBranch), () => invoke(<dynamic>["庙", "旺"], "includes", <dynamic>[$grade])));
            return absent;
          },
        ],
      ),
    ]);
    dynamic $careerCandidate = callFn(v103_ziwei_yang_taboos_all, <dynamic>[
      <dynamic>[
        ($palaceTable == "maleTable"),
        $careerZiFu,
        $fallenWeakLimit,
        (truth(($careerBranch == absent))
            ? absent
            : (callFn(v103_ziwei_yang_taboos_relation, <dynamic>[get($basis, "lifeBranch"), $careerBranch]) == "三合")),
      ],
    ]);
    dynamic $strongCareerZiFuWithFallenWeakLimit = (truth(($careerCandidate != true))
        ? $careerCandidate
        : (truth(
                (callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[
                      $natal,
                      get(
                        callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]),
                        "verifiedLifeBureau",
                      ),
                    ]) ==
                    $careerBranch),
              )
              ? true
              : absent));
    return <String, dynamic>{
      "decadalYangRelation": $decadalRelation,
      "minorYangRelation": $minorRelation,
      "additionalSha": $additionalSha,
      "yangNetOpposedLimitCandidate": $netOpposedLimit,
      "yangNetVerifiedOpposedLimitCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$net, $verifiedLimitOpposed],
      ]),
      "yangNetVerifiedAxes": <String, dynamic>{
        "decadalBranch": $verifiedDecadalBranch,
        "decadalRelation": $verifiedDecadalRelation,
        "minorBranch": maybeGet($verifiedMinorPalace, "earthlyBranch"),
        "minorRelation": $verifiedMinorRelation,
        "sourceDecadal": $sourceDecadal,
        "sourceMinor": $sourceMinor,
        "minorVerified": $verifiedMinor,
      },
      "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
      "fallenYangLimitProof": get(v103_ziwei_yang_taboos_quanshuYangTabooPolicy, "fallenYangLimitProof"),
      "yangNetVolumeTwoIdleLifeCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $netOpposedLimit,
          callFn($idleLifeCandidate, <dynamic>["volumeTwo"]),
        ],
      ]),
      "yangNetMingIdleLifeCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $netOpposedLimit,
          callFn($idleLifeCandidate, <dynamic>["mingEdition"]),
        ],
      ]),
      "yangNetBothOpposed": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $net,
          callFn($equals, <dynamic>[$decadalRelation, "冲"]),
          callFn($equals, <dynamic>[$minorRelation, "冲"]),
        ],
      ]),
      "yangNetAcrossLimits": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$net, $limitOpposed, $limitGuard],
      ]),
      "yangNetVerifiedAcrossLimits": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$net, $limitGuardAndOpposition],
      ]),
      "yangNetVerifiedBothOpposed": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$net, $verifiedDecadalOpposed, $verifiedMinorOpposed],
      ]),
      "yangTombBirthGuardCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$limitGuard, $birthBranchInTombsCandidate],
      ]),
      "yangTombLifeGuardCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$limitGuard, $yangAtTomb, (get($basis, "lifeBranch") == $yangBranch)],
      ]),
      "yangZiChangFuGuardCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$limitGuard, $namedGuardSupport],
      ]),
      "yangZiChangFuContacts": $yangZiChangFuContacts,
      "fallenYangGuardShaCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$fallenWithSha, $verifiedLimitGuard],
      ]),
      "fallenYangOpposedShaCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$fallenWithSha, $verifiedLimitOpposed],
      ]),
      "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
      "fallenYangMingFixedSha": $fallenYangMingFixedSha,
      "fallenYangMingFixedGuardCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$fallenWithMingFixedSha, $verifiedLimitGuard],
      ]),
      "fallenYangMingFixedOpposedCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[$fallenWithMingFixedSha, $verifiedLimitOpposed],
      ]),
      "fallenYangMingBellDoubleGuardCandidate": $fallenYangMingBellDoubleGuardCandidate,
      "mingXingAnProfile": get(v103_ziwei_yang_taboos_quanshuYangTabooPolicy, "mingXingAn"),
      "fallenYangMingJumenGuardCandidate": $fallenYangMingJumenGuardCandidate,
      "fallenYangMingJumenWitness": $fallenYangMingJumenWitness,
      "jielanFireBellProfile": v31_ziwei_firebell_positions_jielanFireBellProfile,
      "fallenYangJielanFireJiCandidate": $fallenYangJielanFireJiCandidate,
      "fallenYangJielanFireJiWitness": $fallenYangJielanFireJiWitness,
      "fallenYangNatalJi": $fallenYangNatalJi,
      "fallenYangAnnualYang": $fallenYangAnnualYang,
      "fallenYangNatalJiCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $yangFallen,
          callFn($equals, <dynamic>[get($fallenYangNatalJi, "relation"), "守"]),
          callFn(v103_ziwei_yang_taboos_any, <dynamic>[
            <dynamic>[$verifiedLimitGuard, $verifiedLimitOpposed],
          ]),
        ],
      ]),
      "fallenYangRepeatAnnualCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $yangFallen,
          callFn($equals, <dynamic>[get($fallenYangAnnualYang, "relation"), "守"]),
          get($fallenYangAnnualYang, "atTaiSui"),
          $verifiedLimitGuard,
        ],
      ]),
      "natalHelpers": $natalHelpers,
      "natalAdditionalHelpers": $natalAdditionalHelpers,
      "natalSupport": $natalSupport,
      "yearSha": $yearSha,
      "matchingTabooSeats": $matchingTabooSeats,
      "matchingTabooPairs": $matchingTabooPairs,
      "namedTabooGuards": $namedTabooGuards,
      "birthTabooWithThreeShaCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $natalSupport,
          callFn(v103_ziwei_yang_taboos_all, <dynamic>[
            invoke($yearSha, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "present");
              },
            ]),
          ]),
          $printedTaboo,
        ],
      ]),
      "namedTabooWithThreeShaCandidate": $namedTabooWithThreeShaCandidate,
      "namedMingFixedFireBellTabooCandidate": $namedMingFixedFireBellTabooCandidate,
      "namedShenTabooAtVerifiedThreeScopes": $namedShenTabooAtVerifiedThreeScopes,
      "mingNamedTabooYearSha": $mingNamedTabooYearSha,
      "mingNamedTabooGuards": (truth(($namedMingFixedFireBellTabooCandidate == true))
          ? $mingNamedTabooGuardStates
          : <dynamic>[]),
      "weakLimitPlacementProof": get(v103_ziwei_yang_taboos_quanshuYangTabooPolicy, "weakLimitPlacement"),
      "weakLimitNatalPalaceNameProof": get(
        v103_ziwei_yang_taboos_quanshuYangTabooPolicy,
        "weakLimitNatalPalaceNameProof",
      ),
      "palaceTable": $palaceTable,
      "supportedStrongPalaces": $supportedStrongPalaces,
      "weakLimits": $weakLimits,
      "strongDignitySupports": $strongDignitySupports,
      "strongMigrationWithFallenWeakLimit": $strongMigrationWithFallenWeakLimit,
      "strongCareerZiFuWithFallenWeakLimit": $strongCareerZiFuWithFallenWeakLimit,
      "strongPalaceWeakLimitCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $strongPalaceSeen,
          callFn(v103_ziwei_yang_taboos_any, <dynamic>[
            invoke($weakLimits, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "weakPalace");
              },
            ]),
          ]),
        ],
      ]),
      "strongPalaceFallenLimitCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $strongPalaceSeen,
          callFn(v103_ziwei_yang_taboos_any, <dynamic>[
            invoke($weakLimits, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "hasFallenMajor");
              },
            ]),
          ]),
        ],
      ]),
      "strongDignityWeakLimitCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $strongDignitySeen,
          callFn(v103_ziwei_yang_taboos_any, <dynamic>[
            invoke($weakLimits, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "weakPalace");
              },
            ]),
          ]),
        ],
      ]),
      "strongDignityFallenLimitCandidate": callFn(v103_ziwei_yang_taboos_all, <dynamic>[
        <dynamic>[
          $strongDignitySeen,
          callFn(v103_ziwei_yang_taboos_any, <dynamic>[
            invoke($weakLimits, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "hasFallenMajor");
              },
            ]),
          ]),
        ],
      ]),
    };
    return absent;
  };
  return <String, dynamic>{
    "ready": true,
    "profile": get(v103_ziwei_yang_taboos_quanshuYangTabooPolicy, "profile"),
    "scope": $scope,
    "lunarYear": $lunarYear,
    "branch": get($focus, "earthlyBranch"),
    "natalName": get($focus, "name"),
    "birthYearBranch": $birthYearBranch,
    "annualBranch": $annualBranch,
    "natalLifeBranch": get($basis, "lifeBranch"),
    "bodyBranch": (truth(get($native, "ready")) ? get($native, "bodyBranch") : absent),
    "yangBranch": $yangBranch,
    "yangGrade": (truth($yangAtTomb) ? "庙" : (truth($yangFallen) ? "陷" : absent)),
    "yangInNet": invoke("辰戌", "includes", <dynamic>[$yangBranch]),
    "yangFallen": $yangFallen,
    ...fields(callFn($at, <dynamic>[$yangBranch])),
    "netMembers": invoke(
      <dynamic>[...valuesOf("辰戌")],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $branch = arg(argv, 0);
          return <String, dynamic>{
            "branch": $branch,
            ...fields(callFn($at, <dynamic>[$branch])),
            "yangRelation": callFn(v103_ziwei_yang_taboos_relation, <dynamic>[$branch, $yangBranch]),
          };
        },
      ],
    ),
    "birthBranchInTombsCandidate": $birthBranchInTombsCandidate,
    "mainPositionsReady": (truth(get($native, "ready")) ? true : absent),
    "mainPositions": $gradeRows,
    "lifeMajorStars": $lifeMajorStars,
    "lifeMajorGradeState": $lifeMajorGradeState,
    "lifeMajorIdleEvidence": $lifeMajorIdleEvidence,
    "focusMajorStars": maybeInvoke($gradeRows, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "focusRelation") == "守");
      },
    ]),
    "lifePalaceGroups": callFn($groups, <dynamic>["命宫"]),
    "focusPalaceGroups": callFn($groups, <dynamic>[get($focus, "name")]),
    "supportReady": get($support, "ready"),
    "supportPositions": $supportPositions,
    "birthTaboo": $taboo,
    "scopeRelations": $scopeRelations,
    "scopePairCandidates": $scopePairCandidates,
    "listedTabooStars": $listedStars,
    "allListedTabooStarsPositioned":
        (truth(
          invoke(get($taboo, "namedStars"), "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return invoke($listedStars, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "star") == $star);
                },
              ]);
            },
          ]),
        )
        ? true
        : absent),
    "sourceFireBellHourVerified": false,
    "encounterRangeVerified": false,
    "wholeChartStrengthVerified": false,
    "geometryOnly": true,
    ...fields((truth(($scope == "yearly")) ? callFn($yearlyEncounters, <dynamic>[]) : <String, dynamic>{})),
  };
  return absent;
}
