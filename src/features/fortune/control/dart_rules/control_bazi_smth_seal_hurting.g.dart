// GENERATED from src/features/fortune/control/bazi-smth-seal-hurting.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v78_bazi_smth_seal_hurting_natalColumns = <dynamic>["year", "month", "day", "hour"];
dynamic v78_bazi_smth_seal_hurting_smthSealHurtingPolicy = <String, dynamic>{
  "profile": "smth-seal-hurting-officer-v1",
  "calendar": "same-natal-candidate-and-beijing-solar-year-with-confirmed-luck-intersection",
  "placement": "distinguish-exposed-main-qi-and-other-hidden; month-secondary-root-must-be-exposed",
  "officerSupport": "own-branch-main-qi-or-natal-month-main-qi-or-smth-printed-month-officer-exposed",
  "blade": "day-stem-lu-next-branch-and-same-window-visible-or-main-qi-killer-candidates",
  "wealthPeer": "smth-hurting-built-lu-peer-wealth-path-v1",
  "sealOfficerReview": "smth-seal-officer-directed-positions-v1",
  "outcome": "geometric-candidates-only; no-strength-usefulness-or-rescue-decision",
};
dynamic v78_bazi_smth_seal_hurting_seal = (dynamic self, List argv) {
  dynamic $god = arg(argv, 0);
  return either(($god == "正印"), () => ($god == "偏印"));
};
dynamic v78_bazi_smth_seal_hurting_wealth = (dynamic self, List argv) {
  dynamic $god = arg(argv, 0);
  return either(($god == "正财"), () => ($god == "偏财"));
};
dynamic v78_bazi_smth_seal_hurting_peer = (dynamic self, List argv) {
  dynamic $god = arg(argv, 0);
  return either(($god == "比肩"), () => ($god == "劫财"));
};
dynamic v78_bazi_smth_seal_hurting_visibleOrMain = (dynamic self, List argv) {
  dynamic $role = arg(argv, 0);
  return (get($role, "placement") != "other_hidden");
};
dynamic v78_bazi_smth_seal_hurting_officerOrKiller = (dynamic self, List argv) {
  dynamic $role = arg(argv, 0);
  return either((get($role, "god") == "正官"), () => (get($role, "god") == "七杀"));
};
dynamic v78_bazi_smth_seal_hurting_smthOfficerMonthSeats = <String, dynamic>{
  "甲": "酉",
  "乙": "申巳",
  "丙": "子",
  "丁": "亥",
  "戊": "卯",
  "己": "寅",
  "庚": "午",
  "辛": "寅巳",
  "壬": "午未丑",
  "癸": "辰巳戌",
};
dynamic v78_bazi_smth_seal_hurting_namedHiddenMonthCases = <dynamic>[
  <String, dynamic>{
    "caseId": "yi-si-geng-shen",
    "dayMaster": "乙",
    "monthBranch": "巳",
    "hour": "甲申",
    "hurtStem": "丙",
    "officerStem": "庚",
    "officerPlacement": "main_qi",
    "movingPillar": "庚申",
  },
  <String, dynamic>{
    "caseId": "bing-wu-gui-chou",
    "dayMaster": "丙",
    "monthBranch": "午",
    "hour": "戊子",
    "hurtStem": "己",
    "officerStem": "癸",
    "officerPlacement": "main_qi",
    "movingPillar": "癸丑",
  },
  <String, dynamic>{
    "caseId": "bing-wu-gui-chou",
    "dayMaster": "丙",
    "monthBranch": "午",
    "hour": "癸巳",
    "hurtStem": "己",
    "officerStem": "癸",
    "officerPlacement": "stem",
    "movingPillar": "癸丑",
  },
];
dynamic v78_bazi_smth_seal_hurting_smthPeerWealth(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $native = arg(argv, 1);
  dynamic $moving = arg(argv, 2);
  dynamic $natalHurt = arg(argv, 3);
  dynamic $luckPeers = arg(argv, 4);
  dynamic $duty = arg(argv, 5);
  dynamic $verifiedFemale = arg(argv, 6);
  dynamic $dayMaster = get(get($natal, "day"), keyOf(0));
  dynamic $builtLuMonth =
      (get(get($natal, "month"), keyOf(1)) ==
      get(callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$dayMaster]), "luBranch"));
  dynamic $decadalRoles = invoke($moving, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "column") == "decadal");
    },
  ]);
  dynamic $targets = invoke(
    <dynamic>[...valuesOf($native), ...valuesOf($decadalRoles)],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
          () => callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
        );
      },
    ],
  );
  dynamic $monthSecondaryHurt = invoke($natalHurt, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "column") == "month"), () => (get($row, "placement") == "other_hidden"));
    },
  ]);
  dynamic $hurtingSources = invoke($natalHurt, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either(
        (get($row, "placement") == "stem"),
        () => both(
          (get($row, "column") == "month"),
          () => either(
            (get($row, "placement") == "main_qi"),
            () => (get($row, "stem") == maybeGet(maybeGet($duty, "slot"), "stem")),
          ),
        ),
      );
    },
  ]);
  dynamic $peerWealthPaths = invoke($targets, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $target = arg(argv, 0);
      dynamic $peers = invoke($luckPeers, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($target, "stem")]);
        },
      ]);
      return (truth(get($peers, "length"))
          ? <dynamic>[
              <String, dynamic>{
                "target": $target,
                "peers": $peers,
                "hurtingSources": (truth((get($target, "column") == "decadal"))
                    ? <dynamic>[]
                    : invoke($hurtingSources, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $source = arg(argv, 0);
                          return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                            get($source, "stem"),
                            get($target, "stem"),
                          ]);
                        },
                      ])),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $officers = invoke(
    <dynamic>[...valuesOf($native), ...valuesOf($moving)],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
          () => callFn(v78_bazi_smth_seal_hurting_officerOrKiller, <dynamic>[$row]),
        );
      },
    ],
  );
  dynamic $competingControls = (truth(get($peerWealthPaths, "length"))
      ? invoke($luckPeers, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $peer = arg(argv, 0);
            dynamic $targets = invoke(
              invoke($peerWealthPaths, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(get($row, "peers"), "includes", <dynamic>[$peer]);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "target");
                },
              ],
            );
            dynamic $controls = invoke($officers, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($peer, "stem")]);
              },
            ]);
            return ((truth(get($targets, "length")) && truth(get($controls, "length")))
                ? <dynamic>[
                    <String, dynamic>{"peer": $peer, "officers": $controls, "targets": $targets},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $onlyHiddenWealth = both(
    (!truth(get($targets, "length"))),
    () => invoke(
      <dynamic>[...valuesOf($native), ...valuesOf($decadalRoles)],
      "some",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]);
        },
      ],
    ),
  );
  dynamic $hurtingPeerWealthCandidate =
      (truth(
        invoke($peerWealthPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "hurtingSources"), "length");
          },
        ]),
      )
      ? true
      : (((truth(get($monthSecondaryHurt, "length")) && !truth(get($hurtingSources, "length"))) &&
                truth(get($peerWealthPaths, "length")))
            ? absent
            : false));
  dynamic $namedHurtingWealthUse = both(
    both(
      both(
        both(both($verifiedFemale, () => (get($natal, "year") == "癸未")), () => (get($natal, "month") == "乙卯")),
        () => (get($natal, "day") == "庚子"),
      ),
      () => (get($natal, "hour") == "庚辰"),
    ),
    () => invoke($peerWealthPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $target = get(temp1, "target");
        dynamic $hurtingSources = get(temp1, "hurtingSources");
        return both(
          both((get($target, "column") == "month"), () => (get($target, "stem") == "乙")),
          () => invoke($hurtingSources, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $source = arg(argv, 0);
              return both(
                both((get($source, "column") == "year"), () => (get($source, "stem") == "癸")),
                () => (get($source, "placement") == "stem"),
              );
            },
          ]),
        );
      },
    ]),
  );
  dynamic $builtLuNoWealthOfficerWithPeer = both(
    both(
      $builtLuMonth,
      () => (!truth(
        invoke($native, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either(
              callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
              () => callFn(v78_bazi_smth_seal_hurting_officerOrKiller, <dynamic>[$row]),
            );
          },
        ]),
      )),
    ),
    () => invoke($luckPeers, "some", <dynamic>[v78_bazi_smth_seal_hurting_visibleOrMain]),
  );
  dynamic $builtLuSourceNoWealthOrOfficer = both(
    both(
      $builtLuNoWealthOfficerWithPeer,
      () => invoke(<dynamic>["甲寅", "乙卯"], "includes", <dynamic>[plus($dayMaster, get(get($natal, "month"), keyOf(1)))]),
    ),
    () => (!truth(
      invoke($moving, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return either(
            callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
            () => callFn(v78_bazi_smth_seal_hurting_officerOrKiller, <dynamic>[$row]),
          );
        },
      ]),
    )),
  );
  return <String, dynamic>{
    "wealthPeerProfile": get(v78_bazi_smth_seal_hurting_smthSealHurtingPolicy, "wealthPeer"),
    "builtLuMonth": $builtLuMonth,
    "hurtingPeerWealthCandidate": $hurtingPeerWealthCandidate,
    "namedHurtingWealthUse": $namedHurtingWealthUse,
    "builtLuNoWealthOfficerWithPeer": $builtLuNoWealthOfficerWithPeer,
    "builtLuSourceNoWealthOrOfficer": $builtLuSourceNoWealthOrOfficer,
    "builtLuPeerWealthCandidate": (truth(relation(get($peerWealthPaths, "length"), ">", 0))
        ? true
        : ((truth($onlyHiddenWealth) && truth(get($luckPeers, "length"))) ? absent : false)),
    "monthHurtDutyDay":
        (truth(
          invoke($hurtingSources, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "placement") == "other_hidden");
            },
          ]),
        )
        ? maybeGet($duty, "elapsedDay")
        : absent),
    "peerWealthPaths": $peerWealthPaths,
    "peerOfficerControls": $competingControls,
  };
  return absent;
}

