// GENERATED from src/features/fortune/control/ziwei-limit-branches.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v50_ziwei_limit_branches_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v50_ziwei_limit_branches_visible = <dynamic>["守", "冲", "三合"];
dynamic v50_ziwei_limit_branches_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v50_ziwei_limit_branches_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v50_ziwei_limit_branches_yearBranch = (dynamic self, List argv) {
  dynamic $year = arg(argv, 0);
  return get(v50_ziwei_limit_branches_branches, keyOf(remainder(plus(remainder(($year - 4), 12), 12), 12)));
};
dynamic v50_ziwei_limit_branches_quanshuMajorPlacementProof = "quanshu-nanyangtang-major-layer-v1";
dynamic v50_ziwei_limit_branches_quanshuLimitBranchesPolicy = <String, dynamic>{
  "profile": "quanshu-limit-branches-v1",
  "year": "same-candidate-native-lunar-year-and-actual-decadal-minor-intersection",
  "relief": "named-pairs-or-individual-guards-in-decadal-limit-with-separate-opposed-seat-witnesses",
  "crossGroupRelief": "different-named-helper-groups-each-aspect-the-actual-decadal-seat-during-tai-sui-opposition",
  "adverse": "named-pairs-or-individual-guards-in-the-actual-opposed-seat",
  "annualAdverse": "named-star-seated-with-tai-sui-when-it-actually-opposes-a-limit",
  "annualTrine": "listed-volume-two-adverse-star-trines-tai-sui-during-an-actual-limit-opposition",
  "annualQisha": "tai-sui-opposes-the-verified-native-qisha-seat-and-the-limit-that-occupies-it",
  "annualOpposition": "quanshu-nanyangtang-verified-limit-opposition-v1",
  "chenXuLife": "shared-xin-ren-years-natal-wenchang-wenqu-guard-life-and-distinct-verified-chen-and-xu-limits",
  "temple": "verified-temple-star-at-the-other-limit-or-reached-by-both-limits-with-guard-or-distinct-aspects",
  "qishaTianfu": "unique-native-seven-kill-guarding-a-real-limit-with-actual-opposed-tianfu-and-separate-partner-limit",
  "qishaAdverse": "unique-native-seven-kill-and-a-verified-yang-tuo-or-archive-fire-bell-guard-the-same-active-limit",
};
dynamic v50_ziwei_limit_branches_contact(dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  if ((!truth($focus) || !truth($target))) {
    return absent;
  }
  dynamic $relation = callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$focus, $target]);
  dynamic $distance = invoke(mathClass, "abs", <dynamic>[
    (invoke(v50_ziwei_limit_branches_branches, "indexOf", <dynamic>[$focus]) -
        invoke(v50_ziwei_limit_branches_branches, "indexOf", <dynamic>[$target])),
  ]);
  return ((truth(($relation == "其他")) && (truth(($distance == 1)) || truth(($distance == 11)))) ? "邻宫" : $relation);
  return absent;
}

