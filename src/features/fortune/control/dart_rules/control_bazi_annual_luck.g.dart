// GENERATED from src/features/fortune/control/bazi-annual-luck.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v74_bazi_annual_luck_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v74_bazi_annual_luck_branches = "子丑寅卯辰巳午未申酉戌亥";
dynamic v74_bazi_annual_luck_sourceStemBirthBranches = "亥午寅酉寅酉巳子申卯";
dynamic v74_bazi_annual_luck_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v74_bazi_annual_luck_baziAnnualLuckPolicy = <String, dynamic>{
  "profile": "smth-annual-luck-atomic-v1",
  "selection": "archived-table-recomputed-sect2-v1",
  "calendar": "beijing-li-chun-year-and-exact-confirmed-luck-transition",
  "blade": "volume3-lu-next-branch-year-and-day-bases-kept-separate",
  "stemExceptions": "volume2-stem-exceptions-volume5-one-killer-and-volume10-branch-wealth-v1",
  "officerControls": "smth-volume-two-officer-control-positions-v1",
  "wealthReview": "smth-volume-two-luck-wealth-roots-and-contacts-v1",
  "taiSui": "smth-volume2-tai-sui-participants-v7",
  "foundation": "smth-volume2-natal-foundation-luck-v6",
  "outcome": "no-strength-usefulness-rescue-or-branch-priority-inference",
};
dynamic v74_bazi_annual_luck_validPillar(dynamic self, List argv) {
  dynamic $value = arg(argv, 0);
  return both(
    both(
      both(
        both((kindOf($value) == "string"), () => (get($value, "length") == 2)),
        () => invoke(v74_bazi_annual_luck_stems, "includes", <dynamic>[get($value, keyOf(0))]),
      ),
      () => invoke(v74_bazi_annual_luck_branches, "includes", <dynamic>[get($value, keyOf(1))]),
    ),
    () =>
        (remainder(invoke(v74_bazi_annual_luck_stems, "indexOf", <dynamic>[get($value, keyOf(0))]), 2) ==
        remainder(invoke(v74_bazi_annual_luck_branches, "indexOf", <dynamic>[get($value, keyOf(1))]), 2)),
  );
  return absent;
}

dynamic v74_bazi_annual_luck_smthStemGrowthBranches(dynamic self, List argv) {
  dynamic $stem = arg(argv, 0);
  dynamic $index = invoke(v74_bazi_annual_luck_stems, "indexOf", <dynamic>[$stem]);
  if ((truth((get($stem, "length") != 1)) || truth(relation($index, "<", 0)))) {
    throw construct(errorFn, <dynamic>["Invalid source stem"]);
  }
  dynamic $birth = get(v74_bazi_annual_luck_sourceStemBirthBranches, keyOf($index));
  dynamic $forward = (remainder($index, 2) == 0);
  return <String, dynamic>{
    "birth": $birth,
    "peak": get(
      v74_bazi_annual_luck_branches,
      keyOf(
        remainder(
          plus(invoke(v74_bazi_annual_luck_branches, "indexOf", <dynamic>[$birth]), (truth($forward) ? 4 : 8)),
          12,
        ),
      ),
    ),
  };
  return absent;
}

dynamic v74_bazi_annual_luck_wealth = (dynamic self, List argv) {
  dynamic $god = arg(argv, 0);
  return either(($god == "正财"), () => ($god == "偏财"));
};
dynamic v74_bazi_annual_luck_wealthOfficerSeal = <dynamic>["正财", "偏财", "正官", "正印", "偏印"];
dynamic v74_bazi_annual_luck_control = <dynamic>["前克后", "后克前"];
dynamic v74_bazi_annual_luck_branchContention = <dynamic>["六冲", "相刑", "六破", "六害"];
dynamic v74_bazi_annual_luck_contention = <dynamic>["天干四冲", ...valuesOf(v74_bazi_annual_luck_branchContention)];
dynamic v74_bazi_annual_luck_jiaBladeHeads = <String, dynamic>{"己卯": "财", "辛卯": "鬼"};
dynamic v74_bazi_annual_luck_jiaBladeTruePillars = <String, dynamic>{
  "sanming": <dynamic>["乙卯", "丁卯"],
  "jingji": <dynamic>["丁卯"],
};
dynamic v74_bazi_annual_luck_jingjiTrueBladeStems = <String, dynamic>{
  "甲": "丁",
  "乙": "庚",
  "丙": "甲",
  "丁": "丁",
  "戊": "戊",
  "己": "辛",
  "庚": "乙",
  "辛": "戊",
  "壬": "壬",
  "癸": "乙",
};
dynamic v74_bazi_annual_luck_repeatYearStemGenerationPatterns = <String, dynamic>{
  "前生后/前生后": "both-feed-year",
  "后生前/后生前": "year-feeds-both",
  "前生后/后生前": "day-feeds-year-feeds-luck",
  "后生前/前生后": "luck-feeds-year-feeds-day",
};
dynamic v74_bazi_annual_luck_smthCoincidentBlades(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $pillar = arg(argv, 1);
  return invoke(
    <dynamic>["year", "day"],
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $basis = arg(argv, 0);
        dynamic $stem = get(get($natal, keyOf($basis)), keyOf(0));
        final temp1 = callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$stem]);
        dynamic $luBranch = get(temp1, "luBranch");
        dynamic $bladeBranch = get(temp1, "bladeBranch");
        if (truth((get($pillar, keyOf(1)) != $bladeBranch))) {
          return <dynamic>[];
        }
        dynamic $jiaType = (truth(($stem == "甲"))
            ? (truth(invoke(get(v74_bazi_annual_luck_jiaBladeTruePillars, "sanming"), "includes", <dynamic>[$pillar]))
                  ? "true_blade"
                  : "secondary_blade")
            : absent);
        dynamic $jiaHead = (truth(($stem == "甲")) ? get(v74_bazi_annual_luck_jiaBladeHeads, keyOf($pillar)) : absent);
        dynamic $ziPingDayBlade = (truth(($basis == "day")) ? invoke("甲丙戊庚壬", "includes", <dynamic>[$stem]) : absent);
        return <dynamic>[
          <String, dynamic>{
            "basis": $basis,
            "stem": $stem,
            "luBranch": $luBranch,
            "bladeBranch": $bladeBranch,
            "jiaType": $jiaType,
            "jiaHead": $jiaHead,
            "ziPingDayBlade": $ziPingDayBlade,
          },
        ];
        return absent;
      },
    ],
  );
  return absent;
}

dynamic v74_bazi_annual_luck_smthCoincidentBladeReview(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $annual = arg(argv, 1);
  dynamic $blade = arg(argv, 2);
  dynamic $columns = invoke(v74_bazi_annual_luck_layers, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return <String, dynamic>{"position": $position, "pillar": get($natal, keyOf($position))};
    },
  ]);
  dynamic $natalBladeHolders = invoke($columns, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "pillar"), keyOf(1)) == get($blade, "bladeBranch"));
    },
  ]);
  dynamic $natalLuHolders = invoke($columns, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(get($row, "pillar"), keyOf(1)) == get($blade, "luBranch"));
    },
  ]);
  dynamic $exposed = invoke(
    invoke($columns, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        final temp2 = arg(argv, 0);
        dynamic $position = get(temp2, "position");
        dynamic $pillar = get(temp2, "pillar");
        return callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>[$position, $pillar, get($blade, "stem")]);
      },
    ]),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "placement") == "stem");
      },
    ],
  );
  dynamic $seals = invoke($exposed, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "god") == "正印"), () => (get($row, "god") == "偏印"));
    },
  ]);
  dynamic $officerSealLinks = invoke(
    invoke($exposed, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "god") == "正官");
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $officer = arg(argv, 0);
        return invoke(
          invoke($seals, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $seal = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($officer, "stem"), get($seal, "stem")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $seal = arg(argv, 0);
              return <String, dynamic>{"officer": $officer, "seal": $seal};
            },
          ],
        );
      },
    ],
  );
  dynamic $jiaYearSources = ((truth((get($blade, "basis") == "year")) && truth((get($blade, "stem") == "甲")))
      ? invoke(invoke(objectClass, "entries", <dynamic>[v74_bazi_annual_luck_jiaBladeTruePillars]), "map", <dynamic>[
          (dynamic self, List argv) {
            final temp3 = valuesOf(arg(argv, 0)).toList();
            dynamic $edition = arg(temp3, 0);
            dynamic $truePillars = arg(temp3, 1);
            return <String, dynamic>{
              "edition": $edition,
              "annualTrue": invoke($truePillars, "includes", <dynamic>[$annual]),
              "natalTrueHolders": invoke($natalBladeHolders, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke($truePillars, "includes", <dynamic>[get($row, "pillar")]);
                },
              ]),
            };
          },
        ])
      : absent);
  dynamic $jingjiYearBlade = ((truth((get($blade, "basis") == "year")) && truth((get($blade, "stem") != "甲")))
      ? <String, dynamic>{
          "truePillar": plus(
            get(v74_bazi_annual_luck_jingjiTrueBladeStems, keyOf(get($blade, "stem"))),
            get($blade, "bladeBranch"),
          ),
          "annualTrue":
              (get($annual, keyOf(0)) == get(v74_bazi_annual_luck_jingjiTrueBladeStems, keyOf(get($blade, "stem")))),
          "natalTrueHolders": invoke($natalBladeHolders, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get(get($row, "pillar"), keyOf(0)) ==
                  get(v74_bazi_annual_luck_jingjiTrueBladeStems, keyOf(get($blade, "stem"))));
            },
          ]),
        }
      : absent);
  dynamic $repeatedWithLu = both(
    relation(get($natalBladeHolders, "length"), ">", 0),
    () => relation(get($natalLuHolders, "length"), ">", 0),
  );
  return <String, dynamic>{
    "basis": get($blade, "basis"),
    "stem": get($blade, "stem"),
    "natalBladeHolders": $natalBladeHolders,
    "natalLuHolders": $natalLuHolders,
    "repeatedWithLu": $repeatedWithLu,
    "officerSealLinks": $officerSealLinks,
    "repeatedWithLuAndOfficerSeal": both($repeatedWithLu, () => relation(get($officerSealLinks, "length"), ">", 0)),
    "jiaYearSources": $jiaYearSources,
    "jingjiYearBlade": $jingjiYearBlade,
  };
  return absent;
}

