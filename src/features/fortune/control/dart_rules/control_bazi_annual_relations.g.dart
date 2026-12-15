// GENERATED from src/features/fortune/control/bazi-annual-relations.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v91_bazi_annual_relations_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v91_bazi_annual_relations_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v91_bazi_annual_relations_sexagenary = invoke(arrayFn, "from", <dynamic>[
  <String, dynamic>{"length": 60},
  (dynamic self, List argv) {
    dynamic $_ = arg(argv, 0);
    dynamic $index = arg(argv, 1);
    return plus(
      get(v91_bazi_annual_relations_stems, keyOf(remainder($index, 10))),
      get(v91_bazi_annual_relations_branches, keyOf(remainder($index, 12))),
    );
  },
]);
dynamic v91_bazi_annual_relations_officerMonths = <dynamic>["酉", "申巳", "子", "亥", "卯", "寅", "午", "寅巳", "午未丑", "辰巳戌"];
dynamic v91_bazi_annual_relations_positions = <dynamic>["year", "month", "day", "hour"];
dynamic v91_bazi_annual_relations_baziAnnualRelationPolicy = <String, dynamic>{
  "profile": "smth-annual-column-relations-v1",
  "calendar": "beijing-li-chun-year-and-actual-luck-boundaries",
  "pairing": "annual-to-one-natal-or-confirmed-luck-column",
  "orientation": "natal-stem-first-annual-stem-second-no-universal-yang-weight",
  "combineDetails": "smth-volume-two-year-combines-v10",
  "jiaWuRescue": "smth-volume-two-jia-wu-rescue-v5",
  "presence": "exposed-versus-hidden-and-whole-gengshen-pillar-kept-separate",
  "unknown": "unknown-hour-or-unconfirmed-luck-never-counted-absent",
  "outcome": "witnesses-not-effective-restraint-rescue-transformations-or-personal-events",
};
dynamic v91_bazi_annual_relations_validPillar(dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return both(
    both(
      both(
        both((kindOf($value) == "string"), () => (get($value, "length") == 2)),
        () => invoke(v91_bazi_annual_relations_stems, "includes", <dynamic>[get($value, keyOf(0))]),
      ),
      () => invoke(v91_bazi_annual_relations_branches, "includes", <dynamic>[get($value, keyOf(1))]),
    ),
    () =>
        (remainder(invoke(v91_bazi_annual_relations_stems, "indexOf", <dynamic>[get($value, keyOf(0))]), 2) ==
        remainder(invoke(v91_bazi_annual_relations_branches, "indexOf", <dynamic>[get($value, keyOf(1))]), 2)),
  );
  return absent;
}

dynamic v91_bazi_annual_relations_cycleIndex = (dynamic self, List argv) {
  dynamic $pillar = arg(argv, 0);
  return invoke(v91_bazi_annual_relations_sexagenary, "indexOf", <dynamic>[$pillar]);
};
dynamic v91_bazi_annual_relations_xunHead = (dynamic self, List argv) {
  dynamic $index = arg(argv, 0);
  return get(v91_bazi_annual_relations_sexagenary, keyOf((invoke(mathClass, "floor", <dynamic>[($index / 10)]) * 10)));
};
dynamic v91_bazi_annual_relations_knownPresence = (dynamic self, List argv) {
  dynamic $count = arg(argv, 0);
  dynamic $complete = arg(argv, 1);
  return (truth(relation($count, ">", 0)) ? true : (truth($complete) ? false : absent));
};
dynamic v91_bazi_annual_relations_fivePositionContact(dynamic self, List argv) {
  dynamic $pillar = arg(argv, 0);
  dynamic $reference = arg(argv, 1);
  dynamic $offset = arg(argv, 2);
  dynamic $referenceTarget = get(
    v91_bazi_annual_relations_sexagenary,
    keyOf(remainder(plus(plus(callFn(v91_bazi_annual_relations_cycleIndex, <dynamic>[$reference]), $offset), 60), 60)),
  );
  if (truth((get($pillar, keyOf(1)) != get($referenceTarget, keyOf(1))))) {
    return absent;
  }
  return <String, dynamic>{
    "reference": $reference,
    "referenceTarget": $referenceTarget,
    "pillar": $pillar,
    "role": (truth(($offset == 5)) ? "house" : "tomb"),
    "match": (truth(($pillar == $referenceTarget)) ? "whole-pillar" : "same-branch"),
  };
  return absent;
}

dynamic v91_bazi_annual_relations_smthVirtueRestriction(dynamic self, List argv) {
  dynamic $taboo = arg(argv, 0);
  dynamic $index = arg(argv, 1);
  dynamic $pillars = arg(argv, 2);
  dynamic $complete = arg(argv, 3);
  dynamic $positions = invoke(
    invoke($pillars, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get(get($row, "pillar"), keyOf($index)) == $taboo);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "position");
      },
    ],
  );
  return <String, dynamic>{
    "taboo": $taboo,
    "positions": $positions,
    "status": (truth(get($positions, "length"))
        ? "listed-counter-present"
        : (truth($complete) ? "listed-counter-absent" : "coverage-unverified")),
  };
  return absent;
}

dynamic v91_bazi_annual_relations_smthNatalOfficerEvidence(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $roles = arg(argv, 1);
  dynamic $natalPairs = arg(argv, 2);
  dynamic $exposedOfficers = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "god") == "正官"), () => (get($row, "placement") == "stem"));
    },
  ]);
  dynamic $exposedKillers = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "god") == "七杀"), () => (get($row, "placement") == "stem"));
    },
  ]);
  dynamic $wealth = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "god") == "正财"), () => (get($row, "god") == "偏财"));
    },
  ]);
  dynamic $seals = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "god") == "正印"), () => (get($row, "god") == "偏印"));
    },
  ]);
  dynamic $hurting = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "god") == "伤官");
    },
  ]);
  dynamic $monthBranch = get(get($natal, "month"), keyOf(1));
  return invoke($exposedOfficers, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $officer = arg(argv, 0);
      return <String, dynamic>{
        "officer": $officer,
        "monthBranch": $monthBranch,
        "sourceOfficerMonth": invoke(
          get(
            v91_bazi_annual_relations_officerMonths,
            keyOf(invoke(v91_bazi_annual_relations_stems, "indexOf", <dynamic>[get(get($natal, "day"), keyOf(0))])),
          ),
          "includes",
          <dynamic>[$monthBranch],
        ),
        "monthRoot": invoke($roles, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "column") == "month"), () => (get($row, "stem") == get($officer, "stem"))),
              () => (get($row, "placement") != "stem"),
            );
          },
        ]),
        "wealthToOfficer": invoke($wealth, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($officer, "stem")]);
          },
        ]),
        "officerToSeals": invoke($seals, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($officer, "stem"), get($row, "stem")]);
          },
        ]),
        "hurtingControls": invoke(
          invoke($hurting, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($officer, "stem")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $role = arg(argv, 0);
              return <String, dynamic>{
                "role": $role,
                "atHourPhase": get(
                  callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "hour"), get($role, "stem")]),
                  "phase",
                ),
                "restrainingSeals": invoke($seals, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $seal = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($seal, "stem"),
                      get($role, "stem"),
                    ]);
                  },
                ]),
              };
            },
          ],
        ),
        "officerAtHourPhase": get(
          callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "hour"), get($officer, "stem")]),
          "phase",
        ),
        "exposedKillers": $exposedKillers,
        "officerCombines": invoke($natalPairs, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "kind") == "天干五合"),
              () => invoke(get($row, "members"), "includes", <dynamic>[get($officer, "column")]),
            );
          },
        ]),
      };
    },
  ]);
  return absent;
}

