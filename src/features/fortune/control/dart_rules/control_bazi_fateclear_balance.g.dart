// GENERATED from src/features/fortune/control/bazi-fateclear-balance.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v85_bazi_fateclear_balance_columns = <dynamic>["year", "month", "day", "hour"];
dynamic v85_bazi_fateclear_balance_elements = <dynamic>["木", "火", "土", "金", "水"];
dynamic v85_bazi_fateclear_balance_unitsPerPoint = 60;
dynamic v85_bazi_fateclear_balance_totalUnits = (7 * v85_bazi_fateclear_balance_unitsPerPoint);
dynamic v85_bazi_fateclear_balance_elementTotalUnits = plus(
  v85_bazi_fateclear_balance_totalUnits,
  v85_bazi_fateclear_balance_unitsPerPoint,
);
dynamic v85_bazi_fateclear_balance_stemUnits = <String, dynamic>{"year": 30, "month": 60, "day": 0, "hour": 60};
dynamic v85_bazi_fateclear_balance_branchUnits = <String, dynamic>{"year": 30, "month": 120, "day": 60, "hour": 60};
dynamic v85_bazi_fateclear_balance_hiddenShares = <dynamic>[
  <dynamic>[1],
  <dynamic>[(2 / 3), (1 / 3)],
  <dynamic>[0.6, 0.3, 0.1],
];
dynamic v85_bazi_fateclear_balance_groupedElements = <String, dynamic>{
  "申子辰": "水",
  "亥卯未": "木",
  "寅午戌": "火",
  "巳酉丑": "金",
  "亥子丑": "水",
  "寅卯辰": "木",
  "巳午未": "火",
  "申酉戌": "金",
};
dynamic v85_bazi_fateclear_balance_publishedClimatePrimaries = <String, dynamic>{
  "戊丑": "火",
  "丙未": "水",
  "丙子": "水",
  "丁子": "木",
  "壬子": "土",
};
dynamic v85_bazi_fateclear_balance_fateClearBalancePolicy = <String, dynamic>{
  "profile": "fateclear-published-example-base-balance-v2",
  "weights": "seven-points-no-day-stem-hidden-shares-reconstructed-from-published-numeric-examples",
  "direction": "month-command-with-clash-and-group-exceptions-then-exact-balance",
  "tongGuan": "fateclear-published-eight-point-tong-guan-v1",
  "climate": "fateclear-published-primary-climate-v1",
};
dynamic v85_bazi_fateclear_balance_showPoints(dynamic self, List argv) {
  dynamic $units = arg(argv, 0);
  return (invoke(mathClass, "round", <dynamic>[(($units * 100) / v85_bazi_fateclear_balance_unitsPerPoint)]) / 100);
  return absent;
}

dynamic v85_bazi_fateclear_balance_tongGuanEvidence(dynamic self, List argv) {
  dynamic $units = arg(argv, 0);
  dynamic $dayElement = arg(argv, 1);
  dynamic $elementalUnits = <String, dynamic>{
    ...fields($units),
    keyOf($dayElement): plus(get($units, keyOf($dayElement)), v85_bazi_fateclear_balance_unitsPerPoint),
  };
  dynamic $share = (dynamic self, List argv) {
    dynamic $amount = arg(argv, 0);
    return (invoke(mathClass, "round", <dynamic>[(($amount * 1000) / v85_bazi_fateclear_balance_elementTotalUnits)]) /
        10);
  };
  dynamic $proportions = invoke(objectClass, "fromEntries", <dynamic>[
    invoke(v85_bazi_fateclear_balance_elements, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $element = arg(argv, 0);
        return <dynamic>[
          $element,
          callFn($share, <dynamic>[get($elementalUnits, keyOf($element))]),
        ];
      },
    ]),
  ]);
  dynamic $routes = invoke(v85_bazi_fateclear_balance_elements, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $controlling = arg(argv, 0);
      dynamic $index = arg(argv, 1);
      dynamic $controlled = get(
        v85_bazi_fateclear_balance_elements,
        keyOf(remainder(plus($index, 2), get(v85_bazi_fateclear_balance_elements, "length"))),
      );
      dynamic $bridge = get(
        v85_bazi_fateclear_balance_elements,
        keyOf(remainder(plus($index, 1), get(v85_bazi_fateclear_balance_elements, "length"))),
      );
      dynamic $controllerUnits = get($elementalUnits, keyOf($controlling));
      dynamic $controlledUnits = get($elementalUnits, keyOf($controlled));
      if (((truth(relation(($controllerUnits * 100), "<", (30 * v85_bazi_fateclear_balance_elementTotalUnits))) ||
              truth(relation(($controlledUnits * 100), "<", (30 * v85_bazi_fateclear_balance_elementTotalUnits)))) ||
          truth(
            relation(
              (plus($controllerUnits, $controlledUnits) * 100),
              "<",
              (62 * v85_bazi_fateclear_balance_elementTotalUnits),
            ),
          ))) {
        return <dynamic>[];
      }
      return <dynamic>[
        <String, dynamic>{"controlling": $controlling, "controlled": $controlled, "bridge": $bridge},
      ];
      return absent;
    },
  ]);
  return <String, dynamic>{"proportions": $proportions, "routes": $routes};
  return absent;
}