dynamic v74_bazi_annual_luck_naYinRestrictedBirths = <String, dynamic>{
  "土": "庚申",
  "水": "戊申",
  "火": "甲寅",
  "金": "乙巳",
  "木": "辛亥",
};
dynamic v74_bazi_annual_luck_smthHorseExchangeNaYin(dynamic self, List argv) {
  dynamic $yearPillar = arg(argv, 0);
  dynamic $luckPillar = arg(argv, 1);
  dynamic $atOpposite = (dynamic self, List argv) {
    dynamic $pillar = arg(argv, 0);
    dynamic $oppositePillar = arg(argv, 1);
    dynamic $naYin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$pillar]), "naYin");
    if (!truth($naYin)) {
      return absent;
    }
    dynamic $element = invoke($naYin, "slice", <dynamic>[(-1)]);
    dynamic $phase = callFn(v33_bazi_calculation_smthNaYinPhase, <dynamic>[$element, get($oppositePillar, keyOf(1))]);
    if (!truth($phase)) {
      return absent;
    }
    return <String, dynamic>{
      "naYin": $naYin,
      "element": $element,
      "oppositePillar": $oppositePillar,
      "phase": $phase,
      "restrictedBirth": both(
        ($phase == "长生"),
        () => (get(v74_bazi_annual_luck_naYinRestrictedBirths, keyOf($element)) == $oppositePillar),
      ),
    };
    return absent;
  };
  dynamic $annual = callFn($atOpposite, <dynamic>[$yearPillar, $luckPillar]);
  dynamic $luck = callFn($atOpposite, <dynamic>[$luckPillar, $yearPillar]);
  if ((!truth($annual) || !truth($luck))) {
    return absent;
  }
  dynamic $growthPositions = invoke(
    invoke(
      <dynamic>[
        <dynamic>["annual", $annual],
        <dynamic>["luck", $luck],
      ],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          final temp5 = valuesOf(arg(argv, 0)).toList();
          dynamic $row = arg(temp5, 1);
          return both(
            (!truth(get($row, "restrictedBirth"))),
            () => invoke(<dynamic>["长生", "临官", "帝旺"], "includes", <dynamic>[get($row, "phase")]),
          );
        },
      ],
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp4 = valuesOf(arg(argv, 0)).toList();
        dynamic $position = arg(temp4, 0);
        return $position;
      },
    ],
  );
  return <String, dynamic>{
    "annual": $annual,
    "luck": $luck,
    "relation": callFn(v33_bazi_calculation_baziElementRelation, <dynamic>[
      get($annual, "element"),
      get($luck, "element"),
    ]),
    "growthPositions": $growthPositions,
  };
  return absent;
}

dynamic v74_bazi_annual_luck_smthTaiSuiExchanges(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $yearPillar = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $annualBranch = get($yearPillar, keyOf(1));
  dynamic $luckBranch = get($luckPillar, keyOf(1));
  dynamic $exchange = (dynamic self, List argv) {
    dynamic $annualTarget = arg(argv, 0);
    dynamic $luckTarget = arg(argv, 1);
    dynamic $luckAtAnnualTarget = ($luckBranch == $annualTarget);
    dynamic $annualAtLuckTarget = ($annualBranch == $luckTarget);
    return <String, dynamic>{
      "annualTarget": $annualTarget,
      "luckTarget": $luckTarget,
      "luckAtAnnualTarget": $luckAtAnnualTarget,
      "annualAtLuckTarget": $annualAtLuckTarget,
      "mutual": both(both(($annualBranch != $luckBranch), () => $luckAtAnnualTarget), () => $annualAtLuckTarget),
    };
    return absent;
  };
  dynamic $lu = callFn($exchange, <dynamic>[
    get(callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[get($yearPillar, keyOf(0))]), "luBranch"),
    get(callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[get($luckPillar, keyOf(0))]), "luBranch"),
  ]);
  dynamic $horse = callFn($exchange, <dynamic>[
    callFn(v33_bazi_calculation_smthHorseBranch, <dynamic>[$annualBranch]),
    callFn(v33_bazi_calculation_smthHorseBranch, <dynamic>[$luckBranch]),
  ]);
  dynamic $nobleSeason = (truth(get($natal, "utc"))
      ? maybeGet(
          callFn(v75_bazi_school_exam_schoolExamNobleSeason, <dynamic>[
            invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
          ]),
          "season",
        )
      : absent);
  dynamic $nobles = both(
    $nobleSeason,
    () => invoke(
      <dynamic>["year", "day"],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $basis = arg(argv, 0);
          dynamic $stem = get(get($natal, keyOf($basis)), keyOf(0));
          final temp6 = callFn(v75_bazi_school_exam_smthTianyiBranches, <dynamic>[$stem, $nobleSeason]);
          dynamic $branch = get(temp6, "chosenNobleBranch");
          dynamic $positions = invoke(
            invoke(
              <dynamic>[
                <String, dynamic>{"position": "annual", "branch": $annualBranch},
                <String, dynamic>{"position": "luck", "branch": $luckBranch},
              ],
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "branch") == $branch);
                },
              ],
            ),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "position");
              },
            ],
          );
          return <String, dynamic>{"basis": $basis, "stem": $stem, "branch": $branch, "positions": $positions};
          return absent;
        },
      ],
    ),
  );
  dynamic $moving = <dynamic>[
    <String, dynamic>{"id": "annual", "pillar": $yearPillar},
    <String, dynamic>{"id": "luck", "pillar": $luckPillar},
  ];
  dynamic $seated = invoke($moving, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (truth((get($row, "id") == "annual"))
          ? get($horse, "annualAtLuckTarget")
          : get($horse, "luckAtAnnualTarget"));
    },
  ]);
  dynamic $natalColumns = invoke(v74_bazi_annual_luck_layers, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $basis = arg(argv, 0);
      return (truth(get($natal, keyOf($basis)))
          ? <dynamic>[
              <String, dynamic>{"id": plus("natal:", $basis), "pillar": get($natal, keyOf($basis))},
            ]
          : <dynamic>[]);
    },
  ]);
  dynamic $pairs = (truth(get($seated, "length"))
      ? get(
          callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
            <dynamic>[...valuesOf($natalColumns), ...valuesOf($moving)],
          ]),
          "pairs",
        )
      : <dynamic>[]);
  dynamic $seats = invoke($seated, "map", <dynamic>[
    (dynamic self, List argv) {
      final temp7 = arg(argv, 0);
      dynamic $position = get(temp7, "id");
      dynamic $pillar = get(temp7, "pillar");
      return <String, dynamic>{
        ...fields(
          callFn(v76_bazi_smth_horse_smthHorseSeatReview, <dynamic>[
            $natal,
            <String, dynamic>{"position": $position, "pillar": $pillar},
            $pairs,
          ]),
        ),
        "luBases": invoke(
          <dynamic>["year", "day"],
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $basis = arg(argv, 0);
              return (get(
                    callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[get(get($natal, keyOf($basis)), keyOf(0))]),
                    "luBranch",
                  ) ==
                  get($pillar, keyOf(1)));
            },
          ],
        ),
        "nobleBases": maybeInvoke(
          maybeInvoke($nobles, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(get($row, "positions"), "includes", <dynamic>[$position]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "basis");
            },
          ],
        ),
      };
    },
  ]);
  return <String, dynamic>{
    "lu": $lu,
    "horse": <String, dynamic>{
      ...fields($horse),
      "naYin": (truth(get($horse, "mutual"))
          ? callFn(v74_bazi_annual_luck_smthHorseExchangeNaYin, <dynamic>[$yearPillar, $luckPillar])
          : absent),
    },
    "nobleSeason": $nobleSeason,
    "nobles": $nobles,
    "horseSeats": $seats,
  };
  return absent;
}