dynamic v50_ziwei_limit_branches_inArea = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent))
      ? absent
      : invoke(v50_ziwei_limit_branches_visible, "includes", <dynamic>[$relation]));
};
dynamic v50_ziwei_limit_branches_seated = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : ($relation == "守"));
};
dynamic v50_ziwei_limit_branches_inAspect = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : invoke(<dynamic>["冲", "三合"], "includes", <dynamic>[$relation]));
};
dynamic v50_ziwei_limit_branches_quanshuLimitBranches(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $frame = arg(argv, 1);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  dynamic $annual = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($frame, "yearIndex"));
    },
  ]);
  dynamic $decadal = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($frame, "decadalIndex"));
    },
  ]);
  dynamic $minor = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($frame, "minorIndex"));
    },
  ]);
  if (((((((((truth((get($basis, "status") != "ready")) ||
                                  !truth(invoke(numberFn, "isInteger", <dynamic>[get($frame, "lunarYear")]))) ||
                              truth(
                                relation(
                                  get($frame, "lunarYear"),
                                  "<",
                                  invoke(mathClass, "max", <dynamic>[1, get($basis, "birthYear")]),
                                ),
                              )) ||
                          truth(relation(get($frame, "lunarYear"), ">", 9998))) ||
                      truth(
                        (get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) !=
                            callFn(v50_ziwei_limit_branches_yearBranch, <dynamic>[get($basis, "birthYear")])),
                      )) ||
                  !truth($annual)) ||
              truth(
                (get($annual, "earthlyBranch") !=
                    callFn(v50_ziwei_limit_branches_yearBranch, <dynamic>[get($frame, "lunarYear")])),
              )) ||
          (truth((get($frame, "decadalIndex") != absent)) && !truth($decadal))) ||
      (truth((get($frame, "minorIndex") != absent)) && !truth($minor)))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $annualBranch = get($annual, "earthlyBranch");
  dynamic $decadalBranch = maybeGet($decadal, "earthlyBranch");
  dynamic $minorBranch = maybeGet($minor, "earthlyBranch");
  dynamic $nominalAge = plus((get($frame, "lunarYear") - get($basis, "birthYear")), 1);
  final temp1 = callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]);
  dynamic $verifiedLifeBureau = get(temp1, "verifiedLifeBureau");
  dynamic $sourceDecadal = callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
    $natal,
    $basis,
    $decadal,
    get($frame, "lunarYear"),
    $verifiedLifeBureau,
  ]);
  dynamic $verifiedDecadalBranch = (truth((maybeGet($sourceDecadal, "verified") == true))
      ? get($sourceDecadal, "branch")
      : absent);
  dynamic $sourceMinorLimit = callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
    get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
    get($natal, "gender"),
    $nominalAge,
  ]);
  dynamic $sourceMinor = both(
    $sourceMinorLimit,
    () => <String, dynamic>{
      ...fields($sourceMinorLimit),
      "verified": (truth($minor) ? (get($sourceMinorLimit, "branch") == $minorBranch) : absent),
    },
  );
  dynamic $verifiedMinorBranch = (truth((maybeGet($sourceMinor, "verified") == true))
      ? get($sourceMinor, "branch")
      : absent);
  dynamic $expectedBody = get(
    callFn(v40_ziwei_body_limits_quanshuBodyLifePositions, <dynamic>[
      get($basis, "birthMonth"),
      get($basis, "birthHour"),
    ]),
    "bodyBranch",
  );
  dynamic $bodySeats = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "isBodyPalace") == true);
    },
  ]);
  dynamic $bodyBranch =
      (((truth((get($bodySeats, "length") == 1)) &&
              truth((get(get($bodySeats, keyOf(0)), "earthlyBranch") == $expectedBody))) &&
          truth((get($natal, "earthlyBranchOfBodyPalace") == $expectedBody)))
      ? $expectedBody
      : absent);
  dynamic $limitRelations = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "decadalRelation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$verifiedDecadalBranch, $branch]),
      "minorRelation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$verifiedMinorBranch, $branch]),
    };
  };
  dynamic $yearContacts = <String, dynamic>{
    "decadalRelation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$decadalBranch, $annualBranch]),
    "minorRelation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$minorBranch, $annualBranch]),
  };
  dynamic $opposed = (dynamic self, List argv) {
    dynamic $relation = arg(argv, 0);
    return (truth(($relation == absent)) ? absent : ($relation == "冲"));
  };
  dynamic $verifiedYearContacts = callFn($limitRelations, <dynamic>[$annualBranch]);
  dynamic $decadalOpposed = callFn($opposed, <dynamic>[get($verifiedYearContacts, "decadalRelation")]);
  dynamic $verifiedMinorOpposed = callFn($opposed, <dynamic>[get($verifiedYearContacts, "minorRelation")]);
  dynamic $anyVerifiedOpposed = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    <dynamic>[$decadalOpposed, $verifiedMinorOpposed],
  ]);
  dynamic $auxiliary = callFn(v35_ziwei_source_support_quanshuAuxiliaryPositions, <dynamic>[
    get($basis, "birthMonth"),
    get($basis, "birthHour"),
    get($basis, "birthStem"),
  ]);
  dynamic $archiveBranch = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    dynamic $positions = invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        return invoke(
          invoke(
            <dynamic>[
              ...valuesOf(get($palace, "majorStars")),
              ...valuesOf(get($palace, "minorStars")),
              ...valuesOf(get($palace, "adjectiveStars")),
            ],
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $star = arg(argv, 0);
                return (get($star, "name") == $name);
              },
            ],
          ),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              return get($palace, "earthlyBranch");
            },
          ],
        );
      },
    ]);
    return (truth((get($positions, "length") == 1)) ? get($positions, keyOf(0)) : absent);
    return absent;
  };
  dynamic $archivedAuxiliaryBranch = (dynamic self, List argv) {
    dynamic $name = arg(argv, 0);
    dynamic $branch = callFn($archiveBranch, <dynamic>[$name]);
    return (truth(
          maybeInvoke(
            maybeGet(
              invoke(get($natal, "palaces"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "earthlyBranch") == $branch);
                },
              ]),
              "minorStars",
            ),
            "some",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "name") == $name);
              },
            ],
          ),
        )
        ? $branch
        : absent);
    return absent;
  };
  dynamic $verifiedAuxiliary = invoke(get($auxiliary, "named"), "map", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $star = get(temp2, "star");
      dynamic $branch = get(temp2, "branch");
      return <String, dynamic>{
        "star": $star,
        "branch": (truth((callFn($archivedAuxiliaryBranch, <dynamic>[$star]) == $branch)) ? $branch : absent),
      };
    },
  ]);
  dynamic $verifiedNatalYangTuo = invoke(
    <dynamic>[
      <String, dynamic>{"star": "擎羊", "branch": get($basis, "qingyangBranch")},
      <String, dynamic>{"star": "陀罗", "branch": get($basis, "tuoluoBranch")},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $star = get(temp3, "star");
        dynamic $branch = get(temp3, "branch");
        return <String, dynamic>{
          "star": $star,
          "branch": (truth((callFn($archivedAuxiliaryBranch, <dynamic>[$star]) == $branch)) ? $branch : absent),
        };
      },
    ],
  );
  dynamic $sourceHorse = callFn(v41_ziwei_firebell_quanshuHorseBranch, <dynamic>[
    get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
  ]);
  dynamic $natalHorseBranch = (truth((callFn($archiveBranch, <dynamic>["天马"]) == $sourceHorse))
      ? $sourceHorse
      : absent);
  dynamic $archivedNobles = invoke(<dynamic>["天魁", "天钺"], "map", <dynamic>[$archivedAuxiliaryBranch]);
  dynamic $verifiedNobles = invoke(get($auxiliary, "noblePair"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $branch = arg(argv, 0);
      return <String, dynamic>{
        "star": "魁钺组",
        "branch":
            (truth(
              (get(
                    invoke($archivedNobles, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $candidate = arg(argv, 0);
                        return ($candidate == $branch);
                      },
                    ]),
                    "length",
                  ) ==
                  1),
            )
            ? $branch
            : absent),
      };
    },
  ]);
  dynamic $verifiedBellNatalAid = <dynamic>[
    <String, dynamic>{
      "star": "禄存",
      "branch": (truth((callFn($archivedAuxiliaryBranch, <dynamic>["禄存"]) == get($basis, "lucunBranch")))
          ? get($basis, "lucunBranch")
          : absent),
    },
    <String, dynamic>{
      "star": "天马",
      "branch": (truth((callFn($archivedAuxiliaryBranch, <dynamic>["天马"]) == $sourceHorse)) ? $sourceHorse : absent),
    },
    ...valuesOf($verifiedNobles),
  ];
  dynamic $archivedMajors = invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $branch = callFn($archiveBranch, <dynamic>[$star]);
      dynamic $majorLayerVerified = maybeInvoke(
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
      );
      return <String, dynamic>{"star": $star, "branch": $branch, "majorLayerVerified": $majorLayerVerified};
      return absent;
    },
  ]);
  dynamic $principalPositions = <dynamic>[...valuesOf($archivedMajors), ...valuesOf($verifiedAuxiliary)];
  dynamic $verifiedMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $position = invoke($archivedMajors, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "star") == $star);
        },
      ]);
      return (truth((maybeGet($position, "majorLayerVerified") == true)) ? get($position, "branch") : absent);
      return absent;
    },
  ]);
  dynamic $expectedZiwei = callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[
    $natal,
    $verifiedLifeBureau,
  ]);
  dynamic $archivedZiwei = invoke($verifiedMajors, "get", <dynamic>["紫微"]);
  dynamic $ziweiBirthAnchorVerified = ((truth(($expectedZiwei == absent)) || truth(($archivedZiwei == absent)))
      ? absent
      : ($expectedZiwei == $archivedZiwei));
  dynamic $anchoredMajor = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return (truth(($ziweiBirthAnchorVerified == true)) ? invoke($verifiedMajors, "get", <dynamic>[$star]) : absent);
  };
  dynamic $birthAnchoredMajorBranches = invoke(objectClass, "fromEntries", <dynamic>[
    invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return <dynamic>[
          $star,
          callFn($anchoredMajor, <dynamic>[$star]),
        ];
      },
    ]),
  ]);
  dynamic $xiangBranch = maybeGet(
    invoke($principalPositions, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "天相");
      },
    ]),
    "branch",
  );
  dynamic $xiangGrowth = ((truth($xiangBranch) && truth($verifiedLifeBureau))
      ? callFn(v32_ziwei_growth_stages_quanshuGrowthAtBranch, <dynamic>[
          $verifiedLifeBureau,
          get($natal, "gender"),
          $xiangBranch,
        ])
      : absent);
  dynamic $locateAuxiliary = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return <String, dynamic>{
      "star": $star,
      "branch": maybeGet(
        invoke($verifiedAuxiliary, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == $star);
          },
        ]),
        "branch",
      ),
    };
  };
  dynamic $relief = invoke(
    <dynamic>[
      <String, dynamic>{
        "name": "紫微天府",
        "stars": invoke(
          <dynamic>["紫微", "天府"],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return <String, dynamic>{
                "star": $star,
                "branch": callFn($anchoredMajor, <dynamic>[$star]),
              };
            },
          ],
        ),
      },
      <String, dynamic>{
        "name": "文昌文曲",
        "stars": invoke(<dynamic>["文昌", "文曲"], "map", <dynamic>[$locateAuxiliary]),
      },
      <String, dynamic>{
        "name": "左辅右弼",
        "stars": invoke(<dynamic>["左辅", "右弼"], "map", <dynamic>[$locateAuxiliary]),
      },
      <String, dynamic>{
        "name": "魁钺无序组",
        "stars": invoke(get($auxiliary, "noblePair"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $branch = arg(argv, 0);
            return <String, dynamic>{"star": "魁钺组", "branch": $branch};
          },
        ]),
      },
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        dynamic $stars = invoke(get($group, "stars"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              ...fields(callFn($limitRelations, <dynamic>[get($row, "branch")])),
            };
          },
        ]);
        return <String, dynamic>{
          ...fields($group),
          "stars": $stars,
          "decadalPair": callFn(v50_ziwei_limit_branches_all, <dynamic>[
            invoke($stars, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($row, "decadalRelation")]);
              },
            ]),
          ]),
        };
        return absent;
      },
    ],
  );
  dynamic $decadalReliefAspects = invoke($relief, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp4 = arg(argv, 0);
      dynamic $name = get(temp4, "name");
      dynamic $stars = get(temp4, "stars");
      return <String, dynamic>{
        "name": $name,
        "stars": invoke($stars, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (callFn(v50_ziwei_limit_branches_inAspect, <dynamic>[get($row, "decadalRelation")]) == true);
          },
        ]),
        "present": callFn(v50_ziwei_limit_branches_any, <dynamic>[
          invoke($stars, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v50_ziwei_limit_branches_inAspect, <dynamic>[get($row, "decadalRelation")]);
            },
          ]),
        ]),
      };
    },
  ]);
  dynamic $crossGroupRelief = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    invoke($decadalReliefAspects, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $first = arg(argv, 0);
        dynamic $index = arg(argv, 1);
        return invoke(invoke($decadalReliefAspects, "slice", <dynamic>[plus($index, 1)]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $second = arg(argv, 0);
            return callFn(v50_ziwei_limit_branches_all, <dynamic>[
              <dynamic>[get($first, "present"), get($second, "present")],
            ]);
          },
        ]);
      },
    ]),
  ]);
  dynamic $fireBell = callFn(v31_ziwei_firebell_positions_readQuanshuArchivedFireBell, <dynamic>[
    $natal,
    get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
    get(get(get(get($natal, "rawDates"), "chineseDate"), "hourly"), keyOf(1)),
  ]);
  dynamic $voids = callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal]);
  dynamic $skyBranch = (truth(get($voids, "ready"))
      ? get($voids, "skyBranch")
      : (truth(hasKey($voids, "verifiedSkyBranch")) ? get($voids, "verifiedSkyBranch") : absent));
  dynamic $robberyBranch = (truth(get($voids, "ready"))
      ? get($voids, "robberyBranch")
      : (truth(hasKey($voids, "verifiedRobberyBranch")) ? get($voids, "verifiedRobberyBranch") : absent));
  dynamic $shangShi = invoke(
    callFn(v45_ziwei_source_year_quanshuShangShiPalaces, <dynamic>[get($basis, "lifeIndex")]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp5 = arg(argv, 0);
        dynamic $star = get(temp5, "star");
        dynamic $name = get(temp5, "name");
        dynamic $index = get(temp5, "index");
        dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "index") == $index);
          },
        ]);
        dynamic $branch =
            ((truth((maybeGet($palace, "name") == $name)) &&
                truth((callFn($archiveBranch, <dynamic>[$star]) == get($palace, "earthlyBranch"))))
            ? get($palace, "earthlyBranch")
            : absent);
        dynamic $verifiedBranch =
            (truth(
              maybeInvoke(maybeGet($palace, "adjectiveStars"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "name") == $star);
                },
              ]),
            )
            ? $branch
            : absent);
        return <String, dynamic>{"star": $star, "branch": $branch, "verifiedBranch": $verifiedBranch};
        return absent;
      },
    ],
  );
  dynamic $verifiedShangShi = invoke($shangShi, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp6 = arg(argv, 0);
      dynamic $star = get(temp6, "star");
      dynamic $verifiedBranch = get(temp6, "verifiedBranch");
      return <String, dynamic>{"star": $star, "branch": $verifiedBranch};
    },
  ]);
  dynamic $shangShiPairKnown = invoke($shangShi, "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") != absent);
    },
  ]);
  dynamic $locateAdverseGroup = (dynamic self, List argv) {
    final temp7 = arg(argv, 0);
    dynamic $name = get(temp7, "name");
    dynamic $positions = get(temp7, "stars");
    dynamic $stars = invoke($positions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          ...fields(callFn($limitRelations, <dynamic>[get($row, "branch")])),
        };
      },
    ]);
    return <String, dynamic>{
      "name": $name,
      "stars": $stars,
      "decadalPair": callFn(v50_ziwei_limit_branches_all, <dynamic>[
        <dynamic>[
          $decadalOpposed,
          ...valuesOf(
            invoke($stars, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($row, "decadalRelation")]);
              },
            ]),
          ),
        ],
      ]),
      "minorPair": (truth(($verifiedMinorBranch == absent))
          ? absent
          : callFn(v50_ziwei_limit_branches_all, <dynamic>[
              <dynamic>[
                $verifiedMinorOpposed,
                ...valuesOf(
                  invoke($stars, "map", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($row, "minorRelation")]);
                    },
                  ]),
                ),
              ],
            ])),
    };
    return absent;
  };
  dynamic $adverse = invoke(
    <dynamic>[
      <String, dynamic>{
        "name": "羊陀",
        "stars": <dynamic>[
          <String, dynamic>{"star": "擎羊", "branch": get($basis, "qingyangBranch")},
          <String, dynamic>{"star": "陀罗", "branch": get($basis, "tuoluoBranch")},
        ],
      },
      <String, dynamic>{"name": "归档火铃", "stars": get($fireBell, "verifiedArchivedFireBell")},
      <String, dynamic>{
        "name": "古空劫",
        "stars": <dynamic>[
          <String, dynamic>{"star": "古天空", "branch": $skyBranch},
          <String, dynamic>{"star": "地劫", "branch": $robberyBranch},
        ],
      },
      <String, dynamic>{
        "name": "伤使",
        "stars": invoke($shangShi, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp8 = arg(argv, 0);
            dynamic $star = get(temp8, "star");
            dynamic $branch = get(temp8, "branch");
            return <String, dynamic>{"star": $star, "branch": (truth($shangShiPairKnown) ? $branch : absent)};
          },
        ]),
      },
    ],
    "map",
    <dynamic>[$locateAdverseGroup],
  );
  dynamic $annualOppositionAdverse = invoke($adverse, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      if (truth((get($group, "name") == "羊陀"))) {
        return callFn($locateAdverseGroup, <dynamic>[
          <String, dynamic>{"name": get($group, "name"), "stars": $verifiedNatalYangTuo},
        ]);
      }
      if (truth((get($group, "name") == "伤使"))) {
        return callFn($locateAdverseGroup, <dynamic>[
          <String, dynamic>{"name": get($group, "name"), "stars": $verifiedShangShi},
        ]);
      }
      return $group;
      return absent;
    },
  ]);
  dynamic $helperPositions = invoke($relief, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $group = arg(argv, 0);
      return get($group, "stars");
    },
  ]);
  dynamic $adversePositions = (dynamic self, List argv) {
    dynamic $groups = arg(argv, 0);
    return invoke($groups, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(get($group, "stars"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{
              ...fields($row),
              "star": (truth((get($group, "name") == "归档火铃")) ? plus("归档", get($row, "star")) : get($row, "star")),
            };
          },
        ]);
      },
    ]);
  };
  dynamic $oppositionAdversePositions = callFn($adversePositions, <dynamic>[$annualOppositionAdverse]);
  dynamic $annualAdverseGuards = invoke(
    invoke($oppositionAdversePositions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "branch") == $annualBranch);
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
  dynamic $annualAdverseGuard = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    invoke($oppositionAdversePositions, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth((get($row, "branch") == absent)) ? absent : (get($row, "branch") == $annualBranch));
      },
    ]),
  ]);
  dynamic $annualAdverseContacts = invoke($oppositionAdversePositions, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp9 = arg(argv, 0);
      dynamic $star = get(temp9, "star");
      dynamic $branch = get(temp9, "branch");
      return <String, dynamic>{
        "star": $star,
        "branch": $branch,
        "relation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$annualBranch, $branch]),
      };
    },
  ]);
  dynamic $annualTrineAdverse = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    invoke($annualAdverseContacts, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth((get($row, "relation") == absent)) ? absent : (get($row, "relation") == "三合"));
      },
    ]),
  ]);
  dynamic $annualMingFixedSha = invoke(get($fireBell, "quanshuFixedFireBell"), "map", <dynamic>[
    (dynamic self, List argv) {
      final temp10 = arg(argv, 0);
      dynamic $star = get(temp10, "star");
      dynamic $branch = get(temp10, "branch");
      return <String, dynamic>{
        "star": $star,
        "branch": $branch,
        "annualRelation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$annualBranch, $branch]),
        ...fields(callFn($limitRelations, <dynamic>[$branch])),
      };
    },
  ]);
  dynamic $annualMingFixedOppositionShaCandidate = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    <dynamic>[
      callFn(v50_ziwei_limit_branches_all, <dynamic>[
        <dynamic>[
          $decadalOpposed,
          callFn(v50_ziwei_limit_branches_any, <dynamic>[
            invoke($annualMingFixedSha, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v50_ziwei_limit_branches_seated, <dynamic>[get($row, "decadalRelation")]);
              },
            ]),
          ]),
        ],
      ]),
      callFn(v50_ziwei_limit_branches_all, <dynamic>[
        <dynamic>[
          $verifiedMinorOpposed,
          callFn(v50_ziwei_limit_branches_any, <dynamic>[
            invoke($annualMingFixedSha, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v50_ziwei_limit_branches_seated, <dynamic>[get($row, "minorRelation")]);
              },
            ]),
          ]),
        ],
      ]),
      callFn(v50_ziwei_limit_branches_all, <dynamic>[
        <dynamic>[
          $anyVerifiedOpposed,
          callFn(v50_ziwei_limit_branches_any, <dynamic>[
            invoke($annualMingFixedSha, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either((get($row, "annualRelation") == "守"), () => (get($row, "annualRelation") == "三合"));
              },
            ]),
          ]),
        ],
      ]),
    ],
  ]);
  dynamic $seatEvidence = invoke(
    <dynamic>[
      <String, dynamic>{
        "scope": "decadal",
        "branch": $verifiedDecadalBranch,
        "opposed": $decadalOpposed,
        "field": "decadalRelation",
      },
      <String, dynamic>{
        "scope": "minor",
        "branch": $verifiedMinorBranch,
        "opposed": $verifiedMinorOpposed,
        "field": "minorRelation",
      },
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp11 = arg(argv, 0);
        dynamic $scope = get(temp11, "scope");
        dynamic $branch = get(temp11, "branch");
        dynamic $opposed = get(temp11, "opposed");
        dynamic $field = get(temp11, "field");
        dynamic $relation = (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (truth(($branch == absent)) ? absent : get($row, keyOf($field)));
        };
        dynamic $helperRelations = invoke($helperPositions, "map", <dynamic>[$relation]);
        dynamic $adverseRelations = invoke($oppositionAdversePositions, "map", <dynamic>[$relation]);
        return <String, dynamic>{
          "scope": $scope,
          "branch": $branch,
          "opposed": $opposed,
          "helperGuards": invoke(
            invoke($helperPositions, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (callFn($relation, <dynamic>[$row]) == "守");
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
          "adverseGuards": invoke(
            invoke($oppositionAdversePositions, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (callFn($relation, <dynamic>[$row]) == "守");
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
          "hasHelperGuard": callFn(v50_ziwei_limit_branches_any, <dynamic>[
            invoke($helperRelations, "map", <dynamic>[v50_ziwei_limit_branches_seated]),
          ]),
          "hasOpposedAdverseGuard": callFn(v50_ziwei_limit_branches_all, <dynamic>[
            <dynamic>[
              $opposed,
              callFn(v50_ziwei_limit_branches_any, <dynamic>[
                invoke($adverseRelations, "map", <dynamic>[v50_ziwei_limit_branches_seated]),
              ]),
            ],
          ]),
          "opposedCounts": (truth(($opposed == true))
              ? <String, dynamic>{
                  "visibleHelpers": get(
                    invoke($helperRelations, "filter", <dynamic>[v50_ziwei_limit_branches_inArea]),
                    "length",
                  ),
                  "unresolvedHelpers": get(
                    invoke($helperRelations, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $relation = arg(argv, 0);
                        return ($relation == absent);
                      },
                    ]),
                    "length",
                  ),
                  "visibleAdverse": get(
                    invoke($adverseRelations, "filter", <dynamic>[v50_ziwei_limit_branches_inArea]),
                    "length",
                  ),
                  "unresolvedAdverse": get(
                    invoke($adverseRelations, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $relation = arg(argv, 0);
                        return ($relation == absent);
                      },
                    ]),
                    "length",
                  ),
                }
              : absent),
        };
        return absent;
      },
    ],
  );
  dynamic $atChenXu = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return (truth(($branch == absent)) ? absent : invoke(<dynamic>["辰", "戌"], "includes", <dynamic>[$branch]));
  };
  dynamic $decadalAtChenXu = callFn($atChenXu, <dynamic>[$verifiedDecadalBranch]);
  dynamic $minorAtChenXu = callFn($atChenXu, <dynamic>[$verifiedMinorBranch]);
  dynamic $eitherAtChenXu = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    <dynamic>[$decadalAtChenXu, $minorAtChenXu],
  ]);
  dynamic $distinctLimits = ((truth(($verifiedDecadalBranch == absent)) || truth(($verifiedMinorBranch == absent)))
      ? absent
      : ($verifiedDecadalBranch != $verifiedMinorBranch));
  dynamic $birthYearClause = invoke(<dynamic>["己", "辛", "壬"], "includes", <dynamic>[get($basis, "birthStem")]);
  dynamic $changQu = invoke(
    <dynamic>["文昌", "文曲"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        final temp12 = callFn($locateAuxiliary, <dynamic>[$star]);
        dynamic $branch = get(temp12, "branch");
        dynamic $relations = callFn($limitRelations, <dynamic>[$branch]);
        dynamic $grade = (truth($branch)
            ? callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, $branch])
            : absent);
        dynamic $atTemple = (truth(($branch == absent)) ? absent : ($grade == "庙"));
        dynamic $bothLimitsContact = callFn(v50_ziwei_limit_branches_all, <dynamic>[
          <dynamic>[
            callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($relations, "decadalRelation")]),
            callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($relations, "minorRelation")]),
          ],
        ]);
        dynamic $atOtherLimit = (dynamic self, List argv) {
          dynamic $meets = arg(argv, 0);
          return callFn(v50_ziwei_limit_branches_any, <dynamic>[
            <dynamic>[
              callFn(v50_ziwei_limit_branches_all, <dynamic>[
                <dynamic>[
                  $decadalAtChenXu,
                  callFn($meets, <dynamic>[get($relations, "minorRelation")]),
                ],
              ]),
              callFn(v50_ziwei_limit_branches_all, <dynamic>[
                <dynamic>[
                  $minorAtChenXu,
                  callFn($meets, <dynamic>[get($relations, "decadalRelation")]),
                ],
              ]),
            ],
          ]);
        };
        return <String, dynamic>{
          "star": $star,
          "branch": $branch,
          "grade": $grade,
          ...fields($relations),
          "atChenXuLimit": callFn(v50_ziwei_limit_branches_any, <dynamic>[
            <dynamic>[
              callFn(v50_ziwei_limit_branches_all, <dynamic>[
                <dynamic>[
                  $decadalAtChenXu,
                  callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($relations, "decadalRelation")]),
                ],
              ]),
              callFn(v50_ziwei_limit_branches_all, <dynamic>[
                <dynamic>[
                  $minorAtChenXu,
                  callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($relations, "minorRelation")]),
                ],
              ]),
            ],
          ]),
          "bothLimitsMeet": callFn(v50_ziwei_limit_branches_all, <dynamic>[
            <dynamic>[$eitherAtChenXu, $bothLimitsContact],
          ]),
          "templeAtOtherLimit": callFn(v50_ziwei_limit_branches_all, <dynamic>[
            <dynamic>[
              $atTemple,
              callFn($atOtherLimit, <dynamic>[v50_ziwei_limit_branches_seated]),
            ],
          ]),
          "templeAspectAtOtherLimit": callFn(v50_ziwei_limit_branches_all, <dynamic>[
            <dynamic>[
              $atTemple,
              callFn($atOtherLimit, <dynamic>[v50_ziwei_limit_branches_inAspect]),
            ],
          ]),
          "templeBothLimitsMeet": callFn(v50_ziwei_limit_branches_all, <dynamic>[
            <dynamic>[
              $atTemple,
              $bothLimitsContact,
              callFn(v50_ziwei_limit_branches_any, <dynamic>[
                <dynamic>[
                  callFn(v50_ziwei_limit_branches_seated, <dynamic>[get($relations, "decadalRelation")]),
                  callFn(v50_ziwei_limit_branches_seated, <dynamic>[get($relations, "minorRelation")]),
                  $distinctLimits,
                ],
              ]),
            ],
          ]),
        };
        return absent;
      },
    ],
  );
  final temp13 = valuesOf($changQu).toList();
  dynamic $chang = arg(temp13, 0);
  dynamic $qu = arg(temp13, 1);
  dynamic $zhouChangQuCoSeat = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      $birthYearClause,
      callFn(v50_ziwei_limit_branches_seated, <dynamic>[
        callFn(v50_ziwei_limit_branches_contact, <dynamic>[get($chang, "branch"), get($qu, "branch")]),
      ]),
    ],
  ]);
  dynamic $zhouChangQuTempleLifeDoubleGuardCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      $zhouChangQuCoSeat,
      (truth((get($chang, "grade") == absent)) ? absent : (get($chang, "grade") == "庙")),
      (truth((get($qu, "grade") == absent)) ? absent : (get($qu, "grade") == "庙")),
      callFn($atChenXu, <dynamic>[get($basis, "lifeBranch")]),
      callFn(v50_ziwei_limit_branches_seated, <dynamic>[
        callFn(v50_ziwei_limit_branches_contact, <dynamic>[get($basis, "lifeBranch"), $verifiedDecadalBranch]),
      ]),
      callFn(v50_ziwei_limit_branches_seated, <dynamic>[
        callFn(v50_ziwei_limit_branches_contact, <dynamic>[get($basis, "lifeBranch"), $annualBranch]),
      ]),
    ],
  ]);
  dynamic $zhouTempleExceptionAbsent = (truth(($zhouChangQuTempleLifeDoubleGuardCandidate == absent))
      ? absent
      : (!truth($zhouChangQuTempleLifeDoubleGuardCandidate)));
  dynamic $zhouChangQuChenXuDecadalCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[$zhouChangQuCoSeat, $decadalAtChenXu, $zhouTempleExceptionAbsent],
  ]);
  dynamic $zhouChangQuChenXuAnnualCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      $zhouChangQuCoSeat,
      callFn($atChenXu, <dynamic>[$annualBranch]),
      $zhouTempleExceptionAbsent,
    ],
  ]);
  dynamic $natalChangQuLifeWithChenXuLimits = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      $decadalAtChenXu,
      $minorAtChenXu,
      $distinctLimits,
      callFn(v50_ziwei_limit_branches_seated, <dynamic>[
        callFn(v50_ziwei_limit_branches_contact, <dynamic>[get($basis, "lifeBranch"), get($chang, "branch")]),
      ]),
      callFn(v50_ziwei_limit_branches_seated, <dynamic>[
        callFn(v50_ziwei_limit_branches_contact, <dynamic>[get($basis, "lifeBranch"), get($qu, "branch")]),
      ]),
    ],
  ]);
  dynamic $mingChenXuNatalChangQuLifeCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      invoke(<dynamic>["辛", "壬"], "includes", <dynamic>[get($basis, "birthStem")]),
      $natalChangQuLifeWithChenXuLimits,
    ],
  ]);
  dynamic $threeVolumeJiChenXuNatalChangQuLifeCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[(get($basis, "birthStem") == "己"), $natalChangQuLifeWithChenXuLimits],
  ]);
  dynamic $chenXuNatalChangQuLifeWitness = (truth(($natalChangQuLifeWithChenXuLimits == true))
      ? <String, dynamic>{
          "birthStem": get($basis, "birthStem"),
          "lifeBranch": get($basis, "lifeBranch"),
          "stars": invoke(
            <dynamic>[$chang, $qu],
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                final temp14 = arg(argv, 0);
                dynamic $star = get(temp14, "star");
                dynamic $branch = get(temp14, "branch");
                return <String, dynamic>{"star": $star, "branch": $branch};
              },
            ],
          ),
          "decadalBranch": $verifiedDecadalBranch,
          "minorBranch": $verifiedMinorBranch,
        }
      : absent);
  dynamic $sharedStarAtBoth = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    invoke($changQu, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "bothLimitsMeet");
      },
    ]),
  ]);
  dynamic $splitStarContacts = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    <dynamic>[
      callFn(v50_ziwei_limit_branches_all, <dynamic>[
        <dynamic>[
          callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($chang, "decadalRelation")]),
          callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($qu, "minorRelation")]),
        ],
      ]),
      callFn(v50_ziwei_limit_branches_all, <dynamic>[
        <dynamic>[
          callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($qu, "decadalRelation")]),
          callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($chang, "minorRelation")]),
        ],
      ]),
    ],
  ]);
  dynamic $annualQishaBranch = callFn($anchoredMajor, <dynamic>["七杀"]);
  dynamic $qishaBranch = maybeGet(
    invoke($principalPositions, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "七杀");
      },
    ]),
    "branch",
  );
  dynamic $tianfuBranch = maybeGet(
    invoke($principalPositions, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") == "天府");
      },
    ]),
    "branch",
  );
  dynamic $qishaTianfuRelation = callFn(v50_ziwei_limit_branches_contact, <dynamic>[$qishaBranch, $tianfuBranch]);
  dynamic $qishaLimits = invoke(
    <dynamic>[
      <dynamic>["decadal", $decadalBranch],
      <dynamic>["minor", $minorBranch],
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp15 = valuesOf(arg(argv, 0)).toList();
        dynamic $scope = arg(temp15, 0);
        dynamic $branch = arg(temp15, 1);
        return <String, dynamic>{
          "scope": $scope,
          "branch": $branch,
          "qishaRelation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$branch, $qishaBranch]),
          "tianfuRelation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$branch, $tianfuBranch]),
        };
      },
    ],
  );
  dynamic $qishaGuardsLimit = callFn(v50_ziwei_limit_branches_any, <dynamic>[
    invoke($qishaLimits, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v50_ziwei_limit_branches_seated, <dynamic>[get($row, "qishaRelation")]);
      },
    ]),
  ]);
  dynamic $qishaTianfuAtLimitCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      callFn($opposed, <dynamic>[$qishaTianfuRelation]),
      $qishaGuardsLimit,
    ],
  ]);
  dynamic $qishaTianfuBothLimitsCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      $qishaTianfuAtLimitCandidate,
      ...valuesOf(
        invoke($qishaLimits, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v50_ziwei_limit_branches_inArea, <dynamic>[get($row, "qishaRelation")]);
          },
        ]),
      ),
    ],
  ]);
  dynamic $qishaAdverseContacts = invoke(
    invoke(callFn($adversePositions, <dynamic>[$adverse]), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(<dynamic>["擎羊", "陀罗", "归档火星", "归档铃星"], "includes", <dynamic>[get($row, "star")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp16 = arg(argv, 0);
        dynamic $star = get(temp16, "star");
        dynamic $branch = get(temp16, "branch");
        return <String, dynamic>{
          "star": $star,
          "branch": $branch,
          "relation": callFn(v50_ziwei_limit_branches_contact, <dynamic>[$qishaBranch, $branch]),
        };
      },
    ],
  );
  dynamic $qishaAdverseAtLimitCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      $qishaGuardsLimit,
      callFn(v50_ziwei_limit_branches_any, <dynamic>[
        invoke($qishaAdverseContacts, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v50_ziwei_limit_branches_seated, <dynamic>[get($row, "relation")]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $annualOpposedDecadalFullReliefCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      $decadalOpposed,
      ...valuesOf(
        invoke($relief, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "decadalPair");
          },
        ]),
      ),
    ],
  ]);
  dynamic $annualOpposedDecadalVerifiedFullReliefCandidate = callFn(v50_ziwei_limit_branches_all, <dynamic>[
    <dynamic>[
      $annualOpposedDecadalFullReliefCandidate,
      ...valuesOf(
        invoke($verifiedNobles, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v50_ziwei_limit_branches_inArea, <dynamic>[
              get(callFn($limitRelations, <dynamic>[get($row, "branch")]), "decadalRelation"),
            ]);
          },
        ]),
      ),
    ],
  ]);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v50_ziwei_limit_branches_quanshuLimitBranchesPolicy, "profile"),
    "lunarYear": get($frame, "lunarYear"),
    "annualBranch": $annualBranch,
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "bodyBranch": $bodyBranch,
    "yearContacts": $yearContacts,
    "relief": $relief,
    "adverse": $adverse,
    "seatEvidence": $seatEvidence,
    "birthStem": get($basis, "birthStem"),
    "principalPositions": $principalPositions,
    "verifiedMajorBranches": invoke(objectClass, "fromEntries", <dynamic>[$verifiedMajors]),
    "birthAnchoredMajorBranches": $birthAnchoredMajorBranches,
    "ziweiBirthAnchorVerified": $ziweiBirthAnchorVerified,
    "verifiedTianliangBranch": invoke($verifiedMajors, "get", <dynamic>["天梁"]),
    "verifiedWuquBranch": invoke($verifiedMajors, "get", <dynamic>["武曲"]),
    "verifiedPojunBranch": invoke($verifiedMajors, "get", <dynamic>["破军"]),
    "verifiedLianzhenBranch": invoke($verifiedMajors, "get", <dynamic>["廉贞"]),
    "verifiedSunBranch": invoke($verifiedMajors, "get", <dynamic>["太阳"]),
    "verifiedTaiyinBranch": invoke($verifiedMajors, "get", <dynamic>["太阴"]),
    "verifiedJumenBranch": invoke($verifiedMajors, "get", <dynamic>["巨门"]),
    "starPlacementProof": v50_ziwei_limit_branches_quanshuMajorPlacementProof,
    "xiangGrowth": $xiangGrowth,
    "natalLucunBranch": get($basis, "lucunBranch"),
    "natalHorseBranch": $natalHorseBranch,
    "verifiedNatalYangTuo": $verifiedNatalYangTuo,
    "verifiedBellNatalAid": $verifiedBellNatalAid,
    "verifiedShangShi": $verifiedShangShi,
    "jielanFireBell": get($fireBell, "jielanFireBell"),
    "quanshuFixedFireBell": get($fireBell, "quanshuFixedFireBell"),
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "annualMingFixedSha": $annualMingFixedSha,
    "annualMingFixedOppositionShaCandidate": $annualMingFixedOppositionShaCandidate,
    "annualOppositionProfile": get(v50_ziwei_limit_branches_quanshuLimitBranchesPolicy, "annualOpposition"),
    "sourceDecadal": $sourceDecadal,
    "sourceMinor": $sourceMinor,
    "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
    "annualDoubleVerifiedOppositionCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[$decadalOpposed, $verifiedMinorOpposed],
    ]),
    "decadalAtChenXu": $decadalAtChenXu,
    "minorAtChenXu": $minorAtChenXu,
    "changQu": $changQu,
    "annualReliefCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[
        $anyVerifiedOpposed,
        callFn(v50_ziwei_limit_branches_any, <dynamic>[
          invoke($relief, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "decadalPair");
            },
          ]),
        ]),
      ],
    ]),
    "annualOpposedDecadalFullReliefCandidate": $annualOpposedDecadalFullReliefCandidate,
    "annualOpposedDecadalVerifiedFullReliefCandidate": $annualOpposedDecadalVerifiedFullReliefCandidate,
    "annualCrossGroupReliefCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[$anyVerifiedOpposed, $crossGroupRelief],
    ]),
    "annualCrossGroupReliefWitnesses": invoke($decadalReliefAspects, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "present") == true);
      },
    ]),
    "annualOppositionAdverse": $annualOppositionAdverse,
    "annualAdverseCandidate": callFn(v50_ziwei_limit_branches_any, <dynamic>[
      invoke($annualOppositionAdverse, "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <dynamic>[get($row, "decadalPair"), get($row, "minorPair")];
        },
      ]),
    ]),
    "annualSeatedReliefCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[$anyVerifiedOpposed, get(get($seatEvidence, keyOf(0)), "hasHelperGuard")],
    ]),
    "annualSeatedAdverseCandidate": callFn(v50_ziwei_limit_branches_any, <dynamic>[
      invoke($seatEvidence, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "hasOpposedAdverseGuard");
        },
      ]),
    ]),
    "annualOpposedGuardCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[$anyVerifiedOpposed, $annualAdverseGuard],
    ]),
    "annualAdverseGuards": $annualAdverseGuards,
    "annualTrineAdverseCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[$anyVerifiedOpposed, $annualTrineAdverse],
    ]),
    "annualTrineAdverseWitnesses": invoke($annualAdverseContacts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "relation") == "三合");
      },
    ]),
    "annualOpposedQishaCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[
        $anyVerifiedOpposed,
        callFn($opposed, <dynamic>[
          callFn(v50_ziwei_limit_branches_contact, <dynamic>[$annualBranch, $annualQishaBranch]),
        ]),
      ],
    ]),
    "annualQishaBranch": $annualQishaBranch,
    "chenXuChangQuCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[
        $birthYearClause,
        callFn(v50_ziwei_limit_branches_any, <dynamic>[
          invoke($changQu, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "atChenXuLimit");
            },
          ]),
        ]),
      ],
    ]),
    "chenXuBothLimitsCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[$birthYearClause, $sharedStarAtBoth],
    ]),
    "chenXuSplitChangQuCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[
        $birthYearClause,
        $eitherAtChenXu,
        $splitStarContacts,
        (truth(($sharedStarAtBoth == absent)) ? absent : (!truth($sharedStarAtBoth))),
      ],
    ]),
    "chenXuTempleCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[
        $birthYearClause,
        callFn(v50_ziwei_limit_branches_any, <dynamic>[
          invoke($changQu, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "templeAtOtherLimit");
            },
          ]),
        ]),
      ],
    ]),
    "chenXuTempleAspectCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[
        $birthYearClause,
        callFn(v50_ziwei_limit_branches_any, <dynamic>[
          invoke($changQu, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "templeAspectAtOtherLimit");
            },
          ]),
        ]),
      ],
    ]),
    "templeChangQuBothLimitsCandidate": callFn(v50_ziwei_limit_branches_all, <dynamic>[
      <dynamic>[
        $birthYearClause,
        callFn(v50_ziwei_limit_branches_any, <dynamic>[
          invoke($changQu, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "templeBothLimitsMeet");
            },
          ]),
        ]),
      ],
    ]),
    "zhouChangQuChenXuDecadalCandidate": $zhouChangQuChenXuDecadalCandidate,
    "zhouChangQuChenXuAnnualCandidate": $zhouChangQuChenXuAnnualCandidate,
    "zhouChangQuTempleLifeDoubleGuardCandidate": $zhouChangQuTempleLifeDoubleGuardCandidate,
    "mingChenXuNatalChangQuLifeCandidate": $mingChenXuNatalChangQuLifeCandidate,
    "mingChenXuNatalChangQuLifeWitness": (truth(($mingChenXuNatalChangQuLifeCandidate == true))
        ? $chenXuNatalChangQuLifeWitness
        : absent),
    "threeVolumeJiChenXuNatalChangQuLifeCandidate": $threeVolumeJiChenXuNatalChangQuLifeCandidate,
    "threeVolumeJiChenXuNatalChangQuLifeWitness": (truth(($threeVolumeJiChenXuNatalChangQuLifeCandidate == true))
        ? $chenXuNatalChangQuLifeWitness
        : absent),
    "qishaTianfuAtLimitCandidate": $qishaTianfuAtLimitCandidate,
    "qishaTianfuBothLimitsCandidate": $qishaTianfuBothLimitsCandidate,
    "qishaAdverseAtLimitCandidate": $qishaAdverseAtLimitCandidate,
    "qishaAdverseGuards": invoke($qishaAdverseContacts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "relation") == "守");
      },
    ]),
    "qishaTianfu": <String, dynamic>{
      "qishaBranch": $qishaBranch,
      "tianfuBranch": $tianfuBranch,
      "relation": $qishaTianfuRelation,
      "limits": $qishaLimits,
      "qishaGrade": both(
        $qishaBranch,
        () => callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["七杀", $qishaBranch]),
      ),
      "tianfuGrade": both(
        $tianfuBranch,
        () => callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["天府", $tianfuBranch]),
      ),
    },
  };
  return absent;
}
