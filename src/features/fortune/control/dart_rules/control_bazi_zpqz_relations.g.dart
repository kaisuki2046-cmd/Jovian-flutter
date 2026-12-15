// GENERATED from src/features/fortune/control/bazi-zpqz-relations.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v97_bazi_zpqz_relations_positions = <dynamic>["year", "month", "day", "hour"];
dynamic v97_bazi_zpqz_relations_branches = <dynamic>[...valuesOf("子丑寅卯辰巳午未申酉戌亥")];
dynamic v97_bazi_zpqz_relations_classes = <dynamic>[
  <String, dynamic>{"kind": "四生", "values": "寅申巳亥"},
  <String, dynamic>{"kind": "四正", "values": "子午卯酉"},
  <String, dynamic>{"kind": "四库", "values": "辰戌丑未"},
];
dynamic v97_bazi_zpqz_relations_directions = <dynamic>[
  <String, dynamic>{"name": "东方", "values": "寅卯辰", "element": "木"},
  <String, dynamic>{"name": "南方", "values": "巳午未", "element": "火"},
  <String, dynamic>{"name": "西方", "values": "申酉戌", "element": "金"},
  <String, dynamic>{"name": "北方", "values": "亥子丑", "element": "水"},
];
dynamic v97_bazi_zpqz_relations_printedDirectionExamples = <dynamic>[
  <String, dynamic>{
    "label": "原文干支同类对照",
    "pillars": <dynamic>["庚申", "辛酉", "甲寅", "乙卯"],
  },
  <String, dynamic>{
    "label": "原文木火同气对照",
    "pillars": <dynamic>["甲午", "乙未", "丙寅", "丁卯"],
  },
  <String, dynamic>{
    "label": "原文金水同气对照",
    "pillars": <dynamic>["庚子", "辛丑", "壬申", "癸酉"],
  },
  <String, dynamic>{
    "label": "原文运干本支无根例",
    "pillars": <dynamic>["丙子", "丙申", "庚寅", "辛卯"],
  },
];
dynamic v97_bazi_zpqz_relations_clash = (dynamic self, List argv) {
  dynamic $a = arg(argv, 0);
  dynamic $b = arg(argv, 1);
  return both(
    relation(invoke(v97_bazi_zpqz_relations_branches, "indexOf", <dynamic>[$a]), ">=", 0),
    () =>
        (remainder(plus(invoke(v97_bazi_zpqz_relations_branches, "indexOf", <dynamic>[$a]), 6), 12) ==
        invoke(v97_bazi_zpqz_relations_branches, "indexOf", <dynamic>[$b])),
  );
};
dynamic v97_bazi_zpqz_relations_unique = (dynamic self, List argv) {
  dynamic $items = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(construct(setFn, <dynamic>[$items])),
  ];
};
dynamic v97_bazi_zpqz_relations_dayMs = 86400000;
dynamic v97_bazi_zpqz_relations_zpqzMovingPolicy = <String, dynamic>{
  "profile": "zpqz-moving-root-clash-atomic-v1",
  "source": "zpqz-1936-interpretation-p002,p024,p032-p042,p046-p053",
  "stemBranch": v98_bazi_zpqz_stem_branch_zpqzStemBranchPolicy,
  "quantities": "natal-column-multiplicity; unknown-hour-not-zero",
  "links": "same-candidate-same-luck-stage-same-annual-fragment",
  "root": "same-element-hidden-qi-with-exact-stem-separated; not-effective-strength",
  "sourceRelations": "witnesses-not-resolved-clash-combination-transformation-or-usefulness",
};
dynamic v97_bazi_zpqz_relations_zpqzChenBirthTiming(dynamic self, List argv) {
  dynamic $utc = arg(argv, 0);
  dynamic $birthAt = invoke(dateFn, "parse", <dynamic>[$utc]);
  if (!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$birthAt]))) {
    return absent;
  }
  dynamic $lunar = callFn(v17_fortune_calendar_lunarAtBeijing, <dynamic>[$birthAt]);
  dynamic $previous = invoke($lunar, "getPrevJie", <dynamic>[]);
  if ((truth((get(invoke($lunar, "getMonthInGanZhiExact", <dynamic>[]), keyOf(1)) != "辰")) || !truth($previous))) {
    return absent;
  }
  dynamic $start = invoke(dateFn, "parse", <dynamic>[
    plus(
      invoke(invoke(invoke($previous, "getSolar", <dynamic>[]), "toYmdHms", <dynamic>[]), "replace", <dynamic>[
        " ",
        "T",
      ]),
      "+08:00",
    ),
  ]);
  if ((!truth(invoke(numberFn, "isSafeInteger", <dynamic>[$start])) || truth(relation($start, ">", $birthAt)))) {
    return absent;
  }
  dynamic $elapsed = ($birthAt - $start);
  dynamic $elapsedDay = plus(invoke(mathClass, "floor", <dynamic>[($elapsed / v97_bazi_zpqz_relations_dayMs)]), 1);
  dynamic $tableDutyStem = (truth(relation($elapsedDay, "<=", 9))
      ? "乙"
      : (truth(relation($elapsedDay, "<=", 12)) ? "癸" : (truth(relation($elapsedDay, "<=", 30)) ? "戊" : absent)));
  return <String, dynamic>{
    "qingmingAt": invoke(construct(dateFn, <dynamic>[$start]), "toISOString", <dynamic>[]),
    "elapsedDay": $elapsedDay,
    "tableDutyStem": $tableDutyStem,
    "tableYiOnDuty": ($tableDutyStem == "乙"),
    "proseYiOnDuty": relation($elapsedDay, "<=", 12),
  };
  return absent;
}