dynamic v74_bazi_annual_luck_baziSmthTaiSuiContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $yearPillar = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $coincidentBlades = (truth(($yearPillar == $luckPillar))
      ? callFn(v74_bazi_annual_luck_smthCoincidentBlades, <dynamic>[$natal, $yearPillar])
      : absent);
  dynamic $fullNatal = ((truth(get($natal, "month")) && truth(get($natal, "hour")))
      ? <String, dynamic>{
          "year": get($natal, "year"),
          "month": get($natal, "month"),
          "day": get($natal, "day"),
          "hour": get($natal, "hour"),
        }
      : absent);
  dynamic $coincidentBladeReview = both(
    $fullNatal,
    () => maybeInvoke($coincidentBlades, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $blade = arg(argv, 0);
        return callFn(v74_bazi_annual_luck_smthCoincidentBladeReview, <dynamic>[$fullNatal, $yearPillar, $blade]);
      },
    ]),
  );
  dynamic $coincidentRoles = (truth(($yearPillar == $luckPillar))
      ? invoke(
          callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>[
            "annual",
            $yearPillar,
            get(get($natal, "day"), keyOf(0)),
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              final temp8 = arg(argv, 0);
              dynamic $stem = get(temp8, "stem");
              dynamic $god = get(temp8, "god");
              dynamic $placement = get(temp8, "placement");
              if (!truth($god)) {
                return <dynamic>[];
              }
              dynamic $kind = (truth(($god == "七杀"))
                  ? "七杀"
                  : (truth(invoke(v74_bazi_annual_luck_wealthOfficerSeal, "includes", <dynamic>[$god]))
                        ? "财官印"
                        : absent));
              return (truth($kind)
                  ? <dynamic>[
                      <String, dynamic>{"stem": $stem, "god": $god, "placement": $placement, "kind": $kind},
                    ]
                  : <dynamic>[]);
              return absent;
            },
          ],
        )
      : absent);
  dynamic $visibleCoincidentRole = maybeInvoke($coincidentRoles, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "placement") == "stem");
    },
  ]);
  dynamic $coincidentSharedBasisRole =
      ((((truth($visibleCoincidentRole) &&
                  truth((get(get($natal, "year"), keyOf(0)) == get(get($natal, "day"), keyOf(0))))) &&
              !truth(maybeGet($coincidentBlades, "length"))) &&
          truth(
            maybeInvoke($coincidentRoles, "every", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "kind") == get($visibleCoincidentRole, "kind"));
              },
            ]),
          ))
      ? get($visibleCoincidentRole, "kind")
      : absent);
  dynamic $participants = <dynamic>[
    <String, dynamic>{"id": "day", "pillar": get($natal, "day")},
    <String, dynamic>{"id": "luck", "pillar": $luckPillar},
  ];
  dynamic $repeated = (truth(($yearPillar == get($natal, "year")))
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          <dynamic>[
            ...valuesOf($participants),
            <String, dynamic>{"id": "annual", "pillar": $yearPillar},
          ],
        ])
      : absent);
  dynamic $repeatYearContacts = both(
    $repeated,
    () => invoke($participants, "map", <dynamic>[
      (dynamic self, List argv) {
        final temp9 = arg(argv, 0);
        dynamic $position = get(temp9, "id");
        dynamic $pillar = get(temp9, "pillar");
        dynamic $relations = invoke(get($repeated, "elemental"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "from") == $position), () => (get($row, "to") == "annual"));
          },
        ]);
        dynamic $contacts = invoke(get($repeated, "pairs"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get(get($row, "members"), keyOf(0)) == $position),
              () => (get(get($row, "members"), keyOf(1)) == "annual"),
            );
          },
        ]);
        return <String, dynamic>{
          "position": $position,
          "pillar": $pillar,
          "stemRelation": maybeGet(
            invoke($relations, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "part") == "stem");
              },
            ]),
            "kind",
          ),
          "branchRelation": maybeGet(
            invoke($relations, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "part") == "branch");
              },
            ]),
            "kind",
          ),
          "contacts": invoke($contacts, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "kind");
            },
          ]),
        };
        return absent;
      },
    ]),
  );
  dynamic $repeatYearPunishments = maybeInvoke(maybeGet($repeated, "groups"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "三刑");
    },
  ]);
  dynamic $repeatYearComparedPositions = maybeInvoke(
    maybeInvoke($repeatYearContacts, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(get($row, "stemRelation"), () => get($row, "branchRelation"));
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
  dynamic $compared = (truth((maybeGet($repeatYearComparedPositions, "length") == 2)) ? $repeatYearContacts : absent);
  dynamic $contentious = maybeInvoke($compared, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either(
        either(
          invoke(v74_bazi_annual_luck_control, "includes", <dynamic>[fallback(get($row, "stemRelation"), () => "")]),
          () => invoke(v74_bazi_annual_luck_control, "includes", <dynamic>[
            fallback(get($row, "branchRelation"), () => ""),
          ]),
        ),
        () => invoke(get($row, "contacts"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $contact = arg(argv, 0);
            return invoke(v74_bazi_annual_luck_contention, "includes", <dynamic>[$contact]);
          },
        ]),
      );
    },
  ]);
  dynamic $repeatYearContentionPositions = maybeInvoke($contentious, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "position");
    },
  ]);
  dynamic $repeatYearCombinationContentionPositions = maybeInvoke(
    maybeInvoke($contentious, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return either(
          invoke(get($row, "contacts"), "includes", <dynamic>["六合"]),
          () => invoke(get($row, "contacts"), "includes", <dynamic>["天干五合"]),
        );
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
  dynamic $repeatYearFullPillarCombinations = maybeInvoke($compared, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        invoke(get($row, "contacts"), "includes", <dynamic>["天干五合"]),
        () => invoke(get($row, "contacts"), "includes", <dynamic>["六合"]),
      );
    },
  ]);
  dynamic $day = maybeInvoke($compared, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") == "day");
    },
  ]);
  dynamic $luck = maybeInvoke($compared, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") == "luck");
    },
  ]);
  dynamic $repeatYearVerifiedLuckPillarCombination = ((truth($day) && truth($luck))
      ? both(
          both(
            both(
              both(
                both(
                  both(
                    (maybeInvoke($repeatYearFullPillarCombinations, "includes", <dynamic>[$luck]) == true),
                    () => (get($day, "stemRelation") == get($day, "branchRelation")),
                  ),
                  () => invoke(
                    <dynamic>["前生后", "后生前"],
                    "includes",
                    <dynamic>[fallback(get($day, "stemRelation"), () => "")],
                  ),
                ),
                () => (!truth(maybeInvoke($repeatYearContentionPositions, "includes", <dynamic>["day"]))),
              ),
              () => (!truth(
                invoke(v74_bazi_annual_luck_control, "includes", <dynamic>[
                  fallback(get($luck, "branchRelation"), () => ""),
                ]),
              )),
            ),
            () => (!truth(
              invoke(get($luck, "contacts"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $contact = arg(argv, 0);
                  return invoke(v74_bazi_annual_luck_contention, "includes", <dynamic>[$contact]);
                },
              ]),
            )),
          ),
          () => (maybeGet($repeatYearPunishments, "length") == 0),
        )
      : absent);
  dynamic $repeatYearStemGeneration = ((truth($day) && truth($luck))
      ? fallback(
          get(
            v74_bazi_annual_luck_repeatYearStemGenerationPatterns,
            keyOf(["", textOf(get($day, "stemRelation")), "/", textOf(get($luck, "stemRelation")), ""].join()),
          ),
          () => "not-both-generating",
        )
      : absent);
  dynamic $directedControls = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return invoke(
      <dynamic>["stem", "branch"],
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $part = arg(argv, 0);
          dynamic $relation = (truth(($part == "stem")) ? get($row, "stemRelation") : get($row, "branchRelation"));
          if (truth(($relation == "前克后"))) {
            return <dynamic>[
              <String, dynamic>{"part": $part, "source": get($row, "position")},
            ];
          }
          if (truth(($relation == "后克前"))) {
            return <dynamic>[
              <String, dynamic>{"part": $part, "source": "annual"},
            ];
          }
          return <dynamic>[];
          return absent;
        },
      ],
    );
  };
  dynamic $repeatYearLuckClashControls = (truth(maybeInvoke(maybeGet($luck, "contacts"), "includes", <dynamic>["六冲"]))
      ? callFn($directedControls, <dynamic>[$luck])
      : absent);
  dynamic $repeatYearCompoundContention = maybeInvoke($compared, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $frictions = invoke(get($row, "contacts"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $contact = arg(argv, 0);
          return invoke(v74_bazi_annual_luck_branchContention, "includes", <dynamic>[$contact]);
        },
      ]);
      dynamic $controls = callFn($directedControls, <dynamic>[$row]);
      return ((truth(get($frictions, "length")) && truth(get($controls, "length")))
          ? <dynamic>[
              <String, dynamic>{
                "position": get($row, "position"),
                "pillar": get($row, "pillar"),
                "frictions": $frictions,
                "controls": $controls,
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $repeatYearMutualContentionAt = maybeInvoke(
    maybeInvoke($repeatYearCompoundContention, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          invoke(get($row, "controls"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $control = arg(argv, 0);
              return (get($control, "source") == "annual");
            },
          ]),
          () => invoke(get($row, "controls"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $control = arg(argv, 0);
              return (get($control, "source") == get($row, "position"));
            },
          ]),
        );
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
  dynamic $isDoubleClash = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return both(
      maybeInvoke(maybeGet($row, "contacts"), "includes", <dynamic>["天干四冲"]),
      () => invoke(get($row, "contacts"), "includes", <dynamic>["六冲"]),
    );
  };
  dynamic $repeatYearNatalLuckStrikeWitness =
      ((((truth($fullNatal) && truth($luck)) && truth((get($luck, "pillar") == get($fullNatal, "hour")))) &&
          truth(callFn($isDoubleClash, <dynamic>[$luck])))
      ? <String, dynamic>{
          "natalYear": get($fullNatal, "year"),
          "natalHour": get($fullNatal, "hour"),
          "luck": get($luck, "pillar"),
          "contacts": get($luck, "contacts"),
        }
      : absent);
  dynamic $repeatYearNatalRepeatedStrikeAt = both(
    $compared,
    () => <dynamic>[
      ...valuesOf((truth(callFn($isDoubleClash, <dynamic>[$day])) ? <dynamic>["day"] : <dynamic>[])),
      ...valuesOf((truth($repeatYearNatalLuckStrikeWitness) ? <dynamic>["luck"] : <dynamic>[])),
    ],
  );
  dynamic $repeatYearUnqualifiedMutualContentionAt = maybeInvoke($repeatYearMutualContentionAt, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return (!truth(maybeInvoke($repeatYearNatalRepeatedStrikeAt, "includes", <dynamic>[$position])));
    },
  ]);
  dynamic $uncontentiousGeneration = ((truth($day) && truth($luck))
      ? both(
          both((maybeGet($contentious, "length") == 0), () => (maybeGet($repeatYearPunishments, "length") == 0)),
          () => ($repeatYearStemGeneration != "not-both-generating"),
        )
      : absent);
  dynamic $repeatYearCompatibleCandidate = (truth(($uncontentiousGeneration == absent))
      ? absent
      : both($uncontentiousGeneration, () => (maybeGet($luck, "stemRelation") == maybeGet($luck, "branchRelation"))));
  dynamic $repeatYearCombinationCandidate = (truth(($uncontentiousGeneration == absent))
      ? absent
      : both(
          $uncontentiousGeneration,
          () => (maybeInvoke(maybeGet($luck, "contacts"), "includes", <dynamic>["六合"]) == true),
        ));
  dynamic $repeatYearExchanges = (truth($repeated)
      ? callFn(v74_bazi_annual_luck_smthTaiSuiExchanges, <dynamic>[$natal, $yearPillar, $luckPillar])
      : absent);
  dynamic $repeatYearMutualLuCandidate = both(
    both(
      both($compared, () => (maybeGet(maybeGet($repeatYearExchanges, "lu"), "mutual") == true)),
      () => (maybeGet($contentious, "length") == 0),
    ),
    () => (maybeGet($repeatYearPunishments, "length") == 0),
  );
  dynamic $repeatYearVerifiedNobleLuHorsePositions =
      ((truth($fullNatal) && truth(maybeGet($repeatYearExchanges, "nobleSeason")))
      ? invoke(
          invoke(get($repeatYearExchanges, "horseSeats"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $seat = arg(argv, 0);
              return both(
                both(
                  both(
                    both(get(get($seat, "luBases"), "length"), () => maybeGet(get($seat, "nobleBases"), "length")),
                    () => (!truth(get(get($seat, "voidSources"), "length"))),
                  ),
                  () => (!truth(get($seat, "progressRestriction"))),
                ),
                () => (!truth(get(get($seat, "breakContacts"), "length"))),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $seat = arg(argv, 0);
              return get($seat, "position");
            },
          ],
        )
      : absent);
  return <String, dynamic>{
    "taiSuiProfile": get(v74_bazi_annual_luck_baziAnnualLuckPolicy, "taiSui"),
    "coincidentRoles": $coincidentRoles,
    "coincidentSharedBasisRole": $coincidentSharedBasisRole,
    "coincidentRoleGroups": both(
      $coincidentRoles,
      () => <dynamic>[
        ...valuesOf(
          construct(setFn, <dynamic>[
            invoke($coincidentRoles, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "kind");
              },
            ]),
          ]),
        ),
      ],
    ),
    "coincidentBlades": $coincidentBlades,
    "coincidentBladeBases": maybeInvoke($coincidentBlades, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "basis");
      },
    ]),
    "coincidentBladeReview": $coincidentBladeReview,
    "repeatYearContacts": $repeatYearContacts,
    "repeatYearComparedPositions": $repeatYearComparedPositions,
    "repeatYearContentionPositions": $repeatYearContentionPositions,
    "repeatYearCompatibleCandidate": $repeatYearCompatibleCandidate,
    "repeatYearCombinationCandidate": $repeatYearCombinationCandidate,
    "repeatYearCombinationContentionPositions": $repeatYearCombinationContentionPositions,
    "repeatYearFullPillarCombinations": $repeatYearFullPillarCombinations,
    "repeatYearVerifiedLuckPillarCombination": $repeatYearVerifiedLuckPillarCombination,
    "repeatYearPunishments": $repeatYearPunishments,
    "repeatYearStemGeneration": $repeatYearStemGeneration,
    "repeatYearLuckClashControls": $repeatYearLuckClashControls,
    "repeatYearCompoundContention": $repeatYearCompoundContention,
    "repeatYearMutualContentionAt": $repeatYearMutualContentionAt,
    "repeatYearNatalRepeatedStrikeAt": $repeatYearNatalRepeatedStrikeAt,
    "repeatYearNatalLuckStrikeWitness": $repeatYearNatalLuckStrikeWitness,
    "repeatYearUnqualifiedMutualContentionAt": $repeatYearUnqualifiedMutualContentionAt,
    "repeatYearExchanges": $repeatYearExchanges,
    "repeatYearMutualLuCandidate": $repeatYearMutualLuCandidate,
    "repeatYearVerifiedNobleLuHorsePositions": $repeatYearVerifiedNobleLuHorsePositions,
  };
  return absent;
}

