// GENERATED from src/features/fortune/control/bazi-conditions.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v93_bazi_conditions_positions = <dynamic>["year", "month", "day", "hour"];
dynamic v93_bazi_conditions_stems = "甲乙丙丁戊己庚辛壬癸";
dynamic v93_bazi_conditions_tenGods = <dynamic>["比肩", "劫财", "食神", "伤官", "偏财", "正财", "七杀", "正官", "偏印", "正印"];
dynamic v93_bazi_conditions_unique = (dynamic self, List argv) {
  dynamic $values = arg(argv, 0);
  return <dynamic>[
    ...valuesOf(construct(setFn, <dynamic>[$values])),
  ];
};
dynamic v93_bazi_conditions_baziNatalConditions(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $pillars = invoke(
    invoke(v93_bazi_conditions_positions, "filter", <dynamic>[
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
  dynamic $exposed = invoke($pillars, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pillar = arg(argv, 0);
      return (get($pillar, "layer") != "day");
    },
  ]);
  dynamic $hidden = invoke($pillars, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pillar = arg(argv, 0);
      return get($pillar, "hiddenStems");
    },
  ]);
  dynamic $presentTenGods = callFn(v93_bazi_conditions_unique, <dynamic>[
    <dynamic>[
      ...valuesOf(
        invoke($exposed, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pillar = arg(argv, 0);
            return get($pillar, "tenGod");
          },
        ]),
      ),
      ...valuesOf(
        invoke($hidden, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $item = arg(argv, 0);
            return get($item, "tenGod");
          },
        ]),
      ),
    ],
  ]);
  dynamic $stemConditions = invoke(
    <dynamic>[...valuesOf(v93_bazi_conditions_stems)],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $stem = arg(argv, 0);
        dynamic $detail = callFn(v33_bazi_calculation_describeBaZiStem, <dynamic>[
          $stem,
          get(get($natal, "day"), keyOf(0)),
        ]);
        dynamic $exposurePositions = invoke(
          invoke($exposed, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pillar = arg(argv, 0);
              return (get($pillar, "stem") == $stem);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pillar = arg(argv, 0);
              return get($pillar, "layer");
            },
          ],
        );
        dynamic $rootPositions = invoke(
          invoke($pillars, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pillar = arg(argv, 0);
              return invoke(get($pillar, "hiddenStems"), "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $item = arg(argv, 0);
                  return (get($item, "element") == get($detail, "stemElement"));
                },
              ]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $pillar = arg(argv, 0);
              return get($pillar, "layer");
            },
          ],
        );
        return <String, dynamic>{
          "stem": $stem,
          "tenGod": get($detail, "tenGod"),
          "exposed": (truth(get($exposurePositions, "length")) ? true : (truth($timeKnown) ? false : absent)),
          "hidden":
              (truth(
                invoke($hidden, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $item = arg(argv, 0);
                    return (get($item, "stem") == $stem);
                  },
                ]),
              )
              ? true
              : (truth($timeKnown) ? false : absent)),
          "rooted": (truth(get($rootPositions, "length")) ? true : (truth($timeKnown) ? false : absent)),
          "exposurePositions": $exposurePositions,
          "rootPositions": $rootPositions,
        };
        return absent;
      },
    ],
  );
  return <String, dynamic>{
    "dayMaster": get(get($natal, "day"), keyOf(0)),
    "yearPillar": get($natal, "year"),
    "monthPillar": get($natal, "month"),
    "dayPillar": get($natal, "day"),
    ...fields(
      (truth($timeKnown)
          ? <String, dynamic>{"hourPillar": get($natal, "hour"), "hourBranch": get(get($natal, "hour"), keyOf(1))}
          : <String, dynamic>{}),
    ),
    "yearBranch": get(get($natal, "year"), keyOf(1)),
    "monthBranch": get(get($natal, "month"), keyOf(1)),
    "dayBranch": get(get($natal, "day"), keyOf(1)),
    "timeKnown": $timeKnown,
    "exposedStems": callFn(v93_bazi_conditions_unique, <dynamic>[
      invoke($exposed, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pillar = arg(argv, 0);
          return get($pillar, "stem");
        },
      ]),
    ]),
    "hiddenStems": callFn(v93_bazi_conditions_unique, <dynamic>[
      invoke($hidden, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return get($item, "stem");
        },
      ]),
    ]),
    "exposedTenGods": callFn(v93_bazi_conditions_unique, <dynamic>[
      invoke($exposed, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $pillar = arg(argv, 0);
          return get($pillar, "tenGod");
        },
      ]),
    ]),
    "hiddenTenGods": callFn(v93_bazi_conditions_unique, <dynamic>[
      invoke($hidden, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return get($item, "tenGod");
        },
      ]),
    ]),
    "presentTenGods": $presentTenGods,
    "absentTenGods": (truth($timeKnown)
        ? invoke(v93_bazi_conditions_tenGods, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $god = arg(argv, 0);
              return (!truth(invoke($presentTenGods, "includes", <dynamic>[$god])));
            },
          ])
        : absent),
    "branches": invoke($pillars, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pillar = arg(argv, 0);
        return get($pillar, "branch");
      },
    ]),
    "repeatedBranches": callFn(v93_bazi_conditions_unique, <dynamic>[
      invoke(
        invoke($pillars, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pillar = arg(argv, 0);
            return relation(
              get(
                invoke($pillars, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $other = arg(argv, 0);
                    return (get($other, "branch") == get($pillar, "branch"));
                  },
                ]),
                "length",
              ),
              ">",
              1,
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $pillar = arg(argv, 0);
            return get($pillar, "branch");
          },
        ],
      ),
    ]),
    "singleBranches": (truth($timeKnown)
        ? invoke(
            invoke($pillars, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pillar = arg(argv, 0);
                return (get(
                      invoke($pillars, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $other = arg(argv, 0);
                          return (get($other, "branch") == get($pillar, "branch"));
                        },
                      ]),
                      "length",
                    ) ==
                    1);
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $pillar = arg(argv, 0);
                return get($pillar, "branch");
              },
            ],
          )
        : absent),
    "monthMainQi": maybeGet(get(get(get($pillars, keyOf(1)), "hiddenStems"), keyOf(0)), "stem"),
    "monthMainQiTenGod": maybeGet(get(get(get($pillars, keyOf(1)), "hiddenStems"), keyOf(0)), "tenGod"),
    "monthHiddenTenGods": invoke(get(get($pillars, keyOf(1)), "hiddenStems"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);
        return get($item, "tenGod");
      },
    ]),
    "rootPolicy": "same-element-hidden-qi-v1",
    "stemConditions": $stemConditions,
  };
  return absent;
}

