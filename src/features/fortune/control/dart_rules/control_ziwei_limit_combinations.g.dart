// GENERATED from src/features/fortune/control/ziwei-limit-combinations.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v47_ziwei_limit_combinations_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v47_ziwei_limit_combinations_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v47_ziwei_limit_combinations_namedMajors = <dynamic>["贪狼", "破军", "巨门", "廉贞"];
dynamic v47_ziwei_limit_combinations_branchOfYear = (dynamic self, List argv) {
  dynamic $year = arg(argv, 0);
  return get(v47_ziwei_limit_combinations_branches, keyOf(remainder(plus(remainder(($year - 4), 12), 12), 12)));
};
dynamic v47_ziwei_limit_combinations_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v47_ziwei_limit_combinations_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v47_ziwei_limit_combinations_quanshuLimitCombinationPolicy = <String, dynamic>{
  "profile": "quanshu-limit-combinations-v1",
  "yangTuo": "named-natal-co-seat-with-at-least-one-active-limit-seated",
  "fireBell": "verified-product-archive-one-companion-at-a-time",
  "tuoHelpers": "natal-tuo-trine-to-life-or-body-with-a-verified-helper-pair-and-limit-guard",
  "yangQuan": "natal-yang-and-qisha-with-a-verified-natal-or-year-quan-recipient-at-one-limit",
  "mingXingQiuSha": "quanshu-nanyangtang-blade-prison-kill-v1",
  "tanHao": "tanlang-and-pojun-at-separate-trine-seats-with-year-and-limit-guards",
  "fourMajors": "same-named-star-seated-in-one-limit-visible-to-both-and-to-body-or-life",
  "splitMajors": "distinct-named-majors-guarding-or-opposing-their-own-limit-with-separate-life-and-body-contacts",
  "scope": "one-candidate-and-half-open-natal-lunar-year-limit-intersection",
};
dynamic v47_ziwei_limit_combinations_quanshuLimitCombinations(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $frame = arg(argv, 1);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  if (((((truth((get($basis, "status") != "ready")) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[get($frame, "lunarYear")]))) ||
              truth(
                relation(
                  get($frame, "lunarYear"),
                  "<",
                  invoke(mathClass, "max", <dynamic>[get($basis, "birthYear"), 1]),
                ),
              )) ||
          truth(relation(get($frame, "lunarYear"), ">", 9998))) ||
      truth(
        (get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) !=
            callFn(v47_ziwei_limit_combinations_branchOfYear, <dynamic>[get($basis, "birthYear")])),
      ))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $annual = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "index") == get($frame, "yearIndex"));
    },
  ]);
  dynamic $decade = invoke(get($natal, "palaces"), "find", <dynamic>[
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
  if ((((!truth($annual) ||
              truth(
                (get($annual, "earthlyBranch") !=
                    callFn(v47_ziwei_limit_combinations_branchOfYear, <dynamic>[get($frame, "lunarYear")])),
              )) ||
          (truth((get($frame, "decadalIndex") != absent)) && !truth($decade))) ||
      (truth((get($frame, "minorIndex") != absent)) && !truth($minor)))) {
    return <String, dynamic>{"ready": false};
  }
  final temp1 = $annual;
  dynamic $annualBranch = get(temp1, "earthlyBranch");
  final temp2 = callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]);
  dynamic $verifiedLifeBureau = get(temp2, "verifiedLifeBureau");
  dynamic $sourceDecadal = callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
    $natal,
    $basis,
    $decade,
    get($frame, "lunarYear"),
    $verifiedLifeBureau,
  ]);
  dynamic $sourceMinor = callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
    get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
    get($natal, "gender"),
    plus((get($frame, "lunarYear") - get($basis, "birthYear")), 1),
  ]);
  dynamic $sourceMinorVerified = both(
    ($minor != absent),
    () => (get($minor, "earthlyBranch") == maybeGet($sourceMinor, "branch")),
  );
  dynamic $decadalBranch = (truth((maybeGet($sourceDecadal, "verified") == true))
      ? get($sourceDecadal, "branch")
      : absent);
  dynamic $minorBranch = (truth($sourceMinorVerified) ? maybeGet($sourceMinor, "branch") : absent);
  dynamic $body = callFn(v40_ziwei_body_limits_readQuanshuBodyNatal, <dynamic>[$natal]);
  dynamic $bodyBranch = (truth(get($body, "ready")) ? get($body, "bodyBranch") : absent);
  dynamic $relation = (dynamic self, List argv) {
    dynamic $focus = arg(argv, 0);
    dynamic $target = arg(argv, 1);
    return ((truth($focus) && truth($target))
        ? callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$focus, $target])
        : absent);
  };
  dynamic $atSeat = (dynamic self, List argv) {
    dynamic $contact = arg(argv, 0);
    return (truth(($contact == absent)) ? absent : ($contact == "守"));
  };
  dynamic $sees = (dynamic self, List argv) {
    dynamic $contact = arg(argv, 0);
    return (truth(($contact == absent)) ? absent : ($contact != "其他"));
  };
  dynamic $aspect = (dynamic self, List argv) {
    dynamic $contact = arg(argv, 0);
    return (truth(($contact == absent)) ? absent : either(($contact == "冲"), () => ($contact == "三合")));
  };
  dynamic $limitRelations = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "decadalRelation": callFn($relation, <dynamic>[$decadalBranch, $branch]),
      "minorRelation": callFn($relation, <dynamic>[$minorBranch, $branch]),
    };
  };
  dynamic $limitGuard = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    dynamic $limits = callFn($limitRelations, <dynamic>[$branch]);
    return callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      <dynamic>[
        callFn($atSeat, <dynamic>[get($limits, "decadalRelation")]),
        callFn($atSeat, <dynamic>[get($limits, "minorRelation")]),
      ],
    ]);
    return absent;
  };
  dynamic $archive = construct(mapFn, <dynamic>[]);
  for (final loop3 in valuesOf(get($natal, "palaces"))) {
    dynamic $palace = loop3;
    {
      for (final loop4 in valuesOf(<dynamic>["majorStars", "minorStars", "adjectiveStars"])) {
        dynamic $layer = loop4;
        {
          for (final loop5 in valuesOf(get($palace, keyOf($layer)))) {
            final temp6 = loop5;
            dynamic $name = get(temp6, "name");
            {
              invoke($archive, "set", <dynamic>[
                $name,
                (truth(invoke($archive, "has", <dynamic>[$name]))
                    ? absent
                    : <String, dynamic>{"branch": get($palace, "earthlyBranch"), "layer": $layer}),
              ]);
            }
          }
        }
      }
    }
  }
  dynamic $archiveMajor = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $row = invoke($archive, "get", <dynamic>[$star]);
    return (truth((maybeGet($row, "layer") == "majorStars")) ? get($row, "branch") : absent);
    return absent;
  };
  dynamic $verifiedMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[$archiveMajor]);
  dynamic $position = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return invoke($verifiedMajors, "get", <dynamic>[$star]);
  };
  dynamic $expectedZiwei = callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[
    $natal,
    $verifiedLifeBureau,
  ]);
  dynamic $birthAnchored =
      ((truth(($expectedZiwei != absent)) && truth(($expectedZiwei == callFn($position, <dynamic>["紫微"]))))
      ? true
      : absent);
  dynamic $fireBell = callFn(v41_ziwei_firebell_quanshuFireBellCondition, <dynamic>[
    $natal,
    get($annual, "index"),
    get($annual, "index"),
    get($frame, "lunarYear"),
    "yearly",
  ]);
  dynamic $starPairs = invoke(
    <dynamic>[
      <String, dynamic>{"primary": "陀罗", "companion": "太阳"},
      <String, dynamic>{"primary": "陀罗", "companion": "太阴"},
      <String, dynamic>{"primary": "擎羊", "companion": "贪狼"},
      <String, dynamic>{"primary": "陀罗", "companion": "贪狼"},
      <String, dynamic>{"primary": "擎羊", "companion": "巨门"},
      ...valuesOf(
        invoke(
          <dynamic>["擎羊", "陀罗"],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $primary = arg(argv, 0);
              return invoke(
                <dynamic>["火星", "铃星"],
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $companion = arg(argv, 0);
                    return <String, dynamic>{"primary": $primary, "companion": $companion};
                  },
                ],
              );
            },
          ],
        ),
      ),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        dynamic $primaryBranch = (truth((get($pair, "primary") == "擎羊"))
            ? get($basis, "qingyangBranch")
            : get($basis, "tuoluoBranch"));
        dynamic $archiveFireBell = invoke(<dynamic>["火星", "铃星"], "includes", <dynamic>[get($pair, "companion")]);
        dynamic $companionBranch = (truth($archiveFireBell)
            ? (truth(get($fireBell, "ready"))
                  ? maybeGet(
                      invoke(get($fireBell, "archivedFireBell"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "star") == get($pair, "companion"));
                        },
                      ]),
                      "branch",
                    )
                  : absent)
            : callFn($position, <dynamic>[get($pair, "companion")]));
        dynamic $sameSeat = (truth(($companionBranch == absent)) ? absent : ($primaryBranch == $companionBranch));
        dynamic $limits = callFn($limitRelations, <dynamic>[$primaryBranch]);
        return <String, dynamic>{
          ...fields($pair),
          "primaryBranch": $primaryBranch,
          "companionBranch": $companionBranch,
          "sameSeat": $sameSeat,
          "archiveFireBell": $archiveFireBell,
          ...fields($limits),
          "candidate": callFn(v47_ziwei_limit_combinations_all, <dynamic>[
            <dynamic>[
              $sameSeat,
              callFn(v47_ziwei_limit_combinations_any, <dynamic>[
                <dynamic>[
                  callFn($atSeat, <dynamic>[get($limits, "decadalRelation")]),
                  callFn($atSeat, <dynamic>[get($limits, "minorRelation")]),
                ],
              ]),
            ],
          ]),
        };
        return absent;
      },
    ],
  );
  dynamic $verifiedDoubleGuardPair = (dynamic self, List argv) {
    dynamic $primary = arg(argv, 0);
    dynamic $companion = arg(argv, 1);
    dynamic $pair = invoke($starPairs, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "primary") == $primary), () => (get($row, "companion") == $companion));
      },
    ]);
    dynamic $archived = invoke($archive, "get", <dynamic>[$primary]);
    dynamic $verifiedPrimary =
        ((truth((maybeGet($archived, "layer") == "minorStars")) &&
            truth((get($archived, "branch") == maybeGet($pair, "primaryBranch"))))
        ? true
        : absent);
    dynamic $candidate = callFn(v47_ziwei_limit_combinations_all, <dynamic>[
      <dynamic>[
        $birthAnchored,
        $verifiedPrimary,
        maybeGet($pair, "sameSeat"),
        callFn($atSeat, <dynamic>[maybeGet($pair, "decadalRelation")]),
        callFn($atSeat, <dynamic>[maybeGet($pair, "minorRelation")]),
      ],
    ]);
    return <String, dynamic>{"candidate": $candidate, "witness": (truth(($candidate == true)) ? $pair : absent)};
    return absent;
  };
  dynamic $mingBladeDark = callFn($verifiedDoubleGuardPair, <dynamic>["擎羊", "巨门"]);
  dynamic $mingTuoTanlang = callFn($verifiedDoubleGuardPair, <dynamic>["陀罗", "贪狼"]);
  dynamic $mingBladePeach = callFn($verifiedDoubleGuardPair, <dynamic>["擎羊", "贪狼"]);
  dynamic $majorContacts = invoke(v47_ziwei_limit_combinations_namedMajors, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $branch = callFn($position, <dynamic>[$star]);
      dynamic $limits = callFn($limitRelations, <dynamic>[$branch]);
      dynamic $lifeRelation = callFn($relation, <dynamic>[get($basis, "lifeBranch"), $branch]);
      dynamic $bodyRelation = callFn($relation, <dynamic>[$bodyBranch, $branch]);
      return <String, dynamic>{
        "star": $star,
        "branch": $branch,
        "grade": (truth($branch) ? callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, $branch]) : absent),
        "lifeRelation": $lifeRelation,
        "bodyRelation": $bodyRelation,
        ...fields($limits),
        "candidate": (truth(get($body, "ready"))
            ? callFn(v47_ziwei_limit_combinations_all, <dynamic>[
                <dynamic>[
                  callFn(v47_ziwei_limit_combinations_any, <dynamic>[
                    <dynamic>[
                      callFn($atSeat, <dynamic>[get($limits, "decadalRelation")]),
                      callFn($atSeat, <dynamic>[get($limits, "minorRelation")]),
                    ],
                  ]),
                  callFn($sees, <dynamic>[get($limits, "decadalRelation")]),
                  callFn($sees, <dynamic>[get($limits, "minorRelation")]),
                  callFn(v47_ziwei_limit_combinations_any, <dynamic>[
                    <dynamic>[
                      callFn($sees, <dynamic>[$lifeRelation]),
                      callFn($sees, <dynamic>[$bodyRelation]),
                    ],
                  ]),
                ],
              ])
            : absent),
      };
      return absent;
    },
  ]);
  dynamic $fallenDoubleGuard = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return callFn(v47_ziwei_limit_combinations_all, <dynamic>[
      <dynamic>[
        $birthAnchored,
        get($row, "candidate"),
        (truth((get($row, "grade") == absent)) ? absent : (get($row, "grade") == "陷")),
        callFn($atSeat, <dynamic>[get($row, "decadalRelation")]),
        callFn($atSeat, <dynamic>[get($row, "minorRelation")]),
        callFn($aspect, <dynamic>[get($row, "lifeRelation")]),
        callFn($aspect, <dynamic>[get($row, "bodyRelation")]),
        (truth(($bodyBranch == absent)) ? absent : ($bodyBranch != get($basis, "lifeBranch"))),
      ],
    ]);
  };
  dynamic $jumen = invoke($majorContacts, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "巨门");
    },
  ]);
  dynamic $fallenJumenDoubleGuardCandidate = callFn($fallenDoubleGuard, <dynamic>[$jumen]);
  dynamic $tanPoLian = invoke(
    invoke($majorContacts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "star") != "巨门");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "row": $row,
          "candidate": callFn($fallenDoubleGuard, <dynamic>[$row]),
        };
      },
    ],
  );
  dynamic $fallenTanPoLianDoubleGuardCandidate = callFn(v47_ziwei_limit_combinations_any, <dynamic>[
    invoke($tanPoLian, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "candidate");
      },
    ]),
  ]);
  dynamic $fallenTanPoLianDoubleGuardWitnesses = invoke(
    invoke($tanPoLian, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "row");
      },
    ],
  );
  final temp7 = $basis;
  dynamic $qingyangBranch = get(temp7, "qingyangBranch");
  dynamic $tuoluoBranch = get(temp7, "tuoluoBranch");
  dynamic $mingFixedFireBell = get(
    callFn(v31_ziwei_firebell_positions_quanshuFireBellAnchors, <dynamic>[
      get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
    ]),
    "engineNamedAnchors",
  );
  dynamic $mingFixedBladeFireBellPairs = invoke(
    <dynamic>[
      <String, dynamic>{"primary": "擎羊", "primaryBranch": $qingyangBranch},
      <String, dynamic>{"primary": "陀罗", "primaryBranch": $tuoluoBranch},
    ],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        final temp8 = arg(argv, 0);
        dynamic $primary = get(temp8, "primary");
        dynamic $primaryBranch = get(temp8, "primaryBranch");
        return invoke($mingFixedFireBell, "map", <dynamic>[
          (dynamic self, List argv) {
            final temp9 = arg(argv, 0);
            dynamic $companion = get(temp9, "star");
            dynamic $companionBranch = get(temp9, "branch");
            dynamic $sameSeat = ($primaryBranch == $companionBranch);
            return <String, dynamic>{
              "primary": $primary,
              "primaryBranch": $primaryBranch,
              "companion": $companion,
              "companionBranch": $companionBranch,
              "sameSeat": $sameSeat,
              ...fields(callFn($limitRelations, <dynamic>[$primaryBranch])),
              "candidate": callFn(v47_ziwei_limit_combinations_all, <dynamic>[
                <dynamic>[
                  $sameSeat,
                  callFn($limitGuard, <dynamic>[$primaryBranch]),
                ],
              ]),
            };
            return absent;
          },
        ]);
      },
    ],
  );
  dynamic $mingFixedDoubleGuards = invoke($mingFixedBladeFireBellPairs, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      dynamic $blade = invoke($archive, "get", <dynamic>[get($pair, "primary")]);
      dynamic $verifiedBlade =
          ((truth((maybeGet($blade, "layer") == "minorStars")) &&
              truth((get($blade, "branch") == get($pair, "primaryBranch"))))
          ? true
          : absent);
      dynamic $confirmed = callFn(v47_ziwei_limit_combinations_all, <dynamic>[
        <dynamic>[
          get($pair, "sameSeat"),
          $verifiedBlade,
          callFn($atSeat, <dynamic>[get($pair, "decadalRelation")]),
          callFn($atSeat, <dynamic>[get($pair, "minorRelation")]),
        ],
      ]);
      return <String, dynamic>{"pair": $pair, "confirmed": $confirmed};
      return absent;
    },
  ]);
  dynamic $tuoLife = callFn($relation, <dynamic>[$tuoluoBranch, get($basis, "lifeBranch")]);
  dynamic $tuoBody = callFn($relation, <dynamic>[$tuoluoBranch, $bodyBranch]);
  dynamic $trine = (dynamic self, List argv) {
    dynamic $contact = arg(argv, 0);
    return (truth(($contact == absent)) ? absent : ($contact == "三合"));
  };
  dynamic $opposed = (dynamic self, List argv) {
    dynamic $contact = arg(argv, 0);
    return (truth(($contact == absent)) ? absent : ($contact == "冲"));
  };
  dynamic $auxiliary = callFn(v35_ziwei_source_support_quanshuAuxiliaryPositions, <dynamic>[
    get($basis, "birthMonth"),
    get($basis, "birthHour"),
    get($basis, "birthStem"),
  ]);
  dynamic $auxiliaryGroups = invoke(
    <dynamic>[
      <dynamic>["文昌", "文曲"],
      <dynamic>["左辅", "右弼"],
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        dynamic $stars = invoke($pair, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            dynamic $archived = invoke($archive, "get", <dynamic>[$star]);
            dynamic $expected = maybeGet(
              invoke(get($auxiliary, "named"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "star") == $star);
                },
              ]),
              "branch",
            );
            dynamic $branch =
                ((truth((maybeGet($archived, "layer") == "minorStars")) &&
                    truth((get($archived, "branch") == $expected)))
                ? get($archived, "branch")
                : absent);
            return <String, dynamic>{
              "star": $star,
              "branch": $branch,
              "relation": callFn($relation, <dynamic>[$tuoluoBranch, $branch]),
            };
            return absent;
          },
        ]);
        return <String, dynamic>{
          "stars": $stars,
          "candidate": callFn(v47_ziwei_limit_combinations_all, <dynamic>[
            <dynamic>[
              callFn($limitGuard, <dynamic>[$tuoluoBranch]),
              callFn(v47_ziwei_limit_combinations_any, <dynamic>[
                <dynamic>[
                  callFn($trine, <dynamic>[$tuoLife]),
                  callFn($trine, <dynamic>[$tuoBody]),
                ],
              ]),
              ...valuesOf(
                invoke($stars, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn($sees, <dynamic>[get($row, "relation")]);
                  },
                ]),
              ),
            ],
          ]),
        };
        return absent;
      },
    ],
  );
  dynamic $annualStem = get(
    v47_ziwei_limit_combinations_stems,
    keyOf(remainder(plus(remainder((get($frame, "lunarYear") - 4), 10), 10), 10)),
  );
  dynamic $qishaBranch = callFn($position, <dynamic>["七杀"]);
  dynamic $mingXingQiuShaCandidate = callFn(v47_ziwei_limit_combinations_all, <dynamic>[
    <dynamic>[
      callFn($limitGuard, <dynamic>[$qingyangBranch]),
      callFn($atSeat, <dynamic>[
        callFn($relation, <dynamic>[$qingyangBranch, $qishaBranch]),
      ]),
      callFn($atSeat, <dynamic>[
        callFn($relation, <dynamic>[
          $qingyangBranch,
          callFn($position, <dynamic>["廉贞"]),
        ]),
      ]),
    ],
  ]);
  dynamic $mingXingQiuShaWitness = (truth(($mingXingQiuShaCandidate == true))
      ? <String, dynamic>{
          "branch": $qingyangBranch,
          "guardScopes": <dynamic>[
            ...valuesOf((truth(($decadalBranch == $qingyangBranch)) ? <dynamic>["decadal"] : <dynamic>[])),
            ...valuesOf((truth(($minorBranch == $qingyangBranch)) ? <dynamic>["minor"] : <dynamic>[])),
          ],
        }
      : absent);
  dynamic $quanShaGroups = invoke(
    <dynamic>[
      <String, dynamic>{"layer": "natal", "stem": get($basis, "birthStem")},
      <String, dynamic>{"layer": "yearly", "stem": $annualStem},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp10 = arg(argv, 0);
        dynamic $layer = get(temp10, "layer");
        dynamic $stem = get(temp10, "stem");
        dynamic $star = get(
          invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "权");
            },
          ]),
          "star",
        );
        dynamic $branch = callFn($position, <dynamic>[$star]);
        return <String, dynamic>{
          "layer": $layer,
          "stem": $stem,
          "star": $star,
          "branch": $branch,
          "candidate": callFn(v47_ziwei_limit_combinations_all, <dynamic>[
            <dynamic>[
              callFn($limitGuard, <dynamic>[$qingyangBranch]),
              callFn($atSeat, <dynamic>[
                callFn($relation, <dynamic>[$qingyangBranch, $qishaBranch]),
              ]),
              callFn($atSeat, <dynamic>[
                callFn($relation, <dynamic>[$qingyangBranch, $branch]),
              ]),
            ],
          ]),
        };
        return absent;
      },
    ],
  );
  dynamic $tanlang = callFn($position, <dynamic>["贪狼"]);
  dynamic $pojun = callFn($position, <dynamic>["破军"]);
  dynamic $tanHaoGroups = invoke(
    <dynamic>[
      <String, dynamic>{"annualStar": "贪狼", "yearSeat": $tanlang, "limitStar": "破军", "limitSeat": $pojun},
      <String, dynamic>{"annualStar": "破军", "yearSeat": $pojun, "limitStar": "贪狼", "limitSeat": $tanlang},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          ...fields(callFn($limitRelations, <dynamic>[get($row, "limitSeat")])),
          "candidate": callFn(v47_ziwei_limit_combinations_all, <dynamic>[
            <dynamic>[
              callFn($atSeat, <dynamic>[
                callFn($relation, <dynamic>[$annualBranch, get($row, "yearSeat")]),
              ]),
              callFn($trine, <dynamic>[
                callFn($relation, <dynamic>[get($row, "yearSeat"), get($row, "limitSeat")]),
              ]),
              callFn($limitGuard, <dynamic>[get($row, "limitSeat")]),
            ],
          ]),
        };
      },
    ],
  );
  dynamic $distinctBody = (truth(($bodyBranch == absent)) ? absent : ($bodyBranch != get($basis, "lifeBranch")));
  dynamic $splitMajorPairs = invoke($majorContacts, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $decadal = arg(argv, 0);
      return invoke(
        invoke($majorContacts, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $minor = arg(argv, 0);
            return (get($minor, "star") != get($decadal, "star"));
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $minor = arg(argv, 0);
            dynamic $contact = callFn($relation, <dynamic>[get($decadal, "branch"), get($minor, "branch")]);
            dynamic $bothGuard = callFn(v47_ziwei_limit_combinations_all, <dynamic>[
              <dynamic>[
                callFn($atSeat, <dynamic>[get($decadal, "decadalRelation")]),
                callFn($atSeat, <dynamic>[get($minor, "minorRelation")]),
              ],
            ]);
            dynamic $bothOppose = callFn(v47_ziwei_limit_combinations_all, <dynamic>[
              <dynamic>[
                callFn($opposed, <dynamic>[get($decadal, "decadalRelation")]),
                callFn($opposed, <dynamic>[get($minor, "minorRelation")]),
              ],
            ]);
            return <String, dynamic>{
              "decadal": $decadal,
              "minor": $minor,
              "contact": $contact,
              "bothGuard": $bothGuard,
              "bothOppose": $bothOppose,
              "candidate": callFn(v47_ziwei_limit_combinations_all, <dynamic>[
                <dynamic>[
                  $distinctBody,
                  callFn(v47_ziwei_limit_combinations_any, <dynamic>[
                    <dynamic>[$bothGuard, $bothOppose],
                  ]),
                  callFn(v47_ziwei_limit_combinations_any, <dynamic>[
                    <dynamic>[
                      callFn($trine, <dynamic>[$contact]),
                      callFn($opposed, <dynamic>[$contact]),
                    ],
                  ]),
                  callFn(v47_ziwei_limit_combinations_any, <dynamic>[
                    <dynamic>[
                      callFn(v47_ziwei_limit_combinations_all, <dynamic>[
                        <dynamic>[
                          callFn($sees, <dynamic>[get($decadal, "lifeRelation")]),
                          callFn($sees, <dynamic>[get($minor, "bodyRelation")]),
                        ],
                      ]),
                      callFn(v47_ziwei_limit_combinations_all, <dynamic>[
                        <dynamic>[
                          callFn($sees, <dynamic>[get($decadal, "bodyRelation")]),
                          callFn($sees, <dynamic>[get($minor, "lifeRelation")]),
                        ],
                      ]),
                    ],
                  ]),
                ],
              ]),
            };
            return absent;
          },
        ],
      );
    },
  ]);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v47_ziwei_limit_combinations_quanshuLimitCombinationPolicy, "profile"),
    "lunarYear": get($frame, "lunarYear"),
    "annualBranch": $annualBranch,
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "mingFixedBladeFireBellPairs": invoke($mingFixedBladeFireBellPairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "mingFixedBladeFireBellCandidate": callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      invoke($mingFixedBladeFireBellPairs, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "mingFixedBladeFireBellDoubleGuardCandidate": callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      invoke($mingFixedDoubleGuards, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "confirmed");
        },
      ]),
    ]),
    "mingFixedBladeFireBellDoubleGuardWitnesses": invoke(
      invoke($mingFixedDoubleGuards, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "confirmed") == true);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "pair");
        },
      ],
    ),
    "decadalBranch": $decadalBranch,
    "minorBranch": $minorBranch,
    "sourceDecadal": $sourceDecadal,
    "sourceMinorVerified": $sourceMinorVerified,
    "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
    "lifeBranch": get($basis, "lifeBranch"),
    "bodyBranch": $bodyBranch,
    "starPairs": $starPairs,
    "majorContacts": $majorContacts,
    "mingBladeDarkDoubleGuardCandidate": get($mingBladeDark, "candidate"),
    "mingBladeDarkDoubleGuardWitness": get($mingBladeDark, "witness"),
    "mingTuoTanlangDoubleGuardCandidate": get($mingTuoTanlang, "candidate"),
    "mingTuoTanlangDoubleGuardWitness": get($mingTuoTanlang, "witness"),
    "mingBladePeachDoubleGuardCandidate": get($mingBladePeach, "candidate"),
    "mingBladePeachDoubleGuardWitness": get($mingBladePeach, "witness"),
    "fallenJumenDoubleGuardCandidate": $fallenJumenDoubleGuardCandidate,
    "fallenJumenDoubleGuardWitness": (truth(($fallenJumenDoubleGuardCandidate == true)) ? $jumen : absent),
    "fallenTanPoLianDoubleGuardCandidate": $fallenTanPoLianDoubleGuardCandidate,
    "fallenTanPoLianDoubleGuardWitnesses": $fallenTanPoLianDoubleGuardWitnesses,
    "tuoluoBranch": $tuoluoBranch,
    "tuoLife": $tuoLife,
    "tuoBody": $tuoBody,
    "auxiliaryGroups": invoke($auxiliaryGroups, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "qingyangBranch": $qingyangBranch,
    "quanShaGroups": invoke($quanShaGroups, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "mingXingQiuShaProfile": get(v47_ziwei_limit_combinations_quanshuLimitCombinationPolicy, "mingXingQiuSha"),
    "mingXingQiuShaCandidate": $mingXingQiuShaCandidate,
    "mingXingQiuShaWitness": $mingXingQiuShaWitness,
    "tanHaoGroups": invoke($tanHaoGroups, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "splitMajorPairs": invoke($splitMajorPairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "candidate") == true);
      },
    ]),
    "yangTuoCandidate": callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      invoke($starPairs, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "tuoHelperPairCandidate": callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      invoke($auxiliaryGroups, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "yangQuanShaCandidate": callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      invoke($quanShaGroups, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "tanHaoAnnualCandidate": callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      invoke($tanHaoGroups, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "fourMajorsCandidate": callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      invoke($majorContacts, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "splitMajorPairCandidate": callFn(v47_ziwei_limit_combinations_any, <dynamic>[
      invoke($splitMajorPairs, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
  };
  return absent;
}