dynamic v74_bazi_annual_luck_seasonalPowers = <dynamic>[
  <String, dynamic>{"months": "寅卯辰", "order": "木火水金土"},
  <String, dynamic>{"months": "巳午", "order": "火土木水金"},
  <String, dynamic>{"months": "未", "order": "土金火木水"},
  <String, dynamic>{"months": "申酉戌", "order": "金水土火木"},
  <String, dynamic>{"months": "亥子丑", "order": "水木金土火"},
];
dynamic v74_bazi_annual_luck_smthSeasonalPowers(dynamic self, List argv) {
  dynamic $monthBranch = arg(argv, 0);
  dynamic $order = fallback(
    maybeGet(
      invoke(v74_bazi_annual_luck_seasonalPowers, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke(get($row, "months"), "includes", <dynamic>[$monthBranch]);
        },
      ]),
      "order",
    ),
    () => "",
  );
  return invoke(
    <dynamic>[...valuesOf($order)],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $element = arg(argv, 0);
        dynamic $index = arg(argv, 1);
        return <String, dynamic>{"element": $element, "power": get("旺相休囚死", keyOf($index))};
      },
    ],
  );
  return absent;
}

dynamic v74_bazi_annual_luck_majorLuckDirections = <dynamic>[
  <String, dynamic>{"element": "木", "direction": "东", "branches": "寅卯辰"},
  <String, dynamic>{"element": "火", "direction": "南", "branches": "巳午未"},
  <String, dynamic>{"element": "金", "direction": "西", "branches": "申酉戌"},
  <String, dynamic>{"element": "水", "direction": "北", "branches": "亥子丑"},
];
dynamic v74_bazi_annual_luck_southwest = <String, dynamic>{"element": "土", "direction": "西南", "branches": "未申"};
dynamic v74_bazi_annual_luck_smthLuckYangBranches = "子丑寅卯辰巳";
dynamic v74_bazi_annual_luck_smthMajorLuckPolarity(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $luckPillar = arg(argv, 1);
  if ((!truth(callFn(v74_bazi_annual_luck_validPillar, <dynamic>[$luckPillar])) ||
      !truth(
        invoke(v74_bazi_annual_luck_layers, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return callFn(v74_bazi_annual_luck_validPillar, <dynamic>[get($natal, keyOf($position))]);
          },
        ]),
      ))) {
    return absent;
  }
  dynamic $yangPositions = invoke(v74_bazi_annual_luck_layers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return invoke(v74_bazi_annual_luck_smthLuckYangBranches, "includes", <dynamic>[
        get(get($natal, keyOf($position)), keyOf(1)),
      ]);
    },
  ]);
  dynamic $yinPositions = invoke(v74_bazi_annual_luck_layers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return (!truth(invoke($yangPositions, "includes", <dynamic>[$position])));
    },
  ]);
  dynamic $luckBranch = get($luckPillar, keyOf(1));
  dynamic $luckHalf = (truth(invoke(v74_bazi_annual_luck_smthLuckYangBranches, "includes", <dynamic>[$luckBranch]))
      ? "yang"
      : "yin");
  dynamic $natalMajority = (truth((get($yangPositions, "length") == get($yinPositions, "length")))
      ? "even"
      : (truth(relation(get($yangPositions, "length"), ">", get($yinPositions, "length"))) ? "yang" : "yin"));
  dynamic $condition = (truth(($natalMajority == "even"))
      ? "even"
      : (truth(($natalMajority == $luckHalf))
            ? "same-half"
            : (truth(($luckHalf == "yang")) ? "yin-into-yang" : "yang-into-yin")));
  return <String, dynamic>{
    "yangPositions": $yangPositions,
    "yinPositions": $yinPositions,
    "luckBranch": $luckBranch,
    "luckHalf": $luckHalf,
    "natalMajority": $natalMajority,
    "condition": $condition,
  };
  return absent;
}

dynamic v74_bazi_annual_luck_smthMajorLuckNaYin(dynamic self, List argv) {
  dynamic $yearPillar = arg(argv, 0);
  dynamic $luckPillar = arg(argv, 1);
  dynamic $yearNaYin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$yearPillar]), "naYin");
  final temp10 = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar]);
  dynamic $luckNaYin = get(temp10, "naYin");
  dynamic $luckBranch = get(temp10, "branch");
  if ((!truth($yearNaYin) || !truth($luckNaYin))) {
    return absent;
  }
  dynamic $yearElement = invoke($yearNaYin, "slice", <dynamic>[(-1)]);
  dynamic $luckElement = invoke($luckNaYin, "slice", <dynamic>[(-1)]);
  dynamic $cardinal = invoke(v74_bazi_annual_luck_majorLuckDirections, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "branches"), "includes", <dynamic>[$luckBranch]);
    },
  ]);
  dynamic $expected = (truth(($yearElement == "土"))
      ? v74_bazi_annual_luck_southwest
      : invoke(v74_bazi_annual_luck_majorLuckDirections, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "element") == $yearElement);
          },
        ]));
  if ((!truth($cardinal) || !truth($expected))) {
    return absent;
  }
  return <String, dynamic>{
    "yearPillar": $yearPillar,
    "yearNaYin": $yearNaYin,
    "luckPillar": $luckPillar,
    "luckNaYin": $luckNaYin,
    "luckBranch": $luckBranch,
    "cardinalDirection": get($cardinal, "direction"),
    "inSouthwest": invoke(get(v74_bazi_annual_luck_southwest, "branches"), "includes", <dynamic>[$luckBranch]),
    "expectedDirection": get($expected, "direction"),
    "directionMatches": invoke(get($expected, "branches"), "includes", <dynamic>[$luckBranch]),
    "relation": callFn(v33_bazi_calculation_baziElementRelation, <dynamic>[$yearElement, $luckElement]),
  };
  return absent;
}

