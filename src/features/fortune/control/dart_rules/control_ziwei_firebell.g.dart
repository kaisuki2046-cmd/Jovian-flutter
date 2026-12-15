// GENERATED from src/features/fortune/control/ziwei-firebell.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v41_ziwei_firebell_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v41_ziwei_firebell_mod = (dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return remainder(plus(remainder($value, 12), 12), 12);
};
dynamic v41_ziwei_firebell_majorNames = <dynamic>[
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
dynamic v41_ziwei_firebell_all = (dynamic self, List argv) {
  dynamic $p = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(get($p, "majorStars")),
    ...valuesOf(get($p, "minorStars")),
    ...valuesOf(get($p, "adjectiveStars")),
  ];
};
dynamic v41_ziwei_firebell_quanshuFireBellPolicy = <String, dynamic>{
  "profile": "quanshu-firebell-anchor-archive-v1",
  "source": "four-birth-year-groups-pair-only-hour-rule-unresolved",
  "archive": "iztro-2.6.5-both-forward-from-named-anchor-by-birth-hour",
  "comparison": v31_ziwei_firebell_positions_jielanFireBellProfile,
  "brightness": "quanshu-volume3-explicit-cells-v2-firebell",
  "horse": "natal-year-table-separate-from-product-annual-candidate",
  "flowingHorse": "verified-product-yearly-horse-guarded-by-an-active-limit",
  "verse": v42_ziwei_verse_seats_quanshuVersePolicy,
};
dynamic v41_ziwei_firebell_relation = (dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $distance = callFn(v41_ziwei_firebell_mod, <dynamic>[
    (invoke(v41_ziwei_firebell_branches, "indexOf", <dynamic>[$target]) -
        invoke(v41_ziwei_firebell_branches, "indexOf", <dynamic>[$focus])),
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

dynamic v41_ziwei_firebell_quanshuHorseBranch(dynamic self, List argv) {
  dynamic $yearBranch = arg(argv, 0);
  if ((truth((get($yearBranch, "length") != 1)) ||
      !truth(invoke(v41_ziwei_firebell_branches, "includes", <dynamic>[$yearBranch])))) {
    throw construct(errorFn, <dynamic>["Invalid horse year branch"]);
  }
  return get(
    invoke(
      <dynamic>[
        <String, dynamic>{"years": "寅午戌", "branch": "申"},
        <String, dynamic>{"years": "申子辰", "branch": "寅"},
        <String, dynamic>{"years": "巳酉丑", "branch": "亥"},
        <String, dynamic>{"years": "亥卯未", "branch": "巳"},
      ],
      "find",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($row, "years"), "includes", <dynamic>[$yearBranch]);
        },
      ],
    ),
    "branch",
  );
  return absent;
}

dynamic v41_ziwei_firebell_verifiedQuanshuYearlyStar(dynamic self, List argv) {
  dynamic $palaces = arg(argv, 0);
  dynamic $name = arg(argv, 1);
  dynamic $expected = arg(argv, 2);
  dynamic $actual = maybeInvoke($palaces, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $palace = arg(argv, 0);
      return fallback(
        maybeInvoke(
          maybeInvoke(get($palace, "movingStarIds"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return ($star == $name);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              return get($palace, "branch");
            },
          ],
        ),
        () => <dynamic>[],
      );
    },
  ]);
  return ((truth((maybeGet($actual, "length") == 1)) && truth((get($actual, keyOf(0)) == $expected)))
      ? $expected
      : absent);
  return absent;
}

dynamic v41_ziwei_firebell_quanshuFlowHorse(dynamic self, List argv) {
  dynamic $annualBranch = arg(argv, 0);
  dynamic $palaces = arg(argv, 1);
  dynamic $decadalBranch = arg(argv, 2);
  dynamic $minorBranch = arg(argv, 3);
  dynamic $branch = callFn(v41_ziwei_firebell_verifiedQuanshuYearlyStar, <dynamic>[
    $palaces,
    "流马",
    callFn(v41_ziwei_firebell_quanshuHorseBranch, <dynamic>[$annualBranch]),
  ]);
  dynamic $limits = <dynamic>[
    <String, dynamic>{"scope": "decadal", "branch": $decadalBranch},
    <String, dynamic>{"scope": "minor", "branch": $minorBranch},
  ];
  dynamic $guardingLimits = (truth(($branch == absent))
      ? <dynamic>[]
      : invoke(
          invoke($limits, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $limit = arg(argv, 0);
              return (get($limit, "branch") == $branch);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $limit = arg(argv, 0);
              return get($limit, "scope");
            },
          ],
        ));
  dynamic $atLimit = (truth(relation(get($guardingLimits, "length"), ">", 0))
      ? true
      : ((truth(($branch != absent)) &&
                truth(
                  invoke($limits, "every", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $limit = arg(argv, 0);
                      return (get($limit, "branch") != absent);
                    },
                  ]),
                ))
            ? false
            : absent));
  return <String, dynamic>{"branch": $branch, "guardingLimits": $guardingLimits, "atLimit": $atLimit};
  return absent;
}