dynamic v78_bazi_smth_seal_hurting_sourceMainQiSealMonths = <String, dynamic>{
  "水": "亥子",
  "木": "寅卯",
  "火": "巳午",
  "金": "申酉",
};
dynamic v78_bazi_smth_seal_hurting_smthSealWealthReview(dynamic self, List argv) {
  dynamic $dayMaster = arg(argv, 0);
  dynamic $monthSeals = arg(argv, 1);
  dynamic $monthSealCandidates = arg(argv, 2);
  dynamic $native = arg(argv, 3);
  dynamic $moving = arg(argv, 4);
  dynamic $movingWealth = arg(argv, 5);
  dynamic $luckPeers = arg(argv, 6);
  dynamic $luckStatus = arg(argv, 7);
  dynamic $duty = arg(argv, 8);
  dynamic $groups = arg(argv, 9);
  dynamic $luckKnown = ($luckStatus != "unavailable");
  dynamic $dutySeal = invoke($monthSeals, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "placement") == "other_hidden"),
        () => (get($row, "stem") == maybeGet(maybeGet($duty, "slot"), "stem")),
      );
    },
  ]);
  dynamic $targets = ((truth($dutySeal) && !truth(invoke($monthSealCandidates, "includes", <dynamic>[$dutySeal])))
      ? <dynamic>[...valuesOf($monthSealCandidates), $dutySeal]
      : $monthSealCandidates);
  dynamic $nativeWealth = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
        () => callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
      );
    },
  ]);
  dynamic $nativePeers = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "god") == "比肩"), () => callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]));
    },
  ]);
  dynamic $roles = <dynamic>[...valuesOf($native), ...valuesOf($moving)];
  dynamic $officers = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
        () => callFn(v78_bazi_smth_seal_hurting_officerOrKiller, <dynamic>[$row]),
      );
    },
  ]);
  dynamic $sealLuckWealthAssemblies = (truth(get($targets, "length"))
      ? invoke($groups, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $group = arg(argv, 0);
            if (truth((get($group, "kind") != "三合"))) {
              return <dynamic>[];
            }
            dynamic $positions = invoke(get($group, "byBranch"), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $columns = arg(argv, 0);
                return invoke($columns, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $column = arg(argv, 0);
                    return ($column != "annual");
                  },
                ]);
              },
            ]);
            if ((!truth(
                  invoke($positions, "every", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $columns = arg(argv, 0);
                      return get($columns, "length");
                    },
                  ]),
                ) ||
                !truth(
                  invoke($positions, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $columns = arg(argv, 0);
                      return both((get($columns, "length") == 1), () => (get($columns, keyOf(0)) == "decadal"));
                    },
                  ]),
                ))) {
              return <dynamic>[];
            }
            dynamic $peak = invoke(
              <dynamic>[...valuesOf($native), ...valuesOf($moving)],
              "find",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    both(
                      invoke(get($positions, keyOf(1)), "includes", <dynamic>[get($row, "column")]),
                      () => (get($row, "placement") == "main_qi"),
                    ),
                    () => callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
                  );
                },
              ],
            );
            dynamic $affectedSeals = (truth($peak)
                ? invoke($targets, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                        get($peak, "stem"),
                        get($row, "stem"),
                      ]);
                    },
                  ])
                : <dynamic>[]);
            return ((truth($peak) && truth(get($affectedSeals, "length")))
                ? <dynamic>[
                    <String, dynamic>{
                      "branches": get($group, "values"),
                      "positions": $positions,
                      "peak": $peak,
                      "affectedSeals": $affectedSeals,
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $sealWealthPaths = invoke($targets, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $target = arg(argv, 0);
      dynamic $arrivingWealth = invoke($movingWealth, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($target, "stem")]);
        },
      ]);
      dynamic $natalWealth = invoke($nativeWealth, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($target, "stem")]);
        },
      ]);
      dynamic $feedingOfficers = invoke($officers, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($target, "stem")]);
        },
      ]);
      return <String, dynamic>{
        "target": $target,
        "dutyDay": (truth(($target == $dutySeal)) ? maybeGet($duty, "elapsedDay") : absent),
        "arrivingWealth": $arrivingWealth,
        "natalYearHourWealth": invoke($natalWealth, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either((get($row, "column") == "year"), () => (get($row, "column") == "hour"));
          },
        ]),
        "feedingOfficers": $feedingOfficers,
        "wealthOfficerRelays": invoke(
          <dynamic>[...valuesOf($natalWealth), ...valuesOf($arrivingWealth)],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $wealth = arg(argv, 0);
              return invoke(
                invoke($feedingOfficers, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $officer = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($wealth, "stem"),
                      get($officer, "stem"),
                    ]);
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $officer = arg(argv, 0);
                    return <String, dynamic>{"wealth": $wealth, "officer": $officer};
                  },
                ],
              );
            },
          ],
        ),
        "arrivingWealthWithNativePeers": invoke($arrivingWealth, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $wealth = arg(argv, 0);
            dynamic $peers = invoke($nativePeers, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($row, "stem"),
                  get($wealth, "stem"),
                ]);
              },
            ]);
            return (truth(get($peers, "length"))
                ? <dynamic>[
                    <String, dynamic>{"wealth": $wealth, "peers": $peers},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ]),
        "nativeWealthWithLuckPeers": invoke($natalWealth, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $wealth = arg(argv, 0);
            dynamic $peers = invoke($luckPeers, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($row, "stem"),
                  get($wealth, "stem"),
                ]);
              },
            ]);
            return (truth(get($peers, "length"))
                ? <dynamic>[
                    <String, dynamic>{"wealth": $wealth, "peers": $peers},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ]),
      };
      return absent;
    },
  ]);
  dynamic $sealSourceSiDutyEarthWealthPaths =
      (((truth(invoke("庚辛", "includes", <dynamic>[$dayMaster])) &&
              truth((maybeGet(maybeGet($dutySeal, "pillar"), keyOf(1)) == "巳"))) &&
          truth((get($dutySeal, "stem") == "戊")))
      ? invoke($sealWealthPaths, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            if (truth((get($path, "target") != $dutySeal))) {
              return <dynamic>[];
            }
            dynamic $arrivingWealth = invoke(get($path, "arrivingWealth"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get($row, "placement") == "main_qi"), () => (get($row, "element") == "木"));
              },
            ]);
            return (truth(get($arrivingWealth, "length"))
                ? <dynamic>[
                    <String, dynamic>{...fields($path), "arrivingWealth": $arrivingWealth},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $unknownMovingWealth = invoke($moving, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
        () => (get($row, "placement") == "other_hidden"),
      );
    },
  ]);
  dynamic $sealWealthPathCandidate =
      (truth(
        invoke($sealWealthPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "arrivingWealth"), "length");
          },
        ]),
      )
      ? true
      : ((!truth(get($monthSeals, "length")) ||
                ((truth($luckKnown) && !truth($unknownMovingWealth)) &&
                    (!truth(get($movingWealth, "length")) || truth(relation(get($targets, "length"), ">", 0)))))
            ? false
            : absent));
  dynamic $sealNativeWealthReliefCandidate = (truth($luckKnown)
      ? invoke($sealWealthPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return relation(get(get($row, "nativeWealthWithLuckPeers"), "length"), ">", 0);
          },
        ])
      : absent);
  dynamic $sourceSealPaths = invoke($sealWealthPaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      final temp2 = arg(argv, 0);
      dynamic $target = get(temp2, "target");
      return both(
        (get($target, "placement") == "main_qi"),
        () => (!truth(
          invoke($roles, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                callFn(v78_bazi_smth_seal_hurting_officerOrKiller, <dynamic>[$row]),
                () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($target, "stem")]),
              );
            },
          ]),
        )),
      );
    },
  ]);
  dynamic $wealthWithoutPeer = (dynamic self, List argv) {
    dynamic $target = arg(argv, 0);
    return (!truth(
      invoke($roles, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            both(
              callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
              () => callFn(v78_bazi_smth_seal_hurting_peer, <dynamic>[get($row, "god")]),
            ),
            () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($target, "stem")]),
          );
        },
      ]),
    ));
  };
  dynamic $wealthLandPaths =
      (truth(
        invoke($native, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "placement") == "stem"),
              () => callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
            );
          },
        ]),
      )
      ? <dynamic>[]
      : invoke($sourceSealPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            final temp3 = arg(argv, 0);
            dynamic $target = get(temp3, "target");
            return maybeInvoke(
              get(v78_bazi_smth_seal_hurting_sourceMainQiSealMonths, keyOf(get($target, "element"))),
              "includes",
              <dynamic>[get(get($target, "pillar"), keyOf(1))],
            );
          },
        ]));
  dynamic $isWealthLand = (dynamic self, List argv) {
    dynamic $column = arg(argv, 0);
    return invoke($wealthLandPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        final temp4 = arg(argv, 0);
        dynamic $arrivingWealth = get(temp4, "arrivingWealth");
        return invoke($arrivingWealth, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "column") == $column), () => (get($row, "placement") == "main_qi")),
              () => callFn($wealthWithoutPeer, <dynamic>[$row]),
            );
          },
        ]);
      },
    ]);
  };
  dynamic $sealSourceWealthLand = callFn($isWealthLand, <dynamic>["decadal"]);
  dynamic $sealSourceAnnualWealthLand = (truth(($luckStatus == "confirmed"))
      ? callFn($isWealthLand, <dynamic>["annual"])
      : absent);
  dynamic $namedLandPositions = ((truth(($dayMaster == "乙")) && truth(($luckStatus == "confirmed")))
      ? invoke($roles, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                either((get($row, "column") == "hour"), () => (get($row, "column") == "decadal")),
                () => (get($row, "placement") == "main_qi"),
              ),
              () => invoke("卯辰巳", "includes", <dynamic>[get(get($row, "pillar"), keyOf(1))]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $sealNamedLandAnnualWealthPaths = (truth(get($namedLandPositions, "length"))
      ? invoke($sourceSealPaths, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp5 = arg(argv, 0);
            dynamic $target = get(temp5, "target");
            dynamic $arrivingWealth = get(temp5, "arrivingWealth");
            if ((truth((get($target, "element") != "水")) ||
                !truth(invoke("亥子", "includes", <dynamic>[get(get($target, "pillar"), keyOf(1))])))) {
              return <dynamic>[];
            }
            dynamic $annualWealth = invoke($arrivingWealth, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get($row, "column") == "annual"), () => callFn($wealthWithoutPeer, <dynamic>[$row]));
              },
            ]);
            return (truth(get($annualWealth, "length"))
                ? <dynamic>[
                    <String, dynamic>{
                      "target": $target,
                      "namedLandPositions": $namedLandPositions,
                      "annualWealth": $annualWealth,
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $sealSourceNatalVisibleWealthPaths = (truth(($luckStatus == "confirmed"))
      ? invoke($sourceSealPaths, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp6 = arg(argv, 0);
            dynamic $target = get(temp6, "target");
            dynamic $natalYearHourWealth = get(temp6, "natalYearHourWealth");
            if (truth((get($target, "god") != "正印"))) {
              return <dynamic>[];
            }
            dynamic $wealth = invoke($natalYearHourWealth, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get($row, "placement") == "stem"), () => callFn($wealthWithoutPeer, <dynamic>[$row]));
              },
            ]);
            return (truth(get($wealth, "length"))
                ? <dynamic>[
                    <String, dynamic>{"target": $target, "wealth": $wealth},
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  return <String, dynamic>{
    "sealWealthPathCandidate": $sealWealthPathCandidate,
    "sealNativeWealthReliefCandidate": $sealNativeWealthReliefCandidate,
    "sealWealthPaths": $sealWealthPaths,
    "sealLuckWealthAssemblies": $sealLuckWealthAssemblies,
    "sealSourceWealthLand": $sealSourceWealthLand,
    "sealSourceAnnualWealthLand": $sealSourceAnnualWealthLand,
    "sealSourceNatalVisibleWealthPaths": $sealSourceNatalVisibleWealthPaths,
    "sealNamedLandAnnualWealthPaths": $sealNamedLandAnnualWealthPaths,
    "sealSourceSiDutyEarthWealthPaths": $sealSourceSiDutyEarthWealthPaths,
    "sealSourceSiDutyEarthWealth": (truth(($luckStatus == "confirmed"))
        ? relation(get($sealSourceSiDutyEarthWealthPaths, "length"), ">", 0)
        : absent),
    "sealSourceNamedLandAnnualWealth": (truth(($luckStatus == "confirmed"))
        ? relation(get($sealNamedLandAnnualWealthPaths, "length"), ">", 0)
        : absent),
    "sealSourceNatalVisibleWealth": (truth($luckKnown)
        ? relation(get($sealSourceNatalVisibleWealthPaths, "length"), ">", 0)
        : absent),
    "sealLuckWealthAssemblyCandidate": (truth($luckKnown)
        ? relation(get($sealLuckWealthAssemblies, "length"), ">", 0)
        : absent),
  };
  return absent;
}

dynamic v78_bazi_smth_seal_hurting_baziSmthSealHurting(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $yearPillar = arg(argv, 2);
  dynamic $luck = arg(argv, 3);
  dynamic $reviewSource = defaultValue(arg(argv, 4), () => false);
  dynamic $verifiedFemale = defaultValue(arg(argv, 5), () => false);
  dynamic $dayMaster = get(get($natal, "day"), keyOf(0));
  dynamic $natalPillars = invoke(
    invoke(v78_bazi_smth_seal_hurting_natalColumns, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $column = arg(argv, 0);
        return either(($column != "hour"), () => $timeKnown);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $column = arg(argv, 0);
        return <String, dynamic>{"column": $column, "pillar": get($natal, keyOf($column))};
      },
    ],
  );
  dynamic $annual = <String, dynamic>{"column": "annual", "pillar": $yearPillar};
  dynamic $decadal = (truth((get($luck, "status") == "confirmed"))
      ? <String, dynamic>{"column": "decadal", "pillar": get($luck, "pillar")}
      : absent);
  dynamic $movingPillars = (truth($decadal) ? <dynamic>[$annual, $decadal] : <dynamic>[$annual]);
  dynamic $native = invoke($natalPillars, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>[get($p, "column"), get($p, "pillar"), $dayMaster]);
    },
  ]);
  dynamic $moving = invoke($movingPillars, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>[get($p, "column"), get($p, "pillar"), $dayMaster]);
    },
  ]);
  dynamic $known = (dynamic self, List argv) {
    dynamic $present = arg(argv, 0);
    dynamic $complete = arg(argv, 1);
    return (truth($present) ? true : (truth($complete) ? false : absent));
  };
  dynamic $luckKnown = (get($luck, "status") != "unavailable");
  dynamic $monthSeals = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "column") == "month"), () => (get($row, "placement") != "stem")),
        () => callFn(v78_bazi_smth_seal_hurting_seal, <dynamic>[get($row, "god")]),
      );
    },
  ]);
  dynamic $monthSealExposures = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $stem = arg(argv, 0);
      return both(
        (get($stem, "placement") == "stem"),
        () => invoke($monthSeals, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == get($stem, "stem"));
          },
        ]),
      );
    },
  ]);
  dynamic $monthSealCandidates = invoke($monthSeals, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either(
        (get($row, "placement") == "main_qi"),
        () => invoke($monthSealExposures, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $stem = arg(argv, 0);
            return (get($stem, "stem") == get($row, "stem"));
          },
        ]),
      );
    },
  ]);
  dynamic $monthSealCandidate = callFn($known, <dynamic>[
    relation(get($monthSealCandidates, "length"), ">", 0),
    either($timeKnown, () => (!truth(get($monthSeals, "length")))),
  ]);
  dynamic $natalYearHourWealth = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        either((get($row, "column") == "year"), () => (get($row, "column") == "hour")),
        () => callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
      );
    },
  ]);
  dynamic $movingWealth = invoke($moving, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
        () => callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
      );
    },
  ]);
  dynamic $natalHurt = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "伤官");
    },
  ]);
  dynamic $natalOfficers = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "正官");
    },
  ]);
  dynamic $monthMainQi = invoke($native, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "column") == "month"), () => (get($row, "placement") == "main_qi"));
    },
  ]);
  dynamic $monthlyStrongElement = ((truth($reviewSource) && truth($timeKnown))
      ? maybeGet(
          invoke(
            callFn(v74_bazi_annual_luck_smthSeasonalPowers, <dynamic>[get(get($natal, "month"), keyOf(1))]),
            "find",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "power") == "旺");
              },
            ],
          ),
          "element",
        )
      : absent);
  dynamic $printedMonthOfficer =
      ((truth($reviewSource) &&
          truth(
            maybeInvoke(get(v78_bazi_smth_seal_hurting_smthOfficerMonthSeats, keyOf($dayMaster)), "includes", <dynamic>[
              get(get($natal, "month"), keyOf(1)),
            ]),
          ))
      ? invoke($natalOfficers, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "column") == "month"), () => (get($row, "placement") == "other_hidden"));
          },
        ])
      : absent);
  dynamic $officerArrivals = invoke($moving, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "god") == "正官"), () => callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]));
    },
  ]);
  dynamic $supportedOfficers = invoke($officerArrivals, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $officer = arg(argv, 0);
      dynamic $branchSupport = both(
        (get($officer, "placement") == "stem"),
        () => invoke($moving, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "column") == get($officer, "column")), () => (get($row, "placement") == "main_qi")),
              () => (get($row, "element") == get($officer, "element")),
            );
          },
        ]),
      );
      dynamic $monthSupport = (truth((maybeGet($monthMainQi, "element") == get($officer, "element")))
          ? $monthMainQi
          : absent);
      dynamic $sourceMonthOfficer =
          ((truth((get($officer, "placement") == "stem")) &&
              truth((maybeGet($printedMonthOfficer, "stem") == get($officer, "stem"))))
          ? $printedMonthOfficer
          : absent);
      dynamic $seasonalOfficerRoot =
          ((truth((get($officer, "placement") == "stem")) && truth(($monthlyStrongElement == get($officer, "element"))))
          ? invoke($moving, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both(
                    (get($row, "column") == get($officer, "column")),
                    () => (get($row, "stem") == get($officer, "stem")),
                  ),
                  () => (get($row, "placement") == "other_hidden"),
                );
              },
            ])
          : absent);
      return ((((truth($branchSupport) || truth($monthSupport)) || truth($sourceMonthOfficer)) ||
              truth($seasonalOfficerRoot))
          ? <dynamic>[
              <String, dynamic>{
                "officer": $officer,
                "branchSupport": either($branchSupport, () => absent),
                "monthSupport": $monthSupport,
                "sourceMonthOfficer": $sourceMonthOfficer,
                "seasonalOfficerRoot": $seasonalOfficerRoot,
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $relations = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    invoke(
      <dynamic>[...valuesOf($natalPillars), ...valuesOf($movingPillars)],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return <String, dynamic>{"id": get($p, "column"), "pillar": get($p, "pillar")};
        },
      ],
    ),
  ]);
  dynamic $damagePairs = invoke(get($relations, "pairs"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["相刑", "六冲", "六破", "六害"], "includes", <dynamic>[get($row, "kind")]);
    },
  ]);
  dynamic $damageGroups = invoke(get($relations, "groups"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "三刑");
    },
  ]);
  dynamic $supportedColumns = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke($supportedOfficers, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "officer"), "column");
          },
        ]),
      ]),
    ),
  ];
  dynamic $damageAt = (dynamic self, List argv) {
    dynamic $officerColumn = arg(argv, 0);
    return <dynamic>[
      ...valuesOf(
        invoke(
          invoke($damagePairs, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(get($row, "members"), "includes", <dynamic>[$officerColumn]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{...fields($row), "officerColumn": $officerColumn};
            },
          ],
        ),
      ),
      ...valuesOf(
        invoke(
          invoke($damageGroups, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(get($row, "byBranch"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $columns = arg(argv, 0);
                  return invoke($columns, "includes", <dynamic>[$officerColumn]);
                },
              ]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                "kind": get($row, "kind"),
                "values": get($row, "values"),
                "byBranch": get($row, "byBranch"),
                "officerColumn": $officerColumn,
              };
            },
          ],
        ),
      ),
    ];
  };
  dynamic $officerDamage = invoke($supportedColumns, "flatMap", <dynamic>[$damageAt]);
  dynamic $bladeBranch = get(callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$dayMaster]), "bladeBranch");
  dynamic $movingBlades = invoke($movingPillars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return (get(get($p, "pillar"), keyOf(1)) == $bladeBranch);
    },
  ]);
  dynamic $killers = invoke(
    <dynamic>[...valuesOf($native), ...valuesOf($moving)],
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "god") == "七杀"),
          () => callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
        );
      },
    ],
  );
  dynamic $natalWealth = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
        () => callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
      );
    },
  ]);
  dynamic $natalRoots = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "stem") == $dayMaster), () => (get($row, "placement") != "stem"));
    },
  ]);
  dynamic $luckPeerRoles = invoke($moving, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "column") == "decadal"),
        () => callFn(v78_bazi_smth_seal_hurting_peer, <dynamic>[get($row, "god")]),
      );
    },
  ]);
  dynamic $luckPeers = invoke($luckPeerRoles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either(
        callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
        () => invoke($native, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $stem = arg(argv, 0);
            return both((get($stem, "placement") == "stem"), () => (get($stem, "stem") == get($row, "stem")));
          },
        ]),
      );
    },
  ]);
  dynamic $sourceReady = both($reviewSource, () => $timeKnown);
  dynamic $builtLuSourceChart = both(
    both($sourceReady, () => (maybeGet($decadal, "pillar") == "壬寅")),
    () =>
        (invoke(
          <dynamic>[get($natal, "year"), get($natal, "month"), get($natal, "day"), get($natal, "hour")],
          "join",
          <dynamic>[""],
        ) ==
        "丁巳丙午己未戊辰"),
  );
  dynamic $builtLuSourcePeer = (truth($builtLuSourceChart)
      ? invoke($native, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                both((get($row, "column") == "hour"), () => (get($row, "placement") == "stem")),
                () => (get($row, "god") == "劫财"),
              ),
              () => (get($row, "stem") == "戊"),
            );
          },
        ])
      : absent);
  dynamic $builtLuSourceWealth = (truth($builtLuSourceChart)
      ? invoke($moving, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                both((get($row, "column") == "decadal"), () => (get($row, "placement") == "stem")),
                () => callFn(v78_bazi_smth_seal_hurting_wealth, <dynamic>[get($row, "god")]),
              ),
              () => (get($row, "stem") == "壬"),
            );
          },
        ])
      : absent);
  dynamic $builtLuSourcePunishment = (truth($builtLuSourceChart)
      ? invoke($damagePairs, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "kind") == "相刑"), () => invoke(get($row, "members"), "includes", <dynamic>["year"])),
              () => invoke(get($row, "members"), "includes", <dynamic>["decadal"]),
            );
          },
        ])
      : absent);
  dynamic $builtLuNamedWealthPressure =
      ((((truth($builtLuSourcePeer) && truth($builtLuSourceWealth)) && truth($builtLuSourcePunishment)) &&
          truth(
            callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
              get($builtLuSourcePeer, "stem"),
              get($builtLuSourceWealth, "stem"),
            ]),
          ))
      ? <String, dynamic>{
          "peer": $builtLuSourcePeer,
          "wealth": $builtLuSourceWealth,
          "punishment": $builtLuSourcePunishment,
        }
      : absent);
  dynamic $duty =
      (((truth($sourceReady) && truth(get($natal, "utc"))) &&
          truth(
            invoke(
              <dynamic>[...valuesOf($monthSeals), ...valuesOf($natalHurt)],
              "some",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both((get($row, "column") == "month"), () => (get($row, "placement") == "other_hidden"));
                },
              ],
            ),
          ))
      ? callFn(v77_bazi_smth_month_duty_smthMonthDuty, <dynamic>[
          invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
          get(get($natal, "month"), keyOf(1)),
          $dayMaster,
        ])
      : absent);
  dynamic $movingKillers = ((truth($sourceReady) && truth(get($movingBlades, "length")))
      ? invoke($killers, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $killer = arg(argv, 0);
            return both(
              either((get($killer, "column") == "annual"), () => (get($killer, "column") == "decadal")),
              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($killer, "stem"), $dayMaster]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $sealsControllingHurt = (dynamic self, List argv) {
    dynamic $hurt = arg(argv, 0);
    return invoke(
      <dynamic>[...valuesOf($native), ...valuesOf($moving)],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            both(
              callFn(v78_bazi_smth_seal_hurting_seal, <dynamic>[get($row, "god")]),
              () => either(
                callFn(v78_bazi_smth_seal_hurting_visibleOrMain, <dynamic>[$row]),
                () => both(
                  (get($row, "column") == "month"),
                  () => (get($row, "stem") == maybeGet(maybeGet($duty, "slot"), "stem")),
                ),
              ),
            ),
            () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($hurt, "stem")]),
          );
        },
      ],
    );
  };
  dynamic $autumnXinOfficer =
      ((((truth(($dayMaster == "甲")) && truth((get(get($natal, "month"), keyOf(1)) == "酉"))) &&
              truth((maybeGet($monthMainQi, "stem") == "辛"))) &&
          !truth(
            invoke($damagePairs, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "kind") == "六冲"),
                  () => invoke(get($row, "members"), "includes", <dynamic>["month"]),
                );
              },
            ]),
          ))
      ? $monthMainQi
      : absent);
  dynamic $hurtOfficerPaths = (truth($sourceReady)
      ? invoke($natalHurt, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $hurt = arg(argv, 0);
            dynamic $nativeTargets = invoke($natalOfficers, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $officer = arg(argv, 0);
                return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($hurt, "stem"),
                  get($officer, "stem"),
                ]);
              },
            ]);
            if (!truth(get($nativeTargets, "length"))) {
              return <dynamic>[];
            }
            dynamic $arrivals = invoke($supportedOfficers, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp7 = arg(argv, 0);
                dynamic $officer = get(temp7, "officer");
                dynamic $sourceMonthOfficer = get(temp7, "sourceMonthOfficer");
                dynamic $seasonalOfficerRoot = get(temp7, "seasonalOfficerRoot");
                if (!truth(
                  callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($hurt, "stem"), get($officer, "stem")]),
                )) {
                  return <dynamic>[];
                }
                dynamic $damage = invoke($officerDamage, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "officerColumn") == get($officer, "column"));
                  },
                ]);
                return ((truth(get($damage, "length")) || truth(get($movingKillers, "length")))
                    ? <dynamic>[
                        <String, dynamic>{
                          "officer": $officer,
                          "damage": $damage,
                          "movingKillers": $movingKillers,
                          "sourceMonthOfficer": $sourceMonthOfficer,
                          "seasonalOfficerRoot": $seasonalOfficerRoot,
                        },
                      ]
                    : <dynamic>[]);
                return absent;
              },
            ]);
            if (!truth(get($arrivals, "length"))) {
              return <dynamic>[];
            }
            dynamic $competingSeals = callFn($sealsControllingHurt, <dynamic>[$hurt]);
            dynamic $waterOnHurtPillar = ((truth($autumnXinOfficer) && truth((get($hurt, "stem") == "丁")))
                ? invoke($native, "find", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return both(
                        both((get($row, "column") == get($hurt, "column")), () => (get($row, "stem") == "壬")),
                        () => either(
                          both(
                            both(
                              (get($hurt, "placement") == "stem"),
                              () => (get(get($hurt, "pillar"), keyOf(1)) == "亥"),
                            ),
                            () => (get($row, "placement") == "main_qi"),
                          ),
                          () => both(
                            both(
                              (get($hurt, "placement") == "main_qi"),
                              () => (get(get($hurt, "pillar"), keyOf(1)) == "午"),
                            ),
                            () => (get($row, "placement") == "stem"),
                          ),
                        ),
                      );
                    },
                  ])
                : absent);
            dynamic $sourceExceptions = (truth($waterOnHurtPillar)
                ? invoke($arrivals, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      final temp8 = arg(argv, 0);
                      dynamic $officer = get(temp8, "officer");
                      return both(
                        both((get($officer, "placement") == "stem"), () => (get($officer, "stem") == "辛")),
                        () => invoke($moving, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $root = arg(argv, 0);
                            return both(
                              both(
                                (get($root, "column") == get($officer, "column")),
                                () => (get($root, "placement") != "stem"),
                              ),
                              () => (get($root, "stem") == get($officer, "stem")),
                            );
                          },
                        ]),
                      );
                    },
                  ])
                : <dynamic>[]);
            return <dynamic>[
              <String, dynamic>{
                "hurt": $hurt,
                "nativeTargets": $nativeTargets,
                "competingSeals": $competingSeals,
                "waterOnHurtPillar": $waterOnHurtPillar,
                "sourceExceptions": $sourceExceptions,
                "arrivals": invoke(
                  invoke($arrivals, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (!truth(invoke($sourceExceptions, "includes", <dynamic>[$row])));
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return <String, dynamic>{
                        ...fields($row),
                        "sealsFedByOfficer": invoke($competingSeals, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $seal = arg(argv, 0);
                            return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                              get(get($row, "officer"), "stem"),
                              get($seal, "stem"),
                            ]);
                          },
                        ]),
                      };
                    },
                  ],
                ),
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $hurtOfficerReview = invoke(
    invoke($hurtOfficerPaths, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get(get($row, "arrivals"), "length");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp9 = arg(argv, 0);
        dynamic $hurt = get(temp9, "hurt");
        dynamic $nativeTargets = get(temp9, "nativeTargets");
        dynamic $competingSeals = get(temp9, "competingSeals");
        dynamic $arrivals = get(temp9, "arrivals");
        return <String, dynamic>{
          "hurt": $hurt,
          "nativeTargets": $nativeTargets,
          "competingSeals": $competingSeals,
          "arrivals": $arrivals,
        };
      },
    ],
  );
  dynamic $hurtOfficerSeasonalDamage = invoke($hurtOfficerReview, "some", <dynamic>[
    (dynamic self, List argv) {
      final temp10 = arg(argv, 0);
      dynamic $hurt = get(temp10, "hurt");
      dynamic $competingSeals = get(temp10, "competingSeals");
      dynamic $arrivals = get(temp10, "arrivals");
      return both(
        both((get($hurt, "placement") == "stem"), () => (!truth(get($competingSeals, "length")))),
        () => invoke($arrivals, "some", <dynamic>[
          (dynamic self, List argv) {
            final temp11 = arg(argv, 0);
            dynamic $officer = get(temp11, "officer");
            dynamic $damage = get(temp11, "damage");
            return both(
              both(
                both((get($officer, "placement") == "stem"), () => (get($officer, "element") == $monthlyStrongElement)),
                () => relation(get($damage, "length"), ">", 0),
              ),
              () => invoke($moving, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return both(
                    both((get($root, "column") == get($officer, "column")), () => (get($root, "placement") != "stem")),
                    () => (get($root, "stem") == get($officer, "stem")),
                  );
                },
              ]),
            );
          },
        ]),
      );
    },
  ]);
  dynamic $hurtOfficerNamedWuXinYou =
      ((((truth($decadal) && truth(($dayMaster == "甲"))) && truth((get(get($natal, "month"), keyOf(1)) == "午"))) &&
          truth((get($natal, "hour") == "辛未")))
      ? invoke($hurtOfficerReview, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp12 = arg(argv, 0);
            dynamic $hurt = get(temp12, "hurt");
            dynamic $nativeTargets = get(temp12, "nativeTargets");
            dynamic $competingSeals = get(temp12, "competingSeals");
            dynamic $arrivals = get(temp12, "arrivals");
            if ((((truth((get($hurt, "column") != "month")) || truth((get($hurt, "placement") != "main_qi"))) ||
                    truth((get($hurt, "stem") != "丁"))) ||
                truth(get($competingSeals, "length")))) {
              return <dynamic>[];
            }
            dynamic $natalOfficer = invoke($nativeTargets, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both((get($row, "column") == "hour"), () => (get($row, "placement") == "stem")),
                  () => (get($row, "stem") == "辛"),
                );
              },
            ]);
            if (!truth($natalOfficer)) {
              return <dynamic>[];
            }
            return invoke($arrivals, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                final temp13 = arg(argv, 0);
                dynamic $officer = get(temp13, "officer");
                dynamic $damage = get(temp13, "damage");
                if (((truth((get($officer, "placement") != "stem")) || truth((get($officer, "pillar") != "辛酉"))) ||
                    !truth(get($damage, "length")))) {
                  return <dynamic>[];
                }
                dynamic $ownRoot = invoke($moving, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both(
                        (get($row, "column") == get($officer, "column")),
                        () => (get($row, "placement") == "main_qi"),
                      ),
                      () => (get($row, "stem") == "辛"),
                    );
                  },
                ]);
                return (truth($ownRoot)
                    ? <dynamic>[
                        <String, dynamic>{
                          "hurt": $hurt,
                          "natalOfficer": $natalOfficer,
                          "officer": $officer,
                          "ownRoot": $ownRoot,
                          "damage": $damage,
                        },
                      ]
                    : <dynamic>[]);
                return absent;
              },
            ]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $namedCase = ((truth($sourceReady) && truth($decadal))
      ? invoke(v78_bazi_smth_seal_hurting_namedHiddenMonthCases, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                (get($row, "dayMaster") == $dayMaster),
                () => (get($row, "monthBranch") == get(get($natal, "month"), keyOf(1))),
              ),
              () => (get($row, "hour") == get($natal, "hour")),
            );
          },
        ])
      : absent);
  dynamic $hurtOfficerNamedHiddenMonthCases = (truth($namedCase)
      ? invoke($natalHurt, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $hurt = arg(argv, 0);
            if ((((truth((get($hurt, "column") != "month")) || truth((get($hurt, "placement") == "stem"))) ||
                    truth((get($hurt, "stem") != get($namedCase, "hurtStem")))) ||
                truth(get(callFn($sealsControllingHurt, <dynamic>[$hurt]), "length")))) {
              return <dynamic>[];
            }
            dynamic $natalOfficer = invoke($natalOfficers, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  both(
                    both((get($row, "column") == "hour"), () => (get($row, "stem") == get($namedCase, "officerStem"))),
                    () => (get($row, "placement") == get($namedCase, "officerPlacement")),
                  ),
                  () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($hurt, "stem"), get($row, "stem")]),
                );
              },
            ]);
            if (!truth($natalOfficer)) {
              return <dynamic>[];
            }
            return invoke($officerArrivals, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $officer = arg(argv, 0);
                if (((truth((get($officer, "placement") != "stem")) ||
                        truth((get($officer, "pillar") != get($namedCase, "movingPillar")))) ||
                    !truth(
                      callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                        get($hurt, "stem"),
                        get($officer, "stem"),
                      ]),
                    ))) {
                  return <dynamic>[];
                }
                dynamic $ownRoot = invoke($moving, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both((get($row, "column") == get($officer, "column")), () => (get($row, "placement") != "stem")),
                      () => (get($row, "stem") == get($officer, "stem")),
                    );
                  },
                ]);
                dynamic $damage = callFn($damageAt, <dynamic>[get($officer, "column")]);
                return ((truth($ownRoot) && truth(get($damage, "length")))
                    ? <dynamic>[
                        <String, dynamic>{
                          "caseId": get($namedCase, "caseId"),
                          "hurt": $hurt,
                          "natalOfficer": $natalOfficer,
                          "officer": $officer,
                          "ownRoot": $ownRoot,
                          "damage": $damage,
                        },
                      ]
                    : <dynamic>[]);
                return absent;
              },
            ]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $hurtOfficerSeasonalBladeKiller =
      ((truth($decadal) && truth(invoke("甲丙戊庚壬", "includes", <dynamic>[$dayMaster])))
      ? invoke($hurtOfficerReview, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp14 = arg(argv, 0);
            dynamic $hurt = get(temp14, "hurt");
            dynamic $competingSeals = get(temp14, "competingSeals");
            dynamic $arrivals = get(temp14, "arrivals");
            if ((truth((get($hurt, "placement") != "stem")) || truth(get($competingSeals, "length")))) {
              return <dynamic>[];
            }
            return invoke(
              invoke($arrivals, "filter", <dynamic>[
                (dynamic self, List argv) {
                  final temp16 = arg(argv, 0);
                  dynamic $officer = get(temp16, "officer");
                  dynamic $movingKillers = get(temp16, "movingKillers");
                  return both(
                    both(
                      (get($officer, "placement") == "stem"),
                      () => (get($officer, "element") == $monthlyStrongElement),
                    ),
                    () => relation(get($movingKillers, "length"), ">", 0),
                  );
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  final temp15 = arg(argv, 0);
                  dynamic $officer = get(temp15, "officer");
                  dynamic $movingKillers = get(temp15, "movingKillers");
                  return <String, dynamic>{
                    "hurt": $hurt,
                    "officer": $officer,
                    "blades": $movingBlades,
                    "killers": $movingKillers,
                  };
                },
              ],
            );
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $hurtOfficerSourceExceptions = invoke(
    invoke($hurtOfficerPaths, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get(get($row, "sourceExceptions"), "length");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp17 = arg(argv, 0);
        dynamic $hurt = get(temp17, "hurt");
        dynamic $waterOnHurtPillar = get(temp17, "waterOnHurtPillar");
        dynamic $sourceExceptions = get(temp17, "sourceExceptions");
        return <String, dynamic>{
          "hurt": $hurt,
          "water": $waterOnHurtPillar,
          "monthOfficer": $autumnXinOfficer,
          "arrivals": $sourceExceptions,
        };
      },
    ],
  );
  return <String, dynamic>{
    "profile": get(v78_bazi_smth_seal_hurting_smthSealHurtingPolicy, "profile"),
    "dayMaster": $dayMaster,
    "timeKnown": $timeKnown,
    "natalPillars": $natalPillars,
    "yearPillar": $yearPillar,
    ...fields(
      ((truth($sourceReady) && truth($decadal))
          ? callFn(v78_bazi_smth_seal_hurting_smthPeerWealth, <dynamic>[
              $natal,
              $native,
              $moving,
              $natalHurt,
              $luckPeers,
              $duty,
              $verifiedFemale,
            ])
          : <String, dynamic>{}),
    ),
    "builtLuNamedWealthPressure": $builtLuNamedWealthPressure,
    "builtLuNamedWealthPressureVerified": ((truth($sourceReady) && truth($decadal))
        ? callFn(booleanFn, <dynamic>[$builtLuNamedWealthPressure])
        : absent),
    ...fields(
      (truth($sourceReady)
          ? <String, dynamic>{
              "sealOfficerReviewProfile": get(v78_bazi_smth_seal_hurting_smthSealHurtingPolicy, "sealOfficerReview"),
              ...fields(
                callFn(v78_bazi_smth_seal_hurting_smthSealWealthReview, <dynamic>[
                  $dayMaster,
                  $monthSeals,
                  $monthSealCandidates,
                  $native,
                  $moving,
                  $movingWealth,
                  $luckPeers,
                  get($luck, "status"),
                  $duty,
                  get($relations, "groups"),
                ]),
              ),
              "hurtOfficerPathCandidate": callFn($known, <dynamic>[
                either(
                  relation(get($hurtOfficerReview, "length"), ">", 0),
                  () => relation(get($hurtOfficerNamedHiddenMonthCases, "length"), ">", 0),
                ),
                $luckKnown,
              ]),
              "hurtOfficerSeasonalDamage": (truth($luckKnown) ? $hurtOfficerSeasonalDamage : absent),
              "hurtOfficerReview": $hurtOfficerReview,
              "hurtOfficerSourceExceptions": $hurtOfficerSourceExceptions,
              "hurtOfficerNamedWuXinYou": $hurtOfficerNamedWuXinYou,
              "hurtOfficerNamedWuXinYouDamage": (truth($luckKnown)
                  ? relation(get($hurtOfficerNamedWuXinYou, "length"), ">", 0)
                  : absent),
              "hurtOfficerNamedHiddenMonthCases": $hurtOfficerNamedHiddenMonthCases,
              "hurtOfficerNamedYiSiGengShen": (truth($luckKnown)
                  ? invoke($hurtOfficerNamedHiddenMonthCases, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "caseId") == "yi-si-geng-shen");
                      },
                    ])
                  : absent),
              "hurtOfficerNamedBingWuGuiChou": (truth($luckKnown)
                  ? invoke($hurtOfficerNamedHiddenMonthCases, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "caseId") == "bing-wu-gui-chou");
                      },
                    ])
                  : absent),
              "hurtOfficerSeasonalBladeKiller": $hurtOfficerSeasonalBladeKiller,
              "hurtOfficerSeasonalBladeKillerConfirmed": (truth($luckKnown)
                  ? relation(get($hurtOfficerSeasonalBladeKiller, "length"), ">", 0)
                  : absent),
            }
          : <String, dynamic>{}),
    ),
    "luckStatus": get($luck, "status"),
    "luckPillar": maybeGet($decadal, "pillar"),
    "monthSealCandidate": $monthSealCandidate,
    "monthSealCandidates": $monthSealCandidates,
    "monthSealExposures": $monthSealExposures,
    "natalYearHourWealth": $natalYearHourWealth,
    "movingWealth": $movingWealth,
    "annualWealthCandidate": invoke($movingWealth, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "column") == "annual");
      },
    ]),
    "luckWealthCandidate": callFn($known, <dynamic>[
      invoke($movingWealth, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "column") == "decadal");
        },
      ]),
      $luckKnown,
    ]),
    "natalHurt": $natalHurt,
    "natalOfficers": $natalOfficers,
    "natalHurtPresent": callFn($known, <dynamic>[relation(get($natalHurt, "length"), ">", 0), $timeKnown]),
    "natalOfficerPresent": callFn($known, <dynamic>[relation(get($natalOfficers, "length"), ">", 0), $timeKnown]),
    "officerArrivals": $officerArrivals,
    "supportedOfficers": $supportedOfficers,
    "officerDamage": $officerDamage,
    "officerSupportCandidate": callFn($known, <dynamic>[
      relation(get($supportedOfficers, "length"), ">", 0),
      $luckKnown,
    ]),
    "officerDamageCandidate": callFn($known, <dynamic>[
      relation(get($officerDamage, "length"), ">", 0),
      both($timeKnown, () => $luckKnown),
    ]),
    "movingBlades": $movingBlades,
    "killers": $killers,
    "bladeKillerCandidate": callFn($known, <dynamic>[
      both(relation(get($movingBlades, "length"), ">", 0), () => relation(get($killers, "length"), ">", 0)),
      both($timeKnown, () => $luckKnown),
    ]),
    "natalHurtExposedOrMonth": callFn($known, <dynamic>[
      invoke($natalHurt, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return either((get($row, "placement") == "stem"), () => (get($row, "column") == "month"));
        },
      ]),
      $timeKnown,
    ]),
    "natalWealthCandidate": callFn($known, <dynamic>[relation(get($natalWealth, "length"), ">", 0), $timeKnown]),
    "natalWealth": $natalWealth,
    "dayMasterRootCandidate": callFn($known, <dynamic>[relation(get($natalRoots, "length"), ">", 0), $timeKnown]),
    "natalRoots": $natalRoots,
    "luckPeerCandidate": callFn($known, <dynamic>[
      relation(get($luckPeers, "length"), ">", 0),
      both($luckKnown, () => either($timeKnown, () => (!truth(get($luckPeerRoles, "length"))))),
    ]),
    "luckPeers": $luckPeers,
    "strengthVerified": false,
    "useVerified": false,
    "protectionVerified": false,
  };
  return absent;
}