dynamic v74_bazi_annual_luck_majorLuckExamples = <dynamic>[
  <String, dynamic>{
    "sourceCase": "ding-chou-to-ding-wei",
    "natalPillar": "丁丑",
    "luckPillar": "丁未",
    "bases": <dynamic>["year"],
  },
  <String, dynamic>{
    "sourceCase": "wu-yin-to-ding-chou",
    "natalPillar": "戊寅",
    "luckPillar": "丁丑",
    "bases": <dynamic>["year"],
  },
  <String, dynamic>{
    "sourceCase": "geng-chen-and-yi-you",
    "natalPillar": "庚辰",
    "luckPillar": "乙酉",
    "bases": <dynamic>["year", "month"],
  },
  <String, dynamic>{
    "sourceCase": "geng-chen-and-yi-you",
    "natalPillar": "乙酉",
    "luckPillar": "庚辰",
    "bases": <dynamic>["year", "month"],
  },
  <String, dynamic>{
    "sourceCase": "jia-shen-to-bing-yin",
    "natalPillar": "甲申",
    "luckPillar": "丙寅",
    "bases": <dynamic>["year"],
  },
  <String, dynamic>{
    "sourceCase": "bing-xu-to-xin-mao",
    "natalPillar": "丙戌",
    "luckPillar": "辛卯",
    "bases": <dynamic>["year"],
  },
  <String, dynamic>{
    "sourceCase": "bing-zi-to-ren-yin",
    "natalPillar": "丙子",
    "luckPillar": "壬寅",
    "bases": <dynamic>["year"],
  },
];
dynamic v74_bazi_annual_luck_smthNamedMajorLuckExamples(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $luckPillar = arg(argv, 1);
  return invoke(v74_bazi_annual_luck_majorLuckExamples, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $example = arg(argv, 0);
      if (truth((get($example, "luckPillar") != $luckPillar))) {
        return <dynamic>[];
      }
      dynamic $matchedBases = invoke(get($example, "bases"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return (get($natal, keyOf($position)) == get($example, "natalPillar"));
        },
      ]);
      if (!truth(get($matchedBases, "length"))) {
        return <dynamic>[];
      }
      dynamic $natalPillarPositions = invoke(v74_bazi_annual_luck_layers, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return (get($natal, keyOf($position)) == get($example, "natalPillar"));
        },
      ]);
      dynamic $luckPillarPositions = invoke(v74_bazi_annual_luck_layers, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $position = arg(argv, 0);
          return (get($natal, keyOf($position)) == $luckPillar);
        },
      ]);
      dynamic $pair = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
        <dynamic>[
          <String, dynamic>{"id": "natal", "pillar": get($example, "natalPillar")},
          <String, dynamic>{"id": "luck", "pillar": $luckPillar},
        ],
      ]);
      dynamic $isGengYiPair = (get($example, "sourceCase") == "geng-chen-and-yi-you");
      return <dynamic>[
        <String, dynamic>{
          "sourceCase": get($example, "sourceCase"),
          "natalPillar": get($example, "natalPillar"),
          "luckPillar": $luckPillar,
          "matchedBases": $matchedBases,
          "natalPillarPositions": $natalPillarPositions,
          "luckPillarPositions": $luckPillarPositions,
          "contacts": invoke(get($pair, "pairs"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "kind");
            },
          ]),
          "stemRelation": maybeGet(
            invoke(get($pair, "elemental"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "part") == "stem");
              },
            ]),
            "kind",
          ),
          "dingChouWeiException": (truth((get($example, "sourceCase") == "ding-chou-to-ding-wei"))
              ? relation(get($luckPillarPositions, "length"), ">", 0)
              : absent),
          "yiGengYearYouPositions":
              ((truth($isGengYiPair) && truth(invoke("乙庚", "includes", <dynamic>[get(get($natal, "year"), keyOf(0))])))
              ? invoke(v74_bazi_annual_luck_layers, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $position = arg(argv, 0);
                    return (get(get($natal, keyOf($position)), keyOf(1)) == "酉");
                  },
                ])
              : absent),
        },
      ];
      return absent;
    },
  ]);
  return absent;
}

dynamic v74_bazi_annual_luck_smthWaterNaYinLuck(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $luckPillar = arg(argv, 1);
  dynamic $yearNaYin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, "year")]), "naYin");
  if (!truth(maybeInvoke($yearNaYin, "endsWith", <dynamic>["水"]))) {
    return absent;
  }
  dynamic $luckNaYin = get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar]), "naYin");
  dynamic $luckElement = maybeInvoke($luckNaYin, "slice", <dynamic>[(-1)]);
  dynamic $required = (truth(($luckElement == "火")) ? "土" : (truth(($luckElement == "土")) ? "金" : absent));
  dynamic $fireBranches = "寅午戌";
  dynamic $luckBranch = get($luckPillar, keyOf(1));
  dynamic $inFireBranches = invoke($fireBranches, "includes", <dynamic>[$luckBranch]);
  if (((!truth($required) && !truth($inFireBranches)) && truth(($luckElement != "水")))) {
    return absent;
  }
  dynamic $columns = invoke(v74_bazi_annual_luck_layers, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return <String, dynamic>{
        "position": $position,
        ...fields(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, keyOf($position))])),
      };
    },
  ]);
  dynamic $natalNaYin = (dynamic self, List argv) {
    dynamic $element = arg(argv, 0);
    return invoke(
      invoke($columns, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return maybeInvoke(get($row, "naYin"), "endsWith", <dynamic>[$element]);
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp11 = arg(argv, 0);
          dynamic $position = get(temp11, "position");
          dynamic $pillar = get(temp11, "pillar");
          dynamic $naYin = get(temp11, "naYin");
          return <String, dynamic>{"position": $position, "pillar": $pillar, "naYin": $naYin};
        },
      ],
    );
  };
  dynamic $matchingNaYin = (truth($required) ? callFn($natalNaYin, <dynamic>[$required]) : <dynamic>[]);
  dynamic $stemPositions = (truth($required)
      ? invoke(
          invoke($columns, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stemElement") == $required);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "position");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $branchPositions = (truth($required)
      ? invoke(
          invoke($columns, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branchElement") == $required);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "position");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $chain = (!truth(get($matchingNaYin, "length"))
      ? absent
      : (truth(($luckElement == "火")) ? "fire-earth-water" : "earth-metal-water"));
  dynamic $natalFire = ((truth($inFireBranches) || truth(($luckElement == "水")))
      ? callFn($natalNaYin, <dynamic>["火"])
      : <dynamic>[]);
  dynamic $natalMembers = (truth($inFireBranches)
      ? invoke(
          <dynamic>[...valuesOf($fireBranches)],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $branch = arg(argv, 0);
              return <String, dynamic>{
                "branch": $branch,
                "positions": invoke(
                  invoke($columns, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "branch") == $branch);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "position");
                    },
                  ],
                ),
              };
            },
          ],
        )
      : absent);
  dynamic $fireBranchReview = (truth($natalMembers)
      ? <String, dynamic>{
          "luckBranch": $luckBranch,
          "natalFire": $natalFire,
          "natalMembers": $natalMembers,
          "candidateBases": <dynamic>[
            ...valuesOf(
              (truth(
                    invoke($natalMembers, "every", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return get(get($row, "positions"), "length");
                      },
                    ]),
                  )
                  ? <dynamic>["natal-fire-branches"]
                  : <dynamic>[]),
            ),
            ...valuesOf((truth(get($natalFire, "length")) ? <dynamic>["natal-fire-nayin"] : <dynamic>[])),
          ],
        }
      : absent);
  dynamic $natalMetal = (truth(($luckElement == "水")) ? callFn($natalNaYin, <dynamic>["金"]) : absent);
  dynamic $waterLuckReview = (truth($natalMetal)
      ? <String, dynamic>{
          "natalFire": $natalFire,
          "natalMetal": $natalMetal,
          "candidate": both(
            relation(get($natalFire, "length"), ">", 0),
            () => relation(get($natalMetal, "length"), ">", 0),
          ),
        }
      : absent);
  return <String, dynamic>{
    "yearPillar": get($natal, "year"),
    "yearNaYin": $yearNaYin,
    "luckPillar": $luckPillar,
    "luckNaYin": $luckNaYin,
    "required": $required,
    "matchingNaYin": $matchingNaYin,
    "stemPositions": $stemPositions,
    "branchPositions": $branchPositions,
    "chain": $chain,
    "fireBranchReview": $fireBranchReview,
    "waterLuckReview": $waterLuckReview,
  };
  return absent;
}

