// GENERATED from src/features/fortune/control/ziwei-annual-sha.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v48_ziwei_annual_sha_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v48_ziwei_annual_sha_any = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[true]))
      ? true
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : false));
};
dynamic v48_ziwei_annual_sha_all = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return (truth(invoke($values, "includes", <dynamic>[false]))
      ? false
      : (truth(invoke($values, "includes", <dynamic>[absent])) ? absent : true));
};
dynamic v48_ziwei_annual_sha_quanshuAnnualShaPolicy = <String, dynamic>{
  "profile": "quanshu-annual-sha-source-v1",
  "migration": "si-wu-source-fire-seats-natal-and-product-annual-separate",
  "migrationRepeat": "natal-and-annual-same-named-sha-repeat-at-qisha-in-the-same-migration-trine",
  "nativeBladePlacement": "quanshu-verified-native-blade-minor-layer-v1",
  "sha": "source-annual-yang-tuo-and-four-flying-white-tiger-with-archive-and-jielan-bell-branches",
  "guardedPojunTiger": "four-flying-white-tiger-guards-the-same-active-limit-as-pojun",
  "relief": "specific-pojun-tianliang-and-lucun-positions-with-unresolved-control",
  "reliefPlacement": "quanshu-native-minor-lucun-v1",
  "scope": "one-natal-candidate-and-native-lunar-year",
};
dynamic v48_ziwei_annual_sha_contact(dynamic self, List argv) {
  dynamic $focus = arg(argv, 0);
  dynamic $target = arg(argv, 1);
  if ((!truth($focus) || !truth($target))) {
    return absent;
  }
  dynamic $relation = callFn(v30_ziwei_quanshu_quanshuPalaceRelation, <dynamic>[$focus, $target]);
  dynamic $distance = invoke(mathClass, "abs", <dynamic>[
    (invoke(v48_ziwei_annual_sha_branches, "indexOf", <dynamic>[$target]) -
        invoke(v48_ziwei_annual_sha_branches, "indexOf", <dynamic>[$focus])),
  ]);
  return ((truth(($relation == "其他")) && (truth(($distance == 1)) || truth(($distance == 11)))) ? "邻宫" : $relation);
  return absent;
}