dynamic v91_bazi_annual_relations_smthMonthGeneralNatalSupports(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $birthAt = arg(argv, 1);
  dynamic $dayStem = get(get($natal, "day"), keyOf(0));
  dynamic $roles = invoke(v91_bazi_annual_relations_positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>[
        $position,
        get($natal, keyOf($position)),
        $dayStem,
      ]);
    },
  ]);
  dynamic $officers = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $role = arg(argv, 0);
      return either((get($role, "god") == "正官"), () => (get($role, "god") == "七杀"));
    },
  ]);
  dynamic $nobleSeason = maybeGet(callFn(v75_bazi_school_exam_schoolExamNobleSeason, <dynamic>[$birthAt]), "season");
  final temp1 = callFn(v75_bazi_school_exam_smthTianyiBranches, <dynamic>[$dayStem, $nobleSeason]);
  dynamic $chosenNobleBranch = get(temp1, "chosenNobleBranch");
  final temp2 = callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$dayStem]);
  dynamic $luBranch = get(temp2, "luBranch");
  dynamic $horseBranch = callFn(v33_bazi_calculation_smthHorseBranch, <dynamic>[get(get($natal, "year"), keyOf(1))]);
  dynamic $atBranch = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return invoke(v91_bazi_annual_relations_positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return (get(get($natal, keyOf($position)), keyOf(1)) == $branch);
      },
    ]);
  };
  dynamic $tianyiPositions = (truth($chosenNobleBranch) ? callFn($atBranch, <dynamic>[$chosenNobleBranch]) : absent);
  dynamic $luPositions = callFn($atBranch, <dynamic>[$luBranch]);
  dynamic $horsePositions = callFn($atBranch, <dynamic>[$horseBranch]);
  dynamic $natalPairs = get(
    callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
      invoke(v91_bazi_annual_relations_positions, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return <String, dynamic>{"id": $position, "pillar": get($natal, keyOf($position))};
        },
      ]),
    ]),
    "pairs",
  );
  dynamic $natalContacts = invoke($natalPairs, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["六合", "六冲", "六破", "相刑"], "includes", <dynamic>[get($row, "kind")]);
    },
  ]);
  dynamic $voidReferences = invoke(
    <dynamic>["year", "day"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return <String, dynamic>{
          "position": $position,
          "details": callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, keyOf($position))]),
        };
      },
    ],
  );
  dynamic $supportPositions = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        <dynamic>[
          ...valuesOf(fallback($tianyiPositions, () => <dynamic>[])),
          ...valuesOf($luPositions),
          ...valuesOf($horsePositions),
        ],
      ]),
    ),
  ];
  dynamic $branchSupportDetails = invoke($supportPositions, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      dynamic $pillar = get($natal, keyOf($position));
      dynamic $voidSources = invoke(
        invoke($voidReferences, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get(get($row, "details"), "voidBranches"), "includes", <dynamic>[get($pillar, keyOf(1))]);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{"position": get($row, "position"), "xun": get(get($row, "details"), "xun")};
          },
        ],
      );
      dynamic $contacts = invoke($natalContacts, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($row, "members"), "includes", <dynamic>[$position]);
        },
      ]);
      return <String, dynamic>{
        "position": $position,
        "pillar": $pillar,
        "voidSources": $voidSources,
        "contacts": $contacts,
        "voidHasCombination": both(
          relation(get($voidSources, "length"), ">", 0),
          () => invoke($contacts, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "六合");
            },
          ]),
        ),
      };
      return absent;
    },
  ]);
  return <String, dynamic>{
    "officers": $officers,
    "nobleSeason": $nobleSeason,
    "tianyiBranch": $chosenNobleBranch,
    "tianyiPositions": $tianyiPositions,
    "luBranch": $luBranch,
    "luPositions": $luPositions,
    "horseBranch": $horseBranch,
    "horsePositions": $horsePositions,
    "tianyiHorsePositions": maybeInvoke($tianyiPositions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return invoke($horsePositions, "includes", <dynamic>[$position]);
      },
    ]),
    "officerEvidence": callFn(v91_bazi_annual_relations_smthNatalOfficerEvidence, <dynamic>[
      $natal,
      $roles,
      $natalPairs,
    ]),
    "branchSupportDetails": $branchSupportDetails,
    "hasAllNamedPositions": both(
      both(
        both(
          both($tianyiPositions, () => relation(get($tianyiPositions, "length"), ">", 0)),
          () => relation(get($luPositions, "length"), ">", 0),
        ),
        () => relation(get($horsePositions, "length"), ">", 0),
      ),
      () => invoke($officers, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both((get($row, "god") == "正官"), () => (get($row, "placement") == "stem"));
        },
      ]),
    ),
  };
  return absent;
}

