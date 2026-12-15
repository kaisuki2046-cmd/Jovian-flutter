// GENERATED from src/features/fortune/control/ziwei-horse-voids.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v102_ziwei_horse_voids_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v102_ziwei_horse_voids_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v102_ziwei_horse_voids_mod = (dynamic self, List argv) {
  dynamic $n = arg(argv, 0);
  return remainder(plus(remainder($n, 12), 12), 12);
};
dynamic v102_ziwei_horse_voids_relation = (dynamic self, List argv) {
  dynamic $from = arg(argv, 0);
  dynamic $to = arg(argv, 1);
  dynamic $distance = callFn(v102_ziwei_horse_voids_mod, <dynamic>[
    (invoke(v102_ziwei_horse_voids_branches, "indexOf", <dynamic>[$to]) -
        invoke(v102_ziwei_horse_voids_branches, "indexOf", <dynamic>[$from])),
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
dynamic v102_ziwei_horse_voids_quanshuHorseVoidPolicy = <String, dynamic>{
  "profile": "quanshu-horse-birth-void-pairs-atomic-v1",
  "horse": "volume2-birth-year-branch-table; annual-reapplication-is-candidate-only",
  "cutVoid": "volume2-birth-year-stem-unordered-two-palace-group-no-primary-secondary-name-assignment",
  "xunVoid": "volume2-birth-sexagenary-year-six-xun-unordered-pair-not-day-or-current-year",
  "sky": "separate-source-hour-sky-and-robbery-not-any-archive-name-containing-kong",
  "contact": "same-opposite-trine-adjacent-other-separated; dynamic-Chang-unverified",
  "encounters": "yearly-tai-sui-to-native-horse-plus-named-same-seat-companions-or-birth-void-pairs",
  "xingSha": "natal-Tianxing-from-birth-month-and-Qisha-opposite-Tianfu-verified-against-Ziwei",
  "xingShaZiweiPlacement": v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchorProof,
  "flowingHorse": "verified-yearly-flow-horse-and-actual-limit-co-seat-with-named-companions-or-birth-voids",
  "mingNatalHorse": "quanshu-nanyangtang-cut-void-horse-guard-v1",
  "archiveLayers": "quanshu-horse-natal-star-layers-v1",
  "calendar": "native-lunar-new-year-and-civil-midnight",
};
dynamic v102_ziwei_horse_voids_quanshuBirthVoidPairs(dynamic self, List argv) {
  dynamic $yearPillar = arg(argv, 0);
  if ((truth((kindOf($yearPillar) != "string")) || truth((get($yearPillar, "length") != 2)))) {
    throw construct(errorFn, <dynamic>["Invalid source void year"]);
  }
  dynamic $index = invoke(
    invoke(arrayFn, "from", <dynamic>[
      <String, dynamic>{"length": 60},
      (dynamic self, List argv) {
        dynamic $_ = arg(argv, 0);
        dynamic $i = arg(argv, 1);
        return $i;
      },
    ]),
    "find",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $i = arg(argv, 0);
        return (plus(
              get(v102_ziwei_horse_voids_stems, keyOf(remainder($i, 10))),
              get(v102_ziwei_horse_voids_branches, keyOf(remainder($i, 12))),
            ) ==
            $yearPillar);
      },
    ],
  );
  if (truth(($index == absent))) {
    throw construct(errorFn, <dynamic>["Invalid source sexagenary year"]);
  }
  dynamic $xunIndex = invoke(mathClass, "floor", <dynamic>[($index / 10)]);
  dynamic $head = ($index - remainder($index, 10));
  return <String, dynamic>{
    "yearPillar": $yearPillar,
    "xunHead": plus(
      get(v102_ziwei_horse_voids_stems, keyOf(remainder($head, 10))),
      get(v102_ziwei_horse_voids_branches, keyOf(remainder($head, 12))),
    ),
    "cutVoidPair": <dynamic>[
      ...valuesOf(
        get(<dynamic>[
          "申酉",
          "午未",
          "辰巳",
          "寅卯",
          "子丑",
        ], keyOf(remainder(invoke(v102_ziwei_horse_voids_stems, "indexOf", <dynamic>[get($yearPillar, keyOf(0))]), 5))),
      ),
    ],
    "xunVoidPair": <dynamic>[
      ...valuesOf(get(<dynamic>["戌亥", "申酉", "午未", "辰巳", "寅卯", "子丑"], keyOf($xunIndex))),
    ],
  };
  return absent;
}

dynamic v102_ziwei_horse_voids_quanshuHorseVoidCondition(dynamic self, List argv) {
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
  dynamic $unavailable = <String, dynamic>{"ready": false, "reason": "unavailable_horse_void_basis"};
  if ((((truth((get($basis, "status") != "ready")) && truth((get($basis, "status") != "inconsistent_lu_yang_tuo"))) ||
          !truth($focus)) ||
      !truth($annual))) {
    return $unavailable;
  }
  dynamic $birthYear = get(get(get($natal, "rawDates"), "lunarDate"), "lunarYear");
  if ((((!truth(invoke(numberFn, "isInteger", <dynamic>[$lunarYear])) ||
              truth(relation($lunarYear, "<", invoke(mathClass, "max", <dynamic>[1, $birthYear])))) ||
          truth(relation($lunarYear, ">", 9998))) ||
      !truth(invoke(<dynamic>["decadal", "minor", "yearly"], "includes", <dynamic>[$scope])))) {
    return $unavailable;
  }
  dynamic $birthYearBranch = get(
    v102_ziwei_horse_voids_branches,
    keyOf(callFn(v102_ziwei_horse_voids_mod, <dynamic>[($birthYear - 4)])),
  );
  dynamic $annualBranch = get(
    v102_ziwei_horse_voids_branches,
    keyOf(callFn(v102_ziwei_horse_voids_mod, <dynamic>[($lunarYear - 4)])),
  );
  if (((((((truth((get(get(get(get($natal, "rawDates"), "chineseDate"), "yearly"), keyOf(1)) != $birthYearBranch)) ||
                          truth((get($annual, "earthlyBranch") != $annualBranch))) ||
                      (truth(($decadalIndex != absent)) && !truth($decadal))) ||
                  (truth(($minorIndex != absent)) && !truth($minor))) ||
              (truth(($scope == "yearly")) && truth(($palaceIndex != $annualIndex)))) ||
          (truth(($scope == "decadal")) && truth(($palaceIndex != $decadalIndex)))) ||
      (truth(($scope == "minor")) && truth(($palaceIndex != $minorIndex))))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_horse_void_geometry"};
  }
  dynamic $all = (dynamic self, List argv) {
    dynamic $palace = arg(argv, 0);
    return <dynamic>[
      ...valuesOf(get($palace, "majorStars")),
      ...valuesOf(get($palace, "minorStars")),
      ...valuesOf(get($palace, "adjectiveStars")),
    ];
  };
  dynamic $locations = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    return invoke(get($natal, "palaces"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $palace = arg(argv, 0);
        return invoke(
          invoke(callFn($all, <dynamic>[$palace]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $s = arg(argv, 0);
              return (get($s, "name") == $star);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              return get($palace, "earthlyBranch");
            },
          ],
        );
      },
    ]);
  };
  dynamic $layeredBranch = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $layer = arg(argv, 1);
    dynamic $placements = callFn($locations, <dynamic>[$star]);
    if (truth((get($placements, "length") != 1))) {
      return absent;
    }
    dynamic $palace = invoke(get($natal, "palaces"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "earthlyBranch") == get($placements, keyOf(0)));
      },
    ]);
    return (truth(
          maybeInvoke(maybeGet($palace, keyOf($layer)), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "name") == $star);
            },
          ]),
        )
        ? get($placements, keyOf(0))
        : absent);
    return absent;
  };
  dynamic $horseBranch = callFn(v41_ziwei_firebell_quanshuHorseBranch, <dynamic>[$birthYearBranch]);
  if (truth((callFn($layeredBranch, <dynamic>["天马", "minorStars"]) != $horseBranch))) {
    return <String, dynamic>{"ready": false, "reason": "inconsistent_source_horse"};
  }
  dynamic $annualStem = get(
    v102_ziwei_horse_voids_stems,
    keyOf(remainder(plus(remainder(($lunarYear - 4), 10), 10), 10)),
  );
  dynamic $annualAtHorse = ($annualBranch == $horseBranch);
  dynamic $flowTuoluoBranch = callFn(v41_ziwei_firebell_verifiedQuanshuYearlyStar, <dynamic>[
    $yearlyPalaces,
    "流陀",
    get(callFn(v30_ziwei_quanshu_quanshuLuYangTuo, <dynamic>[$annualStem]), "tuoluoBranch"),
  ]);
  dynamic $horseAnnualTuoluoCandidate = (!truth($annualAtHorse)
      ? false
      : (truth(($flowTuoluoBranch == absent)) ? absent : ($flowTuoluoBranch == $horseBranch)));
  dynamic $basisFields = <String, dynamic>{
    "ready": true,
    "profile": get(v102_ziwei_horse_voids_quanshuHorseVoidPolicy, "profile"),
    "horseArchiveLayerProof": get(v102_ziwei_horse_voids_quanshuHorseVoidPolicy, "archiveLayers"),
    "scope": $scope,
    "lunarYear": $lunarYear,
    "branch": get($focus, "earthlyBranch"),
    "natalName": get($focus, "name"),
    "annualStem": $annualStem,
    "annualBranch": $annualBranch,
    "birthYearBranch": $birthYearBranch,
    "horseBranch": $horseBranch,
    "natalHorseAtFocus": (get($focus, "earthlyBranch") == $horseBranch),
    "horseAnnualTuoluoCandidate": $horseAnnualTuoluoCandidate,
    "flowTuoluoBranch": $flowTuoluoBranch,
  };
  if (truth((get($basis, "status") != "ready"))) {
    return (truth(($scope == "yearly")) ? $basisFields : $unavailable);
  }
  dynamic $voids = callFn(v102_ziwei_horse_voids_quanshuBirthVoidPairs, <dynamic>[
    plus(get($basis, "birthStem"), $birthYearBranch),
  ]);
  dynamic $annualVoidCandidates = callFn(v102_ziwei_horse_voids_quanshuBirthVoidPairs, <dynamic>[
    plus($annualStem, $annualBranch),
  ]);
  dynamic $archiveVoids = invoke(
    <dynamic>["截路", "空亡", "旬空", "截空", "副截", "副旬", "天空", "地空", "地劫"],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $star = arg(argv, 0);
        return invoke(callFn($locations, <dynamic>[$star]), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $branch = arg(argv, 0);
            return <String, dynamic>{
              "star": $star,
              "branch": $branch,
              "horseRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[$horseBranch, $branch]),
              "focusRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[
                get($focus, "earthlyBranch"),
                $branch,
              ]),
            };
          },
        ]);
      },
    ],
  );
  dynamic $groups = invoke(
    <dynamic>[
      <String, dynamic>{"kind": "截路空亡", "pair": get($voids, "cutVoidPair")},
      <String, dynamic>{"kind": "旬中空亡", "pair": get($voids, "xunVoidPair")},
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "atHorse": invoke(get($row, "pair"), "includes", <dynamic>[$horseBranch]),
          "atFocus": invoke(get($row, "pair"), "includes", <dynamic>[get($focus, "earthlyBranch")]),
          "members": invoke(get($row, "pair"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $branch = arg(argv, 0);
              return <String, dynamic>{
                "branch": $branch,
                "horseRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[$horseBranch, $branch]),
                "focusRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[
                  get($focus, "earthlyBranch"),
                  $branch,
                ]),
              };
            },
          ]),
        };
      },
    ],
  );
  dynamic $sky = callFn(v34_ziwei_kongjie_quanshuKongJiePositions, <dynamic>[$natal]);
  dynamic $tianxing = callFn(v30_ziwei_quanshu_quanshuTianxingCondition, <dynamic>[$natal, $palaceIndex]);
  dynamic $tianxingBranch = (truth(get($tianxing, "ready")) ? get($tianxing, "tianxingBranch") : absent);
  dynamic $tuoluoBranch = callFn($layeredBranch, <dynamic>["陀罗", "minorStars"]);
  dynamic $ziweiBranch = callFn($layeredBranch, <dynamic>["紫微", "majorStars"]);
  dynamic $tianfuBranch = callFn($layeredBranch, <dynamic>["天府", "majorStars"]);
  dynamic $qishaBranch = callFn($layeredBranch, <dynamic>["七杀", "majorStars"]);
  dynamic $companion = (dynamic self, List argv) {
    dynamic $star = arg(argv, 0);
    dynamic $branch = arg(argv, 1);
    return <String, dynamic>{
      "star": $star,
      "known": ($branch != absent),
      "branch": $branch,
      "horseRelation": (truth(($branch == absent))
          ? absent
          : callFn(v102_ziwei_horse_voids_relation, <dynamic>[$horseBranch, $branch])),
      "focusRelation": (truth(($branch == absent))
          ? absent
          : callFn(v102_ziwei_horse_voids_relation, <dynamic>[get($focus, "earthlyBranch"), $branch])),
    };
  };
  dynamic $companions = <dynamic>[
    callFn($companion, <dynamic>["禄存", get($basis, "lucunBranch")]),
    callFn($companion, <dynamic>["陀罗", $tuoluoBranch]),
    callFn($companion, <dynamic>["紫微", $ziweiBranch]),
    callFn($companion, <dynamic>["天府", $tianfuBranch]),
    callFn($companion, <dynamic>["七杀", $qishaBranch]),
    ...valuesOf(
      (truth($tianxingBranch)
          ? <dynamic>[
              callFn($companion, <dynamic>["天刑", $tianxingBranch]),
            ]
          : <dynamic>[]),
    ),
  ];
  dynamic $support = callFn(v35_ziwei_source_support_readQuanshuSupportNatal, <dynamic>[$natal]);
  dynamic $annualHorseCandidateBranch = callFn(v41_ziwei_firebell_quanshuHorseBranch, <dynamic>[$annualBranch]);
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
                  "horseRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[
                    $horseBranch,
                    get(get($row, "palace"), "earthlyBranch"),
                  ]),
                  "focusRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[
                    get($focus, "earthlyBranch"),
                    get(get($row, "palace"), "earthlyBranch"),
                  ]),
                },
              ]
            : <dynamic>[]);
      },
    ],
  );
  dynamic $nominalAge = plus(($lunarYear - $birthYear), 1);
  final temp2 = callFn(v32_ziwei_growth_stages_quanshuLifeBureau, <dynamic>[$natal, $basis]);
  dynamic $verifiedLifeBureau = get(temp2, "verifiedLifeBureau");
  dynamic $horseGrowth = (truth($verifiedLifeBureau)
      ? callFn(v32_ziwei_growth_stages_quanshuGrowthAtBranch, <dynamic>[
          $verifiedLifeBureau,
          get($natal, "gender"),
          $horseBranch,
        ])
      : absent);
  dynamic $horseDeadOrExtinctStageCandidate = (!truth($annualAtHorse)
      ? false
      : both($horseGrowth, () => invoke(<dynamic>["死", "绝"], "includes", <dynamic>[get($horseGrowth, "phase")])));
  dynamic $sourceDecadal = callFn(v32_ziwei_growth_stages_quanshuDecadalVerification, <dynamic>[
    $natal,
    $basis,
    $decadal,
    $lunarYear,
    $verifiedLifeBureau,
  ]);
  dynamic $verifiedDecadal = (truth((maybeGet($sourceDecadal, "verified") == true))
      ? get($sourceDecadal, "branch")
      : absent);
  dynamic $minorSource = callFn(v30_ziwei_quanshu_quanshuMinorLimit, <dynamic>[
    $birthYearBranch,
    get($natal, "gender"),
    $nominalAge,
  ]);
  dynamic $sourceMinorVerified = ((truth($minorSource) && truth($minor))
      ? (get($minor, "earthlyBranch") == get($minorSource, "branch"))
      : absent);
  dynamic $verifiedMinor = (truth(($sourceMinorVerified == true)) ? maybeGet($minorSource, "branch") : absent);
  dynamic $mingHorseGuardScopes = <dynamic>[
    ...valuesOf((truth(($verifiedDecadal == $horseBranch)) ? <dynamic>["decadal"] : <dynamic>[])),
    ...valuesOf((truth(($verifiedMinor == $horseBranch)) ? <dynamic>["minor"] : <dynamic>[])),
  ];
  dynamic $mingHorseGuard = (truth(relation(get($mingHorseGuardScopes, "length"), ">", 0))
      ? true
      : ((!truth($verifiedDecadal) || !truth($verifiedMinor)) ? absent : false));
  dynamic $horseCutVoidCandidate = both(
    $annualAtHorse,
    () => invoke(get($voids, "cutVoidPair"), "includes", <dynamic>[$horseBranch]),
  );
  dynamic $mingHorseCutVoidGuardCandidate = (truth($horseCutVoidCandidate) ? $mingHorseGuard : false);
  dynamic $mingHorseCutVoidAnnualCandidate = both(
    $horseCutVoidCandidate,
    () => ($mingHorseCutVoidGuardCandidate != true),
  );
  dynamic $skyBranch = (truth(get($sky, "ready"))
      ? get($sky, "skyBranch")
      : (truth(hasKey($sky, "verifiedSkyBranch")) ? get($sky, "verifiedSkyBranch") : absent));
  dynamic $robberyBranch = (truth(get($sky, "ready"))
      ? get($sky, "robberyBranch")
      : (truth(hasKey($sky, "verifiedRobberyBranch")) ? get($sky, "verifiedRobberyBranch") : absent));
  dynamic $horseSkyVoidCandidate = (!truth($annualAtHorse)
      ? false
      : (truth(($skyBranch == absent)) ? absent : ($skyBranch == $horseBranch)));
  dynamic $horseXunVoidCandidate = both(
    $annualAtHorse,
    () => invoke(get($voids, "xunVoidPair"), "includes", <dynamic>[$horseBranch]),
  );
  dynamic $bodyPositionAtHorse =
      (get(
        callFn(v40_ziwei_body_limits_quanshuBodyLifePositions, <dynamic>[
          get($basis, "birthMonth"),
          get($basis, "birthHour"),
        ]),
        "bodyBranch",
      ) ==
      $horseBranch);
  dynamic $bodyAtHorse =
      ((((truth($annualAtHorse) && truth((get($basis, "lifeBranch") != $horseBranch))) &&
              truth($bodyPositionAtHorse)) &&
          (truth(($horseSkyVoidCandidate != false)) || truth($horseXunVoidCandidate)))
      ? callFn(v40_ziwei_body_limits_readQuanshuBodyNatal, <dynamic>[$natal])
      : absent);
  dynamic $mingHorseLifeBodyRole = (!truth($annualAtHorse)
      ? absent
      : (truth((get($basis, "lifeBranch") == $horseBranch))
            ? "命宫"
            : (truth((maybeGet($bodyAtHorse, "ready") == true)) ? "身宫" : absent)));
  dynamic $lifeBodyVoid = (dynamic self, List argv) {
    dynamic $candidate = arg(argv, 0);
    return ((truth(($candidate == false)) ||
            (!truth($bodyPositionAtHorse) && truth((get($basis, "lifeBranch") != $horseBranch))))
        ? false
        : (truth($mingHorseLifeBodyRole) ? $candidate : absent));
  };
  dynamic $mingHorseLifeBodySkyVoidAnnualCandidate = callFn($lifeBodyVoid, <dynamic>[$horseSkyVoidCandidate]);
  dynamic $mingHorseLifeBodyXunVoidAnnualCandidate = callFn($lifeBodyVoid, <dynamic>[$horseXunVoidCandidate]);
  dynamic $sourceVoidsAtHorse =
      (truth(
        invoke(
          <dynamic>[$skyBranch, $robberyBranch],
          "some",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $branch = arg(argv, 0);
              return both(($branch != absent), () => ($branch != $horseBranch));
            },
          ],
        ),
      )
      ? false
      : ((truth(($skyBranch == $horseBranch)) && truth(($robberyBranch == $horseBranch))) ? true : absent));
  dynamic $mingHorseNativeVoidsGuardCandidate =
      (((!truth($annualAtHorse) || truth(($mingHorseGuard == false))) || truth(($sourceVoidsAtHorse == false)))
      ? false
      : (truth(($sourceVoidsAtHorse == true)) ? $mingHorseGuard : absent));
  dynamic $ziweiExpectedBranch = callFn(v29_ziwei_birth_major_anchor_quanshuZiweiBirthAnchor, <dynamic>[
    $natal,
    $verifiedLifeBureau,
  ]);
  dynamic $ziweiVerified = ((truth(($ziweiBranch == absent)) || truth(($ziweiExpectedBranch == absent)))
      ? absent
      : ($ziweiBranch == $ziweiExpectedBranch));
  dynamic $tianfuExpectedBranch = (truth(($ziweiExpectedBranch == absent))
      ? absent
      : get(
          v102_ziwei_horse_voids_branches,
          keyOf(
            callFn(v102_ziwei_horse_voids_mod, <dynamic>[
              (4 - invoke(v102_ziwei_horse_voids_branches, "indexOf", <dynamic>[$ziweiExpectedBranch])),
            ]),
          ),
        ));
  dynamic $tianfuVerified = ((truth(($tianfuBranch == absent)) || truth(($tianfuExpectedBranch == absent)))
      ? absent
      : ($tianfuBranch == $tianfuExpectedBranch));
  dynamic $qishaExpectedBranch = (truth(($tianfuExpectedBranch == absent))
      ? absent
      : get(
          v102_ziwei_horse_voids_branches,
          keyOf(
            callFn(v102_ziwei_horse_voids_mod, <dynamic>[
              plus(invoke(v102_ziwei_horse_voids_branches, "indexOf", <dynamic>[$tianfuExpectedBranch]), 6),
            ]),
          ),
        ));
  dynamic $qishaVerified =
      ((((truth(($qishaBranch == absent)) || truth(($qishaExpectedBranch == absent))) ||
              truth(($ziweiVerified == absent))) ||
          truth(($tianfuVerified == absent)))
      ? absent
      : both(both($ziweiVerified, () => $tianfuVerified), () => ($qishaBranch == $qishaExpectedBranch)));
  dynamic $sourceQishaBranch = (truth($qishaVerified) ? $qishaBranch : absent);
  dynamic $xingShaSeatProof = <String, dynamic>{
    "tianxingBranch": $tianxingBranch,
    "ziweiBranch": $ziweiBranch,
    "ziweiExpectedBranch": $ziweiExpectedBranch,
    "ziweiVerified": $ziweiVerified,
    "tianfuBranch": $tianfuBranch,
    "tianfuExpectedBranch": $tianfuExpectedBranch,
    "tianfuVerified": $tianfuVerified,
    "qishaBranch": $qishaBranch,
    "qishaExpectedBranch": $qishaExpectedBranch,
    "qishaVerified": $qishaVerified,
  };
  dynamic $tianxingAtHorse = (truth(($tianxingBranch == absent)) ? absent : ($tianxingBranch == $horseBranch));
  dynamic $qishaAtHorse = (truth(($sourceQishaBranch == absent)) ? absent : ($sourceQishaBranch == $horseBranch));
  dynamic $horseLuQishaXunVoidGuardCandidate =
      ((((!truth($horseXunVoidCandidate) || truth((get($basis, "lucunBranch") != $horseBranch))) ||
              truth(($mingHorseGuard == false))) ||
          truth(($qishaAtHorse == false)))
      ? false
      : ((truth(($mingHorseGuard == true)) && truth(($qishaAtHorse == true))) ? true : absent));
  dynamic $horseTianxingQishaCandidate =
      (((!truth($annualAtHorse) || truth(($tianxingAtHorse == false))) || truth(($qishaAtHorse == false)))
      ? false
      : ((truth(($tianxingAtHorse == true)) && truth(($qishaAtHorse == true))) ? true : absent));
  dynamic $lifeHorseXingShaAtVerifiedLimit =
      (((truth(($horseTianxingQishaCandidate == false)) || truth((get($basis, "lifeBranch") != $horseBranch))) ||
          truth(($mingHorseGuard == false)))
      ? false
      : ((truth(($horseTianxingQishaCandidate == true)) && truth(($mingHorseGuard == true))) ? true : absent));
  dynamic $decadalHorseGuard = (truth(($verifiedDecadal == absent)) ? absent : ($verifiedDecadal == $horseBranch));
  dynamic $nonLifeHorseXingShaAtVerifiedDecade =
      (((truth(($horseTianxingQishaCandidate == false)) || truth((get($basis, "lifeBranch") == $horseBranch))) ||
          truth(($decadalHorseGuard == false)))
      ? false
      : ((truth(($horseTianxingQishaCandidate == true)) && truth(($decadalHorseGuard == true))) ? true : absent));
  dynamic $horseXingShaAnnualCandidate = (truth(($horseTianxingQishaCandidate == true))
      ? both(($lifeHorseXingShaAtVerifiedLimit != true), () => ($nonLifeHorseXingShaAtVerifiedDecade != true))
      : $horseTianxingQishaCandidate);
  dynamic $sourceVoids = invoke(
    <dynamic>[
      ...valuesOf(
        (truth($skyBranch)
            ? <dynamic>[
                <String, dynamic>{"kind": "古天空", "branch": $skyBranch},
              ]
            : <dynamic>[]),
      ),
      ...valuesOf(
        (truth($robberyBranch)
            ? <dynamic>[
                <String, dynamic>{"kind": "地劫", "branch": $robberyBranch},
              ]
            : <dynamic>[]),
      ),
    ],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "horseRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[$horseBranch, get($row, "branch")]),
          "focusRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[
            get($focus, "earthlyBranch"),
            get($row, "branch"),
          ]),
        };
      },
    ],
  );
  dynamic $flowHorse = callFn(v41_ziwei_firebell_quanshuFlowHorse, <dynamic>[
    $annualBranch,
    $yearlyPalaces,
    $verifiedDecadal,
    $verifiedMinor,
  ]);
  dynamic $flowMeets = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return callFn(v41_ziwei_firebell_quanshuFlowHorseAtBranch, <dynamic>[$flowHorse, $branch]);
  };
  dynamic $flowTianxing = callFn($flowMeets, <dynamic>[$tianxingBranch]);
  dynamic $flowQisha = callFn($flowMeets, <dynamic>[$sourceQishaBranch]);
  dynamic $flowInVoid = (dynamic self, List argv) {
    dynamic $pair = arg(argv, 0);
    return ((truth((get($flowHorse, "atLimit") == false)) ||
            (truth(get($flowHorse, "branch")) &&
                !truth(invoke($pair, "includes", <dynamic>[get($flowHorse, "branch")]))))
        ? false
        : get($flowHorse, "atLimit"));
  };
  return <String, dynamic>{
    ...fields($basisFields),
    "xingShaNatalZiweiPlacementProof": get(v102_ziwei_horse_voids_quanshuHorseVoidPolicy, "xingShaZiweiPlacement"),
    ...fields($voids),
    "annualHorseCandidateBranch": $annualHorseCandidateBranch,
    "annualHorseAtFocus": (get($focus, "earthlyBranch") == $annualHorseCandidateBranch),
    "annualHorseRuleVerified": false,
    "annualVoidCandidates": $annualVoidCandidates,
    "annualVoidRuleVerified": false,
    "scopeRelations": $scopeRelations,
    "sourceDecadal": $sourceDecadal,
    "limitPlacementProof": v32_ziwei_growth_stages_quanshuLimitPlacementProof,
    "sourceMinor": both(
      $minorSource,
      () => <String, dynamic>{...fields($minorSource), "verified": $sourceMinorVerified},
    ),
    "decadalMinorSamePalace": ((truth($verifiedDecadal) && truth($verifiedMinor))
        ? ($verifiedDecadal == $verifiedMinor)
        : absent),
    "groups": $groups,
    "archiveVoids": $archiveVoids,
    "sourceSkyReady": ($skyBranch != absent),
    "sourceRobberyReady": ($robberyBranch != absent),
    "sourceVoidPairReady": get($sky, "ready"),
    "horseTianxingQishaCandidate": $horseTianxingQishaCandidate,
    "lifeHorseXingShaAtVerifiedLimit": $lifeHorseXingShaAtVerifiedLimit,
    "nonLifeHorseXingShaAtVerifiedDecade": $nonLifeHorseXingShaAtVerifiedDecade,
    "horseXingShaAnnualCandidate": $horseXingShaAnnualCandidate,
    "horseCutVoidCandidate": $horseCutVoidCandidate,
    "horseLuQishaXunVoidGuardCandidate": $horseLuQishaXunVoidGuardCandidate,
    "horseXunVoidCandidate": $horseXunVoidCandidate,
    "horseSkyVoidCandidate": $horseSkyVoidCandidate,
    "mingHorseLifeBodyRole": $mingHorseLifeBodyRole,
    "mingHorseLifeBodySkyVoidAnnualCandidate": $mingHorseLifeBodySkyVoidAnnualCandidate,
    "mingHorseLifeBodyXunVoidAnnualCandidate": $mingHorseLifeBodyXunVoidAnnualCandidate,
    "horseGrowthProfile": v32_ziwei_growth_stages_quanshuGrowthProfile,
    "horseGrowth": $horseGrowth,
    "horseDeadOrExtinctStageCandidate": $horseDeadOrExtinctStageCandidate,
    "mingNatalHorseProfile": get(v102_ziwei_horse_voids_quanshuHorseVoidPolicy, "mingNatalHorse"),
    "mingHorseCutVoidGuardCandidate": $mingHorseCutVoidGuardCandidate,
    "mingHorseCutVoidAnnualCandidate": $mingHorseCutVoidAnnualCandidate,
    "mingHorseNativeVoidsGuardCandidate": $mingHorseNativeVoidsGuardCandidate,
    "mingHorseGuardScopes":
        ((truth(($mingHorseCutVoidGuardCandidate == true)) || truth(($mingHorseNativeVoidsGuardCandidate == true)))
        ? $mingHorseGuardScopes
        : <dynamic>[]),
    "horseTuoluoTogetherCandidate": (!truth($annualAtHorse)
        ? false
        : (truth(($tuoluoBranch == absent)) ? absent : ($tuoluoBranch == $horseBranch))),
    "flowHorse": $flowHorse,
    "flowHorseXingShaCandidate": ((truth(($flowTianxing == false)) || truth(($flowQisha == false)))
        ? false
        : ((truth(($flowTianxing == true)) && truth(($flowQisha == true))) ? true : absent)),
    "flowHorseCutVoidCandidate": callFn($flowInVoid, <dynamic>[get($voids, "cutVoidPair")]),
    "flowHorseXunVoidCandidate": callFn($flowInVoid, <dynamic>[get($voids, "xunVoidPair")]),
    "flowHorseSkyVoidCandidate": callFn($flowMeets, <dynamic>[$skyBranch]),
    "flowHorseNatalTuoluoCandidate": callFn($flowMeets, <dynamic>[$tuoluoBranch]),
    "flowHorseAnnualTuoluoCandidate": callFn($flowMeets, <dynamic>[$flowTuoluoBranch]),
    "sourceVoids": (truth(get($sourceVoids, "length")) ? $sourceVoids : absent),
    "modernSkyBranches": (truth(get($sky, "ready"))
        ? get($sky, "modernSkyBranches")
        : callFn($locations, <dynamic>["天空"])),
    "companions": $companions,
    "tianxingReady": ($tianxingBranch != absent),
    "xingShaSeatProof": $xingShaSeatProof,
    "tuoluoBranch": $tuoluoBranch,
    "tuoluoHorseRelation": (truth(($tuoluoBranch == absent))
        ? absent
        : callFn(v102_ziwei_horse_voids_relation, <dynamic>[$horseBranch, $tuoluoBranch])),
    "supportReady": get($support, "ready"),
    "natalAuxiliary": (truth(get($support, "ready"))
        ? invoke(
            invoke(get($support, "sourcePositions"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(<dynamic>["文昌", "文曲"], "includes", <dynamic>[get($row, "star")]);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return <String, dynamic>{
                  ...fields($row),
                  "horseRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[
                    $horseBranch,
                    get($row, "branch"),
                  ]),
                  "focusRelation": callFn(v102_ziwei_horse_voids_relation, <dynamic>[
                    get($focus, "earthlyBranch"),
                    get($row, "branch"),
                  ]),
                };
              },
            ],
          )
        : absent),
    "flowChangRuleVerified": false,
    "geometryOnly": true,
  };
  return absent;
}