dynamic v74_bazi_annual_luck_baziSmthFoundation(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $luckPillar = arg(argv, 1);
  dynamic $dayStem = get(get($natal, "day"), keyOf(0));
  dynamic $pillars = invoke(v74_bazi_annual_luck_layers, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return <String, dynamic>{
        "position": $position,
        ...fields(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($natal, keyOf($position)), $dayStem])),
      };
    },
  ]);
  dynamic $monthBranch = get(get($pillars, keyOf(1)), "branch");
  dynamic $monthDuty = callFn(v77_bazi_smth_month_duty_smthMonthDuty, <dynamic>[
    invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
    $monthBranch,
    $dayStem,
  ]);
  dynamic $season = callFn(v74_bazi_annual_luck_smthSeasonalPowers, <dynamic>[$monthBranch]);
  dynamic $luck = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, $dayStem]);
  dynamic $columns = invoke($pillars, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{
        "position": get($row, "position"),
        "pillar": get($row, "pillar"),
        "stemElement": get($row, "stemElement"),
        "branchElement": get($row, "branchElement"),
        "hiddenStems": invoke(get($row, "hiddenStems"), "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $hidden = arg(argv, 0);
            return get($hidden, "stem");
          },
        ]),
        "dayStemPhase": get($row, "phase"),
      };
    },
  ]);
  dynamic $rootPositions = invoke($pillars, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (truth(
            invoke(get($row, "hiddenStems"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $hidden = arg(argv, 0);
                return (get($hidden, "element") == get(get($pillars, keyOf(2)), "stemElement"));
              },
            ]),
          )
          ? <dynamic>[
              <String, dynamic>{
                "position": get($row, "position"),
                "pillar": get($row, "pillar"),
                "sameStem": invoke(get($row, "hiddenStems"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $hidden = arg(argv, 0);
                    return (get($hidden, "stem") == $dayStem);
                  },
                ]),
              },
            ]
          : <dynamic>[]);
    },
  ]);
  dynamic $links = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[
      ...valuesOf(
        invoke($columns, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
          },
        ]),
      ),
      <String, dynamic>{"id": "luck", "pillar": $luckPillar},
    ],
  ]);
  dynamic $branchComparisons = invoke(
    invoke(get($links, "elemental"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "part") == "branch"), () => (get($row, "to") == "luck"));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "position": get($row, "from"),
          "relation": get($row, "kind"),
          "contacts": invoke(
            invoke(get($links, "pairs"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  both(
                    both(
                      (get(get($pair, "members"), keyOf(0)) == get($row, "from")),
                      () => (get(get($pair, "members"), keyOf(1)) == "luck"),
                    ),
                    () => (!truth(invoke(get($pair, "kind"), "startsWith", <dynamic>["天干"]))),
                  ),
                  () => (get($pair, "kind") != "同柱"),
                );
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return get($pair, "kind");
              },
            ],
          ),
        };
      },
    ],
  );
  dynamic $majorLuckNaYin = callFn(v74_bazi_annual_luck_smthMajorLuckNaYin, <dynamic>[
    get($natal, "year"),
    $luckPillar,
  ]);
  dynamic $majorLuckPolarity = callFn(v74_bazi_annual_luck_smthMajorLuckPolarity, <dynamic>[$natal, $luckPillar]);
  dynamic $waterNaYinLuck = callFn(v74_bazi_annual_luck_smthWaterNaYinLuck, <dynamic>[$natal, $luckPillar]);
  return <String, dynamic>{
    "foundationProfile": get(v74_bazi_annual_luck_baziAnnualLuckPolicy, "foundation"),
    "monthDutyProfile": maybeGet($monthDuty, "profile"),
    "majorLuckNaYinRelation": maybeGet($majorLuckNaYin, "relation"),
    "majorLuckPolarityCondition": maybeGet($majorLuckPolarity, "condition"),
    "foundationWaterNaYinChain": maybeGet($waterNaYinLuck, "chain"),
    "foundationWaterFireBranchBases": fallback(
      maybeGet(maybeGet($waterNaYinLuck, "fireBranchReview"), "candidateBases"),
      () => <dynamic>[],
    ),
    "foundationWaterMetalFireInWaterLuck": fallback(
      maybeGet(maybeGet($waterNaYinLuck, "waterLuckReview"), "candidate"),
      () => false,
    ),
    "foundation": <String, dynamic>{
      "columns": $columns,
      "monthBranch": $monthBranch,
      "monthDuty": $monthDuty,
      "season": $season,
      "rootPositions": $rootPositions,
      "branchComparisons": $branchComparisons,
      "luckPhase": get($luck, "phase"),
      "luckBranchElement": get($luck, "branchElement"),
      "luckHiddenStems": invoke(get($luck, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $hidden = arg(argv, 0);
          return get($hidden, "stem");
        },
      ]),
      "majorLuckNaYin": $majorLuckNaYin,
      "majorLuckPolarity": $majorLuckPolarity,
      "waterNaYinLuck": $waterNaYinLuck,
      "namedMajorExamples": callFn(v74_bazi_annual_luck_smthNamedMajorLuckExamples, <dynamic>[$natal, $luckPillar]),
    },
  };
  return absent;
}

dynamic v74_bazi_annual_luck_smthOfficerControls(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $luck = arg(argv, 1);
  dynamic $killers = arg(argv, 2);
  dynamic $controls = arg(argv, 3);
  dynamic $exposed = arg(argv, 4);
  if (truth((get($luck, "tenGod") != "正官"))) {
    return <String, dynamic>{};
  }
  dynamic $food = invoke($controls, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "tenGod") == "食神");
    },
  ]);
  dynamic $monthHasControl = both(
    invoke($food, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "layer") == "month"), () => (get($row, "placement") != "天干"));
      },
    ]),
    () => invoke($food, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "layer") != "month"), () => (get($row, "placement") == "天干"));
      },
    ]),
  );
  dynamic $monthHasSecondaryKiller = invoke($killers, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "layer") == "month"), () => (get($row, "placement") == "支非本气"));
    },
  ]);
  dynamic $duty = ((truth(get($natal, "utc")) && (truth($monthHasControl) || truth($monthHasSecondaryKiller)))
      ? callFn(v77_bazi_smth_month_duty_smthMonthDuty, <dynamic>[
          invoke(dateFn, "parse", <dynamic>[get($natal, "utc")]),
          get(get($natal, "month"), keyOf(1)),
          get(get($natal, "day"), keyOf(0)),
        ])
      : absent);
  dynamic $onMonthDuty = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return both(
      both((get($row, "layer") == "month"), () => (get($row, "placement") != "天干")),
      () => (get($row, "stem") == maybeGet(maybeGet($duty, "slot"), "stem")),
    );
  };
  dynamic $targets = invoke($killers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "placement") != "支非本气"), () => callFn($onMonthDuty, <dynamic>[$row]));
    },
  ]);
  dynamic $singleKiller = both(
    (get(
          construct(setFn, <dynamic>[
            invoke($killers, "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "layer");
              },
            ]),
          ]),
          "size",
        ) ==
        1),
    () => relation(get($targets, "length"), ">", 0),
  );
  dynamic $activePaths = (truth($singleKiller)
      ? invoke(
          invoke($controls, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((get($row, "placement") != "支非本气"), () => callFn($onMonthDuty, <dynamic>[$row]));
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              dynamic $reached = invoke($targets, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $killer = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($row, "stem"),
                    get($killer, "stem"),
                  ]);
                },
              ]);
              if (!truth(get($reached, "length"))) {
                return <dynamic>[];
              }
              dynamic $controllingSeals = invoke($exposed, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return both(
                    (get($seal, "tenGod") == "偏印"),
                    () =>
                        callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($seal, "stem"), get($row, "stem")]),
                  );
                },
              ]);
              dynamic $combinesOfficer = both(
                (get($row, "placement") == "天干"),
                () => invoke(
                  get(
                    callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
                      <dynamic>[
                        <String, dynamic>{"id": get($row, "layer"), "pillar": get($natal, keyOf(get($row, "layer")))},
                        <String, dynamic>{"id": "luck", "pillar": get($luck, "pillar")},
                      ],
                    ]),
                    "pairs",
                  ),
                  "some",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return (get($pair, "kind") == "天干五合");
                    },
                  ],
                ),
              );
              return <dynamic>[
                <String, dynamic>{
                  ...fields($row),
                  "targets": $reached,
                  "controllingSeals": $controllingSeals,
                  "combinesOfficer": $combinesOfficer,
                },
              ];
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $foodPaths = invoke($activePaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "tenGod") == "食神");
    },
  ]);
  dynamic $exposedFood = invoke($foodPaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "placement") == "天干");
    },
  ]);
  dynamic $exposedHurt = invoke($activePaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "tenGod") == "伤官"), () => (get($row, "placement") == "天干"));
    },
  ]);
  dynamic $mixedExposedControls =
      (((truth(get($exposedFood, "length")) && truth(get($exposedHurt, "length"))) &&
          truth(
            invoke($exposedFood, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $food = arg(argv, 0);
                return invoke($exposedHurt, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $hurt = arg(argv, 0);
                    return both(
                      (get($hurt, "layer") != get($food, "layer")),
                      () => invoke(get($food, "targets"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $target = arg(argv, 0);
                          return invoke(get($hurt, "targets"), "includes", <dynamic>[$target]);
                        },
                      ]),
                    );
                  },
                ]);
              },
            ]),
          ))
      ? <dynamic>[...valuesOf($exposedFood), ...valuesOf($exposedHurt)]
      : <dynamic>[]);
  dynamic $monthFood = invoke($foodPaths, "find", <dynamic>[$onMonthDuty]);
  dynamic $monthFoodOnDuty = callFn(booleanFn, <dynamic>[
    both(
      $monthFood,
      () => invoke($exposedFood, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "layer") != "month");
        },
      ]),
    ),
  ]);
  dynamic $monthResidualKillerOnDuty = both(
    $singleKiller,
    () => invoke($targets, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "placement") == "支非本气"), () => callFn($onMonthDuty, <dynamic>[$row]));
      },
    ]),
  );
  dynamic $officerControlPattern = absent;
  if (truth(relation(get($exposedFood, "length"), ">=", 2))) {
    ($officerControlPattern = (truth($monthResidualKillerOnDuty)
        ? "separate-exposed-food-to-month-residual-killer"
        : "separate-exposed-food"));
  } else {
    if (truth($monthFoodOnDuty)) {
      ($officerControlPattern = (truth((maybeGet($monthFood, "placement") == "支非本气"))
          ? "exposed-food-and-month-residual-duty"
          : "exposed-food-and-month-duty"));
    } else {
      if (truth(get($mixedExposedControls, "length"))) {
        ($officerControlPattern = "mixed-exposed-food-hurt");
      }
    }
  }
  dynamic $recordedPaths = invoke($foodPaths, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either(
        (get($row, "placement") != "支非本气"),
        () => both(($row == $monthFood), () => ($officerControlPattern == "exposed-food-and-month-residual-duty")),
      );
    },
  ]);
  dynamic $clearExposedControls = invoke($exposedFood, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((!truth(get($row, "combinesOfficer"))), () => (!truth(get(get($row, "controllingSeals"), "length"))));
    },
  ]);
  dynamic $namedHourKillerControls = invoke($clearExposedControls, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "targets"), "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $target = arg(argv, 0);
          return both((get($target, "layer") == "hour"), () => (get($target, "placement") == "天干"));
        },
      ]);
    },
  ]);
  dynamic $soleKiller = (truth((get($killers, "length") == 1)) ? get($killers, keyOf(0)) : absent);
  dynamic $hasSoleMainQiKillerWithSeparateFoodControls = both(
    both(
      both(
        both((maybeGet($soleKiller, "placement") == "支本气"), () => (maybeGet($monthFood, "placement") == "支本气")),
        () => (!truth(get(get($monthFood, "controllingSeals"), "length"))),
      ),
      () => invoke(get($monthFood, "targets"), "includes", <dynamic>[$soleKiller]),
    ),
    () => invoke($clearExposedControls, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "layer") != "month"),
          () => invoke(get($row, "targets"), "includes", <dynamic>[$soleKiller]),
        );
      },
    ]),
  );
  dynamic $hasSoleMonthDutyKillerWithSeparateFoodControls = both(
    both((maybeGet($soleKiller, "placement") == "支非本气"), () => callFn($onMonthDuty, <dynamic>[$soleKiller])),
    () => relation(
      get(
        invoke($clearExposedControls, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get($row, "targets"), "includes", <dynamic>[$soleKiller]);
          },
        ]),
        "length",
      ),
      ">=",
      2,
    ),
  );
  dynamic $hasDedicatedLuSiKillerWithWaterControls = both(
    both(
      both(
        both(
          both((get(get($natal, "day"), keyOf(0)) == "庚"), () => (get(get($natal, "hour"), keyOf(1)) == "巳")),
          () => (maybeGet($soleKiller, "layer") == "hour"),
        ),
        () => (get($soleKiller, "stem") == "丙"),
      ),
      () => (get($soleKiller, "placement") == "支本气"),
    ),
    () => invoke(
      <dynamic>["壬", "癸"],
      "every",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $stem = arg(argv, 0);
          return invoke($mixedExposedControls, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both((get($row, "stem") == $stem), () => (!truth(get(get($row, "controllingSeals"), "length"))));
            },
          ]);
        },
      ],
    ),
  );
  return <String, dynamic>{
    "officerControlProfile": get(v74_bazi_annual_luck_baziAnnualLuckPolicy, "officerControls"),
    "officerControlPattern": $officerControlPattern,
    "hasNamedHourKillerWithSeparateControls": relation(get($namedHourKillerControls, "length"), ">=", 2),
    "hasSoleNonHourExposedKillerWithSeparateControls":
        ((truth((maybeGet($soleKiller, "placement") == "天干")) && truth((get($soleKiller, "layer") != "hour")))
        ? relation(
            get(
              invoke($clearExposedControls, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke(get($row, "targets"), "includes", <dynamic>[$soleKiller]);
                },
              ]),
              "length",
            ),
            ">=",
            2,
          )
        : false),
    "hasSoleMainQiKillerWithSeparateFoodControls": $hasSoleMainQiKillerWithSeparateFoodControls,
    "hasSoleMonthDutyKillerWithSeparateFoodControls": $hasSoleMonthDutyKillerWithSeparateFoodControls,
    "hasDedicatedLuSiKillerWithWaterControls": $hasDedicatedLuSiKillerWithWaterControls,
    "officerControlEvidence": (truth($singleKiller)
        ? <String, dynamic>{
            "foodPaths": $recordedPaths,
            "mixedExposedControls": $mixedExposedControls,
            "monthFoodOnDuty": both(
              both($monthFoodOnDuty, () => ($monthFood != absent)),
              () => invoke($recordedPaths, "includes", <dynamic>[$monthFood]),
            ),
            "monthResidualKillerOnDuty": $monthResidualKillerOnDuty,
            "monthDutyStem": maybeGet(maybeGet($duty, "slot"), "stem"),
            "monthDutyDay": maybeGet($duty, "elapsedDay"),
          }
        : absent),
  };
  return absent;
}