dynamic v97_bazi_zpqz_relations_baziZpqzMovingRelations(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $annualPillar = arg(argv, 3);
  dynamic $context = callFn(v90_bazi_zpqz_baziZpqzLuckContext, <dynamic>[$natal, $timeKnown, $luckPillar]);
  dynamic $native = invoke(
    invoke(v97_bazi_zpqz_relations_positions, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return either(($position != "hour"), () => $timeKnown);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        return <String, dynamic>{
          "position": $position,
          ...fields(
            callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
              get($natal, keyOf($position)),
              get(get($natal, "day"), keyOf(0)),
            ]),
          ),
        };
      },
    ],
  );
  dynamic $luck = <String, dynamic>{
    "position": "decadal",
    ...fields(
      callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, get(get($natal, "day"), keyOf(0))]),
    ),
  };
  dynamic $annual = <String, dynamic>{
    "position": "annual",
    ...fields(
      callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$annualPillar, get(get($natal, "day"), keyOf(0))]),
    ),
  };
  dynamic $witness = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    return <String, dynamic>{
      "position": get($row, "position"),
      "pillar": get($row, "pillar"),
      "stem": get($row, "stem"),
      "branch": get($row, "branch"),
    };
  };
  dynamic $hiddenRoles = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    dynamic $stems = arg(argv, 1);
    return invoke(get($row, "hiddenStems"), "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $hidden = arg(argv, 0);
        dynamic $index = arg(argv, 1);
        return (truth(invoke($stems, "includes", <dynamic>[get($hidden, "stem")]))
            ? <dynamic>[
                <String, dynamic>{
                  "stem": get($hidden, "stem"),
                  "tenGod": get($hidden, "tenGod"),
                  "mainQi": ($index == 0),
                },
              ]
            : <dynamic>[]);
      },
    ]);
  };
  dynamic $hiddenWitness = (dynamic self, List argv) {
    dynamic $row = arg(argv, 0);
    dynamic $stem = arg(argv, 1);
    dynamic $hidden = invoke(get($row, "hiddenStems"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $value = arg(argv, 0);
        return (get($value, "stem") == $stem);
      },
    ]);
    return (truth($hidden)
        ? <String, dynamic>{
            ...fields(callFn($witness, <dynamic>[$row])),
            "stem": get($hidden, "stem"),
            "tenGod": get($hidden, "tenGod"),
          }
        : absent);
    return absent;
  };
  dynamic $count = (dynamic self, List argv) {
    dynamic $branch = arg(argv, 0);
    return <String, dynamic>{
      "branch": $branch,
      "positions": invoke(
        invoke($native, "filter", <dynamic>[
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
      "knownCount": get(
        invoke($native, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "branch") == $branch);
          },
        ]),
        "length",
      ),
      "totalCount": (truth($timeKnown)
          ? get(
              invoke($native, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "branch") == $branch);
                },
              ]),
              "length",
            )
          : absent),
    };
  };
  dynamic $branchCounts = invoke(v97_bazi_zpqz_relations_branches, "map", <dynamic>[$count]);
  dynamic $shen = callFn($count, <dynamic>["申"]);
  dynamic $yin = callFn($count, <dynamic>["寅"]);
  dynamic $exactTwoShenOneYin = (truth($timeKnown)
      ? both((get($shen, "totalCount") == 2), () => (get($yin, "totalCount") == 1))
      : absent);
  dynamic $rooted = (dynamic self, List argv) {
    dynamic $stem = arg(argv, 0);
    dynamic $rows = arg(argv, 1);
    dynamic $element = get(
      callFn(v33_bazi_calculation_describeBaZiStem, <dynamic>[$stem, get(get($natal, "day"), keyOf(0))]),
      "stemElement",
    );
    return invoke($rows, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (truth(
              invoke(get($row, "hiddenStems"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hidden = arg(argv, 0);
                  return (get($hidden, "element") == $element);
                },
              ]),
            )
            ? <dynamic>[
                <String, dynamic>{
                  ...fields(callFn($witness, <dynamic>[$row])),
                  "exactStem": invoke(get($row, "hiddenStems"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $hidden = arg(argv, 0);
                      return (get($hidden, "stem") == $stem);
                    },
                  ]),
                  "hiddenStems": invoke(
                    invoke(get($row, "hiddenStems"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $hidden = arg(argv, 0);
                        return (get($hidden, "element") == $element);
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $hidden = arg(argv, 0);
                        return get($hidden, "stem");
                      },
                    ],
                  ),
                },
              ]
            : <dynamic>[]);
      },
    ]);
    return absent;
  };
  dynamic $movingClashes = invoke(
    invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($luck, "branch"), get($row, "branch")]);
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return <String, dynamic>{
          "natal": callFn($witness, <dynamic>[$row]),
          "luck": callFn($witness, <dynamic>[$luck]),
          "annual":
              (truth(callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($row, "branch")]))
              ? callFn($witness, <dynamic>[$annual])
              : absent),
          "annualAlsoClashes": callFn(v97_bazi_zpqz_relations_clash, <dynamic>[
            get($annual, "branch"),
            get($row, "branch"),
          ]),
          "isMonthCommand": (get($row, "position") == "month"),
          "textUrgency": (truth(invoke(<dynamic>["year", "month"], "includes", <dynamic>[get($row, "position")]))
              ? "急"
              : "缓"),
          "sourceLayer": "branch",
          "branchClass": get(
            invoke(v97_bazi_zpqz_relations_classes, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $group = arg(argv, 0);
                return invoke(get($group, "values"), "includes", <dynamic>[get($row, "branch")]);
              },
            ]),
            "kind",
          ),
          "luckBranchClass": get(
            invoke(v97_bazi_zpqz_relations_classes, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $group = arg(argv, 0);
                return invoke(get($group, "values"), "includes", <dynamic>[get($luck, "branch")]);
              },
            ]),
            "kind",
          ),
        };
      },
    ],
  );
  dynamic $annualJointClashTargets = invoke(
    invoke($movingClashes, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "annualAlsoClashes");
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get(get($row, "natal"), "position");
      },
    ],
  );
  dynamic $isZhangChart = both(
    $timeKnown,
    () =>
        (invoke(
          invoke(v97_bazi_zpqz_relations_positions, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return get($natal, keyOf($position));
            },
          ]),
          "join",
          <dynamic>[""],
        ) ==
        "丙寅戊戌辛酉戊子"),
  );
  dynamic $hasZhangReviewedWealthMonthClash = (truth($timeKnown)
      ? both(
          both($isZhangChart, () => (get($luck, "pillar") == "甲辰")),
          () => invoke($annualJointClashTargets, "includes", <dynamic>["month"]),
        )
      : absent);
  dynamic $hasZhangReviewedWealthDayClash = (truth($timeKnown)
      ? both(
          both(
            both(
              both($isZhangChart, () => (get($luck, "pillar") == "癸卯")),
              () => (maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "stem") == "乙"),
            ),
            () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>["乙", get(get($native, keyOf(1)), "stem")]),
          ),
          () => invoke($annualJointClashTargets, "includes", <dynamic>["day"]),
        )
      : absent);
  dynamic $nativeClashes = invoke(
    invoke(
      get(
        callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          invoke($native, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
            },
          ]),
        ]),
        "pairs",
      ),
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $pair = arg(argv, 0);
          return (get($pair, "kind") == "六冲");
        },
      ],
    ),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          "kind": get($pair, "kind"),
          "members": invoke(get($pair, "members"), "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return callFn($witness, <dynamic>[
                invoke($native, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "position") == $position);
                  },
                ]),
              ]);
            },
          ]),
        };
      },
    ],
  );
  dynamic $groupMembers = (dynamic self, List argv) {
    dynamic $values = arg(argv, 0);
    return invoke(
      <dynamic>[...valuesOf($values)],
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $branch = arg(argv, 0);
          return <String, dynamic>{
            "branch": $branch,
            "natalPositions": invoke(
              invoke($native, "filter", <dynamic>[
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
            "luckPresent": (get($luck, "branch") == $branch),
          };
        },
      ],
    );
  };
  dynamic $groups = invoke(
    <dynamic>["巳酉丑", "亥卯未", "申子辰", "寅午戌"],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $values = arg(argv, 0);
        dynamic $members = callFn($groupMembers, <dynamic>[$values]);
        dynamic $missing = invoke(
          invoke($members, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (!truth(get(get($row, "natalPositions"), "length"))),
                () => (!truth(get($row, "luckPresent"))),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "branch");
            },
          ],
        );
        dynamic $natalComplete = invoke($members, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get(get($row, "natalPositions"), "length");
          },
        ]);
        return <String, dynamic>{
          "values": $values,
          "members": $members,
          "natalComplete": (truth($natalComplete) ? true : (truth($timeKnown) ? false : absent)),
          "completeWithLuck": (!truth(get($missing, "length")) ? true : (truth($timeKnown) ? false : absent)),
          "missingInKnownPositions": $missing,
          "completedByLuck": ((!truth(get($missing, "length")) && !truth($natalComplete))
              ? (truth($timeKnown) ? true : absent)
              : false),
        };
        return absent;
      },
    ],
  );
  dynamic $natalShens = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") == "申");
    },
  ]);
  dynamic $natalYin = invoke($native, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") == "寅");
    },
  ]);
  dynamic $twoClashPairings =
      (((truth($exactTwoShenOneYin) && truth($natalYin)) && truth((get($luck, "branch") == "寅")))
      ? invoke(
          <dynamic>[0, 1],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $index = arg(argv, 0);
              dynamic $yins = <dynamic>[$natalYin, $luck];
              return <String, dynamic>{
                "pairs": invoke($natalShens, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    dynamic $i = arg(argv, 1);
                    return <String, dynamic>{
                      "shen": callFn($witness, <dynamic>[$row]),
                      "yin": callFn($witness, <dynamic>[get($yins, keyOf(remainder(plus($i, $index), 2)))]),
                    };
                  },
                ]),
              };
              return absent;
            },
          ],
        )
      : <dynamic>[]);
  dynamic $nonDay = invoke($native, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") != "day");
    },
  ]);
  dynamic $natalYinJia = ((truth($exactTwoShenOneYin) && truth($natalYin))
      ? callFn($hiddenWitness, <dynamic>[$natalYin, "甲"])
      : absent);
  dynamic $luckYinJia = ((truth($exactTwoShenOneYin) && truth((get($luck, "branch") == "寅")))
      ? callFn($hiddenWitness, <dynamic>[$luck, "甲"])
      : absent);
  dynamic $nativeGeng = (truth($natalYinJia)
      ? invoke($natalShens, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            dynamic $hiddenGeng = callFn($hiddenWitness, <dynamic>[$row, "庚"]);
            return ((truth($hiddenGeng) &&
                    truth(
                      callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                        get($hiddenGeng, "stem"),
                        get($natalYinJia, "stem"),
                      ]),
                    ))
                ? <dynamic>[$hiddenGeng]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $shenYinClashComparison = ((truth($natalYinJia) && truth((get($nativeGeng, "length") == 2)))
      ? <String, dynamic>{
          "natalYinJia": $natalYinJia,
          "luckYinJia": $luckYinJia,
          "nativeGeng": $nativeGeng,
          "onlyAnnualYin": ((!truth($luckYinJia) && truth((get($annual, "branch") == "寅")))
              ? callFn($witness, <dynamic>[$annual])
              : absent),
        }
      : absent);
  dynamic $hasShenYinClashPairings = callFn(booleanFn, <dynamic>[
    both(
      both(both($shenYinClashComparison, () => $luckYinJia), () => (get($twoClashPairings, "length") == 2)),
      () => invoke($nativeGeng, "every", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($luckYinJia, "stem")]);
        },
      ]),
    ),
  ]);
  dynamic $shenYinOfficerContext =
      ((truth((get(get($natal, "day"), keyOf(0)) == "乙")) && truth($shenYinClashComparison))
      ? <String, dynamic>{
          "natalYinJia": $natalYinJia,
          "luckYinJia": $luckYinJia,
          "nativeOfficerGeng": $nativeGeng,
          "exposedOfficers": invoke(
            invoke($nonDay, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == "庚");
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "betweenOfficers": invoke(
            invoke($native, "slice", <dynamic>[
              plus(invoke($native, "indexOf", <dynamic>[get($natalShens, keyOf(0))]), 1),
              invoke($native, "indexOf", <dynamic>[get($natalShens, keyOf(1))]),
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "onlyAnnualYin": get($shenYinClashComparison, "onlyAnnualYin"),
        }
      : absent);
  dynamic $hasShenYinOfficerPairings = callFn(booleanFn, <dynamic>[
    both($shenYinOfficerContext, () => $hasShenYinClashPairings),
  ]);
  dynamic $kangMovingClashes =
      (((truth($timeKnown) && truth((get($luck, "pillar") == "戊午"))) && truth(get($context, "kangExposureContext")))
      ? invoke($movingClashes, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return either(
              (get(get($row, "natal"), "position") == "day"),
              () => (get(get($row, "natal"), "position") == "hour"),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $kangNatalClashes = (truth((get($kangMovingClashes, "length") == 2))
      ? invoke($nativeClashes, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get(get(get($row, "members"), keyOf(0)), "position") == "year"),
              () => invoke($kangMovingClashes, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $arrival = arg(argv, 0);
                  return (get(get($arrival, "natal"), "position") ==
                      get(get(get($row, "members"), keyOf(1)), "position"));
                },
              ]),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $kangDoubleClash =
      ((truth((get($kangNatalClashes, "length") == 2)) && truth(get($context, "kangExposureContext")))
      ? <String, dynamic>{
          "killer": get(get($context, "kangExposureContext"), "natalKiller"),
          "natalClashes": $kangNatalClashes,
          "movingClashes": $kangMovingClashes,
          "alternativePairings": invoke($kangNatalClashes, "map", <dynamic>[
            (dynamic self, List argv) {
              final temp1 = arg(argv, 0);
              final temp2 = valuesOf(get(temp1, "members")).toList();
              dynamic $wu = arg(temp2, 0);
              dynamic $zi = arg(temp2, 1);
              return <dynamic>[
                <String, dynamic>{"wu": $wu, "zi": $zi},
                ...valuesOf(
                  invoke(
                    invoke($kangMovingClashes, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get(get($row, "natal"), "position") != get($zi, "position"));
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return <String, dynamic>{"wu": get($row, "luck"), "zi": get($row, "natal")};
                      },
                    ],
                  ),
                ),
              ];
            },
          ]),
        }
      : absent);
  dynamic $ren = invoke(
    invoke($nonDay, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "stem") == "壬");
      },
    ]),
    "map",
    <dynamic>[$witness],
  );
  dynamic $stemSubstituteMeeting = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    dynamic $branches = arg(argv, 1);
    dynamic $center = arg(argv, 2);
    dynamic $stems = arg(argv, 3);
    dynamic $outside = invoke(
      <dynamic>[...valuesOf($branches)],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $branch = arg(argv, 0);
          return ($branch != $center);
        },
      ],
    );
    if ((truth(
          invoke($rows, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branch") == $center);
            },
          ]),
        ) ||
        !truth(
          invoke($outside, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $branch = arg(argv, 0);
              return invoke($rows, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "branch") == $branch);
                },
              ]);
            },
          ]),
        ))) {
      return absent;
    }
    if (!truth(
      invoke(
        <dynamic>[...valuesOf($stems)],
        "every",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $stem = arg(argv, 0);
            return invoke($nonDay, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == $stem);
              },
            ]);
          },
        ],
      ),
    )) {
      return absent;
    }
    return <String, dynamic>{
      "branches": $branches,
      "center": $center,
      "outerMembers": invoke(
        invoke($rows, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke($outside, "includes", <dynamic>[get($row, "branch")]);
          },
        ]),
        "map",
        <dynamic>[$witness],
      ),
      "exposedStems": invoke(
        invoke($nonDay, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke($stems, "includes", <dynamic>[get($row, "stem")]);
          },
        ]),
        "map",
        <dynamic>[$witness],
      ),
    };
    return absent;
  };
  dynamic $renNativeRoots = callFn($rooted, <dynamic>["壬", $native]);
  dynamic $renLuckRoots = callFn($rooted, <dynamic>[
    "壬",
    <dynamic>[$luck],
  ]);
  dynamic $renRootsConfinedToChen = (truth($timeKnown)
      ? both(
          relation(get($renNativeRoots, "length"), ">", 0),
          () => invoke($renNativeRoots, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "branch") == "辰");
            },
          ]),
        )
      : absent);
  dynamic $monthRenRoot = invoke($renNativeRoots, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") == "month");
    },
  ]);
  dynamic $incomingRenRoot = get($renLuckRoots, keyOf(0));
  dynamic $renRootDetail = (dynamic self, List argv) {
    dynamic $pillar = arg(argv, 0);
    dynamic $root = arg(argv, 1);
    return <String, dynamic>{
      ...fields($root),
      "renPhase": get(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[get($root, "pillar"), "壬"]), "phase"),
      "hiddenRoles": callFn($hiddenRoles, <dynamic>[$pillar, get($root, "hiddenStems")]),
    };
  };
  dynamic $dingChenOfficerRootArrival =
      ((((((truth($renRootsConfinedToChen) && truth((get(get($natal, "day"), keyOf(0)) == "丁"))) &&
                      truth(get($ren, "length"))) &&
                  truth((maybeGet($monthRenRoot, "branch") == "辰"))) &&
              truth($incomingRenRoot)) &&
          truth(invoke(<dynamic>["申", "子"], "includes", <dynamic>[get($luck, "branch")])))
      ? <String, dynamic>{
          "natal": callFn($renRootDetail, <dynamic>[get($native, keyOf(1)), $monthRenRoot]),
          "arriving": callFn($renRootDetail, <dynamic>[$luck, $incomingRenRoot]),
          "incomingClashes": invoke($movingClashes, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "natal");
            },
          ]),
        }
      : absent);
  dynamic $outsideChenRoots = invoke($renNativeRoots, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "branch") != "辰");
    },
  ]);
  dynamic $outsideChenRoot = (truth((get($outsideChenRoots, "length") == 1))
      ? get($outsideChenRoots, keyOf(0))
      : absent);
  dynamic $shenColumn =
      ((truth((maybeGet($outsideChenRoot, "branch") == "申")) && truth(get($outsideChenRoot, "exactStem")))
      ? invoke($native, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "position") == get($outsideChenRoot, "position"));
          },
        ])
      : absent);
  dynamic $dingChenZiRootComparison =
      (((((((((truth($timeKnown) && truth((get(get($natal, "day"), keyOf(0)) == "丁"))) && truth(get($ren, "length"))) &&
                              truth((maybeGet($monthRenRoot, "branch") == "辰"))) &&
                          truth($shenColumn)) &&
                      truth($outsideChenRoot)) &&
                  truth($incomingRenRoot)) &&
              truth((get($luck, "branch") == "子"))) &&
          truth((maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "stem") == "癸")))
      ? <String, dynamic>{
          "natal": callFn($renRootDetail, <dynamic>[get($native, keyOf(1)), $monthRenRoot]),
          "originalShen": callFn($renRootDetail, <dynamic>[$shenColumn, $outsideChenRoot]),
          "arriving": callFn($renRootDetail, <dynamic>[$luck, $incomingRenRoot]),
          "annualClash":
              (truth(
                callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($shenColumn, "branch")]),
              )
              ? callFn($witness, <dynamic>[$annual])
              : absent),
          "incomingClashes": invoke($movingClashes, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "natal");
            },
          ]),
        }
      : absent);
  dynamic $ziColumn =
      ((truth((maybeGet($outsideChenRoot, "branch") == "子")) &&
          truth(invoke(get($outsideChenRoot, "hiddenStems"), "includes", <dynamic>["癸"])))
      ? invoke($native, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "position") == get($outsideChenRoot, "position"));
          },
        ])
      : absent);
  dynamic $dingChenShenRootComparison =
      ((((((((truth($timeKnown) && truth((get(get($natal, "day"), keyOf(0)) == "丁"))) && truth(get($ren, "length"))) &&
                          truth((maybeGet($monthRenRoot, "branch") == "辰"))) &&
                      truth($ziColumn)) &&
                  truth($outsideChenRoot)) &&
              truth(maybeGet($incomingRenRoot, "exactStem"))) &&
          truth((get($luck, "branch") == "申")))
      ? <String, dynamic>{
          "natal": callFn($renRootDetail, <dynamic>[get($native, keyOf(1)), $monthRenRoot]),
          "originalZi": callFn($renRootDetail, <dynamic>[$ziColumn, $outsideChenRoot]),
          "arriving": callFn($renRootDetail, <dynamic>[$luck, $incomingRenRoot]),
          "annualClash":
              (truth(callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($ziColumn, "branch")]))
              ? callFn($witness, <dynamic>[$annual])
              : absent),
          "incomingClashes": invoke($movingClashes, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "natal");
            },
          ]),
        }
      : absent);
  dynamic $haiColumn =
      ((truth((maybeGet($outsideChenRoot, "branch") == "亥")) && truth(get($outsideChenRoot, "exactStem")))
      ? invoke($native, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "position") == get($outsideChenRoot, "position"));
          },
        ])
      : absent);
  dynamic $dingChenHaiRootComparison =
      (((((((((truth($timeKnown) && truth((get(get($natal, "day"), keyOf(0)) == "丁"))) && truth(get($ren, "length"))) &&
                              truth((maybeGet($monthRenRoot, "branch") == "辰"))) &&
                          truth($haiColumn)) &&
                      truth($outsideChenRoot)) &&
                  truth($incomingRenRoot)) &&
              truth((get($luck, "branch") == "子"))) &&
          truth((maybeGet(get(get($luck, "hiddenStems"), keyOf(0)), "stem") == "癸")))
      ? <String, dynamic>{
          "natal": callFn($renRootDetail, <dynamic>[get($native, keyOf(1)), $monthRenRoot]),
          "originalHai": callFn($renRootDetail, <dynamic>[$haiColumn, $outsideChenRoot]),
          "arriving": callFn($renRootDetail, <dynamic>[$luck, $incomingRenRoot]),
          "annualClash":
              (truth(
                callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($haiColumn, "branch")]),
              )
              ? callFn($witness, <dynamic>[$annual])
              : absent),
          "incomingClashes": invoke($movingClashes, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "natal");
            },
          ]),
        }
      : absent);
  dynamic $checkShenRootClash = both(
    both($dingChenOfficerRootArrival, () => (get($luck, "branch") == "申")),
    () => relation(get($movingClashes, "length"), "<=", 1),
  );
  dynamic $shenRootClash = (truth($checkShenRootClash) ? get($movingClashes, keyOf(0)) : absent);
  dynamic $annualShenRootClash =
      ((truth($checkShenRootClash) &&
          truth(callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($luck, "branch")])))
      ? <String, dynamic>{
          "annual": callFn($witness, <dynamic>[$annual]),
          "luck": callFn($witness, <dynamic>[$luck]),
        }
      : absent);
  dynamic $activeRootColumns = ((truth($shenRootClash) || truth($annualShenRootClash))
      ? <dynamic>[...valuesOf($native), $luck, $annual]
      : <dynamic>[]);
  dynamic $rootRelations = (truth(get($activeRootColumns, "length"))
      ? callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          invoke($activeRootColumns, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
            },
          ]),
        ])
      : absent);
  dynamic $isShenClashEnd = (dynamic self, List argv) {
    dynamic $position = arg(argv, 0);
    return either(
      either(($position == "decadal"), () => ($position == maybeGet(maybeGet($shenRootClash, "natal"), "position"))),
      () => both(($position == "annual"), () => ($annualShenRootClash != absent)),
    );
  };
  dynamic $shenRootOpposition = (truth($rootRelations)
      ? <String, dynamic>{
          "clash": $shenRootClash,
          "annualClash": $annualShenRootClash,
          "combinations": invoke(get($rootRelations, "pairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                (get($pair, "kind") == "六合"),
                () => invoke(get($pair, "members"), "some", <dynamic>[$isShenClashEnd]),
              );
            },
          ]),
          "meetings": invoke(get($rootRelations, "groups"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return invoke(get($group, "byBranch"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $members = arg(argv, 0);
                  return invoke($members, "some", <dynamic>[$isShenClashEnd]);
                },
              ]);
            },
          ]),
          "middleBranches": invoke(
            invoke($activeRootColumns, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either((get($row, "branch") == "午"), () => (get($row, "branch") == "子"));
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "stemSubstituteMeeting": callFn($stemSubstituteMeeting, <dynamic>[$activeRootColumns, "申子辰", "子", "壬癸"]),
        }
      : absent);
  dynamic $water = invoke($groups, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "values") == "申子辰");
    },
  ]);
  dynamic $waterNativeAssociates = callFn(v97_bazi_zpqz_relations_unique, <dynamic>[
    invoke(
      invoke(get($water, "members"), "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both((get($row, "branch") != "辰"), () => get(get($row, "natalPositions"), "length"));
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "branch");
        },
      ],
    ),
  ]);
  dynamic $waterHidden = invoke(get($context, "hiddenActivations"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["壬", "癸"], "includes", <dynamic>[get($row, "stem")]);
    },
  ]);
  dynamic $waterGroupHidden = invoke($waterHidden, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(<dynamic>["申", "子", "辰"], "includes", <dynamic>[get($row, "branch")]);
    },
  ]);
  dynamic $waterSealExposures = invoke($waterGroupHidden, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return get($row, "luckStemSame");
    },
  ]);
  dynamic $newWaterSealExposure = (truth($timeKnown)
      ? invoke($waterSealExposures, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "newlyExposedByLuck") == true);
          },
        ])
      : absent);
  dynamic $yiChenSealCase = both(
    both(
      both($timeKnown, () => (get(get($natal, "day"), keyOf(0)) == "乙")),
      () => (get(get($natal, "month"), keyOf(1)) == "辰"),
    ),
    () => relation(get($waterNativeAssociates, "length"), ">", 0),
  );
  dynamic $waterSealExposureRoute = ((truth($yiChenSealCase) && truth($newWaterSealExposure))
      ? (truth((get($luck, "stem") == "壬")) ? "ren-from-shen" : "gui-from-zi-chen")
      : "none");
  dynamic $sealQi = (dynamic self, List argv) {
    final temp3 = arg(argv, 0);
    dynamic $position = get(temp3, "position");
    dynamic $pillar = get(temp3, "pillar");
    dynamic $stem = get(temp3, "stem");
    dynamic $tenGod = get(temp3, "tenGod");
    return <String, dynamic>{
      "position": $position,
      "pillar": $pillar,
      "stem": $stem,
      "tenGod": $tenGod,
      "mainQi":
          (maybeGet(
            maybeGet(
              maybeGet(
                invoke($native, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "position") == $position);
                  },
                ]),
                "hiddenStems",
              ),
              keyOf(0),
            ),
            "stem",
          ) ==
          $stem),
    };
  };
  dynamic $yiChenVisibleSeals = (truth($yiChenSealCase)
      ? invoke(
          invoke($nonDay, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return invoke(<dynamic>["壬", "癸"], "includes", <dynamic>[get($row, "stem")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                ...fields(callFn($witness, <dynamic>[$row])),
                "tenGod": get($row, "tenGod"),
              };
            },
          ],
        )
      : <dynamic>[]);
  dynamic $sealKinds = (dynamic self, List argv) {
    dynamic $rows = arg(argv, 0);
    return invoke(
      <dynamic>["正印", "偏印"],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $kind = arg(argv, 0);
          return invoke($rows, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "tenGod") == $kind);
            },
          ]);
        },
      ],
    );
  };
  dynamic $yiChenNativeSeals = (truth($yiChenSealCase)
      ? <String, dynamic>{
          "group": invoke($waterGroupHidden, "map", <dynamic>[$sealQi]),
          "outsideGroup": invoke(
            invoke($waterHidden, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (!truth(invoke(<dynamic>["申", "子", "辰"], "includes", <dynamic>[get($row, "branch")])));
              },
            ]),
            "map",
            <dynamic>[$sealQi],
          ),
          "visible": $yiChenVisibleSeals,
          "nativeWaterGroup": <String, dynamic>{
            "complete": get($water, "natalComplete"),
            "members": invoke(get($water, "members"), "map", <dynamic>[
              (dynamic self, List argv) {
                final temp4 = arg(argv, 0);
                dynamic $branch = get(temp4, "branch");
                dynamic $natalPositions = get(temp4, "natalPositions");
                return <String, dynamic>{"branch": $branch, "natalPositions": $natalPositions};
              },
            ]),
            "missingBranches": invoke(
              invoke(get($water, "members"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (!truth(get(get($row, "natalPositions"), "length")));
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return get($row, "branch");
                },
              ],
            ),
          },
          "groupKinds": callFn($sealKinds, <dynamic>[$waterGroupHidden]),
          "natalKinds": callFn($sealKinds, <dynamic>[
            <dynamic>[...valuesOf($waterHidden), ...valuesOf($yiChenVisibleSeals)],
          ]),
          "newExposure": (truth($newWaterSealExposure)
              ? <String, dynamic>{
                  "incoming": <String, dynamic>{
                    ...fields(callFn($witness, <dynamic>[$luck])),
                    "tenGod": get($luck, "tenGod"),
                  },
                  "sourceColumns": invoke(
                    invoke($waterSealExposures, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return (get($row, "newlyExposedByLuck") == true);
                      },
                    ]),
                    "map",
                    <dynamic>[$sealQi],
                  ),
                  "otherExposed": invoke($yiChenVisibleSeals, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "stem") != get($luck, "stem"));
                    },
                  ]),
                }
              : absent),
        }
      : absent);
  dynamic $waterSealPromotionReady = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[
          both(
            maybeGet($yiChenNativeSeals, "newExposure"),
            () => (get(get($yiChenNativeSeals, "natalKinds"), "length") == 2),
          ),
        ])
      : absent);
  dynamic $youExample = <String, dynamic>{
    "natalJia": (get(get($natal, "day"), keyOf(0)) == "甲"),
    "natalYouPositions": get(callFn($count, <dynamic>["酉"]), "positions"),
    "movingMao": (get($luck, "branch") == "卯"),
    "natalSiPositions": get(callFn($count, <dynamic>["巳"]), "positions"),
    "natalChouPositions": get(callFn($count, <dynamic>["丑"]), "positions"),
    "natalHaiPositions": get(callFn($count, <dynamic>["亥"]), "positions"),
    "natalWeiPositions": get(callFn($count, <dynamic>["未"]), "positions"),
    "natalChenPositions": get(callFn($count, <dynamic>["辰"]), "positions"),
    "natalXuPositions": get(callFn($count, <dynamic>["戌"]), "positions"),
  };
  dynamic $checksYouRelief = both(
    both(both($timeKnown, () => get($youExample, "natalJia")), () => (get(get($natal, "month"), keyOf(1)) == "酉")),
    () => get($youExample, "movingMao"),
  );
  dynamic $clashingYou = (truth($checksYouRelief)
      ? invoke(
          invoke($movingClashes, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get(get($row, "natal"), "branch") == "酉");
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return get($row, "natal");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $youLiuheRoutes = (truth($checksYouRelief)
      ? invoke(
          <dynamic>[
            <String, dynamic>{
              "positions": get($youExample, "natalChenPositions"),
              "partner": "辰",
              "rivalValues": "申子辰",
              "center": "子",
              "rivalStems": "壬癸",
              "lu": "亥",
            },
            <String, dynamic>{
              "positions": get($youExample, "natalXuPositions"),
              "partner": "戌",
              "rivalValues": "寅午戌",
              "center": "午",
              "rivalStems": "丙丁",
              "lu": "巳",
            },
          ],
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              final temp5 = arg(argv, 0);
              dynamic $positions = get(temp5, "positions");
              dynamic $partner = get(temp5, "partner");
              dynamic $rivalValues = get(temp5, "rivalValues");
              dynamic $center = get(temp5, "center");
              dynamic $rivalStems = get(temp5, "rivalStems");
              dynamic $lu = get(temp5, "lu");
              if (!truth(get($positions, "length"))) {
                return <dynamic>[];
              }
              dynamic $rival = invoke($groups, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "values") == $rivalValues);
                },
              ]);
              dynamic $missing = invoke(get($rival, "members"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (!truth(get(get($row, "natalPositions"), "length")));
                },
              ]);
              dynamic $luMembers = invoke(
                invoke($native, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "branch") == $lu);
                  },
                ]),
                "map",
                <dynamic>[$witness],
              );
              dynamic $natalRivalLuMeeting =
                  (((truth((get($missing, "length") == 1)) &&
                          truth((get(get($missing, keyOf(0)), "branch") == $center))) &&
                      truth(get($luMembers, "length")))
                  ? <String, dynamic>{
                      "branches": $rivalValues,
                      "center": $center,
                      "outerMembers": invoke(
                        invoke($native, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return both(
                              (get($row, "branch") != $center),
                              () => invoke($rivalValues, "includes", <dynamic>[get($row, "branch")]),
                            );
                          },
                        ]),
                        "map",
                        <dynamic>[$witness],
                      ),
                      "luMembers": $luMembers,
                    }
                  : absent);
              dynamic $sharedChenClash =
                  (((truth(($partner == "辰")) && truth((get($positions, "length") == 1))) &&
                      truth((get($clashingYou, "length") == 2)))
                  ? <String, dynamic>{
                      "partner": callFn($witness, <dynamic>[
                        invoke($native, "find", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return (get($row, "position") == get($positions, keyOf(0)));
                          },
                        ]),
                      ]),
                      "targets": $clashingYou,
                    }
                  : absent);
              return <dynamic>[
                <String, dynamic>{
                  "partner": $partner,
                  "positions": $positions,
                  "rivalValues": $rivalValues,
                  "rivalMembers": get($rival, "members"),
                  "natalRivalComplete": (get($rival, "natalComplete") == true),
                  "natalRivalHalf": both(
                    (get($missing, "length") == 1),
                    () => invoke(get($rival, "members"), "some", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return both(
                          (get($row, "branch") == $center),
                          () => relation(get(get($row, "natalPositions"), "length"), ">", 0),
                        );
                      },
                    ]),
                  ),
                  "natalRivalStemMeeting": callFn($stemSubstituteMeeting, <dynamic>[
                    $native,
                    $rivalValues,
                    $center,
                    $rivalStems,
                  ]),
                  "natalRivalLuMeeting": $natalRivalLuMeeting,
                  "annualCompletesRival": both(
                    (get($missing, "length") == 1),
                    () => (get(get($missing, keyOf(0)), "branch") == get($annual, "branch")),
                  ),
                  "natalPartnerClashes": invoke($nativeClashes, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return invoke(get($pair, "members"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return invoke($positions, "includes", <dynamic>[get($row, "position")]);
                        },
                      ]);
                    },
                  ]),
                  "annualPartnerClashes": invoke(
                    invoke($native, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return both(
                          invoke($positions, "includes", <dynamic>[get($row, "position")]),
                          () => callFn(v97_bazi_zpqz_relations_clash, <dynamic>[
                            get($annual, "branch"),
                            get($row, "branch"),
                          ]),
                        );
                      },
                    ]),
                    "map",
                    <dynamic>[$witness],
                  ),
                  "sharedChenClash": $sharedChenClash,
                },
              ];
              return absent;
            },
          ],
        )
      : absent);
  dynamic $youClashReliefRoutes = <dynamic>[];
  if (truth($youLiuheRoutes)) {
    if (truth(get(get($youExample, "natalSiPositions"), "length"))) {
      invoke($youClashReliefRoutes, "push", <dynamic>["si-you"]);
    }
    if ((truth(get(get($youExample, "natalHaiPositions"), "length")) ||
        truth(get(get($youExample, "natalWeiPositions"), "length")))) {
      invoke($youClashReliefRoutes, "push", <dynamic>["mao-wood"]);
    }
    for (final loop6 in valuesOf($youLiuheRoutes)) {
      dynamic $route = loop6;
      {
        if ((!truth(get($route, "natalRivalComplete")) && !truth(get($route, "sharedChenClash")))) {
          invoke($youClashReliefRoutes, "push", <dynamic>[
            (truth((get($route, "partner") == "辰")) ? "chen-you" : "mao-xu"),
          ]);
        }
      }
    }
  }
  dynamic $youSourceRelief = (truth($checksYouRelief)
      ? <String, dynamic>{
          "month": callFn($witness, <dynamic>[get($native, keyOf(1))]),
          "luck": callFn($witness, <dynamic>[$luck]),
          "nativeSi": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "branch") == "巳");
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "nativeChou": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "branch") == "丑");
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
          "textYearWood":
              (truth(invoke(<dynamic>["亥", "未"], "includes", <dynamic>[get(get($native, keyOf(0)), "branch")]))
              ? callFn($witness, <dynamic>[get($native, keyOf(0))])
              : absent),
          "annotatedNativeWood": invoke(
            invoke($native, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(<dynamic>["亥", "未"], "includes", <dynamic>[get($row, "branch")]);
              },
            ]),
            "map",
            <dynamic>[$witness],
          ),
        }
      : absent);
  dynamic $youSiMeetingSeparatedByYin =
      ((((truth((maybeGet(maybeGet($youSourceRelief, "nativeSi"), "length") == 1)) &&
                  !truth(get(get($youSourceRelief, "nativeChou"), "length"))) &&
              truth((get(get($native, keyOf(2)), "branch") == "寅"))) &&
          truth((get(get($native, keyOf(3)), "branch") == "巳")))
      ? <String, dynamic>{
          "month": get($youSourceRelief, "month"),
          "intervening": callFn($witness, <dynamic>[get($native, keyOf(2))]),
          "si": get(get($youSourceRelief, "nativeSi"), keyOf(0)),
        }
      : absent);
  dynamic $annotatedWoodGroup = both(
    $youSourceRelief,
    () => invoke($groups, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "values") == "亥卯未");
      },
    ]),
  );
  dynamic $nativeHalfMeetingPartner =
      (truth((maybeGet(maybeGet($annotatedWoodGroup, "missingInKnownPositions"), "length") == 1))
      ? maybeGet(maybeGet(maybeGet($youSourceRelief, "annotatedNativeWood"), keyOf(0)), "branch")
      : absent);
  dynamic $youSourceReliefRoutes = (truth($youSourceRelief)
      ? invoke(
          <dynamic>[
            both(relation(get(get($youSourceRelief, "nativeSi"), "length"), ">", 0), () => "natal-si-you"),
            both(
              both(
                relation(get(get($youSourceRelief, "nativeSi"), "length"), ">", 0),
                () => relation(get(get($youSourceRelief, "nativeChou"), "length"), ">", 0),
              ),
              () => "natal-si-you-chou",
            ),
            both(get($youSourceRelief, "textYearWood"), () => "year-hai-wei-meets-luck"),
            both(maybeGet($annotatedWoodGroup, "completeWithLuck"), () => "hai-mao-wei-in-natal-and-luck"),
            both(
              both(
                (maybeGet(maybeGet($annotatedWoodGroup, "missingInKnownPositions"), "length") == 1),
                () => (get(get($annotatedWoodGroup, "missingInKnownPositions"), keyOf(0)) == get($annual, "branch")),
              ),
              () => "hai-mao-wei-annual-supplement",
            ),
          ],
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $route = arg(argv, 0);
              return (kindOf($route) == "string");
            },
          ],
        )
      : <dynamic>[]);
  dynamic $noOtherYouMeetingClash = (dynamic self, List argv) {
    dynamic $branches = arg(argv, 0);
    dynamic $members = invoke($native, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke($branches, "includes", <dynamic>[get($row, "branch")]);
      },
    ]);
    dynamic $positions = construct(setFn, <dynamic>[
      invoke($members, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return get($row, "position");
        },
      ]),
    ]);
    return both(
      both(
        (!truth(
          invoke($nativeClashes, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return invoke(get($pair, "members"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return invoke($positions, "has", <dynamic>[get($row, "position")]);
                },
              ]);
            },
          ]),
        )),
        () => (!truth(
          invoke($members, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($row, "branch")]);
            },
          ]),
        )),
      ),
      () => (!truth(callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($luck, "branch")]))),
    );
    return absent;
  };
  dynamic $youSourceMeetingRoutes = (truth($timeKnown)
      ? ((truth($youSourceRelief) && truth((get($clashingYou, "length") == 1)))
            ? invoke(
                <dynamic>[
                  both(
                    both(
                      both(
                        relation(get(get($youSourceRelief, "nativeSi"), "length"), ">", 0),
                        () => relation(get(get($youSourceRelief, "nativeChou"), "length"), ">", 0),
                      ),
                      () => callFn($noOtherYouMeetingClash, <dynamic>["巳酉丑"]),
                    ),
                    () => "natal-si-you-chou",
                  ),
                  both(
                    both(
                      both(
                        both(
                          both(
                            (get(get($youSourceRelief, "nativeSi"), "length") == 1),
                            () => (!truth(get(get($youSourceRelief, "nativeChou"), "length"))),
                          ),
                          () => (get($annual, "branch") != "丑"),
                        ),
                        () => (!truth($youSiMeetingSeparatedByYin)),
                      ),
                      () => callFn($noOtherYouMeetingClash, <dynamic>["巳酉"]),
                    ),
                    () => "natal-si-with-month-you",
                  ),
                  both(
                    both(
                      maybeGet($annotatedWoodGroup, "completedByLuck"),
                      () => callFn($noOtherYouMeetingClash, <dynamic>["亥未酉"]),
                    ),
                    () => "luck-hai-mao-wei",
                  ),
                  both(
                    both(($nativeHalfMeetingPartner == "亥"), () => callFn($noOtherYouMeetingClash, <dynamic>["亥未酉"])),
                    () => "luck-mao-with-natal-hai",
                  ),
                  both(
                    both(($nativeHalfMeetingPartner == "未"), () => callFn($noOtherYouMeetingClash, <dynamic>["亥未酉"])),
                    () => "luck-mao-with-natal-wei",
                  ),
                ],
                "filter",
                <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $route = arg(argv, 0);
                    return (kindOf($route) == "string");
                  },
                ],
              )
            : <dynamic>[])
      : absent);
  dynamic $youSourceLiuheRoutes = (truth($timeKnown)
      ? invoke(fallback($youLiuheRoutes, () => <dynamic>[]), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $route = arg(argv, 0);
            final temp7 = valuesOf(get($route, "positions")).toList();
            dynamic $partnerPosition = arg(temp7, 0);
            dynamic $partner = get($route, "partner");
            if ((((((((truth((get($clashingYou, "length") != 1)) ||
                                        truth((get(get($route, "positions"), "length") != 1))) ||
                                    truth(get($route, "natalRivalComplete"))) ||
                                truth(get($route, "natalRivalHalf"))) ||
                            truth(get($route, "natalRivalStemMeeting"))) ||
                        truth(get($route, "natalRivalLuMeeting"))) ||
                    truth(
                      invoke(plus(get($route, "rivalValues"), "卯酉"), "includes", <dynamic>[get($annual, "branch")]),
                    )) ||
                !truth(callFn($noOtherYouMeetingClash, <dynamic>[plus("酉", $partner)])))) {
              return <dynamic>[];
            }
            if (truth(($partner == "辰"))) {
              return (truth(invoke(<dynamic>["year", "day"], "includes", <dynamic>[$partnerPosition]))
                  ? <dynamic>["chen-you"]
                  : <dynamic>[]);
            }
            return <dynamic>["mao-xu"];
            return absent;
          },
        ])
      : absent);
  dynamic $luckStemNativeRoots = callFn($rooted, <dynamic>[get($luck, "stem"), $native]);
  dynamic $luckStemOwnRoots = callFn($rooted, <dynamic>[
    get($luck, "stem"),
    <dynamic>[$luck],
  ]);
  dynamic $stemBranch = callFn(v98_bazi_zpqz_stem_branch_baziZpqzStemBranch, <dynamic>[
    $natal,
    $timeKnown,
    $luckPillar,
  ]);
  dynamic $movingStemClashes = invoke(
    invoke(get($stemBranch, "branchRelations"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          (get($pair, "kind") == "天干四冲"),
          () => invoke(get($pair, "members"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "position") == "decadal");
            },
          ]),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          "natal": callFn($witness, <dynamic>[
            invoke($native, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return invoke(get($pair, "members"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $member = arg(argv, 0);
                    return (get($member, "position") == get($row, "position"));
                  },
                ]);
              },
            ]),
          ]),
          "luck": callFn($witness, <dynamic>[$luck]),
          "sourceLayer": "stem",
        };
      },
    ],
  );
  dynamic $annualClashesAt = (dynamic self, List argv) {
    dynamic $targetPositions = arg(argv, 0);
    return invoke($targetPositions, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $position = arg(argv, 0);
        dynamic $target = (truth(($position == "decadal"))
            ? $luck
            : invoke($native, "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "position") == $position);
                },
              ]));
        return ((truth($target) &&
                truth(callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($target, "branch")])))
            ? <dynamic>[
                <String, dynamic>{
                  "target": callFn($witness, <dynamic>[$target]),
                  "annual": callFn($witness, <dynamic>[$annual]),
                },
              ]
            : <dynamic>[]);
        return absent;
      },
    ]);
  };
  dynamic $annualFireMeetingClashes = callFn($annualClashesAt, <dynamic>[
    <dynamic>[
      ...valuesOf(
        construct(setFn, <dynamic>[
          invoke(get($stemBranch, "fireMeetingPaths"), "flatMap", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return <dynamic>[get(get($path, "wuFire"), "position"), get(get($path, "root"), "position"), "decadal"];
            },
          ]),
        ]),
      ),
    ],
  ]);
  dynamic $fireMeetingPaths = invoke(get($stemBranch, "fireMeetingPaths"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      return <String, dynamic>{
        ...fields($path),
        "annualClashes": invoke($annualFireMeetingClashes, "filter", <dynamic>[
          (dynamic self, List argv) {
            final temp8 = arg(argv, 0);
            dynamic $target = get(temp8, "target");
            return invoke(
              <dynamic>[get(get($path, "root"), "position"), get(get($path, "wuFire"), "position"), "decadal"],
              "includes",
              <dynamic>[get($target, "position")],
            );
          },
        ]),
      };
    },
  ]);
  final temp9 = $stemBranch;
  dynamic $dingYouSiWealth = get(temp9, "dingYouSiWealth");
  dynamic $dingYouZiChain = get(temp9, "dingYouZiChain");
  dynamic $groupWitnesses = (dynamic self, List argv) {
    dynamic $values = arg(argv, 0);
    dynamic $group = invoke($groups, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "values") == $values);
      },
    ]);
    dynamic $members = invoke(
      <dynamic>[...valuesOf($native), $luck],
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return invoke($values, "includes", <dynamic>[get($row, "branch")]);
        },
      ],
    );
    dynamic $hasMember = (dynamic self, List argv) {
      dynamic $position = arg(argv, 0);
      return invoke($members, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return (get($row, "position") == $position);
        },
      ]);
    };
    dynamic $competingClashes = <dynamic>[
      ...valuesOf(
        invoke($nativeClashes, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(get($row, "members"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $member = arg(argv, 0);
                return callFn($hasMember, <dynamic>[get($member, "position")]);
              },
            ]);
          },
        ]),
      ),
      ...valuesOf(
        invoke(
          invoke($movingClashes, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either(
                callFn($hasMember, <dynamic>["decadal"]),
                () => callFn($hasMember, <dynamic>[get(get($row, "natal"), "position")]),
              );
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return <String, dynamic>{
                "kind": "六冲",
                "members": <dynamic>[get($row, "natal"), get($row, "luck")],
              };
            },
          ],
        ),
      ),
    ];
    dynamic $missingBranches = get($group, "missingInKnownPositions");
    return <String, dynamic>{
      "values": $values,
      "members": invoke($members, "map", <dynamic>[$witness]),
      "natalComplete": get($group, "natalComplete"),
      "completedByLuck": get($group, "completedByLuck"),
      "missingBranches": $missingBranches,
      "competingClashes": $competingClashes,
      "annualClashes": callFn($annualClashesAt, <dynamic>[
        invoke($members, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return get($row, "position");
          },
        ]),
      ]),
      "annualMissingMember":
          (((truth($timeKnown) && truth((get($missingBranches, "length") == 1))) &&
              truth((get($missingBranches, keyOf(0)) == get($annual, "branch"))))
          ? callFn($witness, <dynamic>[$annual])
          : absent),
    };
    return absent;
  };
  dynamic $fireMeetingGroupWitnesses = (truth(get(get($stemBranch, "fireMeetingPaths"), "length"))
      ? callFn($groupWitnesses, <dynamic>["寅午戌"])
      : absent);
  dynamic $fireMeetingStatus = both(
    $fireMeetingGroupWitnesses,
    () => (truth(get($fireMeetingGroupWitnesses, "natalComplete"))
        ? "natal-complete"
        : (truth(get($fireMeetingGroupWitnesses, "completedByLuck"))
              ? "luck-completes"
              : (truth(get($fireMeetingGroupWitnesses, "annualMissingMember")) ? "annual-supplement" : "incomplete"))),
  );
  dynamic $fireMeetingSourcePaths = (truth(($fireMeetingStatus == "luck-completes"))
      ? invoke($fireMeetingPaths, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            dynamic $partnerBranch = (truth((get($luck, "branch") == "寅")) ? "戌" : "寅");
            dynamic $wuIndex = invoke($native, "findIndex", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "position") == get(get($path, "wuFire"), "position"));
              },
            ]);
            return invoke($native, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $partner = arg(argv, 0);
                dynamic $index = arg(argv, 1);
                if (truth((get($partner, "branch") != $partnerBranch))) {
                  return <dynamic>[];
                }
                dynamic $yinPosition = (truth((get($luck, "branch") == "寅")) ? "decadal" : get($partner, "position"));
                dynamic $selected = construct(setFn, <dynamic>[
                  <dynamic>[
                    get(get($path, "target"), "position"),
                    get(get($path, "root"), "position"),
                    get(get($path, "wuFire"), "position"),
                    get($partner, "position"),
                    "decadal",
                  ],
                ]);
                dynamic $competingClashes = invoke(get($stemBranch, "branchRelations"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return both(
                      (get($pair, "kind") == "六冲"),
                      () => invoke(get($pair, "members"), "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return invoke($selected, "has", <dynamic>[get($row, "position")]);
                        },
                      ]),
                    );
                  },
                ]);
                dynamic $shenRootClash = (truth((get(get($path, "root"), "branch") == "申"))
                    ? invoke($competingClashes, "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $pair = arg(argv, 0);
                          return both(
                            invoke(get($pair, "members"), "some", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return (get($row, "position") == get(get($path, "root"), "position"));
                              },
                            ]),
                            () => invoke(get($pair, "members"), "some", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return (get($row, "position") == $yinPosition);
                              },
                            ]),
                          );
                        },
                      ])
                    : absent);
                return <dynamic>[
                  <String, dynamic>{
                    "target": get($path, "target"),
                    "root": get($path, "root"),
                    "wuFire": get($path, "wuFire"),
                    "partner": callFn($witness, <dynamic>[$partner]),
                    "movingFire": get($path, "movingFire"),
                    "betweenStemAndWu": get($path, "betweenStemAndWu"),
                    "betweenRootAndWu": get($path, "betweenRootAndWu"),
                    "betweenWuAndPartner": invoke(
                      invoke($native, "slice", <dynamic>[
                        plus(invoke(mathClass, "min", <dynamic>[$wuIndex, $index]), 1),
                        invoke(mathClass, "max", <dynamic>[$wuIndex, $index]),
                      ]),
                      "map",
                      <dynamic>[$witness],
                    ),
                    "competingClashes": $competingClashes,
                    "annualClashes": callFn($annualClashesAt, <dynamic>[
                      <dynamic>[...valuesOf($selected)],
                    ]),
                    "shenRootClash": $shenRootClash,
                    "shenRootClashSource": (truth($shenRootClash)
                        ? (truth(($yinPosition == "decadal")) ? "luck-yin" : "natal-yin")
                        : absent),
                  },
                ];
                return absent;
              },
            ]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $fireMeetingUnopposedXin = (truth($timeKnown)
      ? invoke($fireMeetingSourcePaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both(
                      (get(get($path, "target"), "stem") == "辛"),
                      () => relation(get(get($path, "betweenStemAndWu"), "length"), "<=", 1),
                    ),
                    () => relation(get(get($path, "betweenRootAndWu"), "length"), "<=", 1),
                  ),
                  () => relation(get(get($path, "betweenWuAndPartner"), "length"), "<=", 1),
                ),
                () => (!truth(get(get($path, "competingClashes"), "length"))),
              ),
              () => (!truth(get(get($path, "annualClashes"), "length"))),
            );
          },
        ])
      : absent);
  dynamic $fireMeetingWithMonthlyGeng = (truth($timeKnown)
      ? invoke($fireMeetingSourcePaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    both(
                      both(
                        both(
                          (get(get($path, "target"), "stem") == "庚"),
                          () => (get(get($path, "root"), "position") == "month"),
                        ),
                        () => (get($path, "shenRootClash") != absent),
                      ),
                      () => (get(get($path, "competingClashes"), "length") == 1),
                    ),
                    () => (!truth(get(get($path, "annualClashes"), "length"))),
                  ),
                  () => relation(get(get($path, "betweenStemAndWu"), "length"), "<=", 1),
                ),
                () => relation(get(get($path, "betweenRootAndWu"), "length"), "<=", 1),
              ),
              () => relation(get(get($path, "betweenWuAndPartner"), "length"), "<=", 1),
            );
          },
        ])
      : absent);
  dynamic $unopposedFireHalfPaths =
      ((truth((maybeGet(maybeGet($fireMeetingGroupWitnesses, "missingBranches"), "length") == 1)) &&
          !truth(
            invoke($native, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "branch") == get($luck, "branch"));
              },
            ]),
          ))
      ? invoke($fireMeetingPaths, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            dynamic $positions = <dynamic>[
              get(get($path, "target"), "position"),
              get(get($path, "root"), "position"),
              get(get($path, "wuFire"), "position"),
              "decadal",
            ];
            return both(
              both(
                both(
                  relation(get(get($path, "betweenStemAndWu"), "length"), "<=", 1),
                  () => relation(get(get($path, "betweenRootAndWu"), "length"), "<=", 1),
                ),
                () => (!truth(
                  invoke(get($stemBranch, "branchRelations"), "some", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        (get($pair, "kind") == "六冲"),
                        () => invoke(get($pair, "members"), "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return invoke($positions, "includes", <dynamic>[get($row, "position")]);
                          },
                        ]),
                      );
                    },
                  ]),
                )),
              ),
              () => (!truth(get(callFn($annualClashesAt, <dynamic>[$positions]), "length"))),
            );
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $fireHalfMeetingTargetStems = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke(
          invoke($unopposedFireHalfPaths, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return (get(get($path, "root"), "position") == "month");
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return get(get($path, "target"), "stem");
            },
          ],
        ),
      ]),
    ),
  ];
  dynamic $fireHalfYearXinSamePillar = (truth($timeKnown)
      ? invoke($unopposedFireHalfPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both((get(get($path, "target"), "stem") == "辛"), () => (get(get($path, "target"), "position") == "year")),
              () => (get(get($path, "root"), "position") == "year"),
            );
          },
        ])
      : absent);
  dynamic $fireMeetingMonthShenClashes = <dynamic>[
    ...valuesOf(
      construct(setFn, <dynamic>[
        invoke(
          invoke($fireMeetingSourcePaths, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return (get(get($path, "root"), "position") == "month");
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $path = arg(argv, 0);
              return (truth(get($path, "shenRootClashSource"))
                  ? <dynamic>[get($path, "shenRootClashSource")]
                  : <dynamic>[]);
            },
          ],
        ),
      ]),
    ),
  ];
  dynamic $direction = invoke(v97_bazi_zpqz_relations_directions, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return invoke(get($row, "values"), "includes", <dynamic>[get($luck, "branch")]);
    },
  ]);
  dynamic $printedDirectionExample = maybeGet(
    invoke(v97_bazi_zpqz_relations_printedDirectionExamples, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(get($row, "pillars"), "includes", <dynamic>[$luckPillar]);
      },
    ]),
    "label",
  );
  dynamic $directionRootContext =
      ((truth($timeKnown) && (!truth(get($luckStemOwnRoots, "length")) || truth($printedDirectionExample)))
      ? <String, dynamic>{
          "example": $printedDirectionExample,
          "stemElement": get($luck, "stemElement"),
          "branchMainQi": get(get($luck, "hiddenStems"), keyOf(0)),
          "branchFeedsStem": invoke(
            invoke(get($stemBranch, "luckPillarElementLinks"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get(get($row, "from"), "kind") == "运支藏干"), () => (get($row, "relation") == "生"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "from");
              },
            ],
          ),
          "stemFeedsBranch": invoke(
            invoke(get($stemBranch, "luckPillarElementLinks"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get(get($row, "to"), "kind") == "运支藏干"), () => (get($row, "relation") == "生"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "to");
              },
            ],
          ),
          "natalSources": invoke(
            invoke(get($stemBranch, "natalComponentContacts"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get(get($row, "to"), "kind") == "运干"), () => (get($row, "relation") == "生"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return get($row, "from");
              },
            ],
          ),
          "natalDayFeedsStem": callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
            get(get($natal, "day"), keyOf(0)),
            get($luck, "stem"),
          ]),
        }
      : absent);
  dynamic $renHaiOfficer = get($context, "renHaiOfficerContext");
  dynamic $returnOutput = maybeInvoke(maybeGet($renHaiOfficer, "woodContacts"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "position") == "decadal");
    },
  ]);
  dynamic $renHaiReturnContacts = ((truth($renHaiOfficer) && truth($returnOutput))
      ? invoke(get($stemBranch, "returnClashes"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            dynamic $sealStem = (truth((get(get($pair, "natal"), "branch") == "申")) ? "庚" : "辛");
            dynamic $seal = invoke(get(get($pair, "natal"), "hiddenStems"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "stem") == $sealStem);
              },
            ]);
            if ((!truth($seal) ||
                !truth(
                  callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($seal, "stem"),
                    get($returnOutput, "stem"),
                  ]),
                ))) {
              return <dynamic>[];
            }
            return <dynamic>[
              <String, dynamic>{
                "seal": <String, dynamic>{
                  "position": get(get($pair, "natal"), "position"),
                  "pillar": get(get($pair, "natal"), "pillar"),
                  "branch": get(get($pair, "natal"), "branch"),
                  "stem": get($seal, "stem"),
                  "tenGod": get($seal, "tenGod"),
                },
                "output": $returnOutput,
                "monthLu": get($renHaiOfficer, "monthLu"),
              },
            ];
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $chenBirthTiming =
      (((truth($timeKnown) && truth(get($natal, "utc"))) &&
          ((truth($dingChenOfficerRootArrival) || truth($yiChenNativeSeals)) ||
              truth(get($stemBranch, "chenOfficerGuard"))))
      ? callFn(v97_bazi_zpqz_relations_zpqzChenBirthTiming, <dynamic>[get($natal, "utc")])
      : absent);
  dynamic $guard = get($stemBranch, "chenOfficerGuard");
  dynamic $chenMonthClashes =
      ((((((truth($dingChenOfficerRootArrival) || truth($dingChenZiRootComparison)) ||
                      truth($dingChenShenRootComparison)) ||
                  truth($dingChenHaiRootComparison)) ||
              truth($yiChenNativeSeals)) ||
          truth($guard))
      ? <String, dynamic>{
          "month": callFn($witness, <dynamic>[get($native, keyOf(1))]),
          "opposing": invoke(
            invoke(
              <dynamic>[
                ...valuesOf(
                  invoke($native, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "position") != "month");
                    },
                  ]),
                ),
                $luck,
                $annual,
              ],
              "filter",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v97_bazi_zpqz_relations_clash, <dynamic>[
                    get($row, "branch"),
                    get(get($native, keyOf(1)), "branch"),
                  ]);
                },
              ],
            ),
            "map",
            <dynamic>[$witness],
          ),
        }
      : absent);
  dynamic $dingChenUnopposedRootArrival = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[
          both(
            both(
              both(
                $dingChenOfficerRootArrival,
                () => (!truth(get(get($dingChenOfficerRootArrival, "incomingClashes"), "length"))),
              ),
              () => (!truth(
                callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($luck, "branch")]),
              )),
            ),
            () => (maybeGet(maybeGet($chenMonthClashes, "opposing"), "length") == 0),
          ),
        ])
      : absent);
  dynamic $dingChenZiArrivalWithAnnualShenClash = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[
          both(
            both(
              both(
                maybeGet($dingChenZiRootComparison, "annualClash"),
                () => (!truth(get(get($dingChenZiRootComparison, "incomingClashes"), "length"))),
              ),
              () => (!truth(
                callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($luck, "branch")]),
              )),
            ),
            () => (maybeGet(maybeGet($chenMonthClashes, "opposing"), "length") == 0),
          ),
        ])
      : absent);
  dynamic $dingChenShenArrivalWithAnnualZiClash = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[
          both(
            both(
              both(
                maybeGet($dingChenShenRootComparison, "annualClash"),
                () => (!truth(get(get($dingChenShenRootComparison, "incomingClashes"), "length"))),
              ),
              () => (!truth(
                callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($luck, "branch")]),
              )),
            ),
            () => (maybeGet(maybeGet($chenMonthClashes, "opposing"), "length") == 0),
          ),
        ])
      : absent);
  dynamic $dingChenZiArrivalWithAnnualHaiClash = (truth($timeKnown)
      ? callFn(booleanFn, <dynamic>[
          both(
            both(
              both(
                maybeGet($dingChenHaiRootComparison, "annualClash"),
                () => (!truth(get(get($dingChenHaiRootComparison, "incomingClashes"), "length"))),
              ),
              () => (!truth(
                callFn(v97_bazi_zpqz_relations_clash, <dynamic>[get($annual, "branch"), get($luck, "branch")]),
              )),
            ),
            () => (maybeGet(maybeGet($chenMonthClashes, "opposing"), "length") == 0),
          ),
        ])
      : absent);
  dynamic $monthMainQi = maybeGet(get(get(get($native, keyOf(1)), "hiddenStems"), keyOf(0)), "stem");
  dynamic $chenOfficerGuard = both(
    $guard,
    () => <String, dynamic>{
      ...fields($guard),
      "monthSeal": <String, dynamic>{
        ...fields(get($guard, "monthSeal")),
        "mainQi": (get(get($guard, "monthSeal"), "stem") == $monthMainQi),
      },
      "monthHurt": <String, dynamic>{
        ...fields(get($guard, "monthHurt")),
        "mainQi": (get(get($guard, "monthHurt"), "stem") == $monthMainQi),
      },
      "sealRoots": callFn($rooted, <dynamic>["甲", $native]),
      "monthHurtExposure": invoke(get($context, "hiddenActivations"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both((get($row, "position") == "month"), () => (get($row, "stem") == "戊"));
        },
      ]),
      "birthTiming": $chenBirthTiming,
    },
  );
  dynamic $fireNatalFrame = both(
    both((get(get($natal, "day"), keyOf(0)) == "丙"), () => (get(get($natal, "month"), keyOf(1)) == "子")),
    () => (get(get($natal, "year"), keyOf(1)) == "亥"),
  );
  dynamic $yearWater =
      ((truth($fireNatalFrame) &&
          truth((maybeGet(get(get(get($native, keyOf(0)), "hiddenStems"), keyOf(0)), "stem") == "壬")))
      ? callFn($hiddenWitness, <dynamic>[get($native, keyOf(0)), "壬"])
      : absent);
  dynamic $monthCommand =
      ((truth($fireNatalFrame) &&
          truth((maybeGet(get(get(get($native, keyOf(1)), "hiddenStems"), keyOf(0)), "stem") == "癸")))
      ? callFn($hiddenWitness, <dynamic>[get($native, keyOf(1)), "癸"])
      : absent);
  dynamic $coldWaterSeasonBasis = ((truth($yearWater) && truth($monthCommand))
      ? <String, dynamic>{"yearWater": $yearWater, "monthCommand": $monthCommand}
      : absent);
  dynamic $fireNatalWater = (truth($coldWaterSeasonBasis)
      ? <dynamic>[get($coldWaterSeasonBasis, "yearWater"), get($coldWaterSeasonBasis, "monthCommand")]
      : <dynamic>[]);
  dynamic $movingSameFireStem = invoke(<dynamic>["丙", "丁"], "includes", <dynamic>[get($luck, "stem")]);
  dynamic $movingSiWuBranch = invoke(<dynamic>["巳", "午"], "includes", <dynamic>[get($luck, "branch")]);
  dynamic $fireStemSupport = ((truth($coldWaterSeasonBasis) && truth($movingSameFireStem))
      ? <String, dynamic>{
          ...fields(callFn($witness, <dynamic>[$luck])),
          "tenGod": get($luck, "tenGod"),
        }
      : absent);
  dynamic $fireContacts = invoke($movingClashes, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either(
        (get(get($row, "natal"), "position") == "year"),
        () => (get(get($row, "natal"), "position") == "month"),
      );
    },
  ]);
  dynamic $fireBranchContact = ((truth($coldWaterSeasonBasis) && truth($movingSiWuBranch))
      ? invoke($fireContacts, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get(get($row, "natal"), "branch") == (truth((get($luck, "branch") == "巳")) ? "亥" : "子"));
          },
        ])
      : absent);
  dynamic $clashingWaterHidden = both(
    $fireBranchContact,
    () => invoke($fireNatalWater, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get($row, "position") == get(get($fireBranchContact, "natal"), "position"));
      },
    ]),
  );
  dynamic $fireHidden = both(
    $fireBranchContact,
    () => callFn($hiddenWitness, <dynamic>[$luck, (truth((get($luck, "branch") == "巳")) ? "丙" : "丁")]),
  );
  dynamic $coldWaterFireContact =
      (((truth($clashingWaterHidden) && truth($fireHidden)) &&
          truth(
            callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
              get($clashingWaterHidden, "stem"),
              get($fireHidden, "stem"),
            ]),
          ))
      ? <String, dynamic>{"waterHidden": $clashingWaterHidden, "fireHidden": $fireHidden}
      : absent);
  return <String, dynamic>{
    ...fields($stemBranch),
    "chenOfficerGuard": $chenOfficerGuard,
    "chenMonthClashes": $chenMonthClashes,
    "fireMeetingPaths": $fireMeetingPaths,
    "annualFireMeetingClashes": $annualFireMeetingClashes,
    "fireMeetingGroupWitnesses": $fireMeetingGroupWitnesses,
    "fireMeetingStatus": $fireMeetingStatus,
    "fireMeetingSourcePaths": $fireMeetingSourcePaths,
    "fireMeetingUnopposedXin": $fireMeetingUnopposedXin,
    "fireMeetingWithMonthlyGeng": $fireMeetingWithMonthlyGeng,
    "fireMeetingMonthShenClashes": $fireMeetingMonthShenClashes,
    "fireHalfMeetingTargetStems": $fireHalfMeetingTargetStems,
    "fireHalfYearXinSamePillar": $fireHalfYearXinSamePillar,
    "dingYouSiWealth": both(
      $dingYouSiWealth,
      () => <String, dynamic>{
        ...fields($dingYouSiWealth),
        "groupWitnesses": callFn($groupWitnesses, <dynamic>["巳酉丑"]),
        "annualEndpointClashes": callFn($annualClashesAt, <dynamic>[
          <dynamic>[
            get(get($dingYouSiWealth, "youWealth"), "position"),
            get(get($dingYouSiWealth, "siGeng"), "position"),
          ],
        ]),
      },
    ),
    "dingYouZiChain": both(
      $dingYouZiChain,
      () => <String, dynamic>{
        ...fields($dingYouZiChain),
        "groupWitnesses": callFn($groupWitnesses, <dynamic>["申子辰"]),
        "annualEndpointClashes": callFn($annualClashesAt, <dynamic>[
          <dynamic>[
            get(get($dingYouZiChain, "chenWu"), "position"),
            get(get($dingYouZiChain, "youWealth"), "position"),
            get(get($dingYouZiChain, "luckZiGui"), "position"),
          ],
        ]),
      },
    ),
    "profile": get(v97_bazi_zpqz_relations_zpqzMovingPolicy, "profile"),
    "timeKnown": $timeKnown,
    "dayMaster": get(get($natal, "day"), keyOf(0)),
    "natalYearBranch": get(get($natal, "year"), keyOf(1)),
    "natalMonthBranch": get(get($natal, "month"), keyOf(1)),
    "natalPillars": invoke($native, "map", <dynamic>[$witness]),
    "luckPillar": $luckPillar,
    "luckStem": get($luck, "stem"),
    "luckBranch": get($luck, "branch"),
    "luckTenGod": get($luck, "tenGod"),
    "annualPillar": $annualPillar,
    "annualStem": get($annual, "stem"),
    "annualBranch": get($annual, "branch"),
    "natalBranches": invoke($native, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "branch");
      },
    ]),
    "branchCounts": $branchCounts,
    "exactTwoShenOneYin": $exactTwoShenOneYin,
    "twoClashPairings": $twoClashPairings,
    "movingClashes": $movingClashes,
    "movingStemClashes": $movingStemClashes,
    "nativeClashes": $nativeClashes,
    "shenYinClashComparison": $shenYinClashComparison,
    "hasShenYinClashPairings": $hasShenYinClashPairings,
    "shenYinOfficerContext": $shenYinOfficerContext,
    "hasShenYinOfficerPairings": $hasShenYinOfficerPairings,
    "kangDoubleClash": $kangDoubleClash,
    "hasKangDoubleClash": callFn(booleanFn, <dynamic>[$kangDoubleClash]),
    "hasMovingClash": (truth(get($movingClashes, "length")) ? true : (truth($timeKnown) ? false : absent)),
    "movingClashMethodReady": (truth($timeKnown) ? relation(get($movingClashes, "length"), ">", 0) : absent),
    "hasMovingMonthClash": invoke($movingClashes, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "isMonthCommand");
      },
    ]),
    "hasAnnualJointClash": (truth(get($annualJointClashTargets, "length"))
        ? true
        : (truth($timeKnown) ? false : absent)),
    "annualJointClashTargets": $annualJointClashTargets,
    "hasZhangReviewedWealthMonthClash": $hasZhangReviewedWealthMonthClash,
    "hasZhangReviewedWealthDayClash": $hasZhangReviewedWealthDayClash,
    "direction": $direction,
    "directionRootContext": $directionRootContext,
    "hasRootlessDirectionWitness": callFn(booleanFn, <dynamic>[
      both($directionRootContext, () => (!truth(get($luckStemOwnRoots, "length")))),
    ]),
    "luckStemNativeRoots": $luckStemNativeRoots,
    "luckStemOwnRoots": $luckStemOwnRoots,
    "luckStemRootedInOwnBranch": (!!truth(get($luckStemOwnRoots, "length"))),
    "luckStemRootedInNatal": (truth(get($luckStemNativeRoots, "length")) ? true : (truth($timeKnown) ? false : absent)),
    "rootPolicy": get(v97_bazi_zpqz_relations_zpqzMovingPolicy, "root"),
    "groups": $groups,
    "woodMissingBranches": get($context, "woodMissingBranches"),
    "renHaiOfficerRoute": get($context, "renHaiOfficerRoute"),
    "renHaiReturnContacts": $renHaiReturnContacts,
    "hasRenHaiReturnContact": relation(get($renHaiReturnContacts, "length"), ">", 0),
    "fireExample": <String, dynamic>{
      "natalFrame": $fireNatalFrame,
      "movingSameFireStem": $movingSameFireStem,
      "movingSiWuBranch": $movingSiWuBranch,
      "contacts": $fireContacts,
      "natalWater": $fireNatalWater,
      "coldWaterSeasonBasis": $coldWaterSeasonBasis,
      "stemSupport": $fireStemSupport,
      "coldWaterFireContact": $coldWaterFireContact,
    },
    "hasColdWaterSeasonBasis": callFn(booleanFn, <dynamic>[$coldWaterSeasonBasis]),
    "hasFireSourceStem": callFn(booleanFn, <dynamic>[$fireStemSupport]),
    "hasFireSourceBranch": callFn(booleanFn, <dynamic>[$coldWaterFireContact]),
    "youExample": <String, dynamic>{...fields($youExample), "liuheRoutes": $youLiuheRoutes},
    "youSourceRelief": $youSourceRelief,
    "youSiMeetingSeparatedByYin": $youSiMeetingSeparatedByYin,
    "youSourceReliefRoutes": $youSourceReliefRoutes,
    "youSourceMeetingRoutes": $youSourceMeetingRoutes,
    "youSourceLiuheRoutes": $youSourceLiuheRoutes,
    "youClashReliefCandidate": both($youLiuheRoutes, () => relation(get($youClashReliefRoutes, "length"), ">", 0)),
    "youClashReliefRoutes": $youClashReliefRoutes,
    "renExposures": $ren,
    "renExposed": (truth(get($ren, "length")) ? true : (truth($timeKnown) ? false : absent)),
    "chenStorehousePositions": get(callFn($count, <dynamic>["辰"]), "positions"),
    "renRootsWithLuck": <dynamic>[...valuesOf($renNativeRoots), ...valuesOf($renLuckRoots)],
    "renRootsConfinedToChen": $renRootsConfinedToChen,
    "dingChenOfficerRootArrival": both(
      $dingChenOfficerRootArrival,
      () => <String, dynamic>{...fields($dingChenOfficerRootArrival), "birthTiming": $chenBirthTiming},
    ),
    "hasDingChenOfficerRootArrival": callFn(booleanFn, <dynamic>[$dingChenOfficerRootArrival]),
    "dingChenUnopposedRootArrival": $dingChenUnopposedRootArrival,
    "dingChenZiRootComparison": $dingChenZiRootComparison,
    "dingChenZiArrivalWithAnnualShenClash": $dingChenZiArrivalWithAnnualShenClash,
    "dingChenShenRootComparison": $dingChenShenRootComparison,
    "dingChenShenArrivalWithAnnualZiClash": $dingChenShenArrivalWithAnnualZiClash,
    "dingChenHaiRootComparison": $dingChenHaiRootComparison,
    "dingChenZiArrivalWithAnnualHaiClash": $dingChenZiArrivalWithAnnualHaiClash,
    "shenRootOpposition": $shenRootOpposition,
    "dingChenRootClashUnsupported": (truth($timeKnown)
        ? callFn(booleanFn, <dynamic>[
            both(
              both(
                both(
                  both($shenRootOpposition, () => (!truth(get(get($shenRootOpposition, "combinations"), "length")))),
                  () => (!truth(get(get($shenRootOpposition, "meetings"), "length"))),
                ),
                () => (!truth(get(get($shenRootOpposition, "middleBranches"), "length"))),
              ),
              () => (!truth(get($shenRootOpposition, "stemSubstituteMeeting"))),
            ),
          ])
        : absent),
    "waterNativeAssociates": $waterNativeAssociates,
    "waterSealExposures": $waterSealExposures,
    "newWaterSealExposure": $newWaterSealExposure,
    "waterSealExposureRoute": $waterSealExposureRoute,
    "waterSealPromotionReady": $waterSealPromotionReady,
    "yiChenNativeSeals": both(
      $yiChenNativeSeals,
      () => <String, dynamic>{...fields($yiChenNativeSeals), "birthTiming": $chenBirthTiming},
    ),
    "hiddenActivations": get($context, "hiddenActivations"),
    "rootWitnesses": get($context, "rootWitnesses"),
    "requiredSourceEffectStillUnknown": true,
  };
  return absent;
}