dynamic v41_ziwei_firebell_quanshuFlowHorseAtBranch(dynamic self, List argv) {
  dynamic $flow = arg(argv, 0);
  dynamic $other = arg(argv, 1);
  if ((truth((get($flow, "atLimit") == false)) ||
      ((truth((get($flow, "branch") != absent)) && truth(($other != absent))) &&
          truth((get($flow, "branch") != $other))))) {
    return false;
  }
  return ((truth((get($flow, "atLimit") == true)) && truth(($other != absent))) ? true : absent);
  return absent;
}

dynamic v41_ziwei_firebell_quanshuFireBellCondition(dynamic self, List argv) {
  dynamic $args = argv.skip(0).toList();
  final temp1 = valuesOf($args).toList();
  dynamic $natal = arg(temp1, 0);
  dynamic $palaceIndex = arg(temp1, 1);
  dynamic $annualIndex = arg(temp1, 2);
  dynamic $lunarYear = arg(temp1, 3);
  dynamic $scope = arg(temp1, 4);
  dynamic $decadalIndex = arg(temp1, 5);
  dynamic $minorIndex = arg(temp1, 6);
  dynamic $yearlyPalaces = arg(temp1, 7);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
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
  if (((((((truth((get($basis, "status") != "ready")) || !truth($palace)) || !truth($annual)) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear]))) ||
              truth(relation($lunarYear, "<", 1))) ||
          truth(relation($lunarYear, ">", 9998))) ||
      !truth(invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[$scope])))) {
    return <String, dynamic>{"ready": false, "reason": "unavailable_firebell_basis"};
  }
  dynamic $birthYearBranch = get(
    v41_ziwei_firebell_branches,
    keyOf(callFn(v41_ziwei_firebell_mod, <dynamic>[(get($basis, "birthYear") - 4)])),
  );
  dynamic $annualBranch = get(
    v41_ziwei_firebell_branches,
    keyOf(callFn(v41_ziwei_firebell_mod, <dynamic>[($lunarYear - 4)])),
  );
  if (((((truth((get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) != $birthYearBranch)) ||
                  truth((get($annual, "earthlyBranch") != $annualBranch))) ||
              (truth(($scope == "yearly")) && truth(($palaceIndex != $annualIndex)))) ||
          (truth(($scope == "decadal")) && truth(($palaceIndex != $decadalIndex)))) ||
      (truth(($scope == "minor")) && truth(($palaceIndex != $minorIndex))))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_firebell_geometry"};
  }
  dynamic $birthHour = get(get(get(get($natal, "rawDates"), "chineseDate"), "hourly"), keyOf(1));
  final temp2 = callFn(v31_ziwei_firebell_positions_readQuanshuArchivedFireBell, <dynamic>[
    $natal,
    $birthYearBranch,
    $birthHour,
  ]);
  dynamic $anchors = get(temp2, "anchors");
  dynamic $archivedFireBell = get(temp2, "archivedFireBell");
  dynamic $inconsistentStar = get(temp2, "inconsistentStar");
  dynamic $jielanAnchors = get(temp2, "jielanAnchors");
  dynamic $jielanFireBell = get(temp2, "jielanFireBell");
  dynamic $quanshuFixedFireBell = get(temp2, "quanshuFixedFireBell");
  dynamic $locations = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return invoke(
          invoke(callFn(v41_ziwei_firebell_all, <dynamic>[$p]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $s = arg(argv, 0);
              return (get($s, "name") == $star);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              return get($p, "earthlyBranch");
            },
          ],
        );
      },
    ]);
  };
  if (truth($inconsistentStar)) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_product_firebell", "star": $inconsistentStar};
  }
  if (truth(
    invoke(v41_ziwei_firebell_majorNames, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return (get(callFn($locations, <dynamic>[$star]), "length") != 1);
      },
    ]),
  )) {
    return <String, dynamic>{"ready": false, "reason": "incomplete_major_positions"};
  }
  dynamic $fourShaRelations = invoke(
    <dynamic>[
      <String, dynamic>{"star": "擎羊", "branch": get($basis, "qingyangBranch"), "coordinateBasis": "source_calculated"},
      <String, dynamic>{"star": "陀罗", "branch": get($basis, "tuoluoBranch"), "coordinateBasis": "source_calculated"},
      ...valuesOf(
        invoke($archivedFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{...fields($row), "coordinateBasis": "archive_product_hour"};
          },
        ]),
      ),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v41_ziwei_firebell_relation, <dynamic>[
            get($palace, "earthlyBranch"),
            get($row, "branch"),
          ]),
          "sourceGrade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[get($row, "star"), get($row, "branch")]),
        };
      },
    ],
  );
  dynamic $nativeHorse = callFn(v41_ziwei_firebell_quanshuHorseBranch, <dynamic>[$birthYearBranch]);
  dynamic $horseActual = callFn($locations, <dynamic>["天马"]);
  dynamic $natalHorseVerified = both(
    (get($horseActual, "length") == 1),
    () => (get($horseActual, keyOf(0)) == $nativeHorse),
  );
  dynamic $annualHorseCandidateBranch = callFn(v41_ziwei_firebell_quanshuHorseBranch, <dynamic>[$annualBranch]);
  dynamic $archiveMinor = maybeGet(
    invoke(get($natal, "palaces"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "index") == $minorIndex);
      },
    ]),
    "earthlyBranch",
  );
  dynamic $nominalAge = plus(($lunarYear - get($basis, "birthYear")), 1);
  dynamic $sourceMinor = callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
    $birthYearBranch,
    get($natal, "gender"),
    $nominalAge,
  ]);
  dynamic $decadal = callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
    $natal,
    $basis,
    invoke(get($natal, "palaces"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "index") == $decadalIndex);
      },
    ]),
    $lunarYear,
  ]);
  dynamic $flowHorse = callFn(v41_ziwei_firebell_quanshuFlowHorse, <dynamic>[
    $annualBranch,
    $yearlyPalaces,
    (truth((maybeGet($decadal, "verified") == true)) ? get($decadal, "branch") : absent),
    (truth(($archiveMinor == maybeGet($sourceMinor, "branch"))) ? $archiveMinor : absent),
  ]);
  dynamic $support = callFn(v35_ziwei_source_support_readQuanshuSupportNatal, <dynamic>[$natal]);
  dynamic $supportRows = (truth(get($support, "ready"))
      ? invoke(get($support, "sourcePositions"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "relation": callFn(v41_ziwei_firebell_relation, <dynamic>[
                get($palace, "earthlyBranch"),
                get($row, "branch"),
              ]),
            };
          },
        ])
      : absent);
  dynamic $sourceGradeRows = invoke(
    invoke(callFn(v41_ziwei_firebell_all, <dynamic>[$palace]), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return invoke(
          <dynamic>[...valuesOf(v41_ziwei_firebell_majorNames), "擎羊", "陀罗", "火星", "铃星"],
          "includes",
          <dynamic>[get($star, "name")],
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <String, dynamic>{
          "star": get($star, "name"),
          "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[
            get($star, "name"),
            get($palace, "earthlyBranch"),
          ]),
        };
      },
    ],
  );
  dynamic $whiteTigerBranch = get(
    invoke(get(callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[$lunarYear]), "placements"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "name") == "白虎");
      },
    ]),
    "branch",
  );
  dynamic $annualStem = get("甲乙丙丁戊己庚辛壬癸", keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10)));
  dynamic $otherIndex = (truth(($scope == "decadal")) ? $minorIndex : $decadalIndex);
  dynamic $other = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == $otherIndex);
    },
  ]);
  dynamic $verseReady =
      ((truth(get($support, "ready")) && (truth(($otherIndex == absent)) || truth(($other != absent))))
      ? true
      : absent);
  dynamic $verseSubjects = (truth($verseReady)
      ? invoke(
          <dynamic>["太阳", "武曲", "破军"],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              dynamic $branch = get(callFn($locations, <dynamic>[$star]), keyOf(0));
              dynamic $subject = invoke(get($natal, "palaces"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "earthlyBranch") == $branch);
                },
              ]);
              return <String, dynamic>{
                ...fields(callFn(v42_ziwei_verse_seats_quanshuVerseSeat, <dynamic>[$star, $branch])),
                "natalName": get($subject, "name"),
                "focusRelation": callFn(v41_ziwei_firebell_relation, <dynamic>[get($palace, "earthlyBranch"), $branch]),
                "otherRelation": (truth($other)
                    ? callFn(v41_ziwei_firebell_relation, <dynamic>[get($other, "earthlyBranch"), $branch])
                    : absent),
                "annualRelation": callFn(v41_ziwei_firebell_relation, <dynamic>[$annualBranch, $branch]),
                "auxiliaryRelations": (truth(get($support, "ready"))
                    ? invoke(
                        invoke(get($support, "sourcePositions"), "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return invoke(
                              <dynamic>["文昌", "文曲", "左辅", "右弼", "魁钺组"],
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
                              "relation": callFn(v41_ziwei_firebell_relation, <dynamic>[$branch, get($row, "branch")]),
                            };
                          },
                        ],
                      )
                    : absent),
                "fourShaRelations": invoke($fourShaRelations, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return <String, dynamic>{
                      ...fields($row),
                      "relation": callFn(v41_ziwei_firebell_relation, <dynamic>[$branch, get($row, "branch")]),
                    };
                  },
                ]),
                "natalTransformations": invoke(
                  callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[get($basis, "birthStem")]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $change = arg(argv, 0);
                      dynamic $changeBranch = callFn($locations, <dynamic>[get($change, "star")]);
                      return <String, dynamic>{
                        ...fields($change),
                        "branch": (truth((get($changeBranch, "length") == 1)) ? get($changeBranch, keyOf(0)) : absent),
                        "relation": (truth((get($changeBranch, "length") == 1))
                            ? callFn(v41_ziwei_firebell_relation, <dynamic>[$branch, get($changeBranch, keyOf(0))])
                            : absent),
                      };
                      return absent;
                    },
                  ],
                ),
              };
              return absent;
            },
          ],
        )
      : absent);
  dynamic $atFocus = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $temple = defaultValue(arg(argv, 1), () => false);
    return maybeInvoke($verseSubjects, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "star") == $star), () => (get($row, "focusRelation") == "守")),
          () => either((!truth($temple)), () => (get($row, "verseGrade") == "庙")),
        );
      },
    ]);
  };
  return <String, dynamic>{
    "profile": get(v41_ziwei_firebell_quanshuFireBellPolicy, "profile"),
    "ready": true,
    "scope": $scope,
    "branch": get($palace, "earthlyBranch"),
    "natalName": get($palace, "name"),
    "lunarYear": $lunarYear,
    "annualBranch": $annualBranch,
    "birthYearBranch": $birthYearBranch,
    "birthHour": $birthHour,
    ...fields($anchors),
    "archivedFireBell": $archivedFireBell,
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "quanshuFixedFireBell": $quanshuFixedFireBell,
    "quanshuFixedFireAtFocus": (get(get($quanshuFixedFireBell, keyOf(0)), "branch") == get($palace, "earthlyBranch")),
    "quanshuFixedBellAtFocus": (get(get($quanshuFixedFireBell, keyOf(1)), "branch") == get($palace, "earthlyBranch")),
    "quanshuFixedBellAtLife": (get(get($quanshuFixedFireBell, keyOf(1)), "branch") == get($basis, "lifeBranch")),
    "jielanFireBellProfile": v31_ziwei_firebell_positions_jielanFireBellProfile,
    "jielanAnchors": $jielanAnchors,
    "jielanFireBell": $jielanFireBell,
    "jielanFireAtFocus": (get(get($jielanFireBell, keyOf(0)), "branch") == get($palace, "earthlyBranch")),
    "jielanBellAtLife": (get(get($jielanFireBell, keyOf(1)), "branch") == get($basis, "lifeBranch")),
    "sourceHourRuleVerified": false,
    "sourcePairEqualsArchive":
        (invoke(
          invoke(<dynamic>[...valuesOf(get($anchors, "sourcePair"))], "sort", <dynamic>[]),
          "join",
          <dynamic>[],
        ) ==
        invoke(
          invoke(
            invoke($archivedFireBell, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "branch");
              },
            ]),
            "sort",
            <dynamic>[],
          ),
          "join",
          <dynamic>[],
        )),
    "localMainStars": invoke(
      invoke(callFn(v41_ziwei_firebell_all, <dynamic>[$palace]), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return invoke(v41_ziwei_firebell_majorNames, "includes", <dynamic>[get($star, "name")]);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $star = arg(argv, 0);
          return get($star, "name");
        },
      ],
    ),
    "sourceGradeRows": $sourceGradeRows,
    "localSourceFallenStars": invoke(
      invoke($sourceGradeRows, "filter", <dynamic>[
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
    ),
    "tongSourceFallen":
        (truth(
          (maybeGet(
                invoke($sourceGradeRows, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "star") == "天同");
                  },
                ]),
                "grade",
              ) ==
              absent),
        )
        ? absent
        : (get(
                invoke($sourceGradeRows, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "star") == "天同");
                  },
                ]),
                "grade",
              ) ==
              "陷")),
    "unknownSourceGradeStars": invoke(
      invoke($sourceGradeRows, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (!truth(get($row, "grade")));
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
    "fourShaRelations": $fourShaRelations,
    "areaArchiveFourShaStars": invoke(
      invoke($fourShaRelations, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[get($row, "relation")]);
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
    "fireArchiveAtFocus": (get(get($archivedFireBell, keyOf(0)), "branch") == get($palace, "earthlyBranch")),
    "bellArchiveAtFocus": (get(get($archivedFireBell, keyOf(1)), "branch") == get($palace, "earthlyBranch")),
    "natalHorseVerified": $natalHorseVerified,
    "natalHorseBranch": (truth($natalHorseVerified) ? $nativeHorse : absent),
    "natalHorseAtFocus": (truth($natalHorseVerified) ? ($nativeHorse == get($palace, "earthlyBranch")) : absent),
    "annualHorseCandidateBranch": $annualHorseCandidateBranch,
    "annualHorseAtFocus": ($annualHorseCandidateBranch == get($palace, "earthlyBranch")),
    "flowHorse": $flowHorse,
    "flowHorseArchiveFireCandidate": callFn(v41_ziwei_firebell_quanshuFlowHorseAtBranch, <dynamic>[
      $flowHorse,
      get(get($archivedFireBell, keyOf(0)), "branch"),
    ]),
    "flowHorseJielanFireCandidate": callFn(v41_ziwei_firebell_quanshuFlowHorseAtBranch, <dynamic>[
      $flowHorse,
      get(get($jielanFireBell, keyOf(0)), "branch"),
    ]),
    "flowHorseQuanshuFixedFireCandidate": callFn(v41_ziwei_firebell_quanshuFlowHorseAtBranch, <dynamic>[
      $flowHorse,
      get(get($quanshuFixedFireBell, keyOf(0)), "branch"),
    ]),
    "supportReady": get($support, "ready"),
    "sourceSupportRelations": $supportRows,
    "natalLifeBranch": get($basis, "lifeBranch"),
    "qingyangAtLife": (get($basis, "qingyangBranch") == get($basis, "lifeBranch")),
    "bellArchiveAtLife": (get(get($archivedFireBell, keyOf(1)), "branch") == get($basis, "lifeBranch")),
    "whiteTigerBranch": $whiteTigerBranch,
    "annualWhiteTigerAtLife": ($whiteTigerBranch == get($basis, "lifeBranch")),
    "annualLucunBranch": get(callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]), "lucunBranch"),
    "verseProfile": get(v42_ziwei_verse_seats_quanshuVersePolicy, "profile"),
    "verseReady": $verseReady,
    "verseSubjects": $verseSubjects,
    "verseOtherBranch": maybeGet($other, "earthlyBranch"),
    "verseOtherScope": (truth(($scope == "decadal")) ? "minor" : "decadal"),
    "verseSunAtFocus": callFn($atFocus, <dynamic>["太阳"]),
    "verseWuquTempleAtFocus": callFn($atFocus, <dynamic>["武曲", true]),
    "versePoJunTempleAtFocus": callFn($atFocus, <dynamic>["破军", true]),
    "calendarPolicy": "native-lunar-new-year-and-civil-midnight",
    "geometryOnly": true,
  };
  return absent;
}