dynamic v74_bazi_annual_luck_smthLuckWealth(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $year = arg(argv, 1);
  dynamic $luck = arg(argv, 2);
  dynamic $roots = arg(argv, 3);
  dynamic $exposed = arg(argv, 4);
  if (!truth(callFn(v74_bazi_annual_luck_wealth, <dynamic>[get($luck, "tenGod")]))) {
    return <String, dynamic>{};
  }
  dynamic $actors = <dynamic>[
    ...valuesOf($exposed),
    <String, dynamic>{"layer": "annual", "stem": get($year, "stem"), "tenGod": get($year, "tenGod"), "placement": "天干"},
  ];
  dynamic $columns = <dynamic>[
    ...valuesOf(
      invoke(v74_bazi_annual_luck_layers, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $layer = arg(argv, 0);
          return <String, dynamic>{"id": $layer, "pillar": get($natal, keyOf($layer))};
        },
      ]),
    ),
    <String, dynamic>{"id": "annual", "pillar": get($year, "pillar")},
    <String, dynamic>{"id": "luck", "pillar": get($luck, "pillar")},
  ];
  final temp12 = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$columns]);
  dynamic $pairs = get(temp12, "pairs");
  dynamic $elemental = get(temp12, "elemental");
  dynamic $arrivals = construct(setFn, <dynamic>[
    <dynamic>["annual", "luck"],
  ]);
  dynamic $rootPositions = invoke($roots, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $root = arg(argv, 0);
      return <String, dynamic>{
        ...fields($root),
        "contacts": invoke(
          invoke($pairs, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                both(
                  (get(get($pair, "members"), keyOf(0)) == get($root, "layer")),
                  () => invoke($arrivals, "has", <dynamic>[get(get($pair, "members"), keyOf(1))]),
                ),
                () => invoke(<dynamic>["六合", "六冲", "六害", "六破", "相刑"], "includes", <dynamic>[get($pair, "kind")]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return <String, dynamic>{
                "actor": get(get($pair, "members"), keyOf(1)),
                "kind": get($pair, "kind"),
                "branches": get($pair, "values"),
              };
            },
          ],
        ),
      };
    },
  ]);
  dynamic $wealthRootStatus =
      (truth(
        invoke($rootPositions, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(get($row, "sameStem"), () => (get($row, "placement") == "支本气"));
          },
        ]),
      )
      ? "exact-main"
      : (truth(
              invoke($rootPositions, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "sameStem");
                },
              ]),
            )
            ? "exact-hidden"
            : (truth(get($rootPositions, "length")) ? "same-element-only" : "no-natal-root")));
  dynamic $contacts = invoke($actors, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $actor = arg(argv, 0);
      dynamic $kind = maybeGet(
        invoke($elemental, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "part") == "stem"), () => (get($row, "from") == get($actor, "layer"))),
              () => (get($row, "to") == "luck"),
            );
          },
        ]),
        "kind",
      );
      dynamic $feeds = both(
        ($kind == "前生后"),
        () => either((get($actor, "tenGod") == "食神"), () => (get($actor, "tenGod") == "伤官")),
      );
      dynamic $controls = both(
        ($kind == "前克后"),
        () => either((get($actor, "tenGod") == "比肩"), () => (get($actor, "tenGod") == "劫财")),
      );
      dynamic $combines = invoke($pairs, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            both((get($row, "kind") == "天干五合"), () => (get(get($row, "members"), keyOf(0)) == get($actor, "layer"))),
            () => (get(get($row, "members"), keyOf(1)) == "luck"),
          );
        },
      ]);
      return (((truth($feeds) || truth($controls)) || truth($combines))
          ? <dynamic>[
              <String, dynamic>{...fields($actor), "feeds": $feeds, "controls": $controls, "combines": $combines},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  return <String, dynamic>{
    "wealthReviewProfile": get(v74_bazi_annual_luck_baziAnnualLuckPolicy, "wealthReview"),
    "wealthRootStatus": $wealthRootStatus,
    "luckWealthEvidence": <String, dynamic>{"rootPositions": $rootPositions, "contacts": $contacts},
  };
  return absent;
}

dynamic v74_bazi_annual_luck_stemExceptionEvidence(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $year = arg(argv, 2);
  dynamic $luck = arg(argv, 3);
  dynamic $reviewSource = arg(argv, 4);
  dynamic $native = invoke(
    invoke(v74_bazi_annual_luck_layers, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return either(($layer != "hour"), () => $timeKnown);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return <String, dynamic>{
          "layer": $layer,
          ...fields(
            callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
              get($natal, keyOf($layer)),
              get(get($natal, "day"), keyOf(0)),
            ]),
          ),
        };
      },
    ],
  );
  dynamic $exposed = invoke(
    invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return (get($p, "layer") != "day");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $p = arg(argv, 0);
        return <String, dynamic>{
          "layer": get($p, "layer"),
          "stem": get($p, "stem"),
          "tenGod": get($p, "tenGod"),
          "placement": "天干",
        };
      },
    ],
  );
  dynamic $hidden = invoke($native, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $p = arg(argv, 0);
      return invoke(get($p, "hiddenStems"), "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $h = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          return <String, dynamic>{
            "layer": get($p, "layer"),
            "stem": get($h, "stem"),
            "tenGod": get($h, "tenGod"),
            "placement": (truth(($index == 0)) ? "支本气" : "支非本气"),
          };
        },
      ]);
    },
  ]);
  dynamic $roles = <dynamic>[...valuesOf($exposed), ...valuesOf($hidden)];
  dynamic $killers = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "tenGod") == "七杀");
    },
  ]);
  dynamic $controlStems = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "tenGod") == "食神"), () => (get($row, "tenGod") == "伤官"));
    },
  ]);
  dynamic $foodStemColumns = invoke(
    invoke($controlStems, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "tenGod") == "食神"), () => (get($row, "placement") == "天干"));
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
  dynamic $killerColumns = construct(setFn, <dynamic>[
    invoke($killers, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "layer");
      },
    ]),
  ]);
  dynamic $killerCombinations = invoke(
    invoke(
      get(
        callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          invoke($native, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $p = arg(argv, 0);
              return <String, dynamic>{"id": get($p, "layer"), "pillar": get($p, "pillar")};
            },
          ]),
        ]),
        "pairs",
      ),
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return both(
            (get($pair, "kind") == "天干五合"),
            () => invoke($killers, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $target = arg(argv, 0);
                return both(
                  (get($target, "placement") == "天干"),
                  () => invoke(get($pair, "members"), "includes", <dynamic>[get($target, "layer")]),
                );
              },
            ]),
          );
        },
      ],
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{"columns": get($pair, "members"), "stems": get($pair, "values")};
      },
    ],
  );
  dynamic $singleKillerControlColumns =
      ((((truth($timeKnown) && truth((get($killerColumns, "size") == 1))) &&
              truth(
                invoke($killers, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "placement") != "支非本气");
                  },
                ]),
              )) &&
          truth(relation(get($foodStemColumns, "length"), ">=", 2)))
      ? $foodStemColumns
      : absent);
  dynamic $mainWealth = callFn(v74_bazi_annual_luck_wealth, <dynamic>[
    maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "tenGod"),
  ]);
  dynamic $hiddenWealth = invoke(get($luck, "hiddenStems"), "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn(v74_bazi_annual_luck_wealth, <dynamic>[get($row, "tenGod")]);
    },
  ]);
  dynamic $natalWealthRoots = (truth(callFn(v74_bazi_annual_luck_wealth, <dynamic>[get($luck, "tenGod")]))
      ? invoke(
          invoke($hidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v74_bazi_annual_luck_wealth, <dynamic>[get($row, "tenGod")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{...fields($row), "sameStem": (get($row, "stem") == get($luck, "stem"))};
            },
          ],
        )
      : absent);
  return <String, dynamic>{
    "stemExceptionProfile": get(v74_bazi_annual_luck_baziAnnualLuckPolicy, "stemExceptions"),
    ...fields(
      ((truth($timeKnown) && truth($reviewSource))
          ? callFn(v74_bazi_annual_luck_smthOfficerControls, <dynamic>[
              $natal,
              $luck,
              $killers,
              invoke($controlStems, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return either(
                    (get($row, "placement") == "天干"),
                    () => both((get($row, "tenGod") == "食神"), () => (get($row, "layer") == "month")),
                  );
                },
              ]),
              $exposed,
            ])
          : <String, dynamic>{}),
    ),
    ...fields(
      (((truth($timeKnown) && truth($reviewSource)) && truth($natalWealthRoots))
          ? callFn(v74_bazi_annual_luck_smthLuckWealth, <dynamic>[$natal, $year, $luck, $natalWealthRoots, $exposed])
          : <String, dynamic>{}),
    ),
    "luckBranchWealthAbsent": (truth($mainWealth) ? false : (truth($hiddenWealth) ? absent : true)),
    "natalWealthRoots": $natalWealthRoots,
    "natalKillerPresent": (truth(get($killers, "length")) ? true : (truth($timeKnown) ? false : absent)),
    "natalKillerPositions": $killers,
    "natalOutputPositions": (truth(get($killers, "length")) ? $controlStems : absent),
    "natalKillerCombinations": (truth(get($killers, "length")) ? $killerCombinations : absent),
    "singleKillerControlColumns": $singleKillerControlColumns,
    "singleKillerMultipleFoodControls": (truth($singleKillerControlColumns) ? true : absent),
  };
  return absent;
}