dynamic v48_ziwei_annual_sha_samePalace = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : ($relation == "守"));
};
dynamic v48_ziwei_annual_sha_inArea = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : invoke(<dynamic>["守", "冲", "三合"], "includes", <dynamic>[$relation]));
};
dynamic v48_ziwei_annual_sha_trine = (dynamic self, List argv) {
  dynamic $relation = arg(argv, 0);
  return (truth(($relation == absent)) ? absent : ($relation == "三合"));
};
dynamic v48_ziwei_annual_sha_quanshuAnnualSha(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $annual = arg(argv, 1);
  dynamic $yearBranch = arg(argv, 2);
  dynamic $annualMigrationBranch = arg(argv, 3);
  dynamic $limits = arg(argv, 4);
  if (((((!truth(get($annual, "ready")) ||
                  !truth(invoke(numberFn, "isInteger", <dynamic>[get($annual, "lunarYear")]))) ||
              truth(
                relation(
                  get($annual, "lunarYear"),
                  "<",
                  invoke(mathClass, "max", <dynamic>[1, get($annual, "birthYear")]),
                ),
              )) ||
          truth(relation(get($annual, "lunarYear"), ">", 9998))) ||
      truth(relation(get($annual, "birthYear"), "<", 1)))) {
    return <String, dynamic>{"ready": false};
  }
  final temp1 = $annual;
  dynamic $lunarYear = get(temp1, "lunarYear");
  dynamic $lifeBranch = get(temp1, "lifeBranch");
  dynamic $migrationBranch = get(temp1, "migrationBranch");
  dynamic $annualStem = get(temp1, "annualStem");
  dynamic $year = callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[$lunarYear]);
  dynamic $yearSeat = invoke(get($natal, "palaces"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "earthlyBranch") == $yearBranch);
    },
  ]);
  if (((!truth($yearSeat) || truth(($yearBranch != get($year, "yearBranch")))) ||
      truth(
        (maybeGet(maybeGet(maybeGet(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) !=
            get(callFn(v34_ziwei_kongjie_quanshuFourFlying, <dynamic>[get($annual, "birthYear")]), "yearBranch")),
      ))) {
    return <String, dynamic>{"ready": false};
  }
  dynamic $archived = construct(mapFn, <dynamic>[]);
  for (final loop2 in valuesOf(get($natal, "palaces"))) {
    dynamic $palace = loop2;
    {
      for (final loop3 in valuesOf(get($palace, "majorStars"))) {
        dynamic $row = loop3;
        {
          invoke($archived, "set", <dynamic>[
            get($row, "name"),
            (truth(invoke($archived, "has", <dynamic>[get($row, "name")])) ? absent : get($palace, "earthlyBranch")),
          ]);
        }
      }
      for (final loop4 in valuesOf(<dynamic>[
        ...valuesOf(get($palace, "minorStars")),
        ...valuesOf(get($palace, "adjectiveStars")),
      ])) {
        dynamic $row = loop4;
        {
          invoke($archived, "set", <dynamic>[get($row, "name"), absent]);
        }
      }
    }
  }
  dynamic $majors = callFn(v30_ziwei_quanshu_quanshuVerifiedMajorPositions, <dynamic>[
    (dynamic self, List argv) {
      dynamic $star = arg(argv, 0);
      return invoke($archived, "get", <dynamic>[$star]);
    },
  ]);
  dynamic $unverifiedMajorStars = invoke(
    <dynamic>["贪狼", "破军", "巨门", "七杀", "天梁"],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return (invoke($majors, "get", <dynamic>[$star]) == absent);
      },
    ],
  );
  dynamic $sameYearLimits =
      (((truth(maybeGet($limits, "ready")) && truth((get($limits, "lunarYear") == $lunarYear))) &&
          truth((get($limits, "annualBranch") == $yearBranch)))
      ? $limits
      : absent);
  dynamic $verifiedDecadal = (truth((maybeGet(maybeGet($sameYearLimits, "sourceDecadal"), "verified") == true))
      ? get(get($sameYearLimits, "sourceDecadal"), "branch")
      : absent);
  dynamic $verifiedMinor = (truth((maybeGet(maybeGet($sameYearLimits, "sourceMinor"), "verified") == true))
      ? get(get($sameYearLimits, "sourceMinor"), "branch")
      : absent);
  dynamic $position = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return invoke($majors, "get", <dynamic>[$star]);
  };
  dynamic $tanlang = callFn($position, <dynamic>["贪狼"]);
  dynamic $pojun = callFn($position, <dynamic>["破军"]);
  dynamic $jumen = callFn($position, <dynamic>["巨门"]);
  dynamic $qisha = callFn($position, <dynamic>["七杀"]);
  dynamic $nativeMinor = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    return maybeGet(
      invoke(get($natal, "palaces"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            (get($row, "earthlyBranch") == $branch),
            () => invoke(get($row, "minorStars"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $entry = arg(argv, 0);
                return (get($entry, "name") == $star);
              },
            ]),
          );
        },
      ]),
      "earthlyBranch",
    );
  };
  dynamic $flowing = invoke(
    <dynamic>[
      <String, dynamic>{
        "star": "擎羊",
        "branch": get($annual, "annualQingyangBranch"),
        "sourceBranch": get($annual, "qingyangBranch"),
      },
      <String, dynamic>{
        "star": "陀罗",
        "branch": get($annual, "annualTuoluoBranch"),
        "sourceBranch": get($annual, "tuoluoBranch"),
      },
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp5 = arg(argv, 0);
        dynamic $star = get(temp5, "star");
        dynamic $branch = get(temp5, "branch");
        dynamic $sourceBranch = get(temp5, "sourceBranch");
        dynamic $natalBranch = callFn($nativeMinor, <dynamic>[$star, $sourceBranch]);
        return <String, dynamic>{
          "star": $star,
          "branch": $branch,
          "natalBranch": $natalBranch,
          "repeatsNatal": (truth(($branch != $sourceBranch))
              ? false
              : (truth(($natalBranch == absent)) ? absent : true)),
        };
        return absent;
      },
    ],
  );
  dynamic $whiteTiger = get(
    invoke(get($year, "placements"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "name") == "白虎");
      },
    ]),
    "branch",
  );
  dynamic $annualMigration =
      (((truth((maybeGet($annualMigrationBranch, "length") == 1)) &&
              truth(invoke(v48_ziwei_annual_sha_branches, "includes", <dynamic>[$annualMigrationBranch]))) &&
          truth((callFn(v48_ziwei_annual_sha_contact, <dynamic>[$yearBranch, $annualMigrationBranch]) == "冲")))
      ? $annualMigrationBranch
      : absent);
  dynamic $migrations = invoke(
    <dynamic>[
      <String, dynamic>{"layer": "natal", "branch": $migrationBranch},
      <String, dynamic>{"layer": "yearly", "branch": $annualMigration},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $anchor = arg(argv, 0);
        dynamic $fireSeat = (truth((get($anchor, "branch") == absent))
            ? absent
            : invoke(<dynamic>["巳", "午"], "includes", <dynamic>[get($anchor, "branch")]));
        dynamic $tanlangRelation = callFn(v48_ziwei_annual_sha_contact, <dynamic>[get($anchor, "branch"), $tanlang]);
        dynamic $pojunRelation = callFn(v48_ziwei_annual_sha_contact, <dynamic>[get($anchor, "branch"), $pojun]);
        dynamic $annualSha = invoke($flowing, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            return <String, dynamic>{
              ...fields($star),
              "migrationRelation": callFn(v48_ziwei_annual_sha_contact, <dynamic>[
                get($anchor, "branch"),
                get($star, "branch"),
              ]),
              "pojunRelation": callFn(v48_ziwei_annual_sha_contact, <dynamic>[$pojun, get($star, "branch")]),
              "qishaRelation": callFn(v48_ziwei_annual_sha_contact, <dynamic>[$qisha, get($star, "branch")]),
            };
          },
        ]);
        dynamic $annualOverlap = callFn(v48_ziwei_annual_sha_any, <dynamic>[
          invoke($annualSha, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return <dynamic>[
                callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[get($star, "migrationRelation")]),
                callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[get($star, "pojunRelation")]),
              ];
            },
          ]),
        ]);
        dynamic $repeatedSha = invoke($annualSha, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $star = arg(argv, 0);
            return both(
              both(
                both(get($star, "repeatsNatal"), () => (get($star, "qishaRelation") == "守")),
                () => (get($star, "migrationRelation") == "三合"),
              ),
              () => (get($star, "pojunRelation") == "三合"),
            );
          },
        ]);
        dynamic $repeatsAtQisha = callFn(v48_ziwei_annual_sha_any, <dynamic>[
          invoke($annualSha, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $star = arg(argv, 0);
              return callFn(v48_ziwei_annual_sha_all, <dynamic>[
                <dynamic>[
                  get($star, "repeatsNatal"),
                  callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[get($star, "qishaRelation")]),
                  callFn(v48_ziwei_annual_sha_trine, <dynamic>[get($star, "migrationRelation")]),
                  callFn(v48_ziwei_annual_sha_trine, <dynamic>[get($star, "pojunRelation")]),
                ],
              ]);
            },
          ]),
        ]);
        dynamic $tanlangPojunShaRepeat = callFn(v48_ziwei_annual_sha_all, <dynamic>[
          <dynamic>[
            callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[$tanlangRelation]),
            callFn(v48_ziwei_annual_sha_trine, <dynamic>[$pojunRelation]),
            $repeatsAtQisha,
          ],
        ]);
        return <String, dynamic>{
          ...fields($anchor),
          "fireSeat": $fireSeat,
          "tanlang": $tanlang,
          "pojun": $pojun,
          "jumen": $jumen,
          "qisha": $qisha,
          "tanlangRelation": $tanlangRelation,
          "pojunRelation": $pojunRelation,
          "jumenRelation": callFn(v48_ziwei_annual_sha_contact, <dynamic>[get($anchor, "branch"), $jumen]),
          "qishaRelation": callFn(v48_ziwei_annual_sha_contact, <dynamic>[get($anchor, "branch"), $qisha]),
          "annualSha": $annualSha,
          "candidate": callFn(v48_ziwei_annual_sha_all, <dynamic>[
            <dynamic>[
              $fireSeat,
              callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[$tanlangRelation]),
              callFn(v48_ziwei_annual_sha_inArea, <dynamic>[$pojunRelation]),
              $annualOverlap,
            ],
          ]),
          "repeatedShaCandidate": callFn(v48_ziwei_annual_sha_all, <dynamic>[
            <dynamic>[$fireSeat, $tanlangPojunShaRepeat],
          ]),
          "tanlangPojunShaRepeat": $tanlangPojunShaRepeat,
          "repeatedSha": $repeatedSha,
        };
        return absent;
      },
    ],
  );
  dynamic $migrationSharedShaRepeat = callFn(v48_ziwei_annual_sha_all, <dynamic>[
    <dynamic>[
      (truth(($annualMigration == absent)) ? absent : ($migrationBranch == $annualMigration)),
      ...valuesOf(
        invoke($migrations, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "tanlangPojunShaRepeat");
          },
        ]),
      ),
      callFn(v48_ziwei_annual_sha_any, <dynamic>[
        invoke($flowing, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v48_ziwei_annual_sha_all, <dynamic>[
              <dynamic>[get($row, "repeatsNatal"), (get($row, "branch") == $yearBranch)],
            ]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $migrationSharedFireShaRepeat = callFn(v48_ziwei_annual_sha_all, <dynamic>[
    <dynamic>[
      $migrationSharedShaRepeat,
      ...valuesOf(
        invoke($migrations, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "fireSeat");
          },
        ]),
      ),
    ],
  ]);
  dynamic $migrationSharedMingEarthShaRepeat = callFn(v48_ziwei_annual_sha_all, <dynamic>[
    <dynamic>[
      $migrationSharedShaRepeat,
      invoke(<dynamic>["辰", "戌", "丑", "未"], "includes", <dynamic>[$migrationBranch]),
    ],
  ]);
  dynamic $pojunArea = callFn(v48_ziwei_annual_sha_contact, <dynamic>[$yearBranch, $pojun]);
  dynamic $pojunSha = invoke($flowing, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        ...fields($row),
        "relation": callFn(v48_ziwei_annual_sha_contact, <dynamic>[$pojun, get($row, "branch")]),
      };
    },
  ]);
  dynamic $tigerRelation = callFn(v48_ziwei_annual_sha_contact, <dynamic>[$pojun, $whiteTiger]);
  dynamic $guardingLimits = invoke(
    <dynamic>[
      <String, dynamic>{"scope": "decadal", "branch": $verifiedDecadal},
      <String, dynamic>{"scope": "minor", "branch": $verifiedMinor},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "scope": get($row, "scope"),
          "relation": callFn(v48_ziwei_annual_sha_contact, <dynamic>[$pojun, get($row, "branch")]),
        };
      },
    ],
  );
  dynamic $tigerAtPojunLimitCandidate = callFn(v48_ziwei_annual_sha_all, <dynamic>[
    <dynamic>[
      callFn(v48_ziwei_annual_sha_inArea, <dynamic>[$pojunArea]),
      callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[$tigerRelation]),
      callFn(v48_ziwei_annual_sha_any, <dynamic>[
        invoke($guardingLimits, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[get($row, "relation")]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $nativeLucun = callFn($nativeMinor, <dynamic>["禄存", get($annual, "lucunBranch")]);
  dynamic $relief = invoke(
    <dynamic>[
      <String, dynamic>{
        "star": "天梁",
        "layer": "natal",
        "branch": callFn($position, <dynamic>["天梁"]),
      },
      <String, dynamic>{"star": "禄存", "layer": "natal", "branch": $nativeLucun},
      <String, dynamic>{"star": "禄存", "layer": "yearly", "branch": get($annual, "annualLucunBranch")},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "relation": callFn(v48_ziwei_annual_sha_contact, <dynamic>[$pojun, get($row, "branch")]),
        };
      },
    ],
  );
  dynamic $namedReliefInArea = callFn(v48_ziwei_annual_sha_any, <dynamic>[
    invoke($relief, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v48_ziwei_annual_sha_inArea, <dynamic>[get($row, "relation")]);
      },
    ]),
  ]);
  dynamic $pojunCase = <String, dynamic>{
    "branch": $pojun,
    "annualRelation": $pojunArea,
    "grade": (truth($pojun) ? callFn(v30_ziwei_quanshu_quanshuBrightness, <dynamic>["破军", $pojun]) : absent),
    "annualTiger": <String, dynamic>{"branch": $whiteTiger, "relation": $tigerRelation},
    "guardingLimits": invoke(
      invoke($guardingLimits, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "relation") == "守");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "scope");
        },
      ],
    ),
    "annualSha": $pojunSha,
    "relief": $relief,
    "namedReliefInArea": $namedReliefInArea,
    "candidate": callFn(v48_ziwei_annual_sha_all, <dynamic>[
      <dynamic>[
        callFn(v48_ziwei_annual_sha_inArea, <dynamic>[$pojunArea]),
        callFn(v48_ziwei_annual_sha_any, <dynamic>[
          invoke($pojunSha, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[get($row, "relation")]);
            },
          ]),
        ]),
      ],
    ]),
  };
  dynamic $pojunAtGuardedAnnualSha = callFn(v48_ziwei_annual_sha_all, <dynamic>[
    <dynamic>[
      get($pojunCase, "candidate"),
      callFn(v48_ziwei_annual_sha_any, <dynamic>[
        invoke($guardingLimits, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[get($row, "relation")]);
          },
        ]),
      ]),
    ],
  ]);
  dynamic $pojunWangNativeHuaLuSupport = callFn(v48_ziwei_annual_sha_all, <dynamic>[
    <dynamic>[$pojunAtGuardedAnnualSha, (get($annual, "birthStem") == "癸")],
  ]);
  dynamic $pojunYearlyHuaLuContact = callFn(v48_ziwei_annual_sha_all, <dynamic>[
    <dynamic>[$pojunAtGuardedAnnualSha, ($annualStem == "癸")],
  ]);
  dynamic $jielanFlowShaGroup = callFn(v39_ziwei_body_limit_encounters_jielanFlowShaBranches, <dynamic>[$yearBranch]);
  dynamic $knownNamedReliefOutside = (truth(($namedReliefInArea == absent)) ? absent : (!truth($namedReliefInArea)));
  dynamic $pojunJielanMinorFlowShaCandidate = callFn(v48_ziwei_annual_sha_all, <dynamic>[
    <dynamic>[
      callFn(v30_ziwei_quanshu_jielanFallenAt, <dynamic>["破军", $pojun]),
      callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[
        callFn(v48_ziwei_annual_sha_contact, <dynamic>[$pojun, $verifiedMinor]),
      ]),
      callFn(v48_ziwei_annual_sha_inArea, <dynamic>[$pojunArea]),
      ((truth($jielanFlowShaGroup) && truth($verifiedMinor))
          ? invoke($jielanFlowShaGroup, "includes", <dynamic>[$verifiedMinor])
          : absent),
      $knownNamedReliefOutside,
    ],
  ]);
  dynamic $firebell = callFn(v41_ziwei_firebell_quanshuFireBellCondition, <dynamic>[
    $natal,
    get($yearSeat, "index"),
    get($yearSeat, "index"),
    $lunarYear,
    "yearly",
  ]);
  dynamic $bell = (truth(get($firebell, "ready"))
      ? maybeGet(
          invoke(get($firebell, "archivedFireBell"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "star") == "铃星");
            },
          ]),
          "branch",
        )
      : absent);
  dynamic $nativeYang = get(get($flowing, keyOf(0)), "natalBranch");
  dynamic $yangAtLife = (truth((get($annual, "qingyangBranch") != $lifeBranch))
      ? false
      : callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[
          callFn(v48_ziwei_annual_sha_contact, <dynamic>[$lifeBranch, $nativeYang]),
        ]));
  dynamic $bellTigerCase = <String, dynamic>{
    "lifeBranch": $lifeBranch,
    "bell": $bell,
    "nativeYang": $nativeYang,
    "whiteTiger": $whiteTiger,
    "candidate": callFn(v48_ziwei_annual_sha_all, <dynamic>[
      <dynamic>[
        $yangAtLife,
        ($whiteTiger == $lifeBranch),
        (truth(($bell == absent)) ? absent : ($bell == $lifeBranch)),
      ],
    ]),
  };
  dynamic $jielanBellTigerCandidate = (truth(get($firebell, "ready"))
      ? callFn(v48_ziwei_annual_sha_all, <dynamic>[
          <dynamic>[$yangAtLife, ($whiteTiger == $lifeBranch), get($firebell, "jielanBellAtLife")],
        ])
      : absent);
  dynamic $mingBell = get(
    get(
      get(
        callFn(v31_ziwei_firebell_positions_quanshuFireBellAnchors, <dynamic>[
          get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)),
        ]),
        "engineNamedAnchors",
      ),
      keyOf(1),
    ),
    "branch",
  );
  dynamic $quanshuFixedBellTigerCase = <String, dynamic>{
    "lifeBranch": $lifeBranch,
    "bell": $mingBell,
    "nativeYang": $nativeYang,
    "whiteTiger": $whiteTiger,
    "candidate": callFn(v48_ziwei_annual_sha_all, <dynamic>[
      <dynamic>[$yangAtLife, ($whiteTiger == $lifeBranch), ($mingBell == $lifeBranch)],
    ]),
  };
  dynamic $fixedBellTigerZiweiGuard = (truth((get($quanshuFixedBellTigerCase, "candidate") == true))
      ? callFn(v48_ziwei_annual_sha_samePalace, <dynamic>[
          callFn(v48_ziwei_annual_sha_contact, <dynamic>[
            $lifeBranch,
            callFn($position, <dynamic>["紫微"]),
          ]),
        ])
      : absent);
  return <String, dynamic>{
    "ready": true,
    "profile": get(v48_ziwei_annual_sha_quanshuAnnualShaPolicy, "profile"),
    "lunarYear": $lunarYear,
    "yearBranch": $yearBranch,
    "annualStem": $annualStem,
    "migrations": $migrations,
    "pojunCase": $pojunCase,
    "bellTigerCase": $bellTigerCase,
    "limitPlacementProof": maybeGet($sameYearLimits, "limitPlacementProof"),
    "reliefPlacementProof": get(v48_ziwei_annual_sha_quanshuAnnualShaPolicy, "reliefPlacement"),
    "annualShaBladePlacementProof": get(v48_ziwei_annual_sha_quanshuAnnualShaPolicy, "nativeBladePlacement"),
    "unverifiedMajorStars": $unverifiedMajorStars,
    "jielanFireBellProfile": (truth(get($firebell, "ready")) ? get($firebell, "jielanFireBellProfile") : absent),
    "jielanBellTigerCandidate": $jielanBellTigerCandidate,
    "quanshuFixedFireBellProfile": v31_ziwei_firebell_positions_quanshuFixedFireBellProfile,
    "quanshuFixedBellTigerCase": $quanshuFixedBellTigerCase,
    "quanshuFixedBellTigerCandidate": get($quanshuFixedBellTigerCase, "candidate"),
    "fixedBellTigerZiweiGuard": $fixedBellTigerZiweiGuard,
    "migrationFireCandidate": callFn(v48_ziwei_annual_sha_any, <dynamic>[
      invoke($migrations, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "candidate");
        },
      ]),
    ]),
    "migrationFireShaRepeatCandidate": callFn(v48_ziwei_annual_sha_any, <dynamic>[
      invoke($migrations, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "repeatedShaCandidate");
        },
      ]),
    ]),
    "migrationSharedFireShaRepeat": $migrationSharedFireShaRepeat,
    "migrationSharedMingEarthShaRepeat": $migrationSharedMingEarthShaRepeat,
    "yearlyShaCandidate": callFn(v48_ziwei_annual_sha_any, <dynamic>[
      <dynamic>[get($pojunCase, "candidate"), get($bellTigerCase, "candidate")],
    ]),
    "tigerAtPojunLimitCandidate": $tigerAtPojunLimitCandidate,
    "pojunWangNativeHuaLuSupport": $pojunWangNativeHuaLuSupport,
    "pojunYearlyHuaLuContact": $pojunYearlyHuaLuContact,
    "pojunWangNativeHuaLuWitness": (truth(($pojunWangNativeHuaLuSupport == true))
        ? <String, dynamic>{
            "branch": $pojun,
            "birthStem": get($annual, "birthStem"),
            "guardingLimits": get($pojunCase, "guardingLimits"),
            "annualSha": invoke(
              invoke($pojunSha, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "relation") == "守");
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp6 = arg(argv, 0);
                  dynamic $star = get(temp6, "star");
                  dynamic $branch = get(temp6, "branch");
                  return <String, dynamic>{"star": $star, "branch": $branch};
                },
              ],
            ),
          }
        : absent),
    "jielanFlowShaProfile": get(v39_ziwei_body_limit_encounters_quanshuBodyLimitEncounterPolicy, "jielanFlowSha"),
    "jielanDignityProfile": v30_ziwei_quanshu_jielanDignityProfile,
    "pojunJielanMinorFlowShaCandidate": $pojunJielanMinorFlowShaCandidate,
    "pojunJielanMinorFlowShaWitness": (truth(($pojunJielanMinorFlowShaCandidate == true))
        ? <String, dynamic>{
            "minorBranch": $verifiedMinor,
            "branches": $jielanFlowShaGroup,
            "grade": "陷",
            "annualRelation": $pojunArea,
            "relief": get($pojunCase, "relief"),
          }
        : absent),
    "effectiveControl": "unresolved",
  };
  return absent;
}