dynamic v91_bazi_annual_relations_smthJiaWuRescue(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $witnesses = arg(argv, 1);
  dynamic $hiddenGui = arg(argv, 2);
  dynamic $complete = arg(argv, 3);
  dynamic $interactions = arg(argv, 4);
  dynamic $groups = arg(argv, 5);
  dynamic $byPosition = construct(mapFn, <dynamic>[
    invoke($witnesses, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <dynamic>[get($row, "position"), $row];
      },
    ]),
  ]);
  dynamic $stemControls = invoke(get($interactions, "elemental"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      if (truth((get($row, "part") != "stem"))) {
        return <dynamic>[];
      }
      if (truth((get($row, "kind") == "前克后"))) {
        return <dynamic>[
          <String, dynamic>{"source": get($row, "from"), "target": get($row, "to")},
        ];
      }
      if (truth((get($row, "kind") == "后克前"))) {
        return <dynamic>[
          <String, dynamic>{"source": get($row, "to"), "target": get($row, "from")},
        ];
      }
      return <dynamic>[];
      return absent;
    },
  ]);
  dynamic $stemCombines = invoke(get($interactions, "pairs"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "天干五合");
    },
  ]);
  dynamic $branchClashes = invoke(get($interactions, "pairs"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "六冲");
    },
  ]);
  dynamic $hiddenMetalRoots = invoke($witnesses, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $holder = arg(argv, 0);
      return invoke(
        get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($holder, "pillar")]), "hiddenStems"),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $root = arg(argv, 0);
            dynamic $index = arg(argv, 1);
            return (truth((get($root, "element") == "金"))
                ? <dynamic>[
                    <String, dynamic>{
                      ...fields($holder),
                      "stem": get($root, "stem"),
                      "mainQi": ($index == 0),
                      "clashes": invoke($branchClashes, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return invoke(get($row, "members"), "includes", <dynamic>[get($holder, "position")]);
                        },
                      ]),
                    },
                  ]
                : <dynamic>[]);
          },
        ],
      );
    },
  ]);
  dynamic $metalControls = invoke($stemControls, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp3 = arg(argv, 0);
      dynamic $source = get(temp3, "source");
      dynamic $target = get(temp3, "target");
      dynamic $holder = invoke($byPosition, "get", <dynamic>[$source]);
      if (((truth(($target != "day")) || !truth($holder)) ||
          !truth(invoke("庚辛", "includes", <dynamic>[get(get($holder, "pillar"), keyOf(0))])))) {
        return <dynamic>[];
      }
      dynamic $otherCombines = invoke(
        invoke($stemCombines, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return invoke(get($pair, "members"), "includes", <dynamic>[$source]);
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            dynamic $partner = invoke($byPosition, "get", <dynamic>[
              fallback(
                invoke(get($pair, "members"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $position = arg(argv, 0);
                    return ($position != $source);
                  },
                ]),
                () => "",
              ),
            ]);
            return (truth($partner) ? <dynamic>[$partner] : <dynamic>[]);
            return absent;
          },
        ],
      );
      return <dynamic>[
        <String, dynamic>{
          ...fields($holder),
          "target": $target,
          "fireControls": invoke($stemControls, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $link = arg(argv, 0);
              dynamic $fire = invoke($byPosition, "get", <dynamic>[get($link, "source")]);
              return (((truth((get($link, "target") == $source)) && truth($fire)) &&
                      truth(invoke("丙丁", "includes", <dynamic>[get(get($fire, "pillar"), keyOf(0))])))
                  ? <dynamic>[$fire]
                  : <dynamic>[]);
              return absent;
            },
          ]),
          "otherCombines": $otherCombines,
        },
      ];
      return absent;
    },
  ]);
  dynamic $guiPairs = invoke($stemCombines, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(RegExp("^(戊癸|癸戊)\$", caseSensitive: true, unicode: true), "test", <dynamic>[get($row, "values")]);
    },
  ]);
  dynamic $guiCombines = invoke(
    invoke($witnesses, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get(get($row, "pillar"), keyOf(0)) == "癸"),
          () => invoke($guiPairs, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                invoke(get($pair, "members"), "includes", <dynamic>[get($row, "position")]),
                () => invoke(get($pair, "members"), "includes", <dynamic>["annual"]),
              );
            },
          ]),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $holder = arg(argv, 0);
        return <String, dynamic>{
          ...fields($holder),
          "target": "annual",
          "otherWuPositions": invoke(
            invoke($guiPairs, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  invoke(get($pair, "members"), "includes", <dynamic>[get($holder, "position")]),
                  () => (!truth(invoke(get($pair, "members"), "includes", <dynamic>["annual"]))),
                );
              },
            ]),
            "flatMap",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return invoke(get($pair, "members"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $position = arg(argv, 0);
                    return ($position != get($holder, "position"));
                  },
                ]);
              },
            ],
          ),
          "branchClashes": invoke($branchClashes, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(
                invoke(get($row, "members"), "includes", <dynamic>[get($holder, "position")]),
                () => invoke(get($row, "members"), "includes", <dynamic>["annual"]),
              );
            },
          ]),
        };
      },
    ],
  );
  dynamic $dualDirectWitnesses = both(
    relation(get($metalControls, "length"), ">", 0),
    () => relation(get($guiCombines, "length"), ">", 0),
  );
  dynamic $guiCompetingPositions = (truth(relation(get($guiCombines, "length"), ">", 1))
      ? invoke($guiCombines, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "position");
          },
        ])
      : <dynamic>[]);
  dynamic $directPathsWithoutStemCounters = both(
    both(
      invoke($metalControls, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            (!truth(get(get($row, "fireControls"), "length"))),
            () => (!truth(get(get($row, "otherCombines"), "length"))),
          );
        },
      ]),
      () => (get($guiCombines, "length") == 1),
    ),
    () => (!truth(get(get(get($guiCombines, keyOf(0)), "otherWuPositions"), "length"))),
  );
  dynamic $allMetalRootsClashed = both(
    both($complete, () => relation(get($hiddenMetalRoots, "length"), ">", 0)),
    () => invoke($hiddenMetalRoots, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $root = arg(argv, 0);
        return relation(get(get($root, "clashes"), "length"), ">", 0);
      },
    ]),
  );
  dynamic $jiaWuDualWitnessState = (!truth($dualDirectWitnesses)
      ? "not-observed"
      : (!truth($directPathsWithoutStemCounters)
            ? "with-countercontact"
            : (truth(relation(get(get(get($guiCombines, keyOf(0)), "branchClashes"), "length"), ">", 0))
                  ? "with-gui-branch-clash"
                  : (truth($allMetalRootsClashed)
                        ? "with-metal-root-clash"
                        : (truth($complete) ? "verified-without-listed-counters" : "coverage-unverified")))));
  dynamic $metalWithoutListedCounters = invoke($metalControls, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          (!truth(get(get($row, "fireControls"), "length"))),
          () => (!truth(get(get($row, "otherCombines"), "length"))),
        ),
        () => (!truth(
          invoke($branchClashes, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $clash = arg(argv, 0);
              return invoke(get($clash, "members"), "includes", <dynamic>[get($row, "position")]);
            },
          ]),
        )),
      );
    },
  ]);
  dynamic $namedNatalMetal = invoke($metalWithoutListedCounters, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "pillar") == "庚申"), () => (get($row, "position") != "luck"));
    },
  ]);
  dynamic $namedMovingMetal = invoke($metalWithoutListedCounters, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "pillar") == "庚申"), () => (get($row, "position") == "luck"));
    },
  ]);
  dynamic $jiaWuNamedRescuePair = (truth($complete)
      ? both($namedNatalMetal, () => ($jiaWuDualWitnessState == "verified-without-listed-counters"))
      : absent);
  dynamic $monthBranch = get(get($natal, "month"), keyOf(1));
  dynamic $extraWood = invoke($witnesses, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          both((get($row, "position") != "day"), () => (get($row, "position") != "luck")),
          () => invoke("甲乙", "includes", <dynamic>[get(get($row, "pillar"), keyOf(0))]),
        ),
        () => invoke($stemControls, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $link = arg(argv, 0);
            return both((get($link, "source") == get($row, "position")), () => (get($link, "target") == "annual"));
          },
        ]),
      );
    },
  ]);
  dynamic $fireAssembly = invoke($groups, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "kind") == "三合"), () => (get($row, "values") == "寅午戌"));
    },
  ]);
  dynamic $natalFireMembers = maybeInvoke(maybeGet($fireAssembly, "byBranch"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $holders = arg(argv, 0);
      return invoke($holders, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return ($position != "luck");
        },
      ]);
    },
  ]);
  dynamic $woodClause =
      ((truth(invoke("寅卯亥未", "includes", <dynamic>[$monthBranch])) && truth(get($extraWood, "length")))
      ? <String, dynamic>{
          "monthBranch": $monthBranch,
          "extraWood": $extraWood,
          "exposedFire": invoke($witnesses, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get($row, "position") != "luck"),
                () => invoke("丙丁", "includes", <dynamic>[get(get($row, "pillar"), keyOf(0))]),
              );
            },
          ]),
          "natalFireMembers":
              (truth(
                maybeInvoke($natalFireMembers, "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $holders = arg(argv, 0);
                    return relation(get($holders, "length"), ">", 0);
                  },
                ]),
              )
              ? $natalFireMembers
              : absent),
        }
      : absent);
  dynamic $fireCandidate = callFn(booleanFn, <dynamic>[
    both(maybeGet(maybeGet($woodClause, "exposedFire"), "length"), () => get($woodClause, "natalFireMembers")),
  ]);
  dynamic $soleWitnessPath = ((!truth($complete) || truth($fireCandidate))
      ? absent
      : (((truth($namedNatalMetal) && !truth(get($guiCombines, "length"))) && !truth(get($hiddenGui, "length")))
            ? "named-metal-only"
            : (((((truth((get($guiCombines, "length") == 1)) &&
                                  !truth(get(get(get($guiCombines, keyOf(0)), "otherWuPositions"), "length"))) &&
                              !truth(get(get(get($guiCombines, keyOf(0)), "branchClashes"), "length"))) &&
                          !truth(get($metalControls, "length"))) &&
                      !truth(get($hiddenMetalRoots, "length")))
                  ? "gui-only"
                  : absent)));
  dynamic $jiaWuMovingMetalWitness =
      ((((truth($complete) && truth($namedMovingMetal)) && !truth($namedNatalMetal)) && !truth($fireCandidate))
      ? (truth(($jiaWuDualWitnessState == "verified-without-listed-counters"))
            ? "moving-metal-with-gui"
            : ((!truth(get($guiCombines, "length")) && !truth(get($hiddenGui, "length")))
                  ? "moving-metal-only"
                  : absent))
      : absent);
  dynamic $namedXinMetal = invoke($metalWithoutListedCounters, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "pillar") == "辛酉");
    },
  ]);
  dynamic $jiaWuRootedXinWitness =
      (((((truth($complete) && !truth($namedNatalMetal)) && !truth($namedMovingMetal)) && !truth($fireCandidate)) &&
          truth($namedXinMetal))
      ? (truth(($jiaWuDualWitnessState == "verified-without-listed-counters"))
            ? "metal-with-gui"
            : ((!truth(get($guiCombines, "length")) && !truth(get($hiddenGui, "length"))) ? "metal-only" : absent))
      : absent);
  dynamic $crossColumnLuRoot = both(
    both(
      both(
        both(
          both(
            both(
              $complete,
              () => invoke($witnesses, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "position") == "luck");
                },
              ]),
            ),
            () => (!truth($fireCandidate)),
          ),
          () => (!truth($namedNatalMetal)),
        ),
        () => (!truth($namedMovingMetal)),
      ),
      () => (!truth($namedXinMetal)),
    ),
    () => invoke($metalWithoutListedCounters, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $metal = arg(argv, 0);
        dynamic $stem = get(get($metal, "pillar"), keyOf(0));
        final temp4 = callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$stem]);
        dynamic $luBranch = get(temp4, "luBranch");
        return invoke($hiddenMetalRoots, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $root = arg(argv, 0);
            return both(
              both(
                both(
                  both((get($root, "position") != get($metal, "position")), () => (get($root, "stem") == $stem)),
                  () => get($root, "mainQi"),
                ),
                () => (get(get($root, "pillar"), keyOf(1)) == $luBranch),
              ),
              () => (get(get($root, "clashes"), "length") == 0),
            );
          },
        ]);
        return absent;
      },
    ]),
  );
  dynamic $jiaWuCrossColumnMetalWitness = (truth($crossColumnLuRoot)
      ? (truth(($jiaWuDualWitnessState == "verified-without-listed-counters"))
            ? "metal-with-gui"
            : ((!truth(get($guiCombines, "length")) && !truth(get($hiddenGui, "length"))) ? "metal-only" : absent))
      : absent);
  dynamic $gengGrowthRoots =
      ((((((((truth($complete) &&
                                  truth(
                                    invoke($witnesses, "some", <dynamic>[
                                      (dynamic self, List argv) {
                                        dynamic $row = arg(argv, 0);
                                        return (get($row, "position") == "luck");
                                      },
                                    ]),
                                  )) &&
                              !truth($fireCandidate)) &&
                          !truth($namedNatalMetal)) &&
                      !truth($namedMovingMetal)) &&
                  !truth($namedXinMetal)) &&
              !truth($crossColumnLuRoot)) &&
          truth(($jiaWuDualWitnessState == "verified-without-listed-counters")))
      ? invoke(
          invoke($metalWithoutListedCounters, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $metal = arg(argv, 0);
              return (get(get($metal, "pillar"), keyOf(0)) == "庚");
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $metal = arg(argv, 0);
              return invoke(
                invoke($hiddenMetalRoots, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $root = arg(argv, 0);
                    return both(
                      both(
                        both((get($root, "position") != get($metal, "position")), () => (get($root, "stem") == "庚")),
                        () => (get(get($root, "pillar"), keyOf(1)) == "巳"),
                      ),
                      () => (!truth(get(get($root, "clashes"), "length"))),
                    );
                  },
                ]),
                "map",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $root = arg(argv, 0);
                    return <String, dynamic>{"metal": $metal, "root": $root};
                  },
                ],
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $jiaWuGrowingGengMetalWitness = (truth(get($gengGrowthRoots, "length")) ? "metal-with-gui" : absent);
  dynamic $observed = either(
    either(relation(get($metalControls, "length"), ">", 0), () => relation(get($guiCombines, "length"), ">", 0)),
    () => $fireCandidate,
  );
  return <String, dynamic>{
    "jiaWuRescueProfile": get(v91_bazi_annual_relations_baziAnnualRelationPolicy, "jiaWuRescue"),
    "jiaWuRescueCandidate": (truth($observed)
        ? true
        : ((truth($complete) && !truth(get($hiddenGui, "length"))) ? false : absent)),
    "jiaWuDualWitnessState": $jiaWuDualWitnessState,
    "jiaWuNamedRescuePair": $jiaWuNamedRescuePair,
    "jiaWuSoleWitnessPath": $soleWitnessPath,
    "jiaWuMovingMetalWitness": $jiaWuMovingMetalWitness,
    "jiaWuRootedXinWitness": $jiaWuRootedXinWitness,
    "jiaWuCrossColumnMetalWitness": $jiaWuCrossColumnMetalWitness,
    "jiaWuGrowingGengMetalWitness": $jiaWuGrowingGengMetalWitness,
    "jiaWuRescue": <String, dynamic>{
      "metalControls": $metalControls,
      "metalRootReview": invoke($metalControls, "map", <dynamic>[
        (dynamic self, List argv) {
          final temp5 = arg(argv, 0);
          dynamic $position = get(temp5, "position");
          dynamic $pillar = get(temp5, "pillar");
          dynamic $metalStem = get($pillar, keyOf(0));
          final temp6 = callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$metalStem]);
          dynamic $luBranch = get(temp6, "luBranch");
          return <String, dynamic>{
            "position": $position,
            "pillar": $pillar,
            "luBranch": $luBranch,
            "roots": invoke($hiddenMetalRoots, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return <String, dynamic>{...fields($root), "sameStem": (get($root, "stem") == $metalStem)};
              },
            ]),
          };
          return absent;
        },
      ]),
      "gengGrowthRoots": $gengGrowthRoots,
      "guiCombines": $guiCombines,
      "guiCompetingPositions": $guiCompetingPositions,
      "woodClause": $woodClause,
      "fireCandidate": $fireCandidate,
    },
  };
  return absent;
}