dynamic v74_bazi_annual_luck_baziAnnualLuckContext(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $yearPillar = arg(argv, 2);
  dynamic $luckPillar = arg(argv, 3);
  dynamic $reviewSource = defaultValue(arg(argv, 4), () => false);
  if (!truth(
    invoke(
      <dynamic>[
        get($natal, "year"),
        get($natal, "month"),
        get($natal, "day"),
        ...valuesOf((truth($timeKnown) ? <dynamic>[get($natal, "hour")] : <dynamic>[])),
        $yearPillar,
        $luckPillar,
      ],
      "every",
      <dynamic>[v74_bazi_annual_luck_validPillar],
    ),
  )) {
    throw construct(errorFn, <dynamic>["Invalid annual/luck pillars"]);
  }
  dynamic $dayMaster = get(get($natal, "day"), keyOf(0));
  dynamic $year = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$yearPillar, $dayMaster]);
  dynamic $luck = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, $dayMaster]);
  dynamic $dayBasis = callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[$dayMaster]);
  dynamic $yearBasis = callFn(v33_bazi_calculation_smthLuNextBranch, <dynamic>[get(get($natal, "year"), keyOf(0))]);
  dynamic $natalLayers = invoke(v74_bazi_annual_luck_layers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      return either(($layer != "hour"), () => $timeKnown);
    },
  ]);
  dynamic $positions = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return invoke($natalLayers, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $layer = arg(argv, 0);
        return (get(get($natal, keyOf($layer)), keyOf(1)) == $branch);
      },
    ]);
  };
  return <String, dynamic>{
    "profile": get(v74_bazi_annual_luck_baziAnnualLuckPolicy, "profile"),
    "dayMaster": $dayMaster,
    "timeKnown": $timeKnown,
    "natalYear": get($natal, "year"),
    "natalMonth": get($natal, "month"),
    "natalDay": get($natal, "day"),
    ...fields((truth($timeKnown) ? <String, dynamic>{"natalHour": get($natal, "hour")} : <String, dynamic>{})),
    "yearPillar": $yearPillar,
    "luckPillar": $luckPillar,
    "samePillar": ($yearPillar == $luckPillar),
    "sameStem": (get($year, "stem") == get($luck, "stem")),
    "sameBranch": (get($year, "branch") == get($luck, "branch")),
    "yearRepeatsNatalYear": ($yearPillar == get($natal, "year")),
    "yearTenGod": get($year, "tenGod"),
    "yearMainQiTenGod": maybeGet(get(get($year, "hiddenStems"), keyOf(0)), "tenGod"),
    "yearHiddenTenGods": invoke(get($year, "hiddenStems"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $s = arg(argv, 0);
        return get($s, "tenGod");
      },
    ]),
    "luckTenGod": get($luck, "tenGod"),
    "luckMainQiTenGod": maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "tenGod"),
    "luckHiddenTenGods": invoke(get($luck, "hiddenStems"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $s = arg(argv, 0);
        return get($s, "tenGod");
      },
    ]),
    "luckStemWealth": callFn(v74_bazi_annual_luck_wealth, <dynamic>[get($luck, "tenGod")]),
    "luckMainQiWealth": callFn(v74_bazi_annual_luck_wealth, <dynamic>[
      maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "tenGod"),
    ]),
    "luckAnyHiddenWealth": invoke(get($luck, "hiddenStems"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $s = arg(argv, 0);
        return callFn(v74_bazi_annual_luck_wealth, <dynamic>[get($s, "tenGod")]);
      },
    ]),
    ...fields(
      callFn(v74_bazi_annual_luck_stemExceptionEvidence, <dynamic>[$natal, $timeKnown, $year, $luck, $reviewSource]),
    ),
    "dayLuBranch": get($dayBasis, "luBranch"),
    "monthBuiltLu": (get(get($natal, "month"), keyOf(1)) == get($dayBasis, "luBranch")),
    "dayBasisBladeBranch": get($dayBasis, "bladeBranch"),
    "yearBasisBladeBranch": get($yearBasis, "bladeBranch"),
    "yearAtDayBasisBlade": (get($year, "branch") == get($dayBasis, "bladeBranch")),
    "luckAtDayBasisBlade": (get($luck, "branch") == get($dayBasis, "bladeBranch")),
    "yearAtYearBasisBlade": (get($year, "branch") == get($yearBasis, "bladeBranch")),
    "luckAtYearBasisBlade": (get($luck, "branch") == get($yearBasis, "bladeBranch")),
    "natalDayBasisBladePositions": callFn($positions, <dynamic>[get($dayBasis, "bladeBranch")]),
    "natalYearBasisBladePositions": callFn($positions, <dynamic>[get($yearBasis, "bladeBranch")]),
    "bladeBasisAgrees": (get($dayBasis, "bladeBranch") == get($yearBasis, "bladeBranch")),
    "yearLuckRelations": invoke(
      get(
        callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          <dynamic>[
            <String, dynamic>{"id": "year", "pillar": $yearPillar},
            <String, dynamic>{"id": "luck", "pillar": $luckPillar},
          ],
        ]),
        "pairs",
      ),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $p = arg(argv, 0);
          return get($p, "kind");
        },
      ],
    ),
    "bladeEffect": "unresolved-source-basis-and-restraint",
  };
  return absent;
}
