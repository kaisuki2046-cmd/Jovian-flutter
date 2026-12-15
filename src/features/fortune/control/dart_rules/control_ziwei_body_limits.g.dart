// GENERATED from src/features/fortune/control/ziwei-body-limits.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v40_ziwei_body_limits_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v40_ziwei_body_limits_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v40_ziwei_body_limits_majors = <dynamic>[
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
dynamic v40_ziwei_body_limits_mod = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  return remainder(plus(remainder($n, 12), 12), 12);
};
dynamic v40_ziwei_body_limits_all = (dynamic self, List argv) {
  dynamic $p = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(get($p, "majorStars")),
    ...valuesOf(get($p, "minorStars")),
    ...valuesOf(get($p, "adjectiveStars")),
  ];
};
dynamic v40_ziwei_body_limits_relation = (dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  dynamic $distance = callFn(v40_ziwei_body_limits_mod, <dynamic>[
    (invoke(v40_ziwei_body_limits_branches, "indexOf", <dynamic>[$target]) -
        invoke(v40_ziwei_body_limits_branches, "indexOf", <dynamic>[$focus])),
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
dynamic v40_ziwei_body_limits_quanshuBodyLimitPolicy = <String, dynamic>{
  "profile": "quanshu-body-life-limits-atomic-v1",
  "placement": "volume2-birth-month-clockwise-birth-hour-clockwise-body-counterclockwise-life",
  "geometry": "one-candidate-all-annual-decadal-minor-boundaries-no-same-palace-shortcut",
  "transformations": "birth-stem-source-table-and-explicit-annual-extension-candidate-kept-separate",
  "sha": "source-yang-tuo-and-archive-product-firebell-candidates-not-complete-source-sha-set",
  "interpretation": "xing-ji-blade-identities-and-effective-rescue-not-inferred",
};
dynamic v40_ziwei_body_limits_quanshuBodyLifePositions(dynamic self, List argv) {
  dynamic $month = arg(argv, 0);
  dynamic $hour = arg(argv, 1);
  if (((((!truth(invoke(numberFn, "isInteger", <dynamic>[$month])) || truth(relation($month, "<", 1))) ||
              truth(relation($month, ">", 12))) ||
          truth((get($hour, "length") != 1))) ||
      !truth(invoke(v40_ziwei_body_limits_branches, "includes", <dynamic>[$hour])))) {
    throw construct(errorFn, <dynamic>["Invalid source body/life basis"]);
  }
  dynamic $monthStop = callFn(v40_ziwei_body_limits_mod, <dynamic>[(plus(2, $month) - 1)]);
  dynamic $step = invoke(v40_ziwei_body_limits_branches, "indexOf", <dynamic>[$hour]);
  return <String, dynamic>{
    "monthStop": get(v40_ziwei_body_limits_branches, keyOf($monthStop)),
    "lifeBranch": get(
      v40_ziwei_body_limits_branches,
      keyOf(callFn(v40_ziwei_body_limits_mod, <dynamic>[($monthStop - $step)])),
    ),
    "bodyBranch": get(
      v40_ziwei_body_limits_branches,
      keyOf(callFn(v40_ziwei_body_limits_mod, <dynamic>[plus($monthStop, $step)])),
    ),
  };
  return absent;
}

dynamic v40_ziwei_body_limits_readQuanshuBodyNatal(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $basis = callFn(v30_ziwei_quanshu_readQuanshuNatal, <dynamic>[$natal]);
  if (truth((get($basis, "status") != "ready"))) {
    return <String, dynamic>{"ready": false, "reason": get($basis, "status")};
  }
  final temp1 = $basis;
  dynamic $birthMonth = get(temp1, "birthMonth");
  dynamic $birthHour = get(temp1, "birthHour");
  dynamic $calculated = callFn(v40_ziwei_body_limits_quanshuBodyLifePositions, <dynamic>[$birthMonth, $birthHour]);
  dynamic $flagged = invoke(get($natal, "palaces"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get($p, "isBodyPalace") == true);
    },
  ]);
  if ((((((truth(
                        invoke(get($natal, "palaces"), "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $p = arg(argv, 0);
                            return (kindOf(get($p, "isBodyPalace")) != "boolean");
                          },
                        ]),
                      ) ||
                      truth((get($flagged, "length") != 1))) ||
                  truth((get(get($flagged, keyOf(0)), "earthlyBranch") != get($calculated, "bodyBranch")))) ||
              truth((get($natal, "earthlyBranchOfBodyPalace") != get($calculated, "bodyBranch")))) ||
          truth((get($natal, "earthlyBranchOfSoulPalace") != get($calculated, "lifeBranch")))) ||
      truth((get($basis, "lifeBranch") != get($calculated, "lifeBranch"))))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_body_life_archive"};
  }
  dynamic $positions = invoke(v40_ziwei_body_limits_majors, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return invoke(get($natal, "palaces"), "flatMap", <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return invoke(
            invoke(callFn(v40_ziwei_body_limits_all, <dynamic>[$p]), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $s = arg(argv, 0);
                return (get($s, "name") == $star);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                return <String, dynamic>{"star": $star, "branch": get($p, "earthlyBranch"), "index": get($p, "index")};
              },
            ],
          );
        },
      ]);
    },
  ]);
  if (truth(
    invoke(v40_ziwei_body_limits_majors, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return (get(
              invoke($positions, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return (get($p, "star") == $star);
                },
              ]),
              "length",
            ) !=
            1);
      },
    ]),
  )) {
    return <String, dynamic>{"ready": false, "reason": "incomplete_major_positions"};
  }
  return <String, dynamic>{
    "ready": true,
    "basis": $basis,
    "birthMonth": $birthMonth,
    "birthHour": $birthHour,
    ...fields($calculated),
    "bodyIndex": get(get($flagged, keyOf(0)), "index"),
    "bodyNatalName": get(get($flagged, keyOf(0)), "name"),
    "mainPositions": $positions,
  };
  return absent;
}