dynamic v91_bazi_annual_relations_annualRelationNatalClockReady(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $clock = arg(argv, 2);
  dynamic $at = invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]);
  if ((!truth(invoke(numberFn, "isFinite", <dynamic>[$at])) ||
      !truth(
        invoke(
          invoke(v91_bazi_annual_relations_positions, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return either(($p != "hour"), () => $timeKnown);
            },
          ]),
          "every",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return callFn(v91_bazi_annual_relations_validPillar, <dynamic>[get($natal, keyOf($p))]);
            },
          ],
        ),
      ))) {
    return false;
  }
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$at]);
  if (truth($clock)) {
    if ((((!truth($timeKnown) || truth((get($clock, "precision") != "minute"))) ||
            truth((get($clock, "clockVersion") != "gregory-iana-intl-v1"))) ||
        truth((invoke(dateFn, "parse", <dynamic>[get($clock, "birthInstant")]) != $at)))) {
      return false;
    }
    try {
      dynamic $local = callFn(v17_fortune_calendar_lunarAtCivilClock, <dynamic>[
        callFn(v20_period_window_civilClockEpoch, <dynamic>[$at, get($clock, "timeZone")]),
      ]);
      return both(
        both(
          both(
            (get($natal, "year") == invoke($lunar, "getYearInGanZhiExact", <dynamic>[])),
            () => (get($natal, "month") == invoke($lunar, "getMonthInGanZhiExact", <dynamic>[])),
          ),
          () => (get($natal, "day") == invoke($local, "getDayInGanZhiExact", <dynamic>[])),
        ),
        () => (get($natal, "hour") == invoke($local, "getTimeInGanZhi", <dynamic>[])),
      );
    } catch (caughtError, caughtStack) {
      traceFailure(caughtError, caughtStack);
      {
        return false;
      }
    }
  }
  return both(
    both(
      both(
        (get($natal, "year") == invoke($lunar, "getYearInGanZhiExact", <dynamic>[])),
        () => (get($natal, "month") == invoke($lunar, "getMonthInGanZhiExact", <dynamic>[])),
      ),
      () => (get($natal, "day") == invoke($lunar, "getDayInGanZhiExact", <dynamic>[])),
    ),
    () => either((!truth($timeKnown)), () => (get($natal, "hour") == invoke($lunar, "getTimeInGanZhi", <dynamic>[]))),
  );
  return absent;
}