dynamic v93_bazi_conditions_baziLuckConditions(dynamic self, List argv) {
  dynamic $pillar = arg(argv, 0);
  dynamic $dayMaster = arg(argv, 1);
  dynamic $natal = arg(argv, 2);
  dynamic $annualPillar = arg(argv, 3);
  dynamic $detail = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$pillar, $dayMaster]);
  dynamic $native = invoke(v93_bazi_conditions_positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $layer = arg(argv, 0);
      dynamic $value = get($natal, keyOf(["", textOf($layer), "Pillar"].join()));
      return (truth($value)
          ? <dynamic>[
              <String, dynamic>{"id": $layer, "pillar": $value},
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $pairs = (dynamic self, List argv) {
    dynamic $value = arg(argv, 0);
    return invoke(
      get(
        callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
          <dynamic>[
            ...valuesOf($native),
            <String, dynamic>{"id": "moving", "pillar": $value},
          ],
        ]),
        "pairs",
      ),
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $relation = arg(argv, 0);
          return invoke(get($relation, "members"), "includes", <dynamic>["moving"]);
        },
      ],
    );
  };
  dynamic $movingPairs = callFn($pairs, <dynamic>[$pillar]);
  dynamic $movingGroups = invoke(
    get(
      callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
        <dynamic>[
          ...valuesOf($native),
          <String, dynamic>{"id": "moving", "pillar": $pillar},
        ],
      ]),
      "groups",
    ),
    "filter",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $relation = arg(argv, 0);
        return invoke(invoke(get($relation, "byBranch"), "flat", <dynamic>[]), "includes", <dynamic>["moving"]);
      },
    ],
  );
  dynamic $locations = (dynamic self, List argv) {
    dynamic $relations = arg(argv, 0);
    dynamic $kind = arg(argv, 1);
    return invoke(
      invoke($relations, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $relation = arg(argv, 0);
          return (get($relation, "kind") == $kind);
        },
      ]),
      "flatMap",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $relation = arg(argv, 0);
          return invoke(get($relation, "members"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $member = arg(argv, 0);
              return ($member != "moving");
            },
          ]);
        },
      ],
    );
  };
  dynamic $clashedNatalPositions = callFn($locations, <dynamic>[$movingPairs, "六冲"]);
  return <String, dynamic>{
    "stem": get($detail, "stem"),
    "branch": get($detail, "branch"),
    "tenGod": get($detail, "tenGod"),
    "hiddenTenGods": invoke(get($detail, "hiddenStems"), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);
        return get($item, "tenGod");
      },
    ]),
    "mainQiTenGod": maybeGet(get(get($detail, "hiddenStems"), keyOf(0)), "tenGod"),
    "stemRootedInLuckBranch": invoke(get($detail, "hiddenStems"), "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $item = arg(argv, 0);
        return (get($item, "element") == get($detail, "stemElement"));
      },
    ]),
    "stemRootedInNatal": maybeGet(
      invoke(get($natal, "stemConditions"), "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $item = arg(argv, 0);
          return (get($item, "stem") == get($detail, "stem"));
        },
      ]),
      "rooted",
    ),
    "revealsNatalHiddenStem":
        (((truth((get($detail, "stem") != $dayMaster)) &&
                truth(invoke(get($natal, "hiddenStems"), "includes", <dynamic>[get($detail, "stem")]))) &&
            !truth(invoke(get($natal, "exposedStems"), "includes", <dynamic>[get($detail, "stem")])))
        ? true
        : (truth(get($natal, "timeKnown")) ? false : absent)),
    "stemCombinesNatalPositions": callFn($locations, <dynamic>[$movingPairs, "天干五合"]),
    "clashedNatalPositions": $clashedNatalPositions,
    "annualJointClashPositions": (truth($annualPillar)
        ? invoke(
            callFn($locations, <dynamic>[
              callFn($pairs, <dynamic>[$annualPillar]),
              "六冲",
            ]),
            "filter",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $layer = arg(argv, 0);
                return invoke($clashedNatalPositions, "includes", <dynamic>[$layer]);
              },
            ],
          )
        : absent),
    "branchInteractionKinds": callFn(v93_bazi_conditions_unique, <dynamic>[
      <dynamic>[
        ...valuesOf(
          invoke(
            invoke($movingPairs, "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $relation = arg(argv, 0);
                return both((get($relation, "kind") != "天干五合"), () => (get($relation, "kind") != "天干四冲"));
              },
            ]),
            "map",
            <dynamic>[
              (dynamic self, List argv) {
                dynamic $relation = arg(argv, 0);
                return get($relation, "kind");
              },
            ],
          ),
        ),
        ...valuesOf(
          invoke($movingGroups, "map", <dynamic>[
            (dynamic self, List argv) {
              dynamic $relation = arg(argv, 0);
              return get($relation, "kind");
            },
          ]),
        ),
      ],
    ]),
    "branchDirection": invoke(
      <dynamic>["寅卯辰", "巳午未", "申酉戌", "亥子丑"],
      "findIndex",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $group = arg(argv, 0);
          return invoke($group, "includes", <dynamic>[get($detail, "branch")]);
        },
      ],
    ),
    "rootPolicy": get($natal, "rootPolicy"),
  };
  return absent;
}