dynamic v40_ziwei_body_limits_quanshuBodyLimitCondition(dynamic self, List argv) {
  dynamic $args = argv.skip(0).toList();
  final temp2 = valuesOf($args).toList();
  dynamic $natal = arg(temp2, 0);
  dynamic $palaceIndex = arg(temp2, 1);
  dynamic $annualIndex = arg(temp2, 2);
  dynamic $lunarYear = arg(temp2, 3);
  dynamic $scope = arg(temp2, 4);
  dynamic $decadalIndex = arg(temp2, 5);
  dynamic $minorIndex = arg(temp2, 6);
  dynamic $native = callFn(v40_ziwei_body_limits_readQuanshuBodyNatal, <dynamic>[$natal]);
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
  if (((((((!truth(get($native, "ready")) || !truth($palace)) || !truth($annual)) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear]))) ||
              truth(relation($lunarYear, "<", get(get($native, "basis"), "birthYear")))) ||
          truth(relation($lunarYear, ">", 9998))) ||
      !truth(invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[$scope])))) {
    return <String, dynamic>{"ready": false, "reason": "unavailable_body_limit_basis"};
  }
  dynamic $annualBranch = get(
    v40_ziwei_body_limits_branches,
    keyOf(callFn(v40_ziwei_body_limits_mod, <dynamic>[($lunarYear - 4)])),
  );
  dynamic $annualStem = get(
    v40_ziwei_body_limits_stems,
    keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10)),
  );
  if ((((((truth((get($annual, "earthlyBranch") != $annualBranch)) ||
                      (truth(($decadalIndex != absent)) && !truth($decadal))) ||
                  (truth(($minorIndex != absent)) && !truth($minor))) ||
              (truth(($scope == "yearly")) && truth(($palaceIndex != $annualIndex)))) ||
          (truth(($scope == "decadal")) && truth(($palaceIndex != $decadalIndex)))) ||
      (truth(($scope == "minor")) && truth(($palaceIndex != $minorIndex))))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_body_limit_geometry"};
  }
  dynamic $locations = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return invoke(
          invoke(callFn(v40_ziwei_body_limits_all, <dynamic>[$p]), "filter", <dynamic>[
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
  dynamic $qisha = invoke(get($native, "mainPositions"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "star") == "七杀");
    },
  ]);
  dynamic $at = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "focusRelation": callFn(v40_ziwei_body_limits_relation, <dynamic>[get($palace, "earthlyBranch"), $branch]),
      "lifeRelation": callFn(v40_ziwei_body_limits_relation, <dynamic>[get($native, "lifeBranch"), $branch]),
      "bodyRelation": callFn(v40_ziwei_body_limits_relation, <dynamic>[get($native, "bodyBranch"), $branch]),
    };
  };
  dynamic $firebell = callFn(v41_ziwei_firebell_quanshuFireBellCondition, <dynamic>[...valuesOf($args)]);
  dynamic $shaPositions = invoke(
    <dynamic>[
      <String, dynamic>{
        "star": "擎羊",
        "branch": get(get($native, "basis"), "qingyangBranch"),
        "coordinateBasis": "source",
      },
      <String, dynamic>{
        "star": "陀罗",
        "branch": get(get($native, "basis"), "tuoluoBranch"),
        "coordinateBasis": "source",
      },
      ...valuesOf(
        (truth(get($firebell, "ready"))
            ? invoke(get($firebell, "archivedFireBell"), "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return <String, dynamic>{...fields($row), "coordinateBasis": "archive-product"};
                },
              ])
            : <dynamic>[]),
      ),
    ],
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
  dynamic $present = (dynamic self, List argv) {
    dynamic $key = arg(argv, 0);
    return (truth(
          invoke($shaPositions, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, keyOf($key)) == "守");
            },
          ]),
        )
        ? true
        : (truth(get($firebell, "ready")) ? false : absent));
  };
  dynamic $tianxing = callFn(v30_ziwei_quanshu_quanshuTianxingCondition, <dynamic>[$natal, $palaceIndex]);
  dynamic $transformations = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    dynamic $layer = arg(argv, 1);
    return invoke(callFn(v30_ziwei_quanshu_quanshuTransformations, <dynamic>[$stem]), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $t = arg(argv, 0);
        dynamic $found = callFn($locations, <dynamic>[get($t, "star")]);
        dynamic $branch = (truth((get($found, "length") == 1)) ? get($found, keyOf(0)) : absent);
        return <String, dynamic>{
          ...fields($t),
          "layer": $layer,
          "stem": $stem,
          "placed": ($branch != absent),
          "branch": $branch,
          ...fields((truth($branch) ? callFn($at, <dynamic>[$branch]) : <String, dynamic>{})),
          "sourceStatus": (truth(($layer == "natal"))
              ? "birth-stem-explicit-source-table"
              : "extension-candidate-not-verified-annual-rule"),
        };
        return absent;
      },
    ]);
  };
  dynamic $rescuePositions = invoke(
    <dynamic>[
      ...valuesOf(
        invoke(
          <dynamic>["紫微", "天相"],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return invoke(get($native, "mainPositions"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "star") == $star);
                },
              ]);
            },
          ],
        ),
      ),
      <String, dynamic>{
        "star": "禄存",
        "branch": get(get($native, "basis"), "lucunBranch"),
        "index": get(
          invoke(get($natal, "palaces"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return (get($p, "earthlyBranch") == get(get($native, "basis"), "lucunBranch"));
            },
          ]),
          "index",
        ),
      },
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "star": get($row, "star"),
          "branch": get($row, "branch"),
          ...fields(callFn($at, <dynamic>[get($row, "branch")])),
        };
      },
    ],
  );
  dynamic $layerContacts = invoke(
    <dynamic>[
      <String, dynamic>{"scope": "yearly", "palace": $annual},
      ...valuesOf(
        (truth($decadal)
            ? <dynamic>[
                <String, dynamic>{"scope": "decadal", "palace": $decadal},
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth($minor)
            ? <dynamic>[
                <String, dynamic>{"scope": "minor", "palace": $minor},
              ]
            : <dynamic>[]),
      ),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "scope": get($row, "scope"),
          "branch": get(get($row, "palace"), "earthlyBranch"),
          "natalName": get(get($row, "palace"), "name"),
          ...fields(callFn($at, <dynamic>[get(get($row, "palace"), "earthlyBranch")])),
          "qishaRelation": callFn(v40_ziwei_body_limits_relation, <dynamic>[
            get(get($row, "palace"), "earthlyBranch"),
            get($qisha, "branch"),
          ]),
        };
      },
    ],
  );
  return <String, dynamic>{
    "ready": true,
    "profile": get(v40_ziwei_body_limits_quanshuBodyLimitPolicy, "profile"),
    "birthMonth": get($native, "birthMonth"),
    "birthHour": get($native, "birthHour"),
    "scope": $scope,
    "branch": get($palace, "earthlyBranch"),
    "natalName": get($palace, "name"),
    "lunarYear": $lunarYear,
    "annualStem": $annualStem,
    "annualBranch": $annualBranch,
    "bodyBranch": get($native, "bodyBranch"),
    "lifeBranch": get($native, "lifeBranch"),
    "bodyNatalName": get($native, "bodyNatalName"),
    "bodyLifeSame": (get($native, "bodyBranch") == get($native, "lifeBranch")),
    "layerContacts": $layerContacts,
    "decadalMinorSamePalace": ((truth($decadal) && truth($minor))
        ? (get($decadal, "index") == get($minor, "index"))
        : absent),
    "focusMainStars": invoke(
      invoke(get($native, "mainPositions"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "branch") == get($palace, "earthlyBranch"));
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
    "lifeMainStars": invoke(
      invoke(get($native, "mainPositions"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "branch") == get($native, "lifeBranch"));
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
    "bodyMainStars": invoke(
      invoke(get($native, "mainPositions"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "branch") == get($native, "bodyBranch"));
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
    "qishaBranch": get($qisha, "branch"),
    "qishaAtLifeOrBody": invoke(
      <dynamic>[get($native, "lifeBranch"), get($native, "bodyBranch")],
      "includes",
      <dynamic>[get($qisha, "branch")],
    ),
    "qishaGrade": callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["七杀", get($qisha, "branch")]),
    "qishaRelations": callFn($at, <dynamic>[get($qisha, "branch")]),
    "shaPositions": $shaPositions,
    "lifeCandidateShaPresent": callFn($present, <dynamic>["lifeRelation"]),
    "bodyCandidateShaPresent": callFn($present, <dynamic>["bodyRelation"]),
    "firebellProductCoordinatesReady": get($firebell, "ready"),
    "sourceFirebellHourVerified": false,
    "tianxingReady": get($tianxing, "ready"),
    "tianxingBranch": (truth(get($tianxing, "ready")) ? get($tianxing, "tianxingBranch") : absent),
    "tianxingRelations": (truth(get($tianxing, "ready"))
        ? callFn($at, <dynamic>[get($tianxing, "tianxingBranch")])
        : absent),
    "transformations": <dynamic>[
      ...valuesOf(callFn($transformations, <dynamic>[get(get($native, "basis"), "birthStem"), "natal"])),
      ...valuesOf(callFn($transformations, <dynamic>[$annualStem, "annual_candidate"])),
    ],
    "annualTransformationRuleVerified": false,
    "rescuePositions": $rescuePositions,
    "geometryOnly": true,
    "calendarPolicy": "native-lunar-new-year-and-civil-midnight",
  };
  return absent;
}