dynamic v91_bazi_annual_relations_baziAnnualColumnRelations(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $yearPillar = arg(argv, 2);
  dynamic $luck = defaultValue(arg(argv, 3), () => <String, dynamic>{"status": "unavailable"});
  dynamic $knownPositions = invoke(v91_bazi_annual_relations_positions, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return either(($p != "hour"), () => $timeKnown);
    },
  ]);
  if ((!truth(
        invoke(
          <dynamic>[
            ...valuesOf(
              invoke($knownPositions, "map", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return get($natal, keyOf($p));
                },
              ]),
            ),
            $yearPillar,
            ...valuesOf((truth((get($luck, "status") == "confirmed")) ? <dynamic>[get($luck, "pillar")] : <dynamic>[])),
          ],
          "every",
          <dynamic>[v91_bazi_annual_relations_validPillar],
        ),
      ) ||
      !truth(
        invoke(<dynamic>["confirmed", "before_luck", "unavailable"], "includes", <dynamic>[get($luck, "status")]),
      ))) {
    throw construct(errorFn, <dynamic>["Invalid annual column relations"]);
  }
  dynamic $year = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
    $yearPillar,
    get(get($natal, "day"), keyOf(0)),
  ]);
  dynamic $pairs = invoke($knownPositions, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      dynamic $pillar = get($natal, keyOf($position));
      dynamic $compared = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
        <dynamic>[
          <String, dynamic>{"id": "natal", "pillar": $pillar},
          <String, dynamic>{"id": "annual", "pillar": $yearPillar},
        ],
      ]);
      dynamic $relations = invoke(get($compared, "pairs"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "kind");
        },
      ]);
      dynamic $stemElement = invoke(get($compared, "elemental"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "part") == "stem");
        },
      ]);
      return <String, dynamic>{
        "position": $position,
        "pillar": $pillar,
        "stemPair": plus(get($pillar, keyOf(0)), get($yearPillar, keyOf(0))),
        "branchPair": plus(get($pillar, keyOf(1)), get($yearPillar, keyOf(1))),
        "relations": $relations,
        "stemCombine": invoke($relations, "includes", <dynamic>["天干五合"]),
        "branchCombine": invoke($relations, "includes", <dynamic>["六合"]),
        "bothCombine": both(
          invoke($relations, "includes", <dynamic>["天干五合"]),
          () => invoke($relations, "includes", <dynamic>["六合"]),
        ),
        "natalStemControlsYear": (get($stemElement, "kind") == "前克后"),
        "yearControlsNatalStem": (get($stemElement, "kind") == "后克前"),
        "branchClash": invoke($relations, "includes", <dynamic>["六冲"]),
        "branchHarm": invoke($relations, "includes", <dynamic>["六害"]),
        "branchPunishment": invoke($relations, "includes", <dynamic>["相刑"]),
      };
      return absent;
    },
  ]);
  dynamic $birthYear = invoke($pairs, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return (get($pair, "position") == "year");
    },
  ]);
  dynamic $day = invoke($pairs, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return (get($pair, "position") == "day");
    },
  ]);
  dynamic $hour = invoke($pairs, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return (get($pair, "position") == "hour");
    },
  ]);
  final temp7 = valuesOf(get($birthYear, "branchPair")).toList();
  dynamic $birthYearBranch = arg(temp7, 0);
  dynamic $annualBranch = arg(temp7, 1);
  dynamic $birthYearBranchRelations = invoke(get($birthYear, "relations"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $relation = arg(argv, 0);
      return invoke(<dynamic>["六合", "六冲", "六害", "六破", "相刑"], "includes", <dynamic>[$relation]);
    },
  ]);
  if (truth(($birthYearBranch == $annualBranch))) {
    invoke($birthYearBranchRelations, "push", <dynamic>["同支"]);
  }
  dynamic $sameColumnCombines = invoke(
    invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "bothCombine");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "position");
      },
    ],
  );
  dynamic $stemCombinePositions = invoke(
    invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "stemCombine");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "position");
      },
    ],
  );
  dynamic $branchCombinePositions = invoke(
    invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "branchCombine");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "position");
      },
    ],
  );
  dynamic $stemClashPositions = invoke(
    invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke(get($pair, "relations"), "includes", <dynamic>["天干四冲"]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "position");
      },
    ],
  );
  dynamic $branchClashPositions = invoke(
    invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "branchClash");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "position");
      },
    ],
  );
  dynamic $sameColumnDoubleClashPositions = invoke($branchClashPositions, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return invoke($stemClashPositions, "includes", <dynamic>[$position]);
    },
  ]);
  dynamic $natalRepeatPositions = invoke(
    invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return (get($pair, "pillar") == $yearPillar);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return get($pair, "position");
      },
    ],
  );
  dynamic $witnessPillars = <dynamic>[
    ...valuesOf(
      invoke($knownPositions, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return <String, dynamic>{"position": $position, "pillar": get($natal, keyOf($position))};
        },
      ]),
    ),
    ...valuesOf(
      (truth((get($luck, "status") == "confirmed"))
          ? <dynamic>[
              <String, dynamic>{"position": "luck", "pillar": get($luck, "pillar")},
            ]
          : <dynamic>[]),
    ),
  ];
  dynamic $exposedMetal = invoke(
    invoke($witnessPillars, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke("庚辛", "includes", <dynamic>[get(get($row, "pillar"), keyOf(0))]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          ...fields($row),
          "stem": get(get($row, "pillar"), keyOf(0)),
          "roots": invoke($witnessPillars, "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $root = arg(argv, 0);
              return (truth(
                    invoke(
                      get(
                        callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($root, "pillar")]),
                        "hiddenStems",
                      ),
                      "some",
                      <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $hidden = arg(argv, 0);
                          return (get($hidden, "element") == "金");
                        },
                      ],
                    ),
                  )
                  ? <dynamic>[get($root, "position")]
                  : <dynamic>[]);
            },
          ]),
        };
      },
    ],
  );
  dynamic $exposedGui = invoke($witnessPillars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "pillar"), keyOf(0)) == "癸");
    },
  ]);
  dynamic $hiddenGui = invoke($witnessPillars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(
        get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($row, "pillar")]), "hiddenStems"),
        "some",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $hidden = arg(argv, 0);
            return (get($hidden, "stem") == "癸");
          },
        ],
      );
    },
  ]);
  dynamic $allWitnessPositionsKnown = both($timeKnown, () => (get($luck, "status") != "unavailable"));
  dynamic $metalPresent = callFn(v91_bazi_annual_relations_knownPresence, <dynamic>[
    get($exposedMetal, "length"),
    $allWitnessPositionsKnown,
  ]);
  dynamic $guiPresent = callFn(v91_bazi_annual_relations_knownPresence, <dynamic>[
    get($exposedGui, "length"),
    $allWitnessPositionsKnown,
  ]);
  dynamic $witnessBranch = ((truth(($metalPresent == true)) && truth(($guiPresent == true)))
      ? "both-present"
      : ((truth(($metalPresent == true)) && truth(($guiPresent == false)))
            ? "metal-only"
            : ((truth(($metalPresent == false)) && truth(($guiPresent == true)))
                  ? "gui-only"
                  : ((truth(($metalPresent == false)) && truth(($guiPresent == false)))
                        ? "neither-present"
                        : absent))));
  dynamic $all = <dynamic>[
    ...valuesOf($witnessPillars),
    <String, dynamic>{"position": "annual", "pillar": $yearPillar},
  ];
  dynamic $interactions = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    invoke($all, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
      },
    ]),
  ]);
  dynamic $birthYearAnnualPunishmentGroups = (truth(($birthYearBranch != $annualBranch))
      ? invoke(
          invoke(get($interactions, "groups"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return both(
                both(
                  both(
                    (get($group, "kind") == "三刑"),
                    () => invoke(get($group, "values"), "includes", <dynamic>[$birthYearBranch]),
                  ),
                  () => invoke(get($group, "values"), "includes", <dynamic>[$annualBranch]),
                ),
                () => invoke(get($group, "byBranch"), "every", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $members = arg(argv, 0);
                    return invoke($members, "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $position = arg(argv, 0);
                        return ($position != "luck");
                      },
                    ]);
                  },
                ]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return get($group, "values");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $luckRelations = invoke(get($interactions, "pairs"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        invoke(get($row, "members"), "includes", <dynamic>["luck"]),
        () => invoke(get($row, "members"), "includes", <dynamic>["annual"]),
      );
    },
  ]);
  dynamic $luckStemCombine = invoke($luckRelations, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "天干五合");
    },
  ]);
  dynamic $luckBranchCombine = invoke($luckRelations, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "六合");
    },
  ]);
  dynamic $luckAnnualCombination = (truth((get($luck, "status") == "confirmed"))
      ? ((truth($luckStemCombine) && truth($luckBranchCombine))
            ? "both"
            : (truth($luckStemCombine) ? "stem-only" : (truth($luckBranchCombine) ? "branch-only" : "none")))
      : absent);
  dynamic $witnessGroups = get(
    callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
      invoke($witnessPillars, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
        },
      ]),
    ]),
    "groups",
  );
  dynamic $dayIndex = callFn(v91_bazi_annual_relations_cycleIndex, <dynamic>[get($natal, "day")]);
  dynamic $yearIndex = callFn(v91_bazi_annual_relations_cycleIndex, <dynamic>[$yearPillar]);
  dynamic $dayToYearSexagenarySteps = remainder(plus(($yearIndex - $dayIndex), 60), 60);
  dynamic $yearToDaySexagenarySteps = remainder(plus(($dayIndex - $yearIndex), 60), 60);
  dynamic $dayToYearBranchSteps = remainder(
    plus(
      (invoke(v91_bazi_annual_relations_branches, "indexOf", <dynamic>[get($yearPillar, keyOf(1))]) -
          invoke(v91_bazi_annual_relations_branches, "indexOf", <dynamic>[get(get($natal, "day"), keyOf(1))])),
      12,
    ),
    12,
  );
  dynamic $deathOrExtinction = (dynamic self, List argv) {
    dynamic $phase = arg(argv, 0);
    return either(($phase == "死"), () => ($phase == "绝"));
  };
  dynamic $friction = invoke(get($interactions, "pairs"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["相刑", "六害", "六破", "六冲"], "includes", <dynamic>[get($row, "kind")]);
    },
  ]);
  dynamic $clashes = invoke($friction, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "六冲");
    },
  ]);
  dynamic $annualClashes = invoke($clashes, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "members"), "includes", <dynamic>["annual"]);
    },
  ]);
  dynamic $dayHouse = callFn(v91_bazi_annual_relations_fivePositionContact, <dynamic>[
    $yearPillar,
    get($natal, "day"),
    5,
  ]);
  dynamic $hourTomb = both(
    $hour,
    () => callFn(v91_bazi_annual_relations_fivePositionContact, <dynamic>[$yearPillar, get($hour, "pillar"), (-5)]),
  );
  dynamic $dayHourHouseTomb = (dynamic self, List argv) {
    dynamic $position = arg(argv, 0);
    return (truth(($position == "day")) ? $dayHouse : (truth(($position == "hour")) ? $hourTomb : absent));
  };
  dynamic $dayHourStemCombines = invoke(
    invoke($pairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          either((get($pair, "position") == "day"), () => (get($pair, "position") == "hour")),
          () => get($pair, "stemCombine"),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        dynamic $participantPhase = (truth((get($pair, "position") == "day"))
            ? get($year, "phase")
            : get(
                callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
                  $yearPillar,
                  get(get($pair, "pillar"), keyOf(0)),
                ]),
                "phase",
              ));
        return <String, dynamic>{
          "position": get($pair, "position"),
          "pillar": get($pair, "pillar"),
          "stemPair": get($pair, "stemPair"),
          "positionWeight": (truth((get($pair, "position") == "hour")) ? "heavier" : "lighter"),
          "jiaJiWeight": (truth((get($pair, "position") != "day"))
              ? absent
              : (truth((get($pair, "stemPair") == "甲己"))
                    ? "heavier"
                    : (truth((get($pair, "stemPair") == "己甲")) ? "lighter" : absent))),
          "ownHouseTomb": callFn($dayHourHouseTomb, <dynamic>[get($pair, "position")]),
          "dayStemPhaseAtYearBranch": get($year, "phase"),
          "participantStemPhaseAtYearBranch": $participantPhase,
          "annualClashes": $annualClashes,
          "combiningColumnClashes": invoke($clashes, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(get($row, "members"), "includes", <dynamic>[get($pair, "position")]);
            },
          ]),
          "yearClashAtDayStemDeathOrExtinction": both(
            relation(get($annualClashes, "length"), ">", 0),
            () => callFn($deathOrExtinction, <dynamic>[get($year, "phase")]),
          ),
          "yearClashAtParticipantDeathOrExtinction": both(
            relation(get($annualClashes, "length"), ">", 0),
            () => callFn($deathOrExtinction, <dynamic>[$participantPhase]),
          ),
        };
        return absent;
      },
    ],
  );
  dynamic $monthDuty = (((truth(get($dayHourStemCombines, "length")) && truth($timeKnown)) && truth(get($natal, "utc")))
      ? callFn(v77_bazi_smth_month_duty_smthMonthDuty, <dynamic>[
          invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
          get(get($natal, "month"), keyOf(1)),
          get(get($natal, "day"), keyOf(0)),
        ])
      : absent);
  dynamic $seasonalPowers = callFn(v74_bazi_annual_luck_smthSeasonalPowers, <dynamic>[
    get(get($natal, "month"), keyOf(1)),
  ]);
  dynamic $dutySlot = maybeGet($monthDuty, "slot");
  dynamic $dayHourMonthDutySeason = both(
    $dutySlot,
    () => invoke($seasonalPowers, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "element") == get($dutySlot, "element"));
      },
    ]),
  );
  dynamic $dayHouseArrival = (truth(get($dayHourStemCombines, "length")) ? $dayHouse : absent);
  dynamic $hourTombArrival = (truth(get($dayHourStemCombines, "length")) ? $hourTomb : absent);
  dynamic $yearHouseTomb = (dynamic self, List argv) {
    dynamic $pillar = arg(argv, 0);
    return fallback(
      callFn(v91_bazi_annual_relations_fivePositionContact, <dynamic>[$pillar, get($natal, "year"), 5]),
      () => callFn(v91_bazi_annual_relations_fivePositionContact, <dynamic>[$pillar, get($natal, "year"), (-5)]),
    );
  };
  dynamic $annualHouseTomb = callFn($yearHouseTomb, <dynamic>[$yearPillar]);
  dynamic $monthIndex = invoke("寅卯辰巳午未申酉戌亥子丑", "indexOf", <dynamic>[get(get($natal, "month"), keyOf(1))]);
  dynamic $branchVirtues = <dynamic>[
    <String, dynamic>{
      "name": "天德",
      "branch": get(v91_bazi_annual_relations_branches, keyOf(remainder(plus(11, $monthIndex), 12))),
    },
    <String, dynamic>{
      "name": "月德",
      "branch": get(v91_bazi_annual_relations_branches, keyOf(remainder(plus(7, $monthIndex), 12))),
    },
  ];
  final temp8 = callFn(v33_bazi_calculation_smthMoonVirtueRule, <dynamic>[get(get($natal, "month"), keyOf(1))]);
  dynamic $moonVirtue = get(temp8, "stem");
  dynamic $moonTaboo = get(temp8, "taboo");
  dynamic $moonVirtueRestriction = callFn(v91_bazi_annual_relations_smthVirtueRestriction, <dynamic>[
    $moonTaboo,
    0,
    $all,
    $allWitnessPositionsKnown,
  ]);
  final temp9 = callFn(v33_bazi_calculation_smthHeavenVirtue, <dynamic>[get(get($natal, "month"), keyOf(1))]);
  dynamic $heavenVirtue = get(temp9, "readings");
  dynamic $heavenTaboo = callFn(v33_bazi_calculation_smthHeavenVirtueTaboo, <dynamic>[
    get(get($natal, "month"), keyOf(1)),
  ]);
  dynamic $heavenVirtueRestriction = callFn(v91_bazi_annual_relations_smthVirtueRestriction, <dynamic>[
    $heavenTaboo,
    (truth(invoke(v91_bazi_annual_relations_stems, "includes", <dynamic>[$heavenTaboo])) ? 0 : 1),
    $all,
    $allWitnessPositionsKnown,
  ]);
  dynamic $doubleCombinedPillars = invoke($witnessPillars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return (truth((get($pair, "position") == "luck"))
          ? ($luckAnnualCombination == "both")
          : invoke($sameColumnCombines, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $position = arg(argv, 0);
                return ($position == get($pair, "position"));
              },
            ]));
    },
  ]);
  dynamic $birthAt = (((truth(get($doubleCombinedPillars, "length")) && truth($timeKnown)) && truth(get($natal, "utc")))
      ? invoke(dateFn, "parse", <dynamic>[get($natal, "utc")])
      : double.nan);
  dynamic $birthMonthGeneral = callFn(v77_bazi_smth_month_duty_smthBirthMonthGeneral, <dynamic>[
    $birthAt,
    get(get($natal, "month"), keyOf(1)),
  ]);
  dynamic $monthGeneralNatalSupports = (truth(maybeGet($birthMonthGeneral, "matchesHeavenVirtueGeneral"))
      ? callFn(v91_bazi_annual_relations_smthMonthGeneralNatalSupports, <dynamic>[$natal, $birthAt])
      : absent);
  dynamic $doubleCombineDetails = invoke($doubleCombinedPillars, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      dynamic $directFriction = invoke($friction, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            invoke(get($row, "members"), "includes", <dynamic>[get($pair, "position")]),
            () => invoke(get($row, "members"), "includes", <dynamic>["annual"]),
          );
        },
      ]);
      dynamic $punishmentSeason =
          (truth(
            invoke($directFriction, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "kind") == "相刑");
              },
            ]),
          )
          ? callFn((dynamic self, List argv) {
              dynamic $participant = invoke($seasonalPowers, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "element") ==
                      get(
                        callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($pair, "pillar")]),
                        "branchElement",
                      ));
                },
              ]);
              dynamic $annual = invoke($seasonalPowers, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "element") == get($year, "branchElement"));
                },
              ]);
              dynamic $hasRestOrCaptive = invoke(
                <dynamic>[$participant, $annual],
                "some",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return either((get($row, "power") == "休"), () => (get($row, "power") == "囚"));
                  },
                ],
              );
              return <String, dynamic>{
                "month": get($natal, "month"),
                "participant": $participant,
                "annual": $annual,
                "hasRestOrCaptive": $hasRestOrCaptive,
              };
              return absent;
            }, <dynamic>[])
          : absent);
      dynamic $participantXun = callFn(v91_bazi_annual_relations_xunHead, <dynamic>[
        callFn(v91_bazi_annual_relations_cycleIndex, <dynamic>[get($pair, "pillar")]),
      ]);
      dynamic $participantAtMoonVirtue = (get(get($pair, "pillar"), keyOf(0)) == $moonVirtue);
      dynamic $yearAtMoonVirtue = (get($yearPillar, keyOf(0)) == $moonVirtue);
      dynamic $heavenVirtuePositions = invoke($heavenVirtue, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          dynamic $index = (truth((get($row, "basis") == "stem")) ? 0 : 1);
          dynamic $atParticipant = (get(get($pair, "pillar"), keyOf($index)) == get($row, "value"));
          dynamic $atAnnual = (get($yearPillar, keyOf($index)) == get($row, "value"));
          return <String, dynamic>{
            ...fields($row),
            "atParticipant": $atParticipant,
            "atAnnual": $atAnnual,
            "restriction": ((truth($atParticipant) || truth($atAnnual)) ? $heavenVirtueRestriction : absent),
          };
          return absent;
        },
      ]);
      return <String, dynamic>{
        "position": get($pair, "position"),
        "pillar": get($pair, "pillar"),
        "moonVirtue": $moonVirtue,
        "participantXun": $participantXun,
        "annualXun": get($year, "xun"),
        "sameXun": ($participantXun == get($year, "xun")),
        "participantAtMoonVirtue": $participantAtMoonVirtue,
        "yearAtMoonVirtue": $yearAtMoonVirtue,
        "moonVirtueRestriction": ((truth($participantAtMoonVirtue) || truth($yearAtMoonVirtue))
            ? $moonVirtueRestriction
            : absent),
        "natalHouseTomb": ((truth((get($pair, "position") == "day")) || truth((get($pair, "position") == "hour")))
            ? callFn($yearHouseTomb, <dynamic>[get($pair, "pillar")])
            : absent),
        "ownHouseTomb": callFn($dayHourHouseTomb, <dynamic>[get($pair, "position")]),
        "branchVirtues": invoke($branchVirtues, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $virtue = arg(argv, 0);
            return <String, dynamic>{
              ...fields($virtue),
              "atParticipant": (get(get($pair, "pillar"), keyOf(1)) == get($virtue, "branch")),
              "atAnnual": (get($yearPillar, keyOf(1)) == get($virtue, "branch")),
            };
          },
        ]),
        "heavenVirtue": $heavenVirtuePositions,
        "heavenVirtueMonthGeneral":
            ((truth($birthMonthGeneral) &&
                truth(
                  invoke($heavenVirtuePositions, "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return either(get($row, "atParticipant"), () => get($row, "atAnnual"));
                    },
                  ]),
                ))
            ? <String, dynamic>{
                ...fields($birthMonthGeneral),
                "printedFirstMonthExample": both(
                  both(
                    (get($birthMonthGeneral, "middleTerm") == "雨水"),
                    () => get($birthMonthGeneral, "matchesHeavenVirtueGeneral"),
                  ),
                  () => invoke("丙丁", "includes", <dynamic>[get(get($natal, "day"), keyOf(0))]),
                ),
                "natalSupports": $monthGeneralNatalSupports,
              }
            : absent),
        "directFriction": $directFriction,
        "punishmentSeason": $punishmentSeason,
        "otherFriction": invoke($friction, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (invoke(get($row, "members"), "includes", <dynamic>[get($pair, "position")]) !=
                invoke(get($row, "members"), "includes", <dynamic>["annual"]));
          },
        ]),
        "punishments": invoke(get($interactions, "groups"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "kind") == "三刑"),
              () => invoke(get($row, "byBranch"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $members = arg(argv, 0);
                  return either(
                    invoke($members, "includes", <dynamic>[get($pair, "position")]),
                    () => invoke($members, "includes", <dynamic>["annual"]),
                  );
                },
              ]),
            );
          },
        ]),
      };
      return absent;
    },
  ]);
  dynamic $sourceDoubleCombines = invoke($doubleCombineDetails, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both(
          both(
            both(
              invoke(<dynamic>["day", "hour", "luck"], "includes", <dynamic>[get($row, "position")]),
              () => (!truth(get(get($row, "directFriction"), "length"))),
            ),
            () => (!truth(get($row, "natalHouseTomb"))),
          ),
          () => (!truth(get($row, "ownHouseTomb"))),
        ),
        () => (!truth($annualHouseTomb)),
      );
    },
  ]);
  dynamic $exactHouseTombCombines = invoke($doubleCombineDetails, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (maybeGet(get($row, "natalHouseTomb"), "match") == "whole-pillar");
    },
  ]);
  dynamic $doubleWeakPunishmentCombines = invoke($doubleCombineDetails, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $participant = maybeGet(get($row, "punishmentSeason"), "participant");
      if ((truth((maybeGet($participant, "power") != "休")) && truth((maybeGet($participant, "power") != "囚")))) {
        return false;
      }
      dynamic $naYinElement = maybeInvoke(
        get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($row, "pillar")]), "naYin"),
        "slice",
        <dynamic>[(-1)],
      );
      dynamic $naYinPower = maybeGet(
        invoke($seasonalPowers, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $season = arg(argv, 0);
            return (get($season, "element") == $naYinElement);
          },
        ]),
        "power",
      );
      return either(($naYinPower == "休"), () => ($naYinPower == "囚"));
      return absent;
    },
  ]);
  return <String, dynamic>{
    "profile": get(v91_bazi_annual_relations_baziAnnualRelationPolicy, "profile"),
    "timeKnown": $timeKnown,
    "dayMaster": get(get($natal, "day"), keyOf(0)),
    "natalDay": get($natal, "day"),
    "yearPillar": $yearPillar,
    "yearStem": get($yearPillar, keyOf(0)),
    "yearTenGod": get($year, "tenGod"),
    "yearMainQiTenGod": maybeGet(get(get($year, "hiddenStems"), keyOf(0)), "tenGod"),
    "yearTenGodByNatalYearStem": get(
      callFn(v33_bazi_calculation_describeBaZiStem, <dynamic>[
        get($yearPillar, keyOf(0)),
        get(get($natal, "year"), keyOf(0)),
      ]),
      "tenGod",
    ),
    "pairs": $pairs,
    "stemCombinePositions": $stemCombinePositions,
    "branchCombinePositions": $branchCombinePositions,
    "stemClashPositions": $stemClashPositions,
    "branchClashPositions": $branchClashPositions,
    "sameColumnDoubleClashPositions": $sameColumnDoubleClashPositions,
    "natalRepeatPositions": $natalRepeatPositions,
    "birthYearPillar": get($birthYear, "pillar"),
    "birthYearBranchPair": get($birthYear, "branchPair"),
    "birthYearBranchRelations": $birthYearBranchRelations,
    "birthYearAnnualPunishmentGroups": ((truth(get($birthYearAnnualPunishmentGroups, "length")) || truth($timeKnown))
        ? $birthYearAnnualPunishmentGroups
        : absent),
    "dayStemCombine": get($day, "stemCombine"),
    "hourStemCombine": maybeGet($hour, "stemCombine"),
    "hasDayOrHourStemCombine": ((truth(get($day, "stemCombine")) || truth(maybeGet($hour, "stemCombine")))
        ? true
        : (truth($timeKnown) ? false : absent)),
    "sameColumnCombines": $sameColumnCombines,
    "hasSameColumnDoubleCombine": callFn(v91_bazi_annual_relations_knownPresence, <dynamic>[
      get($sameColumnCombines, "length"),
      $timeKnown,
    ]),
    "dayControlsYear": get($day, "natalStemControlsYear"),
    "yearControlsDay": get($day, "yearControlsNatalStem"),
    "dayBranchClash": get($day, "branchClash"),
    "hourControlsYear": maybeGet($hour, "natalStemControlsYear"),
    "yearControlsHour": maybeGet($hour, "yearControlsNatalStem"),
    "dayExample": (truth((get($day, "stemPair") == "甲己"))
        ? "day-jia-year-ji"
        : (truth((get($day, "stemPair") == "己甲")) ? "day-ji-year-jia" : absent)),
    "dayToYearSexagenarySteps": $dayToYearSexagenarySteps,
    "yearToDaySexagenarySteps": $yearToDaySexagenarySteps,
    "dayToYearBranchSteps": $dayToYearBranchSteps,
    "combineDetailProfile": get(v91_bazi_annual_relations_baziAnnualRelationPolicy, "combineDetails"),
    "dayHourStemCombines": $dayHourStemCombines,
    "dayHourStemCombinePositions": ((truth(get($dayHourStemCombines, "length")) || truth($timeKnown))
        ? invoke($dayHourStemCombines, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "position");
            },
          ])
        : absent),
    "fivePositionReferences": (truth(get($dayHourStemCombines, "length"))
        ? <String, dynamic>{
            "sexagenaryForward": ($dayToYearSexagenarySteps == 5),
            "sexagenaryBackward": ($yearToDaySexagenarySteps == 5),
            "branchForward": ($dayToYearBranchSteps == 5),
            "branchBackward": ($dayToYearBranchSteps == 7),
          }
        : absent),
    "dayHouseArrival": $dayHouseArrival,
    "hourTombArrival": $hourTombArrival,
    "annualHouseTomb": $annualHouseTomb,
    "dayHourMonthDuty": both(
      $monthDuty,
      () => <String, dynamic>{
        "month": get($natal, "month"),
        "elapsedDay": get($monthDuty, "elapsedDay"),
        "label": maybeGet(get($monthDuty, "slot"), "label"),
        "stem": maybeGet(get($monthDuty, "slot"), "stem"),
        "outsidePrintedDays": get($monthDuty, "outsidePrintedDays"),
      },
    ),
    "dayHourMonthDutySeason": $dayHourMonthDutySeason,
    "luckAnnualCombination": $luckAnnualCombination,
    "doubleCombineDetails": $doubleCombineDetails,
    "doubleCombineReviewedPositions": ((truth(get($doubleCombineDetails, "length")) || truth($allWitnessPositionsKnown))
        ? invoke($doubleCombineDetails, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "position");
            },
          ])
        : absent),
    "sourceDoubleCombinePositions": ((truth(get($sourceDoubleCombines, "length")) || truth($allWitnessPositionsKnown))
        ? invoke($sourceDoubleCombines, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "position");
            },
          ])
        : absent),
    "sourceExactHouseTombPositions": ((truth(get($exactHouseTombCombines, "length")) || truth($timeKnown))
        ? invoke($exactHouseTombCombines, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "position");
            },
          ])
        : absent),
    "sourceDoubleWeakPunishmentPositions":
        ((truth(get($doubleWeakPunishmentCombines, "length")) || truth($allWitnessPositionsKnown))
        ? invoke($doubleWeakPunishmentCombines, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "position");
            },
          ])
        : absent),
    "luckStatus": get($luck, "status"),
    "luckPillar": (truth((get($luck, "status") == "confirmed")) ? get($luck, "pillar") : absent),
    "natalGengShenPositions": invoke($knownPositions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($natal, keyOf($p)) == "庚申");
      },
    ]),
    "luckGengShen": (truth((get($luck, "status") == "confirmed"))
        ? (get($luck, "pillar") == "庚申")
        : (truth((get($luck, "status") == "before_luck")) ? false : absent)),
    "exposedMetal": $exposedMetal,
    "exposedGui": $exposedGui,
    "hiddenGui": $hiddenGui,
    "metalPresent": $metalPresent,
    "guiPresent": $guiPresent,
    "witnessBranch": $witnessBranch,
    "metalGroups": invoke(
      invoke($witnessGroups, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return (get($group, "values") == "巳酉丑");
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return <String, dynamic>{
            "kind": get($group, "kind"),
            "branches": get($group, "values"),
            "byBranch": get($group, "byBranch"),
          };
        },
      ],
    ),
    ...fields(
      ((truth((get(get($natal, "day"), keyOf(0)) == "甲")) && truth((get($yearPillar, keyOf(0)) == "戊")))
          ? callFn(v91_bazi_annual_relations_smthJiaWuRescue, <dynamic>[
              $natal,
              $witnessPillars,
              $hiddenGui,
              $allWitnessPositionsKnown,
              $interactions,
              $witnessGroups,
            ])
          : <String, dynamic>{}),
    ),
    "sourceRelations": get($interactions, "pairs"),
    "geometryOnly": true,
    "rescueEffective": absent,
    "stemTransformation": absent,
  };
  return absent;
}
