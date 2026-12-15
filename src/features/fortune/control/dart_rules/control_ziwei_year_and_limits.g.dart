// GENERATED from src/features/fortune/control/ziwei-year-and-limits.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v52_ziwei_year_and_limits_allKnown = (dynamic self, List argv) {
  dynamic $checks = arg(argv, 0);
  return (truth(invoke($checks, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($checks, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v52_ziwei_year_and_limits_anyKnown = (dynamic self, List argv) {
  dynamic $checks = arg(argv, 0);
  return (truth(invoke($checks, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($checks, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v52_ziwei_year_and_limits_quanshuYearAndLimitsPolicy = <String, dynamic>{
  "profile": "quanshu-v3-year-and-limits-v1",
  "basis": "one-known-natal-chart-and-native-lunar-year-limit-intersections",
  "guards": "local-book-grade-cells-and-verified-source-star-seats",
  "contacts": "three-pairs-and-annual-opposition-to-natal-yang-tuo-qisha",
  "annualYangTuo": "tai-sui-opposition-to-year-stem-yang-tuo-on-the-same-three-layer-fragment",
  "mutualTrines": "three-distinct-actual-seats-with-all-three-pairs-trinal",
  "shangShi": "three-distinct-actual-seats-each-guarded-by-fallen-major-and-natal-sha-with-verified-shang-or-shi",
  "outcome": "preserve-stage-evidence-without-assuming-a-weight-or-effective-rescue",
};
dynamic v52_ziwei_year_and_limits_quanshuYearAndLimits(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $limits = arg(argv, 1);
  dynamic $annual = arg(argv, 2);
  dynamic $birth = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  if ((!truth(get($limits, "ready")) || truth((get($birth, "status") != "ready")))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $archivedMajors = invoke(v30_ziwei_quanshu_quanshuMajorStarNames, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      final temp1 = valuesOf(
        invoke(get($natal, "palaces"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $p = arg(argv, 0);
            return invoke(
              invoke(get($p, "majorStars"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "name") == $star);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  return $p;
                },
              ],
            );
          },
        ]),
      ).toList();
      dynamic $palace = arg(temp1, 0);
      dynamic $others = temp1.skip(1).toList();
      return ((truth($palace) && !truth(get($others, "length")))
          ? <dynamic>[
              <String, dynamic>{
                "star": $star,
                "branch": get($palace, "earthlyBranch"),
                "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[$star, get($palace, "earthlyBranch")]),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  if (truth((get($archivedMajors, "length") != get(v30_ziwei_quanshu_quanshuMajorStarNames, "length")))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $verifiedMajors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      dynamic $branch = maybeGet(
        invoke($archivedMajors, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == $star);
          },
        ]),
        "branch",
      );
      return (truth(
            ($branch ==
                maybeGet(
                  invoke(get($limits, "principalPositions"), "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "star") == $star);
                    },
                  ]),
                  "branch",
                )),
          )
          ? $branch
          : absent);
      return absent;
    },
  ]);
  dynamic $majors = invoke($archivedMajors, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (invoke($verifiedMajors, "get", <dynamic>[get($row, "star")]) == get($row, "branch"));
    },
  ]);
  dynamic $allMajorSeatsVerified = (get($majors, "length") == get(v30_ziwei_quanshu_quanshuMajorStarNames, "length"));
  dynamic $lucun = <String, dynamic>{"star": "禄存", "branch": get($birth, "lucunBranch")};
  dynamic $helpers = <dynamic>[
    $lucun,
    ...valuesOf(
      invoke(
        invoke(get($limits, "relief"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return invoke(<dynamic>["文昌文曲", "左辅右弼"], "includes", <dynamic>[get($group, "name")]);
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return invoke(get($group, "stars"), "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (truth(get($row, "branch"))
                    ? <dynamic>[
                        <String, dynamic>{"star": get($row, "star"), "branch": get($row, "branch")},
                      ]
                    : <dynamic>[]);
              },
            ]);
          },
        ],
      ),
    ),
  ];
  dynamic $sha = invoke(
    invoke(get($limits, "adverse"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(<dynamic>["羊陀", "归档火铃", "古空劫"], "includes", <dynamic>[get($group, "name")]);
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return invoke(get($group, "stars"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (truth(get($row, "branch"))
                ? <dynamic>[
                    <String, dynamic>{
                      "star": (truth((get($group, "name") == "归档火铃"))
                          ? plus("归档", get($row, "star"))
                          : get($row, "star")),
                      "branch": get($row, "branch"),
                    },
                  ]
                : <dynamic>[]);
          },
        ]);
      },
    ],
  );
  dynamic $addGrade = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return <String, dynamic>{
      ...fields($row),
      "grade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>[
        invoke(get($row, "star"), "replace", <dynamic>[RegExp("^归档", caseSensitive: true, unicode: true), ""]),
        get($row, "branch"),
      ]),
    };
  };
  dynamic $positions = <dynamic>[
    ...valuesOf($majors),
    ...valuesOf(invoke($helpers, "map", <dynamic>[$addGrade])),
    ...valuesOf(invoke($sha, "map", <dynamic>[$addGrade])),
  ];
  dynamic $possibleSupport = invoke(
    invoke($positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          invoke(<dynamic>["紫微", "天府", "天同", "太阳", "太阴", "文昌", "文曲"], "includes", <dynamic>[get($row, "star")]),
          () => either((get($row, "grade") == "庙"), () => (get($row, "grade") == "旺")),
        );
      },
    ]),
    "concat",
    <dynamic>[
      invoke($helpers, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(<dynamic>["左辅", "右弼", "禄存"], "includes", <dynamic>[get($row, "star")]);
        },
      ]),
    ],
  );
  dynamic $scopes = <dynamic>[
    <String, dynamic>{
      "layer": "decadal",
      "branch": (truth((maybeGet(get($limits, "sourceDecadal"), "verified") == true))
          ? get(get($limits, "sourceDecadal"), "branch")
          : absent),
    },
    <String, dynamic>{
      "layer": "minor",
      "branch": (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
          ? get(get($limits, "sourceMinor"), "branch")
          : absent),
    },
    <String, dynamic>{"layer": "yearly", "branch": get($limits, "annualBranch")},
  ];
  dynamic $guards = invoke($scopes, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $layer = get(temp2, "layer");
      dynamic $branch = get(temp2, "branch");
      dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "earthlyBranch") == $branch);
        },
      ]);
      if ((!truth($palace) || !truth($branch))) {
        return <dynamic>[];
      }
      dynamic $stars = invoke($positions, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "branch") == $branch);
        },
      ]);
      dynamic $adverseGuards = invoke(
        invoke($sha, "filter", <dynamic>[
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
      );
      return <dynamic>[
        <String, dynamic>{
          "layer": $layer,
          "branch": $branch,
          "natalName": get($palace, "name"),
          "stars": $stars,
          "adverseGuards": $adverseGuards,
          "supportGuards": invoke(
            invoke($possibleSupport, "filter", <dynamic>[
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
          "fallenMajors": invoke(
            invoke($majors, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get($row, "branch") == $branch), () => (get($row, "grade") == "陷"));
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
        },
      ];
      return absent;
    },
  ]);
  dynamic $pairs = invoke($guards, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $first = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return invoke(invoke($guards, "slice", <dynamic>[plus($i, 1)]), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $second = arg(argv, 0);
          return <String, dynamic>{
            "first": get($first, "layer"),
            "second": get($second, "layer"),
            "relation": callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
              get($first, "branch"),
              get($second, "branch"),
            ]),
          };
        },
      ]);
    },
  ]);
  dynamic $annualOppositions = invoke(
    invoke($guards, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "layer") != "yearly"),
          () =>
              (callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
                get($limits, "annualBranch"),
                get($row, "branch"),
              ]) ==
              "冲"),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "layer");
      },
    ],
  );
  dynamic $annualContact = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return <String, dynamic>{
      ...fields($row),
      "relation": callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
        get($limits, "annualBranch"),
        get($row, "branch"),
      ]),
    };
  };
  dynamic $annualNamedStarContacts = invoke(
    <dynamic>[
      <String, dynamic>{"star": "擎羊", "branch": get($birth, "qingyangBranch")},
      <String, dynamic>{"star": "陀罗", "branch": get($birth, "tuoluoBranch")},
      ...valuesOf(
        invoke($majors, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "star") == "七杀");
          },
        ]),
      ),
    ],
    "map",
    <dynamic>[$annualContact],
  );
  dynamic $annualFlowContacts =
      ((((truth(maybeGet($annual, "ready")) && truth((get($annual, "lunarYear") == get($limits, "lunarYear")))) &&
              truth((get($annual, "birthYear") == get($birth, "birthYear")))) &&
          truth((get($annual, "lifeBranch") == get($birth, "lifeBranch"))))
      ? invoke(
          <dynamic>[
            <String, dynamic>{"star": "擎羊", "branch": get($annual, "annualQingyangBranch")},
            <String, dynamic>{"star": "陀罗", "branch": get($annual, "annualTuoluoBranch")},
          ],
          "map",
          <dynamic>[$annualContact],
        )
      : absent);
  dynamic $independentGuardsReady = (get($guards, "length") == get($scopes, "length"));
  dynamic $annualFlowOppositionCandidate = (truth($independentGuardsReady)
      ? maybeInvoke($annualFlowContacts, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "relation") == "冲");
          },
        ])
      : absent);
  dynamic $threeLayerTrineCandidate = (truth($independentGuardsReady)
      ? invoke($pairs, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "relation") == "三合");
          },
        ])
      : absent);
  dynamic $fallenWithAdverseAtAllThree = both(
    $independentGuardsReady,
    () => invoke($guards, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          relation(get(get($row, "fallenMajors"), "length"), ">", 0),
          () => relation(get(get($row, "adverseGuards"), "length"), ">", 0),
        );
      },
    ]),
  );
  dynamic $knownLimitContact = either(
    either(
      either(
        invoke($pairs, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "relation") == "守");
          },
        ]),
        () => relation(get($annualOppositions, "length"), ">", 0),
      ),
      () => invoke($annualNamedStarContacts, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "冲");
        },
      ]),
    ),
    () => $fallenWithAdverseAtAllThree,
  );
  dynamic $reviewedLimitContact =
      ((truth($independentGuardsReady) && (truth($knownLimitContact) || truth($allMajorSeatsVerified)))
      ? $knownLimitContact
      : absent);
  dynamic $gradedNamedStars = invoke(
    <dynamic>[
      ...valuesOf($majors),
      ...valuesOf(
        invoke(get($limits, "verifiedNatalYangTuo"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (truth((get($row, "branch") == absent))
                ? <dynamic>[]
                : <dynamic>[
                    callFn($addGrade, <dynamic>[
                      <String, dynamic>{"star": get($row, "star"), "branch": get($row, "branch")},
                    ]),
                  ]);
          },
        ]),
      ),
    ],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "grade") != absent);
      },
    ],
  );
  dynamic $completeGradedRoster = both(
    $allMajorSeatsVerified,
    () => invoke(get($limits, "verifiedNatalYangTuo"), "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "branch") != absent);
      },
    ]),
  );
  dynamic $verifiedIndependentGradedGuardsCandidate = (truth($independentGuardsReady)
      ? callFn(v52_ziwei_year_and_limits_allKnown, <dynamic>[
          <dynamic>[
            (get(
                  construct(setFn, <dynamic>[
                    invoke($guards, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "branch");
                      },
                    ]),
                  ]),
                  "size",
                ) ==
                3),
            (get($annualOppositions, "length") == 1),
            ...valuesOf(
              invoke($guards, "map", <dynamic>[
                (dynamic self, List argv) {
                  final temp3 = arg(argv, 0);
                  dynamic $branch = get(temp3, "branch");
                  return (truth(
                        invoke($gradedNamedStars, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "branch") == $branch);
                          },
                        ]),
                      )
                      ? true
                      : (truth($completeGradedRoster) ? false : absent));
                },
              ]),
            ),
          ],
        ])
      : absent);
  dynamic $shangShi = get(
    invoke(get($limits, "adverse"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $group = arg(argv, 0);
        return (get($group, "name") == "伤使");
      },
    ]),
    "stars",
  );
  dynamic $nativeSha = <dynamic>[
    ...valuesOf(
      invoke(
        invoke(get($limits, "adverse"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return invoke(<dynamic>["羊陀", "古空劫"], "includes", <dynamic>[get($group, "name")]);
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            return get($group, "stars");
          },
        ],
      ),
    ),
    ...valuesOf($shangShi),
  ];
  dynamic $knownShaPositions = invoke($nativeSha, "every", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") != absent);
    },
  ]);
  dynamic $sameSeatSha = invoke($guards, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp4 = arg(argv, 0);
      dynamic $layer = get(temp4, "layer");
      dynamic $branch = get(temp4, "branch");
      dynamic $fallenMajors = get(temp4, "fallenMajors");
      return <String, dynamic>{
        "scope": $layer,
        "branch": $branch,
        "fallenStars": $fallenMajors,
        "shaStars": invoke(
          invoke($nativeSha, "filter", <dynamic>[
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
    },
  ]);
  dynamic $atAnyGuard = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return (truth(($branch == absent))
        ? absent
        : invoke($guards, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branch") == $branch);
            },
          ]));
  };
  dynamic $threeLayerFallenShangShiCandidate = (truth($independentGuardsReady)
      ? callFn(v52_ziwei_year_and_limits_allKnown, <dynamic>[
          <dynamic>[
            (get(
                  construct(setFn, <dynamic>[
                    invoke($guards, "map", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get($row, "branch");
                      },
                    ]),
                  ]),
                  "size",
                ) ==
                3),
            callFn(v52_ziwei_year_and_limits_anyKnown, <dynamic>[
              invoke($shangShi, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn($atAnyGuard, <dynamic>[get($row, "branch")]);
                },
              ]),
            ]),
            ...valuesOf(
              invoke($sameSeatSha, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v52_ziwei_year_and_limits_allKnown, <dynamic>[
                    <dynamic>[
                      (truth(relation(get(get($row, "fallenStars"), "length"), ">", 0))
                          ? true
                          : (truth($allMajorSeatsVerified) ? false : absent)),
                      (truth(relation(get(get($row, "shaStars"), "length"), ">", 0))
                          ? true
                          : (truth($knownShaPositions) ? false : absent)),
                    ],
                  ]);
                },
              ]),
            ),
          ],
        ])
      : absent);
  dynamic $annualAtLife = (get($limits, "annualBranch") == get($birth, "lifeBranch"));
  dynamic $annualMinorSameSeatVerified = (truth((maybeGet(get($limits, "sourceMinor"), "verified") == true))
      ? (get(get($limits, "sourceMinor"), "branch") == get($limits, "annualBranch"))
      : absent);
  dynamic $annualAnchoredMajors = (truth((get($limits, "ziweiBirthAnchorVerified") == true))
      ? invoke($majors, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "branch") == get($limits, "annualBranch")),
              () => (get(get($limits, "birthAnchoredMajorBranches"), keyOf(get($row, "star"))) == get($row, "branch")),
            );
          },
        ])
      : absent);
  dynamic $lifeArea = (truth($annualAtLife)
      ? invoke(get($natal, "palaces"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $palace = arg(argv, 0);
            dynamic $branch = get($palace, "earthlyBranch");
            dynamic $relation = callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[
              get($birth, "lifeBranch"),
              $branch,
            ]);
            return (truth(($relation == "其他"))
                ? <dynamic>[]
                : <dynamic>[
                    <String, dynamic>{
                      "branch": $branch,
                      "relation": $relation,
                      "natalName": get($palace, "name"),
                      "stars": invoke($positions, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "branch") == $branch);
                        },
                      ]),
                      "supportPositions": invoke(
                        invoke($possibleSupport, "filter", <dynamic>[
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
                      "adversePositions": invoke(
                        invoke($sha, "filter", <dynamic>[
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
                    },
                  ]);
            return absent;
          },
        ])
      : <dynamic>[]);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v52_ziwei_year_and_limits_quanshuYearAndLimitsPolicy, "profile"),
    "lunarYear": get($limits, "lunarYear"),
    "birthStem": get($birth, "birthStem"),
    "lifeBranch": get($birth, "lifeBranch"),
    "annualBranch": get($limits, "annualBranch"),
    "guards": $guards,
    "pairs": $pairs,
    "annualOppositions": $annualOppositions,
    "annualNamedStarContacts": $annualNamedStarContacts,
    "annualOppositionProfile": get($limits, "annualOppositionProfile"),
    "sourceMinor": get($limits, "sourceMinor"),
    "sourceDecadal": get($limits, "sourceDecadal"),
    "limitPlacementProof": get($limits, "limitPlacementProof"),
    "verifiedIndependentGradedGuardsCandidate": $verifiedIndependentGradedGuardsCandidate,
    "annualDoubleVerifiedOppositionCandidate": get($limits, "annualDoubleVerifiedOppositionCandidate"),
    "annualFlowContacts": $annualFlowContacts,
    "annualFlowOppositionCandidate": $annualFlowOppositionCandidate,
    "threeLayerTrineCandidate": $threeLayerTrineCandidate,
    "threeLayerFallenShangShiCandidate": $threeLayerFallenShangShiCandidate,
    "threeLayerFallenShangShiWitnesses": (truth(($threeLayerFallenShangShiCandidate == true))
        ? $sameSeatSha
        : <dynamic>[]),
    "independentGuardsReady": $independentGuardsReady,
    "fallenWithAdverseAtAllThree": $fallenWithAdverseAtAllThree,
    "reviewedLimitContact": $reviewedLimitContact,
    "annualAtLife": $annualAtLife,
    "lifeArea": $lifeArea,
    "annualMinorSameSeatVerified": $annualMinorSameSeatVerified,
    "annualTempleMajorStars": maybeInvoke(
      maybeInvoke($annualAnchoredMajors, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "grade") == "庙");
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
    "annualNonTempleMajorStars": maybeInvoke(
      maybeInvoke($annualAnchoredMajors, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(get($row, "grade"), () => (get($row, "grade") != "庙"));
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
    "guiLifeZiExample": both(
      both($annualAtLife, () => (get($birth, "birthStem") == "癸")),
      () => (get($birth, "lifeBranch") == "子"),
    ),
  };
  return absent;
}