dynamic v85_bazi_fateclear_balance_fateClearBaseBalance(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $dayStem = get(get($natal, "day"), keyOf(0));
  dynamic $dayElement = get(callFn(v33_bazi_calculation_describeBaZiStem, <dynamic>[$dayStem]), "stemElement");
  dynamic $dayIndex = invoke(v85_bazi_fateclear_balance_elements, "indexOf", <dynamic>[$dayElement]);
  dynamic $sealElement = get(
    v85_bazi_fateclear_balance_elements,
    keyOf(remainder(plus($dayIndex, 4), get(v85_bazi_fateclear_balance_elements, "length"))),
  );
  dynamic $supportingElements = <dynamic>[$dayElement, $sealElement];
  dynamic $restrainingElements = invoke(v85_bazi_fateclear_balance_elements, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $element = arg(argv, 0);
      return (!truth(invoke($supportingElements, "includes", <dynamic>[$element])));
    },
  ]);
  dynamic $positions = invoke(v85_bazi_fateclear_balance_columns, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $column = arg(argv, 0);
      return <String, dynamic>{"id": $column, "pillar": get($natal, keyOf($column))};
    },
  ]);
  dynamic $roles = invoke($positions, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      final temp1 = arg(argv, 0);
      dynamic $id = get(temp1, "id");
      dynamic $pillar = get(temp1, "pillar");
      return callFn(v33_bazi_calculation_baziColumnRoles, <dynamic>[$id, $pillar, $dayStem]);
    },
  ]);
  dynamic $units = invoke(objectClass, "fromEntries", <dynamic>[
    invoke(v85_bazi_fateclear_balance_elements, "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $element = arg(argv, 0);
        return <dynamic>[$element, 0];
      },
    ]),
  ]);
  dynamic $hidden = invoke($roles, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $role = arg(argv, 0);
      return (get($role, "placement") != "stem");
    },
  ]);
  for (final loop2 in valuesOf(v85_bazi_fateclear_balance_columns)) {
    dynamic $column = loop2;
    {
      dynamic $branch = invoke($hidden, "filter", <dynamic>[
        (dynamic self, List argv) {
          dynamic $role = arg(argv, 0);
          return (get($role, "column") == $column);
        },
      ]);
      invoke($branch, "forEach", <dynamic>[
        (dynamic self, List argv) {
          dynamic $role = arg(argv, 0);
          dynamic $index = arg(argv, 1);
          put(
            $units,
            keyOf(get($role, "element")),
            plus(
              get($units, keyOf(get($role, "element"))),
              invoke(mathClass, "round", <dynamic>[
                (get(v85_bazi_fateclear_balance_branchUnits, keyOf($column)) *
                    get(
                      get(v85_bazi_fateclear_balance_hiddenShares, keyOf((get($branch, "length") - 1))),
                      keyOf($index),
                    )),
              ]),
            ),
          );
          return absent;
        },
      ]);
      dynamic $exposed = invoke($roles, "find", <dynamic>[
        (dynamic self, List argv) {
          dynamic $role = arg(argv, 0);
          return both((get($role, "column") == $column), () => (get($role, "placement") == "stem"));
        },
      ]);
      if (truth($exposed)) {
        put(
          $units,
          keyOf(get($exposed, "element")),
          plus(get($units, keyOf(get($exposed, "element"))), get(v85_bazi_fateclear_balance_stemUnits, keyOf($column))),
        );
      }
    }
  }
  dynamic $support = plus(get($units, keyOf($dayElement)), get($units, keyOf($sealElement)));
  dynamic $monthMain = invoke($hidden, "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "column") == "month"), () => (get($row, "placement") == "main_qi"));
    },
  ]);
  dynamic $monthSupports = both(
    ($monthMain != absent),
    () => invoke($supportingElements, "includes", <dynamic>[get($monthMain, "element")]),
  );
  dynamic $rootColumns = invoke(
    invoke($hidden, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "placement") == "main_qi"), () => (get($row, "element") == $dayElement));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return get($row, "column");
      },
    ],
  );
  dynamic $sealExposed = invoke($roles, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "placement") == "stem"), () => (get($row, "element") == $sealElement));
    },
  ]);
  dynamic $relation = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[$positions]);
  dynamic $completeGroups = invoke(get($relation, "groups"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either((get($row, "kind") == "三合"), () => (get($row, "kind") == "三会"));
    },
  ]);
  dynamic $monthClashPositions = invoke(
    invoke(get($relation, "pairs"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "kind") == "六冲"), () => invoke(get($row, "members"), "includes", <dynamic>["month"]));
      },
    ]),
    "flatMap",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke(get($row, "members"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $id = arg(argv, 0);
            return ($id != "month");
          },
        ]);
      },
    ],
  );
  dynamic $monthClashWithoutOtherRoot = both(
    relation(get($monthClashPositions, "length"), ">", 0),
    () => (!truth(
      invoke($rootColumns, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $id = arg(argv, 0);
          return ($id != "month");
        },
      ]),
    )),
  );
  dynamic $restrainingMonthGroups = invoke($completeGroups, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $element = get(v85_bazi_fateclear_balance_groupedElements, keyOf(get($row, "values")));
      return ((truth(invoke($restrainingElements, "includes", <dynamic>[$element])) &&
              truth(
                invoke(get($row, "byBranch"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $ids = arg(argv, 0);
                    return invoke($ids, "includes", <dynamic>["month"]);
                  },
                ]),
              ))
          ? <dynamic>[
              <String, dynamic>{
                "kind": get($row, "kind"),
                "branches": get($row, "values"),
                "element": $element,
                "positions": get($row, "byBranch"),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $monthOverridesScore = both(
    both($monthSupports, () => (!truth($monthClashWithoutOtherRoot))),
    () => (!truth(get($restrainingMonthGroups, "length"))),
  );
  dynamic $scores = invoke(invoke(objectClass, "values", <dynamic>[$units]), "sort", <dynamic>[
    (dynamic self, List argv) {
      dynamic $a = arg(argv, 0);
      dynamic $b = arg(argv, 1);
      return ($b - $a);
    },
  ]);
  final temp3 = valuesOf(
    invoke(
      <dynamic>[...valuesOf($restrainingElements)],
      "sort",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $a = arg(argv, 0);
          dynamic $b = arg(argv, 1);
          return (get($units, keyOf($b)) - get($units, keyOf($a)));
        },
      ],
    ),
  ).toList();
  dynamic $leadingExternal = arg(temp3, 0);
  dynamic $nextExternal = arg(temp3, 1);
  dynamic $leadingExternalGroup = invoke($completeGroups, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get(v85_bazi_fateclear_balance_groupedElements, keyOf(get($row, "values"))) == $leadingExternal);
    },
  ]);
  dynamic $followCheck = both(
    both(
      both(
        both(
          relation(($support * 100), "<=", (v85_bazi_fateclear_balance_totalUnits * 35)),
          () => (!truth(get($rootColumns, "length"))),
        ),
        () => (!truth($sealExposed)),
      ),
      () => relation(get($units, keyOf($leadingExternal)), ">", get($units, keyOf($nextExternal))),
    ),
    () => either(
      relation((get($units, keyOf($leadingExternal)) * 2), ">=", v85_bazi_fateclear_balance_totalUnits),
      () => $leadingExternalGroup,
    ),
  );
  dynamic $dayCanJoinLeadingPair = relation(
    plus(get($units, keyOf($dayElement)), v85_bazi_fateclear_balance_unitsPerPoint),
    ">=",
    get($scores, keyOf(1)),
  );
  dynamic $concentrated = both(
    $dayCanJoinLeadingPair,
    () => relation(
      (plus(get($scores, keyOf(0)), get($scores, keyOf(1))) * 100),
      ">=",
      (v85_bazi_fateclear_balance_totalUnits * 80),
    ),
  );
  dynamic $earthPairs = (truth(invoke(<dynamic>["未", "戌"], "includes", <dynamic>[get(get($natal, "month"), keyOf(1))]))
      ? invoke(get($relation, "pairs"), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    (get($row, "kind") == "天干五合"),
                    () => invoke(<dynamic>["甲己", "己甲"], "includes", <dynamic>[get($row, "values")]),
                  ),
                  () => invoke(get($row, "members"), "includes", <dynamic>["day"]),
                ),
                () => invoke(get($row, "members"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $column = arg(argv, 0);
                    return either(($column == "month"), () => ($column == "hour"));
                  },
                ]),
              ),
              () => (!truth(
                invoke($roles, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $role = arg(argv, 0);
                    return both(
                      (get($role, "element") == "木"),
                      () => either(
                        (get($role, "placement") == "main_qi"),
                        () => both(
                          (get($role, "placement") == "stem"),
                          () => (!truth(invoke(get($row, "members"), "includes", <dynamic>[get($role, "column")]))),
                        ),
                      ),
                    );
                  },
                ]),
              )),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $earthTransformation = (truth((get($earthPairs, "length") == 1))
      ? <String, dynamic>{
          "pair": get(get($earthPairs, keyOf(0)), "values"),
          "partner": invoke(get(get($earthPairs, keyOf(0)), "members"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $column = arg(argv, 0);
              return ($column != "day");
            },
          ]),
          "monthBranch": get(get($natal, "month"), keyOf(1)),
        }
      : absent);
  dynamic $review = invoke(
    <dynamic>[
      both($followCheck, () => "possible-following"),
      both($concentrated, () => "concentrated-elements"),
      both(relation(get($earthPairs, "length"), ">", 0), () => "possible-earth-transformation"),
    ],
    "filter",
    <dynamic>[booleanFn],
  );
  dynamic $strengthBasis = (truth(get($review, "length"))
      ? absent
      : (truth($monthOverridesScore)
            ? "month-command"
            : (truth((($support * 2) == v85_bazi_fateclear_balance_totalUnits)) ? "equal-scores" : "scores")));
  dynamic $strength = (truth(($strengthBasis == "month-command"))
      ? "strong"
      : (truth(($strengthBasis == "scores"))
            ? (truth(relation(($support * 2), ">", v85_bazi_fateclear_balance_totalUnits)) ? "strong" : "weak")
            : absent));
  return <String, dynamic>{
    "profile": get(v85_bazi_fateclear_balance_fateClearBalancePolicy, "profile"),
    "primaryClimate": get(
      v85_bazi_fateclear_balance_publishedClimatePrimaries,
      keyOf(plus($dayStem, get(get($natal, "month"), keyOf(1)))),
    ),
    "scores": invoke(objectClass, "fromEntries", <dynamic>[
      invoke(v85_bazi_fateclear_balance_elements, "map", <dynamic>[
        (dynamic self, List argv) {
          dynamic $element = arg(argv, 0);
          return <dynamic>[
            $element,
            callFn(v85_bazi_fateclear_balance_showPoints, <dynamic>[get($units, keyOf($element))]),
          ];
        },
      ]),
    ]),
    "support": callFn(v85_bazi_fateclear_balance_showPoints, <dynamic>[$support]),
    "restraint": callFn(v85_bazi_fateclear_balance_showPoints, <dynamic>[
      (v85_bazi_fateclear_balance_totalUnits - $support),
    ]),
    "monthMain": maybeGet($monthMain, "stem"),
    "monthSupports": $monthSupports,
    "monthClashPositions": $monthClashPositions,
    "monthClashWithoutOtherRoot": $monthClashWithoutOtherRoot,
    "restrainingMonthGroups": $restrainingMonthGroups,
    "rootColumns": $rootColumns,
    "sealExposed": $sealExposed,
    "review": $review,
    "strength": $strength,
    "strengthBasis": $strengthBasis,
    "earthTransformation": $earthTransformation,
    "tongGuan": callFn(v85_bazi_fateclear_balance_tongGuanEvidence, <dynamic>[$units, $dayElement]),
    "aligned": (truth(($strength == "strong"))
        ? $restrainingElements
        : (truth(($strength == "weak")) ? $supportingElements : absent)),
    "opposed": (truth(($strength == "strong"))
        ? $supportingElements
        : (truth(($strength == "weak")) ? $restrainingElements : absent)),
  };
  return absent;
}
