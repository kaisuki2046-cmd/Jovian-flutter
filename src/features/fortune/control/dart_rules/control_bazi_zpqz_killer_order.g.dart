// GENERATED from src/features/fortune/control/bazi-zpqz-killer-order.ts by tool/dart_compute/generate.cjs.
// See tool/dart_compute/README.md for rule ownership and parity checks.
// ignore_for_file: dead_code, unused_local_variable, unnecessary_cast, unused_element, unnecessary_null_comparison
part of '../../../../shared/local_compute/engine.dart';

dynamic v108_bazi_zpqz_killer_order_layers = <dynamic>["year", "month", "day", "hour"];
dynamic v108_bazi_zpqz_killer_order_elements = "木火土金水";
dynamic v108_bazi_zpqz_killer_order_zpqzKillerOrderPolicy = <String, dynamic>{
  "profile": "zpqz-killer-clearing-helper-order-v1",
  "contacts": "actual-visible-and-concealed-gods-not-effective-clearing",
  "blade": "five-yang-lu-plus-one-coordinates-month-only-pattern; Zhao-hour-not-month",
  "variants": "literal-JiaHu-and-BingHai-retained-as-invalid-not-repaired",
  "order": "native-four-columns-with-day-master; moving-stem-has-no-fifth-column",
};
dynamic v108_bazi_zpqz_killer_order_zpqzKillerOrderCases = <dynamic>[
  <String, dynamic>{
    "id": "noble",
    "name": "一贵造",
    "pillars": <dynamic>["乙亥", "乙酉", "乙卯", "丁丑"],
  },
  <String, dynamic>{
    "id": "tuotuo",
    "name": "脱丞相取运图",
    "pillars": <dynamic>["壬辰", "甲辰", "丙戌", "戊戌"],
  },
  <String, dynamic>{
    "id": "he",
    "name": "何参政",
    "pillars": <dynamic>["丙寅", "戊戌", "壬戌", "辛丑"],
  },
  <String, dynamic>{
    "id": "zhou",
    "name": "周丞相",
    "pillars": <dynamic>["戊戌", "甲子", "丁未", "庚戌"],
  },
  <String, dynamic>{
    "id": "liu-previous",
    "name": "刘运使前章",
    "pillars": <dynamic>["甲申", "乙亥", "丙戌", "庚寅"],
  },
  <String, dynamic>{
    "id": "yue",
    "name": "岳统制",
    "pillars": <dynamic>["癸卯", "丁巳", "庚寅", "庚辰"],
  },
  <String, dynamic>{
    "id": "shen",
    "name": "沈郎中",
    "pillars": <dynamic>["丙子", "甲午", "辛亥", "辛卯"],
  },
  <String, dynamic>{
    "id": "zhao",
    "name": "赵员外",
    "pillars": <dynamic>["戊辰", "甲寅", "戊寅", "戊午"],
  },
  ...valuesOf(v101_bazi_zpqz_seal_food_zpqzHurtWealthCases),
  <String, dynamic>{
    "id": "hurt-officer",
    "name": "丞相伤官用官例",
    "pillars": <dynamic>["戊申", "甲子", "庚午", "丁丑"],
  },
  <String, dynamic>{
    "id": "converted-wealth",
    "name": "另论财旺生官例",
    "pillars": <dynamic>["甲子", "壬申", "己亥", "辛未"],
  },
  <String, dynamic>{
    "id": "zheng",
    "name": "郑丞相",
    "pillars": <dynamic>["丙申", "己亥", "辛未", "己亥"],
  },
];
dynamic v108_bazi_zpqz_killer_order_zpqzKillerOrderVariants = <dynamic>[
  <String, dynamic>{
    "id": "tuotuo-prose",
    "pillars": <dynamic>["壬辰", "甲胡", "丙戌", "戊戌"],
    "validPillars": false,
    "issue": "前章散文录甲胡，取运图另录甲辰；甲胡不是可计算月柱，两个录文不静默合并",
  },
  <String, dynamic>{
    "id": "liu-luck-diagram",
    "pillars": <dynamic>["甲申", "乙亥", "丙亥", "庚寅"],
    "validPillars": false,
    "issue": "取运图录丙亥，前章另录丙戌且后文说寅戌；丙亥不属六十甲子，不改为已核生日",
  },
];
dynamic v108_bazi_zpqz_killer_order_baziZpqzKillerOrder(dynamic self, List argv) {
  dynamic $natal = arg(argv, 0);
  dynamic $timeKnown = arg(argv, 1);
  dynamic $luckPillar = arg(argv, 2);
  dynamic $base = callFn(v101_bazi_zpqz_seal_food_baziZpqzSealFood, <dynamic>[$natal, $timeKnown, $luckPillar]);
  dynamic $order = callFn(v100_bazi_zpqz_stems_baziZpqzStemOrder, <dynamic>[$natal, $timeKnown, $luckPillar]);
  dynamic $rows = invoke(get($base, "gods"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <dynamic>[...valuesOf(get($row, "exposedRows")), ...valuesOf(get($row, "hiddenRows"))];
    },
  ]);
  dynamic $role = (dynamic self, List argv) {
    dynamic $names = arg(argv, 0);
    return invoke($rows, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke($names, "includes", <dynamic>[get($row, "god")]);
      },
    ]);
  };
  dynamic $food = callFn($role, <dynamic>[
    <dynamic>["食神"],
  ]);
  dynamic $hurt = callFn($role, <dynamic>[
    <dynamic>["伤官"],
  ]);
  dynamic $seals = callFn($role, <dynamic>[
    <dynamic>["正印", "偏印"],
  ]);
  dynamic $wealth = callFn($role, <dynamic>[
    <dynamic>["正财", "偏财"],
  ]);
  dynamic $officers = callFn($role, <dynamic>[
    <dynamic>["正官"],
  ]);
  dynamic $killers = callFn($role, <dynamic>[
    <dynamic>["七杀"],
  ]);
  dynamic $seen = (dynamic self, List argv) {
    dynamic $value = arg(argv, 0);
    return (truth($value) ? true : (truth($timeKnown) ? false : absent));
  };
  dynamic $not = (dynamic self, List argv) {
    dynamic $value = arg(argv, 0);
    return (truth(($value == absent)) ? absent : (!truth($value)));
  };
  dynamic $present = (dynamic self, List argv) {
    dynamic $names = arg(argv, 0);
    return callFn($seen, <dynamic>[
      relation(get(callFn($role, <dynamic>[$names]), "length"), ">", 0),
    ]);
  };
  dynamic $contacts = (dynamic self, List argv) {
    dynamic $from = arg(argv, 0);
    dynamic $to = arg(argv, 1);
    return invoke($from, "flatMap", <dynamic>[
      (dynamic self, List argv) {
        dynamic $a = arg(argv, 0);
        return invoke($to, "map", <dynamic>[
          (dynamic self, List argv) {
            dynamic $b = arg(argv, 0);
            return <String, dynamic>{
              "from": $a,
              "to": $b,
              "columnDistance": invoke(mathClass, "abs", <dynamic>[(get($a, "index") - get($b, "index"))]),
              "bothExposed": both((get($a, "kind") == "透干"), () => (get($b, "kind") == "透干")),
              "between": invoke(get($base, "natalPillars"), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $p = arg(argv, 0);
                  return both(
                    relation(
                      invoke(mathClass, "min", <dynamic>[get($a, "index"), get($b, "index")]),
                      "<",
                      invoke(v108_bazi_zpqz_killer_order_layers, "indexOf", <dynamic>[get($p, "position")]),
                    ),
                    () => relation(
                      invoke(v108_bazi_zpqz_killer_order_layers, "indexOf", <dynamic>[get($p, "position")]),
                      "<",
                      invoke(mathClass, "max", <dynamic>[get($a, "index"), get($b, "index")]),
                    ),
                  );
                },
              ]),
            };
          },
        ]);
      },
    ]);
  };
  dynamic $day = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
    get($natal, "day"),
    get($base, "dayMaster"),
  ]);
  dynamic $dayWitness = <String, dynamic>{
    "position": "day",
    "index": 2,
    "pillar": get($natal, "day"),
    "stem": get($day, "stem"),
    "branch": get($day, "branch"),
    "god": "日元",
    "element": get($day, "stemElement"),
    "kind": "日干",
  };
  dynamic $clearingPairs = invoke(get($order, "natalFivePairs"), "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      if (truth(get($pair, "involvesDayMaster"))) {
        return <dynamic>[];
      }
      dynamic $target = invoke(
        <dynamic>[get($pair, "first"), get($pair, "second")],
        "find",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke(<dynamic>["正官", "七杀"], "includes", <dynamic>[get($row, "tenGod")]);
          },
        ],
      );
      return (truth($target)
          ? <dynamic>[
              <String, dynamic>{
                ...fields($pair),
                "target": $target,
                "helper": (truth((get($pair, "first") == $target)) ? get($pair, "second") : get($pair, "first")),
              },
            ]
          : <dynamic>[]);
      return absent;
    },
  ]);
  dynamic $moving = <String, dynamic>{
    "position": "decadal",
    ...fields(callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[$luckPillar, get($base, "dayMaster")])),
  };
  dynamic $movingAttacksClearingHelpers = invoke(
    invoke($clearingPairs, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return (remainder(
              plus(invoke(v108_bazi_zpqz_killer_order_elements, "indexOf", <dynamic>[get($moving, "stemElement")]), 2),
              5,
            ) ==
            invoke(v108_bazi_zpqz_killer_order_elements, "indexOf", <dynamic>[get(get($pair, "helper"), "element")]));
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return <String, dynamic>{
          "moving": $moving,
          "helper": get($pair, "helper"),
          "target": get($pair, "target"),
          "natalPair": $pair,
        };
      },
    ],
  );
  dynamic $coordinates = callFn(v99_bazi_zpqz_month_zpqzMonthPositions, <dynamic>[
    get($base, "dayMaster"),
    get(get($natal, "month"), keyOf(1)),
  ]);
  dynamic $native = invoke(get($base, "natalPillars"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return <String, dynamic>{"id": get($row, "position"), "pillar": get($row, "pillar")};
    },
  ]);
  dynamic $relations = callFn(v33_bazi_calculation_baziInteractions, <dynamic>[
    <dynamic>[
      ...valuesOf($native),
      <String, dynamic>{"id": "decadal", "pillar": $luckPillar},
    ],
  ]);
  dynamic $visible = invoke(get($base, "natalPillars"), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $pillar = callFn(v33_bazi_calculation_describeBaZiPillar, <dynamic>[
        get($row, "pillar"),
        get($base, "dayMaster"),
      ]);
      return <String, dynamic>{
        "position": get($row, "position"),
        ...fields($pillar),
        "god": (truth((get($row, "position") == "day")) ? "日元" : get($pillar, "tenGod")),
        "kind": (truth((get($row, "position") == "day")) ? "日干" : "透干"),
      };
      return absent;
    },
  ]);
  dynamic $printedCases = invoke(v108_bazi_zpqz_killer_order_zpqzKillerOrderCases, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $c = arg(argv, 0);
      return <String, dynamic>{
        ...fields($c),
        "stemCheck": callFn(v101_bazi_zpqz_seal_food_zpqzColumnStemCheck, <dynamic>[get($c, "pillars")]),
        "matches":
            (truth(
              invoke(v108_bazi_zpqz_killer_order_layers, "every", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $position = arg(argv, 0);
                  dynamic $i = arg(argv, 1);
                  return either(
                    both(($position == "hour"), () => (!truth($timeKnown))),
                    () => (get($natal, keyOf($position)) == get(get($c, "pillars"), keyOf($i))),
                  );
                },
              ]),
            )
            ? (truth($timeKnown) ? true : absent)
            : false),
      };
    },
  ]);
  dynamic $matches = (dynamic self, List argv) {
    dynamic $id = arg(argv, 0);
    return invoke($printedCases, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "id") == $id), () => (get($row, "matches") == true));
      },
    ]);
  };
  dynamic $atSameStem = (dynamic self, List argv) {
    dynamic $first = arg(argv, 0);
    dynamic $second = arg(argv, 1);
    return both(
      (get($first, "position") == get($second, "position")),
      () => (get($first, "stem") == get($second, "stem")),
    );
  };
  dynamic $luck = invoke(invoke(get($base, "remedyMovingComponents"), "slice", <dynamic>[0, 2]), "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      dynamic $i = arg(argv, 1);
      return (truth(($i == 0)) ? $row : <String, dynamic>{...fields($row), "kind": "运支本气"});
    },
  ]);
  dynamic $luckOf = (dynamic self, List argv) {
    dynamic $gods = argv.skip(0).toList();
    return invoke($luck, "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return invoke($gods, "includes", <dynamic>[get($row, "god")]);
      },
    ]);
  };
  dynamic $luckOutput = callFn($luckOf, <dynamic>["食神", "伤官"]);
  dynamic $luckSeal = callFn($luckOf, <dynamic>["正印", "偏印"]);
  dynamic $luckWealth = callFn($luckOf, <dynamic>["正财", "偏财"]);
  dynamic $luckAuthority = callFn($luckOf, <dynamic>["正官", "七杀"]);
  dynamic $luckSupport = invoke(callFn($luckOf, <dynamic>["比肩", "劫财", "正印", "偏印"]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return either(
        (get($row, "element") == get($dayWitness, "element")),
        () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($dayWitness, "stem")]),
      );
    },
  ]);
  dynamic $monthKillers = invoke($killers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "position") == "month"), () => (get($row, "kind") == "支藏"));
    },
  ]);
  dynamic $foodKiller = invoke(
    invoke(get($base, "foodKillerContacts"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $link = arg(argv, 0);
        return both(
          both(
            invoke($monthKillers, "includes", <dynamic>[get($link, "to")]),
            () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
              get($dayWitness, "stem"),
              get(get($link, "from"), "stem"),
            ]),
          ),
          () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
            get(get($link, "to"), "stem"),
            get($dayWitness, "stem"),
          ]),
        );
      },
    ]),
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp1 = arg(argv, 0);
        dynamic $output = get(temp1, "from");
        dynamic $killer = get(temp1, "to");
        return <String, dynamic>{
          "output": $output,
          "killer": $killer,
          "outputLuck": invoke($luckOutput, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($killer, "stem")]);
            },
          ]),
          "wealthLuck": invoke($luckWealth, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($killer, "stem")]);
            },
          ]),
          "killerLuck": invoke(callFn($luckOf, <dynamic>["七杀"]), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($output, "stem"), get($row, "stem")]),
                () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($row, "stem"),
                  get($dayWitness, "stem"),
                ]),
              );
            },
          ]),
          "sealLuck": invoke($luckSeal, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($output, "stem")]);
            },
          ]),
          "foodCombines": (truth((get($output, "kind") == "透干"))
              ? invoke(get($order, "movingFivePairs"), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return callFn($atSameStem, <dynamic>[get($pair, "target"), $output]);
                  },
                ])
              : <dynamic>[]),
        };
      },
    ],
  );
  dynamic $incomingOfficer = invoke(callFn($luckOf, <dynamic>["正官"]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($dayWitness, "stem")]);
    },
  ]);
  dynamic $noble = callFn($matches, <dynamic>["noble"]);
  dynamic $nobleFood = (truth($noble)
      ? invoke($foodKiller, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                (get(get($path, "output"), "position") == "hour"),
                () => (get(get($path, "output"), "kind") == "透干"),
              ),
              () => (get(get($path, "output"), "stem") == "丁"),
            );
          },
        ])
      : absent);
  dynamic $movingHidden = invoke(get($base, "remedyMovingComponents"), "slice", <dynamic>[1]);
  dynamic $nobleFoodLuck = (truth($nobleFood)
      ? <String, dynamic>{
          "combinesFood": (truth(($luckPillar == "壬午")) ? get($nobleFood, "foodCombines") : <dynamic>[]),
          "foodRootInLuck": invoke($movingHidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == get(get($nobleFood, "output"), "stem"));
            },
          ]),
          "killerRootInLuck": invoke($movingHidden, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == get(get($nobleFood, "killer"), "stem"));
            },
          ]),
          "metalWaterStemRoots": (truth(invoke(<dynamic>["金", "水"], "includes", <dynamic>[get($moving, "stemElement")]))
              ? <String, dynamic>{
                  "stem": get($moving, "stem"),
                  "sameElement": invoke($movingHidden, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get($row, "element") == get($moving, "stemElement"));
                    },
                  ]),
                }
              : absent),
          "metalGroup": invoke(get($relations, "groups"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $group = arg(argv, 0);
              return both(
                both(
                  both(
                    both(
                      both(($luckPillar == "辛巳"), () => (get($group, "kind") == "三合")),
                      () => (get($group, "values") == "巳酉丑"),
                    ),
                    () => invoke(get(get($group, "byBranch"), keyOf(0)), "includes", <dynamic>["decadal"]),
                  ),
                  () => invoke(get(get($group, "byBranch"), keyOf(1)), "includes", <dynamic>["month"]),
                ),
                () => invoke(get(get($group, "byBranch"), keyOf(2)), "includes", <dynamic>["hour"]),
              );
            },
          ]),
          "metalPair": invoke(get($relations, "pairs"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                both(
                  both(($luckPillar == "庚辰"), () => (get($pair, "kind") == "六合")),
                  () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                ),
                () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
              );
            },
          ]),
          "combinesWood": invoke(get($order, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(($luckPillar == "庚辰"), () => (get(get($pair, "target"), "stem") == "乙"));
            },
          ]),
        }
      : absent);
  dynamic $nobleSourceFoodKillerWarning =
      (truth(
        maybeInvoke(maybeGet($nobleFoodLuck, "combinesFood"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return (get(get($pair, "target"), "position") == "hour");
          },
        ]),
      )
      ? "ren-combines-food"
      : (truth(maybeGet($nobleFoodLuck, "metalGroup"))
            ? "si-supports-killer"
            : ((truth(maybeGet($nobleFoodLuck, "metalPair")) &&
                      truth(
                        invoke(get($nobleFoodLuck, "combinesWood"), "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $pair = arg(argv, 0);
                            return (get(get($pair, "target"), "position") == "month");
                          },
                        ]),
                      ))
                  ? "geng-chen-joins"
                  : (truth($timeKnown) ? "none" : absent))));
  dynamic $nobleWeiFood = ((truth($nobleFood) && truth(($luckPillar == "癸未")))
      ? maybeInvoke(maybeGet($nobleFoodLuck, "foodRootInLuck"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "stem") == "丁"), () => (get($row, "god") == "食神"));
          },
        ])
      : absent);
  dynamic $nobleSouthernFoodRoot =
      ((((truth($nobleFood) && truth($nobleWeiFood)) &&
              truth(
                (maybeGet(maybeGet(maybeGet($nobleFoodLuck, "metalWaterStemRoots"), "sameElement"), "length") == 0),
              )) &&
          truth(
            callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
              get($nobleWeiFood, "stem"),
              get(get($nobleFood, "killer"), "stem"),
            ]),
          ))
      ? <String, dynamic>{
          "food": get($nobleFood, "output"),
          "killer": get($nobleFood, "killer"),
          "root": $nobleWeiFood,
          "luckStem": get($luck, keyOf(0)),
          "sealControlsFood": callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
            get(get($luck, keyOf(0)), "stem"),
            get(get($nobleFood, "output"), "stem"),
          ]),
          "hourClash": invoke(get($relations, "pairs"), "find", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return both(
                both(
                  (get($pair, "kind") == "六冲"),
                  () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                ),
                () => invoke(get($pair, "members"), "includes", <dynamic>["hour"]),
              );
            },
          ]),
        }
      : absent);
  dynamic $he = callFn($matches, <dynamic>["he"]);
  dynamic $foodBodySupport = ((truth($noble) || truth($he)) ? <dynamic>[] : $luckSupport);
  dynamic $dayRoots = fallback(
    maybeInvoke(
      maybeGet(
        invoke(get($order, "roots"), "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == get($dayWitness, "stem"));
          },
        ]),
        "roots",
      ),
      "filter",
      <dynamic>[
        (dynamic self, List argv) {
          dynamic $root = arg(argv, 0);
          return (get($root, "position") != "decadal");
        },
      ],
    ),
    () => <dynamic>[],
  );
  dynamic $hasRootedFoodPeerSupport = both(
    both(
      both(
        (get(
              invoke($dayRoots, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $root = arg(argv, 0);
                  return get($root, "exactStem");
                },
              ]),
              "length",
            ) ==
            1),
        () => (!truth(
          invoke(get($base, "remedyMovingComponents"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "god") == "正官");
            },
          ]),
        )),
      ),
      () => invoke($foodBodySupport, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both((get($row, "god") == "比肩"), () => (get($row, "stem") == get($dayWitness, "stem")));
        },
      ]),
    ),
    () => invoke($foodKiller, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          both((get(get($path, "output"), "kind") == "透干"), () => (get(get($path, "foodCombines"), "length") == 0)),
          () => (!truth(
            invoke(get($base, "remedyMovingComponents"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get($row, "god")]),
                  () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($row, "stem"),
                    get(get($path, "output"), "stem"),
                  ]),
                );
              },
            ]),
          )),
        );
      },
    ]),
  );
  dynamic $killerFoodMatched = both(
    both(both((!truth($he)), () => (!truth($noble))), () => relation(get($foodKiller, "length"), ">", 0)),
    () => either(
      either(
        relation(get($foodBodySupport, "length"), ">", 0),
        () => relation(get($incomingOfficer, "length"), ">", 0),
      ),
      () => invoke($foodKiller, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return either(
            either(
              either(
                either(get(get($path, "outputLuck"), "length"), () => get(get($path, "wealthLuck"), "length")),
                () => get(get($path, "killerLuck"), "length"),
              ),
              () => get(get($path, "sealLuck"), "length"),
            ),
            () => get(get($path, "foodCombines"), "length"),
          );
        },
      ]),
    ),
  );
  dynamic $tuo = callFn($matches, <dynamic>["tuotuo"]);
  dynamic $sealKillers = (truth($tuo)
      ? invoke($killers, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "year"), () => (get($row, "kind") == "透干")),
              () => (get($row, "stem") == "壬"),
            );
          },
        ])
      : $monthKillers);
  dynamic $killerSeal = invoke($sealKillers, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $killer = arg(argv, 0);
      return invoke(
        invoke($seals, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return both(
              both(
                callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($killer, "stem"), get($seal, "stem")]),
                () =>
                    callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($seal, "stem"), get($dayWitness, "stem")]),
              ),
              () => either(
                (!truth($tuo)),
                () => both(
                  both((get($seal, "position") == "month"), () => (get($seal, "kind") == "透干")),
                  () => (get($seal, "stem") == "甲"),
                ),
              ),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return <String, dynamic>{
              "killer": $killer,
              "seal": $seal,
              "hurtLuck": invoke(callFn($luckOf, <dynamic>["伤官"]), "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($seal, "stem"),
                    get($row, "stem"),
                  ]);
                },
              ]),
              "wealthLuck": invoke($luckWealth, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($row, "stem"),
                    get($seal, "stem"),
                  ]);
                },
              ]),
              "authorityLuck": invoke($luckAuthority, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($seal, "stem")]);
                },
              ]),
              "sealLuck": invoke($luckSeal, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($killer, "stem"), get($row, "stem")]),
                    () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($row, "stem"),
                      get($dayWitness, "stem"),
                    ]),
                  );
                },
              ]),
              "peerLuck": invoke($luckSupport, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "element") == get($dayWitness, "element"));
                },
              ]),
              "combinesSeal": (truth((get($seal, "kind") == "透干"))
                  ? invoke(get($order, "movingFivePairs"), "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $pair = arg(argv, 0);
                        return both(
                          (get(get($pair, "moving"), "tenGod") == "伤官"),
                          () => callFn($atSameStem, <dynamic>[get($pair, "target"), $seal]),
                        );
                      },
                    ])
                  : <dynamic>[]),
            };
          },
        ],
      );
    },
  ]);
  dynamic $killerSealMatched = both(
    relation(get($monthKillers, "length"), ">", 0),
    () => invoke($killerSeal, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return either(
          either(
            either(
              either(
                either(get(get($path, "hurtLuck"), "length"), () => get(get($path, "wealthLuck"), "length")),
                () => get(get($path, "authorityLuck"), "length"),
              ),
              () => get(get($path, "sealLuck"), "length"),
            ),
            () => get(get($path, "peerLuck"), "length"),
          ),
          () => get(get($path, "combinesSeal"), "length"),
        );
      },
    ]),
  );
  dynamic $printedTuoSealMatched = both(
    both($tuo, () => relation(get($killerSeal, "length"), ">", 0)),
    () => invoke(<dynamic>["乙巳", "丙午", "丁未", "戊申", "己酉", "庚戌", "辛亥", "壬子", "癸丑"], "includes", <dynamic>[$luckPillar]),
  );
  dynamic $tuoPath = (truth($printedTuoSealMatched) ? get($killerSeal, keyOf(0)) : absent);
  dynamic $tuoSealContext = (truth($tuoPath)
      ? <String, dynamic>{
          "combinesKiller": invoke(get($order, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $pair = arg(argv, 0);
              return callFn($atSameStem, <dynamic>[get($pair, "target"), get($tuoPath, "killer")]);
            },
          ]),
          "killer": get($tuoPath, "killer"),
          "seal": get($tuoPath, "seal"),
        }
      : absent);
  dynamic $hePath = (truth($he)
      ? invoke($killerSeal, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both((get(get($path, "killer"), "stem") == "戊"), () => (get(get($path, "seal"), "position") == "hour")),
                () => (get(get($path, "seal"), "kind") == "透干"),
              ),
              () => (get(get($path, "seal"), "stem") == "辛"),
            );
          },
        ])
      : absent);
  dynamic $heExposedKiller = both(
    $hePath,
    () => invoke($killers, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both((get($row, "position") == "month"), () => (get($row, "kind") == "透干")),
          () => callFn($atSameStem, <dynamic>[$row, get($hePath, "killer")]),
        );
      },
    ]),
  );
  dynamic $heWealth = both(
    $hePath,
    () => invoke($wealth, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          both(
            both((get($row, "position") == "year"), () => (get($row, "kind") == "透干")),
            () => (get($row, "stem") == "丙"),
          ),
          () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
            get($row, "stem"),
            get(get($hePath, "killer"), "stem"),
          ]),
        );
      },
    ]),
  );
  dynamic $heSeparation = both(
    both($heWealth, () => $hePath),
    () => invoke(get($order, "wealthSealPairs"), "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return both(
          callFn($atSameStem, <dynamic>[get($pair, "wealth"), $heWealth]),
          () => callFn($atSameStem, <dynamic>[get($pair, "seal"), get($hePath, "seal")]),
        );
      },
    ]),
  );
  dynamic $heSealContext = ((((truth($hePath) && truth($heExposedKiller)) && truth($heWealth)) && truth($heSeparation))
      ? <String, dynamic>{
          "wealth": $heWealth,
          "killer": get($hePath, "killer"),
          "exposedKiller": $heExposedKiller,
          "seal": get($hePath, "seal"),
          "between": get($heSeparation, "between"),
          "movingSameSeal": invoke(get($base, "remedyMovingComponents"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == get(get($hePath, "seal"), "stem"));
            },
          ]),
        }
      : absent);
  dynamic $printedHeSealMatched = callFn(booleanFn, <dynamic>[
    both($heSealContext, () => invoke(<dynamic>["庚子", "辛丑", "壬寅", "癸卯", "甲辰"], "includes", <dynamic>[$luckPillar])),
  ]);
  dynamic $commentarySealPaths = (truth($he)
      ? invoke($killerSeal, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return ($path == $hePath);
          },
        ])
      : $killerSeal);
  dynamic $killerSealHurtCommentary = (truth($timeKnown)
      ? invoke($commentarySealPaths, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            final temp2 = arg(argv, 0);
            dynamic $killer = get(temp2, "killer");
            dynamic $seal = get(temp2, "seal");
            dynamic $hurtLuck = get(temp2, "hurtLuck");
            dynamic $combinesSeal = get(temp2, "combinesSeal");
            return invoke(
              invoke($hurtLuck, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hurt = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                    get($dayWitness, "stem"),
                    get($hurt, "stem"),
                  ]);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $hurt = arg(argv, 0);
                  return <String, dynamic>{
                    "killer": $killer,
                    "seal": $seal,
                    "day": $dayWitness,
                    "hurt": $hurt,
                    "joinsSeal": both(
                      (get($hurt, "kind") == "运干"),
                      () => invoke($combinesSeal, "some", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $pair = arg(argv, 0);
                          return (get(get($pair, "moving"), "stem") == get($hurt, "stem"));
                        },
                      ]),
                    ),
                  };
                },
              ],
            );
          },
        ])
      : <dynamic>[]);
  dynamic $exposedWealth = invoke($wealth, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "透干");
    },
  ]);
  dynamic $exposedSeals = invoke($seals, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "透干");
    },
  ]);
  dynamic $foodAndHurt = <dynamic>[...valuesOf($food), ...valuesOf($hurt)];
  dynamic $zhou = callFn($matches, <dynamic>["zhou"]);
  dynamic $remedyLuck = (truth($zhou)
      ? <dynamic>[
          ...valuesOf($luck),
          ...valuesOf(invoke(get($base, "remedyMovingComponents"), "slice", <dynamic>[2])),
        ]
      : $luck);
  dynamic $wealthRemedies = invoke($monthKillers, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $killer = arg(argv, 0);
      return invoke(
        invoke($foodAndHurt, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $output = arg(argv, 0);
            return both(
              both(
                callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($dayWitness, "stem"), get($output, "stem")]),
                () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                  get($output, "stem"),
                  get($killer, "stem"),
                ]),
              ),
              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                get($killer, "stem"),
                get($dayWitness, "stem"),
              ]),
            );
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $output = arg(argv, 0);
            return invoke(
              invoke($exposedSeals, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($seal, "stem"),
                    get($output, "stem"),
                  ]);
                },
              ]),
              "flatMap",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $seal = arg(argv, 0);
                  return invoke(
                    invoke($exposedWealth, "filter", <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $money = arg(argv, 0);
                        return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                          get($money, "stem"),
                          get($seal, "stem"),
                        ]);
                      },
                    ]),
                    "map",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $money = arg(argv, 0);
                        return <String, dynamic>{
                          "killer": $killer,
                          "output": $output,
                          "seal": $seal,
                          "wealth": $money,
                          "wealthLuck": invoke($remedyLuck, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return both(
                                invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[get($row, "god")]),
                                () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                  get($row, "stem"),
                                  get($seal, "stem"),
                                ]),
                              );
                            },
                          ]),
                          "outputLuck": invoke($remedyLuck, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return both(
                                invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get($row, "god")]),
                                () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                                  get($row, "stem"),
                                  get($money, "stem"),
                                ]),
                              );
                            },
                          ]),
                          "killerLuck": invoke(callFn($luckOf, <dynamic>["七杀"]), "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return both(
                                both(
                                  (get($row, "kind") == "运干"),
                                  () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                                    get($money, "stem"),
                                    get($row, "stem"),
                                  ]),
                                ),
                                () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                  get($output, "stem"),
                                  get($row, "stem"),
                                ]),
                              );
                            },
                          ]),
                          "hiddenKillerLuck": (truth($zhou)
                              ? invoke($movingHidden, "filter", <dynamic>[
                                  (dynamic self, List argv) {
                                    dynamic $row = arg(argv, 0);
                                    return both(
                                      both(
                                        (get($row, "god") == "七杀"),
                                        () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                                          get($money, "stem"),
                                          get($row, "stem"),
                                        ]),
                                      ),
                                      () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                        get($output, "stem"),
                                        get($row, "stem"),
                                      ]),
                                    );
                                  },
                                ])
                              : <dynamic>[]),
                          "peerLuck": invoke(callFn($luckOf, <dynamic>["劫财"]), "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                get($row, "stem"),
                                get($money, "stem"),
                              ]);
                            },
                          ]),
                          "sealLuck": invoke($luckSeal, "filter", <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $row = arg(argv, 0);
                              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                get($row, "stem"),
                                get($output, "stem"),
                              ]);
                            },
                          ]),
                        };
                      },
                    ],
                  );
                },
              ],
            );
          },
        ],
      );
    },
  ]);
  dynamic $wealthNourishes = invoke($monthKillers, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $killer = arg(argv, 0);
      return invoke(
        invoke($exposedWealth, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $money = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($money, "stem"), get($killer, "stem")]);
          },
        ]),
        "flatMap",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $money = arg(argv, 0);
            return invoke(
              invoke($foodAndHurt, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $output = arg(argv, 0);
                  return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                    get($output, "stem"),
                    get($money, "stem"),
                  ]);
                },
              ]),
              "map",
              <dynamic>[
                (dynamic self, List argv) {
                  dynamic $output = arg(argv, 0);
                  return <String, dynamic>{"killer": $killer, "wealth": $money, "output": $output};
                },
              ],
            );
          },
        ],
      );
    },
  ]);
  dynamic $killerWealthMatched = invoke($wealthRemedies, "some", <dynamic>[
    (dynamic self, List argv) {
      dynamic $path = arg(argv, 0);
      dynamic $heSourceKeepsSeal = both(
        both($heSealContext, () => callFn($atSameStem, <dynamic>[get($path, "wealth"), get($heSealContext, "wealth")])),
        () => callFn($atSameStem, <dynamic>[get($path, "seal"), get($heSealContext, "seal")]),
      );
      return both(
        (!truth($heSourceKeepsSeal)),
        () => either(
          either(
            either(
              either(get(get($path, "wealthLuck"), "length"), () => get(get($path, "outputLuck"), "length")),
              () => get(get($path, "killerLuck"), "length"),
            ),
            () => get(get($path, "peerLuck"), "length"),
          ),
          () => get(get($path, "sealLuck"), "length"),
        ),
      );
      return absent;
    },
  ]);
  dynamic $hasZhouSourceWealthRemedy = both(
    both(
      both($zhou, () => invoke(<dynamic>["戊辰", "己巳"], "includes", <dynamic>[$luckPillar])),
      () => invoke(
        <dynamic>["year", "day", "hour"],
        "every",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $position = arg(argv, 0);
            return invoke($dayRoots, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $root = arg(argv, 0);
                return both((get($root, "position") == $position), () => get($root, "exactStem"));
              },
            ]);
          },
        ],
      ),
    ),
    () => invoke($wealthRemedies, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          both(
            both(
              both(
                both(
                  both(
                    both(
                      both(
                        both(
                          both(
                            (get(get($path, "wealth"), "position") == "hour"),
                            () => (get(get($path, "wealth"), "stem") == "庚"),
                          ),
                          () => (get(get($path, "seal"), "position") == "month"),
                        ),
                        () => (get(get($path, "seal"), "stem") == "甲"),
                      ),
                      () => (get(get($path, "output"), "kind") == "透干"),
                    ),
                    () => (get(get($path, "output"), "position") == "year"),
                  ),
                  () => (get(get($path, "output"), "stem") == "戊"),
                ),
                () => (get(get($path, "killer"), "position") == "month"),
              ),
              () => (get(get($path, "killer"), "stem") == "癸"),
            ),
            () => invoke(get($path, "outputLuck"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "kind") == "运干");
              },
            ]),
          ),
          () => invoke($wealthNourishes, "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $other = arg(argv, 0);
              return both(
                both(
                  (get($other, "wealth") == get($path, "wealth")),
                  () => (get($other, "output") == get($path, "output")),
                ),
                () => (get($other, "killer") == get($path, "killer")),
              );
            },
          ]),
        );
      },
    ]),
  );
  dynamic $yue = callFn($matches, <dynamic>["yue"]);
  dynamic $shen = callFn($matches, <dynamic>["shen"]);
  dynamic $exposedOfficers = invoke($officers, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return (get($row, "kind") == "透干");
    },
  ]);
  dynamic $targetsOf = (dynamic self, List argv) {
    dynamic $god = arg(argv, 0);
    return (truth(($god == "正官")) ? $monthKillers : $officers);
  };
  dynamic $combinedClearing = (((!truth($yue) && !truth($shen)) && truth(get($monthKillers, "length")))
      ? invoke($clearingPairs, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $pair = arg(argv, 0);
            return invoke(callFn($targetsOf, <dynamic>[get(get($pair, "target"), "tenGod")]), "map", <dynamic>[
              (dynamic self, List argv) {
                dynamic $retained = arg(argv, 0);
                return <String, dynamic>{
                  "target": get($pair, "target"),
                  "helper": get($pair, "helper"),
                  "retained": $retained,
                  "via": "combine",
                };
              },
            ]);
          },
        ])
      : <dynamic>[]);
  dynamic $hurtClearing = ((truth($yue) || truth($shen))
      ? <dynamic>[]
      : invoke($monthKillers, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $retained = arg(argv, 0);
            return invoke($exposedOfficers, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $target = arg(argv, 0);
                return invoke(
                  invoke($hurt, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $helper = arg(argv, 0);
                      return both(
                        (get($helper, "kind") == "透干"),
                        () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                          get($helper, "stem"),
                          get($target, "stem"),
                        ]),
                      );
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $helper = arg(argv, 0);
                      return <String, dynamic>{
                        "target": $target,
                        "helper": $helper,
                        "retained": $retained,
                        "via": "hurt-controls-officer",
                      };
                    },
                  ],
                );
              },
            ]);
          },
        ]));
  dynamic $clearingPaths = invoke(
    <dynamic>[...valuesOf($combinedClearing), ...valuesOf($hurtClearing)],
    "map",
    <dynamic>[
      (dynamic self, List argv) {
        final temp3 = arg(argv, 0);
        dynamic $target = get(temp3, "target");
        dynamic $helper = get(temp3, "helper");
        dynamic $retained = get(temp3, "retained");
        dynamic $via = get(temp3, "via");
        dynamic $killer = (truth((get($retained, "god") == "七杀")) ? $retained : $target);
        dynamic $originalControls = invoke(
          invoke($foodAndHurt, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($killer, "stem")]);
            },
          ]),
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $output = arg(argv, 0);
              return <String, dynamic>{
                "output": $output,
                "killer": $killer,
                "attack": invoke($luck, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($output, "stem"),
                    ]);
                  },
                ]),
                "feeds": invoke($luck, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($row, "stem"),
                      get($output, "stem"),
                    ]);
                  },
                ]),
                "combines": (truth((get($output, "kind") == "透干"))
                    ? invoke(get($order, "movingFivePairs"), "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $combination = arg(argv, 0);
                          return callFn($atSameStem, <dynamic>[get($combination, "target"), $output]);
                        },
                      ])
                    : <dynamic>[]),
              };
            },
          ],
        );
        return <String, dynamic>{
          "target": $target,
          "helper": $helper,
          "retained": $retained,
          "via": $via,
          "originalControls": $originalControls,
          "checksHelper": invoke($luck, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($helper, "stem")]);
            },
          ]),
          "combinesHelper": invoke(get($order, "movingFivePairs"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $combination = arg(argv, 0);
              return callFn($atSameStem, <dynamic>[get($combination, "target"), $helper]);
            },
          ]),
          "checksRetained": invoke($luckOutput, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                get($row, "stem"),
                get($retained, "stem"),
              ]);
            },
          ]),
          "checksKiller": (truth((get($retained, "god") == "正官"))
              ? invoke($luckOutput, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($killer, "stem"),
                    ]);
                  },
                ])
              : <dynamic>[]),
        };
        return absent;
      },
    ],
  );
  dynamic $monthClashes = invoke(get($relations, "pairs"), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $pair = arg(argv, 0);
      return both(
        both((get($pair, "kind") == "六冲"), () => invoke(get($pair, "members"), "includes", <dynamic>["month"])),
        () => (!truth(invoke(get($pair, "members"), "includes", <dynamic>["decadal"]))),
      );
    },
  ]);
  dynamic $clashClearing =
      (((truth($yue) || truth($shen)) || truth((get(get($base, "monthHiddenGods"), keyOf(0)) != "七杀")))
      ? <dynamic>[]
      : invoke($monthClashes, "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $clash = arg(argv, 0);
            dynamic $helper = invoke($native, "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "id") != "month"),
                  () => invoke(get($clash, "members"), "includes", <dynamic>[get($row, "id")]),
                );
              },
            ]);
            dynamic $touchesHelper = invoke(get($relations, "pairs"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  both(
                    invoke(<dynamic>["六合", "六冲"], "includes", <dynamic>[get($pair, "kind")]),
                    () => invoke(get($pair, "members"), "includes", <dynamic>["decadal"]),
                  ),
                  () => invoke(get($pair, "members"), "includes", <dynamic>[get($helper, "id")]),
                );
              },
            ]);
            return invoke($monthKillers, "flatMap", <dynamic>[
              (dynamic self, List argv) {
                dynamic $killer = arg(argv, 0);
                return invoke($exposedOfficers, "map", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $officer = arg(argv, 0);
                    return <String, dynamic>{
                      "clash": $clash,
                      "helper": <String, dynamic>{"position": get($helper, "id"), "pillar": get($helper, "pillar")},
                      "killer": $killer,
                      "officer": $officer,
                      "touchesHelper": $touchesHelper,
                      "officerMonthRoots": fallback(
                        maybeInvoke(
                          maybeGet(
                            invoke(get($order, "roots"), "find", <dynamic>[
                              (dynamic self, List argv) {
                                dynamic $row = arg(argv, 0);
                                return (get($row, "stem") == get($officer, "stem"));
                              },
                            ]),
                            "roots",
                          ),
                          "filter",
                          <dynamic>[
                            (dynamic self, List argv) {
                              dynamic $root = arg(argv, 0);
                              return (get($root, "position") == "month");
                            },
                          ],
                        ),
                        () => <dynamic>[],
                      ),
                      "checksKiller": invoke($luckOutput, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                            get($row, "stem"),
                            get($killer, "stem"),
                          ]);
                        },
                      ]),
                      "checksOfficer": invoke($luckOutput, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                            get($row, "stem"),
                            get($officer, "stem"),
                          ]);
                        },
                      ]),
                    };
                  },
                ]);
              },
            ]);
            return absent;
          },
        ]));
  dynamic $yueRegulator = (truth($yue)
      ? invoke($hurt, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              both((get($row, "position") == "year"), () => (get($row, "kind") == "透干")),
              () => (get($row, "stem") == "癸"),
            );
          },
        ])
      : absent);
  dynamic $namedKiller = ((truth($yue) || truth($shen)) ? get($monthKillers, keyOf(0)) : absent);
  dynamic $namedOfficer = ((truth($yue) || truth($shen))
      ? invoke($officers, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both((get($row, "position") == (truth($yue) ? "month" : "year")), () => (get($row, "kind") == "透干"));
          },
        ])
      : absent);
  dynamic $namedSharedRoot =
      (((truth($namedOfficer) && truth($namedKiller)) &&
          truth((get($namedOfficer, "element") == get($namedKiller, "element"))))
      ? maybeInvoke(
          maybeGet(
            invoke(get($order, "roots"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both(
                  (get($row, "stem") == get($namedOfficer, "stem")),
                  () => invoke(get($row, "stemPositions"), "includes", <dynamic>[get($namedOfficer, "position")]),
                );
              },
            ]),
            "roots",
          ),
          "find",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $root = arg(argv, 0);
              return both(
                both(
                  (get($root, "position") == get($namedKiller, "position")),
                  () => (get($root, "pillar") == get($namedKiller, "pillar")),
                ),
                () => (!truth(get($root, "exactStem"))),
              );
            },
          ],
        )
      : absent);
  dynamic $yueAttack = (truth($yueRegulator)
      ? invoke($luck, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
              get($row, "stem"),
              get($yueRegulator, "stem"),
            ]);
          },
        ])
      : <dynamic>[]);
  dynamic $namedClearing = (((truth($namedKiller) && truth($namedOfficer)) && truth($namedSharedRoot))
      ? <String, dynamic>{
          "yue": $yue,
          "killer": $namedKiller,
          "officer": $namedOfficer,
          "sharedRoot": $namedSharedRoot,
          "yueRegulator": $yueRegulator,
          "yueAttack": $yueAttack,
          "yueConcealedAttack": (truth($yueRegulator)
              ? invoke(invoke(get($base, "remedyMovingComponents"), "slice", <dynamic>[2]), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($yueRegulator, "stem"),
                    ]);
                  },
                ])
              : <dynamic>[]),
          "yueChecksOfficer": both(
            $yueRegulator,
            () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
              get($yueRegulator, "stem"),
              get($namedOfficer, "stem"),
            ]),
          ),
          "yueWater": (truth($yue)
              ? invoke($luck, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                        get($row, "stem"),
                        get($namedKiller, "stem"),
                      ]),
                      () => (get($row, "element") == "水"),
                    );
                  },
                ])
              : <dynamic>[]),
          "yueFeedsRegulator": (truth($yueRegulator)
              ? invoke($luck, "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($row, "stem"),
                      get($yueRegulator, "stem"),
                    ]);
                  },
                ])
              : <dynamic>[]),
          "shenClash": (truth($shen)
              ? invoke(get($relations, "pairs"), "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $pair = arg(argv, 0);
                    return both(
                      both(
                        (get($pair, "kind") == "六冲"),
                        () => invoke(get($pair, "members"), "includes", <dynamic>["year"]),
                      ),
                      () => invoke(get($pair, "members"), "includes", <dynamic>["month"]),
                    );
                  },
                ])
              : absent),
          "shenSupport": (truth($shen) ? $luckSupport : <dynamic>[]),
        }
      : absent);
  dynamic $yueStage = both(
    (maybeGet($namedClearing, "yueChecksOfficer") == true),
    () => either(
      invoke(<dynamic>["乙卯", "甲寅", "癸丑", "壬子", "辛亥"], "includes", <dynamic>[$luckPillar]),
      () => relation(get($yueAttack, "length"), ">", 0),
    ),
  );
  dynamic $hasYueSourceRegulatorSupport = both(
    both(
      both(
        (maybeGet($namedClearing, "yueChecksOfficer") == true),
        () => relation(get(get($namedClearing, "yueWater"), "length"), ">", 0),
      ),
      () => (!truth(get($yueAttack, "length"))),
    ),
    () => invoke(<dynamic>["壬子", "辛亥"], "includes", <dynamic>[$luckPillar]),
  );
  dynamic $yueRegulatesSourceKiller = both(
    both((maybeGet($namedClearing, "yueChecksOfficer") == true), () => get($namedClearing, "yueRegulator")),
    () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
      get(get($namedClearing, "yueRegulator"), "stem"),
      get(get($namedClearing, "killer"), "stem"),
    ]),
  );
  dynamic $hasYueSourceRegulatorUnharmedInWood = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[
      both(
        both(
          both($yueRegulatesSourceKiller, () => invoke(<dynamic>["乙卯", "甲寅"], "includes", <dynamic>[$luckPillar])),
          () => invoke($luck, "every", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "element") == "木");
            },
          ]),
        ),
        () => (!truth(get($yueAttack, "length"))),
      ),
    ]),
  ]);
  dynamic $hasYueSourceRegulatorPressureFromLuckStem = callFn($seen, <dynamic>[
    callFn(booleanFn, <dynamic>[
      both(
        $yueRegulatesSourceKiller,
        () => invoke($yueAttack, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "kind") == "运干"),
              () => invoke(<dynamic>["戊", "己"], "includes", <dynamic>[get($row, "stem")]),
            );
          },
        ]),
      ),
    ]),
  ]);
  dynamic $yueGuiChouRoot =
      (((((truth($namedClearing) && truth($yueRegulatesSourceKiller)) && truth(($luckPillar == "癸丑"))) &&
              truth((get(get($luck, keyOf(0)), "stem") == maybeGet(get($namedClearing, "yueRegulator"), "stem")))) &&
          truth(
            callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
              get(get($luck, keyOf(0)), "stem"),
              get(get($namedClearing, "killer"), "stem"),
            ]),
          ))
      ? invoke($movingHidden, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return (get($row, "stem") == "癸");
          },
        ])
      : absent);
  dynamic $yueGuiChouEarth = both(
    $yueGuiChouRoot,
    () => invoke($yueAttack, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both((get($row, "kind") == "运支本气"), () => (get($row, "stem") == "己"));
      },
    ]),
  );
  dynamic $yueGuiChouRegulatorRoot =
      (((truth($yueGuiChouRoot) && truth($yueGuiChouEarth)) && truth(maybeGet($namedClearing, "yueRegulator")))
      ? <String, dynamic>{
          "regulator": get($namedClearing, "yueRegulator"),
          "killer": get($namedClearing, "killer"),
          "movingWater": get($luck, keyOf(0)),
          "waterRoot": $yueGuiChouRoot,
          "movingEarth": $yueGuiChouEarth,
        }
      : absent);
  dynamic $shenStage = both(
    both(
      (maybeGet($namedClearing, "shenClash") != absent),
      () => invoke(<dynamic>["丙申", "丁酉", "戊戌", "己亥"], "includes", <dynamic>[$luckPillar]),
    ),
    () => relation(get($luckSupport, "length"), ">", 0),
  );
  dynamic $shenSourceBodySupport =
      (((truth($shenStage) && truth((get($dayRoots, "length") == 0))) && truth($namedClearing))
      ? callFn((dynamic self, List argv) {
          dynamic $branchPeer = (truth(invoke(<dynamic>["丙申", "丁酉"], "includes", <dynamic>[$luckPillar]))
              ? invoke($luckSupport, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      (get($row, "kind") == "运支本气"),
                      () => either((get($row, "god") == "比肩"), () => (get($row, "god") == "劫财")),
                    );
                  },
                ])
              : absent);
          dynamic $stemSeal = (truth(invoke(<dynamic>["戊戌", "己亥"], "includes", <dynamic>[$luckPillar]))
              ? invoke($luckSeal, "find", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return both(
                      both((get($row, "kind") == "运干"), () => (get($row, "stem") == get($luckPillar, keyOf(0)))),
                      () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get($row, "stem"),
                        get($dayWitness, "stem"),
                      ]),
                    );
                  },
                ])
              : absent);
          dynamic $component = fallback($branchPeer, () => $stemSeal);
          if (truth($component)) {
            return <String, dynamic>{
              "component": $component,
              "day": $dayWitness,
              "officer": get($namedClearing, "officer"),
              "killer": get($namedClearing, "killer"),
              "sharedRoot": get($namedClearing, "sharedRoot"),
              "basis": (truth($branchPeer) ? "branch-peer" : "stem-seal"),
            };
          }
          return absent;
        }, <dynamic>[])
      : absent);
  dynamic $hasShenSourceFoodKillerSupport = callFn($seen, <dynamic>[
    both(
      (maybeGet($shenSourceBodySupport, "basis") == "branch-peer"),
      () => invoke($foodKiller, "some", <dynamic>[
        (dynamic self, List argv) {
          final temp4 = arg(argv, 0);
          dynamic $output = get(temp4, "output");
          dynamic $killer = get(temp4, "killer");
          return both(
            both(
              both((get($output, "position") == "year"), () => (get($output, "kind") == "支藏")),
              () => (get($output, "stem") == "癸"),
            ),
            () => callFn($atSameStem, <dynamic>[$killer, get($shenSourceBodySupport, "killer")]),
          );
        },
      ]),
    ),
  ]);
  dynamic $killerClearingMatched = either(
    either(
      either($yueStage, () => $shenStage),
      () => invoke($clearingPaths, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return either(
            either(
              either(
                either(
                  either(
                    relation(get($luckSupport, "length"), ">", 0),
                    () => get(get($path, "checksHelper"), "length"),
                  ),
                  () => get(get($path, "combinesHelper"), "length"),
                ),
                () => get(get($path, "checksRetained"), "length"),
              ),
              () => get(get($path, "checksKiller"), "length"),
            ),
            () => invoke(get($path, "originalControls"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return either(
                  either(get(get($row, "attack"), "length"), () => get(get($row, "feeds"), "length")),
                  () => get(get($row, "combines"), "length"),
                );
              },
            ]),
          );
        },
      ]),
    ),
    () => invoke($clashClearing, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return either(
          either(
            either(relation(get($luckSupport, "length"), ">", 0), () => get(get($path, "touchesHelper"), "length")),
            () => get(get($path, "checksKiller"), "length"),
          ),
          () => get(get($path, "checksOfficer"), "length"),
        );
      },
    ]),
  );
  dynamic $zhao = callFn($matches, <dynamic>["zhao"]);
  dynamic $bladePosition = invoke(get($base, "natalPillars"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        (get($row, "position") == (truth($zhao) ? "hour" : "month")),
        () => (get(get($row, "pillar"), keyOf(1)) == get($coordinates, "bladeBranch")),
      );
    },
  ]);
  dynamic $bladePeers = (truth($bladePosition)
      ? invoke(
          callFn($role, <dynamic>[
            <dynamic>["劫财"],
          ]),
          "filter",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return both(
                (get($row, "position") == get($bladePosition, "position")),
                () => (get($row, "kind") == "支藏"),
              );
            },
          ],
        )
      : <dynamic>[]);
  dynamic $movingBladePeers = (truth((get($luckPillar, keyOf(1)) == get($coordinates, "bladeBranch")))
      ? invoke($movingHidden, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return invoke($bladePeers, "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $peer = arg(argv, 0);
                return (get($peer, "stem") == get($row, "stem"));
              },
            ]);
          },
        ])
      : <dynamic>[]);
  dynamic $authorityChecksBlade = invoke($luckAuthority, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $moving = arg(argv, 0);
      return invoke(
        invoke($bladePeers, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $peer = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($moving, "stem"), get($peer, "stem")]);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $peer = arg(argv, 0);
            return <String, dynamic>{"moving": $moving, "peer": $peer};
          },
        ],
      );
    },
  ]);
  dynamic $unrestrainedKillers = (((truth($timeKnown) && !truth(get($food, "length"))) && truth($bladePosition))
      ? invoke((truth($zhao) ? $monthKillers : $killers), "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $killer = arg(argv, 0);
            return both(
              callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($killer, "stem"), get($dayWitness, "stem")]),
              () => (!truth(
                invoke($hurt, "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $output = arg(argv, 0);
                    return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($output, "stem"),
                      get($killer, "stem"),
                    ]);
                  },
                ]),
              )),
            );
          },
        ])
      : <dynamic>[]);
  dynamic $bladeKillerPaths = invoke($unrestrainedKillers, "map", <dynamic>[
    (dynamic self, List argv) {
      dynamic $killer = arg(argv, 0);
      return <String, dynamic>{
        "killer": $killer,
        "check": invoke($luckOutput, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($killer, "stem")]);
          },
        ]),
        "feed": invoke($luckWealth, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($killer, "stem")]);
          },
        ]),
        "nativeSeals": invoke($seals, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return both(
              callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($killer, "stem"), get($seal, "stem")]),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($seal, "stem"), get($dayWitness, "stem")]),
            );
          },
        ]),
        "branchMetalChecks": (truth($zhao)
            ? invoke($movingHidden, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    (get($row, "element") == "金"),
                    () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                      get($row, "stem"),
                      get($killer, "stem"),
                    ]),
                  );
                },
              ])
            : <dynamic>[]),
      };
    },
  ]);
  dynamic $arrivingKiller = invoke(callFn($luckOf, <dynamic>["七杀"]), "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($dayWitness, "stem")]);
    },
  ]);
  dynamic $monthKiller = both(
    (!truth($zhao)),
    () => invoke($bladeKillerPaths, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          (get(get($path, "killer"), "position") == "month"),
          () => (get(get($path, "killer"), "kind") == "透干"),
        );
      },
    ]),
  );
  dynamic $monthBlade = both(
    $monthKiller,
    () => invoke($bladePeers, "find", <dynamic>[
      (dynamic self, List argv) {
        dynamic $peer = arg(argv, 0);
        return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
          get(get($monthKiller, "killer"), "stem"),
          get($peer, "stem"),
        ]);
      },
    ]),
  );
  dynamic $monthBladeKillerSealCounterchecks = ((truth($monthKiller) && truth($monthBlade))
      ? invoke(get($monthKiller, "check"), "flatMap", <dynamic>[
          (dynamic self, List argv) {
            dynamic $output = arg(argv, 0);
            dynamic $seals = invoke(get($monthKiller, "nativeSeals"), "filter", <dynamic>[
              (dynamic self, List argv) {
                dynamic $seal = arg(argv, 0);
                return both(
                  (get($seal, "kind") == "透干"),
                  () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                    get($seal, "stem"),
                    get($output, "stem"),
                  ]),
                );
              },
            ]);
            return (truth(get($seals, "length"))
                ? <dynamic>[
                    <String, dynamic>{
                      "blade": $monthBlade,
                      "killer": get($monthKiller, "killer"),
                      "output": $output,
                      "seals": $seals,
                    },
                  ]
                : <dynamic>[]);
            return absent;
          },
        ])
      : <dynamic>[]);
  dynamic $zhaoMetalControlsKiller = both(
    $zhao,
    () => invoke($bladeKillerPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return invoke(get($path, "check"), "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $row = arg(argv, 0);
            return both(
              (get($row, "kind") == "运干"),
              () => invoke(<dynamic>["庚", "辛"], "includes", <dynamic>[get($row, "stem")]),
            );
          },
        ]);
      },
    ]),
  );
  dynamic $zhaoOfficerPressure = both(
    both($zhao, () => ($luckPillar == "乙卯")),
    () => invoke($authorityChecksBlade, "some", <dynamic>[
      (dynamic self, List argv) {
        final temp5 = arg(argv, 0);
        dynamic $moving = get(temp5, "moving");
        dynamic $peer = get(temp5, "peer");
        return both(
          both(
            both((get($moving, "stem") == "乙"), () => invoke($incomingOfficer, "includes", <dynamic>[$moving])),
            () => (get($peer, "position") == "hour"),
          ),
          () => (get($peer, "stem") == "己"),
        );
      },
    ]),
  );
  dynamic $zhaoMovingMetal = both(
    both($zhaoMetalControlsKiller, () => invoke(<dynamic>["庚申", "辛酉"], "includes", <dynamic>[$luckPillar])),
    () => invoke($bladeKillerPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return both(
          both(
            (get(get($path, "killer"), "stem") == "甲"),
            () => invoke(get($path, "check"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return both((get($row, "kind") == "运干"), () => (get($row, "stem") == get($luckPillar, keyOf(0))));
              },
            ]),
          ),
          () => invoke(get($path, "branchMetalChecks"), "some", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "stem") == get($luckPillar, keyOf(0)));
            },
          ]),
        );
      },
    ]),
  );
  dynamic $zhaoSupportingLuck = both(
    both($zhao, () => invoke(<dynamic>["丙辰", "丁巳", "戊午", "己未"], "includes", <dynamic>[$luckPillar])),
    () => relation(get($luckSupport, "length"), ">", 0),
  );
  dynamic $zhaoSourceBladeAuthorityRoute = (truth($zhaoOfficerPressure)
      ? "yi-mao-officer-pressure"
      : (truth($zhaoMovingMetal)
            ? "moving-metal-checks-killer"
            : ((truth($zhaoSupportingLuck) && truth(get($bladeKillerPaths, "length")))
                  ? "supporting-seal-peer"
                  : (truth($timeKnown) ? "none" : absent))));
  dynamic $killerBladeMatched = both(
    both((!truth($zhao)), () => relation(get($bladeKillerPaths, "length"), ">", 0)),
    () => either(
      either(
        either(
          either(
            relation(get($luckSupport, "length"), ">", 0),
            () => relation(get($movingBladePeers, "length"), ">", 0),
          ),
          () => relation(get($arrivingKiller, "length"), ">", 0),
        ),
        () => relation(get($incomingOfficer, "length"), ">", 0),
      ),
      () => invoke($bladeKillerPaths, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $path = arg(argv, 0);
          return either(get(get($path, "check"), "length"), () => get(get($path, "feed"), "length"));
        },
      ]),
    ),
  );
  dynamic $monthHurt = invoke($hurt, "filter", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both((get($row, "position") == "month"), () => (get($row, "kind") == "支藏"));
    },
  ]);
  dynamic $hurtWealthLinks = invoke($monthHurt, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $output = arg(argv, 0);
      return invoke(
        invoke($wealth, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $money = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($output, "stem"), get($money, "stem")]);
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $money = arg(argv, 0);
            return <String, dynamic>{"output": $output, "wealth": $money};
          },
        ],
      );
    },
  ]);
  dynamic $dualCase = (truth(callFn($matches, <dynamic>["wealth-heavy"]))
      ? "wealth-heavy"
      : (truth(callFn($matches, <dynamic>["seal-heavy"])) ? "seal-heavy" : absent));
  dynamic $dualLuck = (truth($dualCase)
      ? <dynamic>[
          ...valuesOf($luck),
          ...valuesOf(invoke(get($base, "remedyMovingComponents"), "slice", <dynamic>[2])),
        ]
      : $luck);
  dynamic $hurtDualPaths = invoke($hurtWealthLinks, "flatMap", <dynamic>[
    (dynamic self, List argv) {
      dynamic $link = arg(argv, 0);
      return invoke(
        invoke($seals, "filter", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return both(
              either((get(get($link, "wealth"), "kind") == "透干"), () => (get($seal, "kind") == "透干")),
              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($seal, "stem"), get($dayWitness, "stem")]),
            );
          },
        ]),
        "map",
        <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            final temp6 = $link;
            dynamic $money = get(temp6, "wealth");
            dynamic $output = get(temp6, "output");
            final temp7 = get(
              callFn($contacts, <dynamic>[
                <dynamic>[$money],
                <dynamic>[$seal],
              ]),
              keyOf(0),
            );
            dynamic $columnDistance = get(temp7, "columnDistance");
            dynamic $between = get(temp7, "between");
            dynamic $nativeCombination = invoke(get($order, "natalFivePairs"), "find", <dynamic>[
              (dynamic self, List argv) {
                dynamic $pair = arg(argv, 0);
                return both(
                  invoke(
                    <dynamic>[get($pair, "first"), get($pair, "second")],
                    "some",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return callFn($atSameStem, <dynamic>[$row, $money]);
                      },
                    ],
                  ),
                  () => invoke(
                    <dynamic>[get($pair, "first"), get($pair, "second")],
                    "some",
                    <dynamic>[
                      (dynamic self, List argv) {
                        dynamic $row = arg(argv, 0);
                        return callFn($atSameStem, <dynamic>[$row, $seal]);
                      },
                    ],
                  ),
                );
              },
            ]);
            return <String, dynamic>{
              ...fields($link),
              "seal": $seal,
              "columnDistance": $columnDistance,
              "between": $between,
              "nativeCombination": ((truth((get($money, "kind") == "透干")) && truth((get($seal, "kind") == "透干")))
                  ? $nativeCombination
                  : absent),
              "sealLuck": invoke($dualLuck, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get($row, "god")]),
                    () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                      get($row, "stem"),
                      get($dayWitness, "stem"),
                    ]),
                  );
                },
              ]),
              "wealthLuck": invoke($dualLuck, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    both(
                      invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[get($row, "god")]),
                      () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                        get($output, "stem"),
                        get($row, "stem"),
                      ]),
                    ),
                    () =>
                        callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($row, "stem"), get($seal, "stem")]),
                  );
                },
              ]),
              "authorityLuck": invoke($dualLuck, "filter", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    both(
                      invoke(<dynamic>["正官", "七杀"], "includes", <dynamic>[get($row, "god")]),
                      () =>
                          callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($money, "stem"), get($row, "stem")]),
                    ),
                    () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[get($row, "stem"), get($seal, "stem")]),
                  );
                },
              ]),
            };
            return absent;
          },
        ],
      );
    },
  ]);
  dynamic $hurtDualMatched = both(
    ($dualCase != "seal-heavy"),
    () => invoke($hurtDualPaths, "some", <dynamic>[
      (dynamic self, List argv) {
        dynamic $path = arg(argv, 0);
        return either(get(get($path, "sealLuck"), "length"), () => get(get($path, "authorityLuck"), "length"));
      },
    ]),
  );
  dynamic $namedDualPair = (truth($dualCase)
      ? invoke($hurtDualPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both((get(get($path, "wealth"), "kind") == "透干"), () => (get(get($path, "seal"), "kind") == "透干"));
          },
        ])
      : absent);
  dynamic $hasHurtDualSourceRelief = callFn(booleanFn, <dynamic>[
    both(
      both($namedDualPair, () => (get($namedDualPair, "columnDistance") == 3)),
      () => either(
        both(
          both(($dualCase == "wealth-heavy"), () => invoke(<dynamic>["丁未", "丙午"], "includes", <dynamic>[$luckPillar])),
          () => get(get($namedDualPair, "sealLuck"), "length"),
        ),
        () => both(
          both(
            ($dualCase == "seal-heavy"),
            () => invoke(<dynamic>["辛亥", "壬子", "癸丑"], "includes", <dynamic>[$luckPillar]),
          ),
          () => get(get($namedDualPair, "wealthLuck"), "length"),
        ),
      ),
    ),
  ]);
  dynamic $sourceAuthorityReading =
      ((truth(($dualCase == "wealth-heavy")) &&
          truth(invoke(<dynamic>["乙巳", "甲辰"], "includes", <dynamic>[$luckPillar])))
      ? "supports-seal"
      : ((truth(($dualCase == "seal-heavy")) && truth(($luckPillar == "甲寅"))) ? "diverts-wealth" : absent));
  dynamic $sourceAuthority =
      (((((truth($namedDualPair) && truth($sourceAuthorityReading)) &&
                  truth((get(get($namedDualPair, "wealth"), "stem") == "壬"))) &&
              truth((get(get($namedDualPair, "seal"), "stem") == "丁"))) &&
          truth(
            invoke(get($namedDualPair, "authorityLuck"), "some", <dynamic>[
              (dynamic self, List argv) {
                dynamic $row = arg(argv, 0);
                return (get($row, "kind") == "运干");
              },
            ]),
          ))
      ? <String, dynamic>{
          "reading": $sourceAuthorityReading,
          "wealth": get($namedDualPair, "wealth"),
          "authority": get($namedDualPair, "authorityLuck"),
          "seal": get($namedDualPair, "seal"),
          "between": get($namedDualPair, "between"),
        }
      : absent);
  dynamic $dualRoots = (truth($namedDualPair)
      ? <String, dynamic>{
          "wealth": get($namedDualPair, "wealth"),
          "seal": get($namedDualPair, "seal"),
          "wealthRoots": fallback(
            maybeGet(
              invoke(get($order, "roots"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "stem") == get(get($namedDualPair, "wealth"), "stem"));
                },
              ]),
              "roots",
            ),
            () => <dynamic>[],
          ),
          "sealRoots": fallback(
            maybeGet(
              invoke(get($order, "roots"), "find", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get($row, "stem") == get(get($namedDualPair, "seal"), "stem"));
                },
              ]),
              "roots",
            ),
            () => <dynamic>[],
          ),
        }
      : absent);
  final temp8 = $base;
  dynamic $convertedWealthPrintedExample = get(temp8, "convertedWealthPrintedExample");
  dynamic $convertedWealthMembers = (truth(($convertedWealthPrintedExample == true))
      ? invoke(
          <dynamic>[...valuesOf("申子辰")],
          "map",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $branch = arg(argv, 0);
              return <String, dynamic>{
                "branch": $branch,
                "positions": invoke(
                  invoke($native, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return (get(get($row, "pillar"), keyOf(1)) == $branch);
                    },
                  ]),
                  "map",
                  <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $row = arg(argv, 0);
                      return get($row, "id");
                    },
                  ],
                ),
              };
            },
          ],
        )
      : absent);
  dynamic $hurtOfficerCase = callFn($matches, <dynamic>["hurt-officer"]);
  dynamic $hurtOfficerLuckComponents = <dynamic>[
    ...valuesOf($luck),
    ...valuesOf(invoke(get($base, "remedyMovingComponents"), "slice", <dynamic>[2])),
  ];
  dynamic $hurtOfficerPaths = (truth((get($base, "hurtExposed") == false))
      ? invoke(
          invoke($officers, "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return (get($row, "kind") == "透干");
            },
          ]),
          "flatMap",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $officer = arg(argv, 0);
              return invoke($monthHurt, "flatMap", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $output = arg(argv, 0);
                  dynamic $moneyLinks = invoke($hurtWealthLinks, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $link = arg(argv, 0);
                      return both(
                        (get($link, "output") == $output),
                        () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                          get(get($link, "wealth"), "stem"),
                          get($officer, "stem"),
                        ]),
                      );
                    },
                  ]);
                  dynamic $protectingSeals = invoke($seals, "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $seal = arg(argv, 0);
                      return both(
                        both(
                          callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                            get($officer, "stem"),
                            get($seal, "stem"),
                          ]),
                          () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                            get($seal, "stem"),
                            get($output, "stem"),
                          ]),
                        ),
                        () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                          get($seal, "stem"),
                          get($dayWitness, "stem"),
                        ]),
                      );
                    },
                  ]);
                  if ((!truth(get($moneyLinks, "length")) && !truth(get($protectingSeals, "length")))) {
                    return <dynamic>[];
                  }
                  dynamic $officerRoots = fallback(
                    maybeGet(
                      invoke(get($order, "roots"), "find", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return (get($row, "stem") == get($officer, "stem"));
                        },
                      ]),
                      "roots",
                    ),
                    () => <dynamic>[],
                  );
                  dynamic $natalRootClashes = invoke(get($relations, "pairs"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        both(
                          both(
                            (get($pair, "kind") == "六冲"),
                            () => (!truth(invoke(get($pair, "members"), "includes", <dynamic>["decadal"]))),
                          ),
                          () => invoke(get($pair, "members"), "includes", <dynamic>[get($output, "position")]),
                        ),
                        () => invoke($officerRoots, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $root = arg(argv, 0);
                            return both(
                              get($root, "exactStem"),
                              () => invoke(get($pair, "members"), "includes", <dynamic>[get($root, "position")]),
                            );
                          },
                        ]),
                      );
                    },
                  ]);
                  dynamic $visibleSupports = invoke(get($order, "wealthSealPairs"), "filter", <dynamic>[
                    (dynamic self, List argv) {
                      dynamic $pair = arg(argv, 0);
                      return both(
                        invoke($moneyLinks, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $link = arg(argv, 0);
                            return callFn($atSameStem, <dynamic>[get($link, "wealth"), get($pair, "wealth")]);
                          },
                        ]),
                        () => invoke($protectingSeals, "some", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $seal = arg(argv, 0);
                            return callFn($atSameStem, <dynamic>[$seal, get($pair, "seal")]);
                          },
                        ]),
                      );
                    },
                  ]);
                  return <dynamic>[
                    <String, dynamic>{
                      "output": $output,
                      "officer": $officer,
                      "moneyLinks": $moneyLinks,
                      "protectingSeals": $protectingSeals,
                      "officerRoots": $officerRoots,
                      "natalRootClashes": $natalRootClashes,
                      "visibleSupports": $visibleSupports,
                      "wealthLuck": invoke($hurtOfficerLuckComponents, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return both(
                            both(
                              invoke(<dynamic>["正财", "偏财"], "includes", <dynamic>[get($row, "god")]),
                              () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                                get($output, "stem"),
                                get($row, "stem"),
                              ]),
                            ),
                            () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                              get($row, "stem"),
                              get($officer, "stem"),
                            ]),
                          );
                        },
                      ]),
                      "sealLuck": invoke($hurtOfficerLuckComponents, "filter", <dynamic>[
                        (dynamic self, List argv) {
                          dynamic $row = arg(argv, 0);
                          return both(
                            both(
                              both(
                                invoke(<dynamic>["正印", "偏印"], "includes", <dynamic>[get($row, "god")]),
                                () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                                  get($officer, "stem"),
                                  get($row, "stem"),
                                ]),
                              ),
                              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                get($row, "stem"),
                                get($output, "stem"),
                              ]),
                            ),
                            () => callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                              get($row, "stem"),
                              get($dayWitness, "stem"),
                            ]),
                          );
                        },
                      ]),
                      "outputLuck": invoke(
                        invoke($hurtOfficerLuckComponents, "filter", <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $row = arg(argv, 0);
                            return both(
                              invoke(<dynamic>["食神", "伤官"], "includes", <dynamic>[get($row, "god")]),
                              () => callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                get($row, "stem"),
                                get($officer, "stem"),
                              ]),
                            );
                          },
                        ]),
                        "map",
                        <dynamic>[
                          (dynamic self, List argv) {
                            dynamic $moving = arg(argv, 0);
                            return <String, dynamic>{
                              "moving": $moving,
                              "moneyLinks": invoke($moneyLinks, "filter", <dynamic>[
                                (dynamic self, List argv) {
                                  dynamic $link = arg(argv, 0);
                                  return callFn(v33_bazi_calculation_baziStemFeeds, <dynamic>[
                                    get($moving, "stem"),
                                    get(get($link, "wealth"), "stem"),
                                  ]);
                                },
                              ]),
                              "protectingSeals": invoke($protectingSeals, "filter", <dynamic>[
                                (dynamic self, List argv) {
                                  dynamic $seal = arg(argv, 0);
                                  return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[
                                    get($seal, "stem"),
                                    get($moving, "stem"),
                                  ]);
                                },
                              ]),
                            };
                          },
                        ],
                      ),
                      "winterWaterWithFire": both(
                        both(
                          both(
                            (get($dayWitness, "element") == "金"),
                            () => invoke("亥子丑", "includes", <dynamic>[get(get($natal, "month"), keyOf(1))]),
                          ),
                          () => (get($output, "element") == "水"),
                        ),
                        () => (get($officer, "element") == "火"),
                      ),
                      "namedWuOfficer":
                          ((((truth($hurtOfficerCase) && truth(($luckPillar == "庚午"))) &&
                                  truth((get(get($luck, keyOf(1)), "kind") == "运支本气"))) &&
                              truth((get(get($luck, keyOf(1)), "stem") == get($officer, "stem"))))
                          ? get($luck, keyOf(1))
                          : absent),
                    },
                  ];
                  return absent;
                },
              ]);
            },
          ],
        )
      : <dynamic>[]);
  dynamic $zheng = callFn($matches, <dynamic>["zheng"]);
  dynamic $zhengOfficer = (truth($zheng)
      ? invoke($hurtOfficerPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    (get(get($path, "officer"), "position") == "year"),
                    () => (get(get($path, "officer"), "stem") == "丙"),
                  ),
                  () => (get(get($path, "output"), "position") == "month"),
                ),
                () => (get(get($path, "output"), "stem") == "壬"),
              ),
              () => get($path, "winterWaterWithFire"),
            );
          },
        ])
      : absent);
  dynamic $zhengNativeWealth = fallback(
    maybeInvoke(
      maybeInvoke(maybeGet($zhengOfficer, "moneyLinks"), "filter", <dynamic>[
        (dynamic self, List argv) {
          final temp10 = arg(argv, 0);
          dynamic $wealth = get(temp10, "wealth");
          return both(
            (get($wealth, "kind") == "支藏"),
            () => invoke(<dynamic>["亥", "未"], "includes", <dynamic>[get($wealth, "branch")]),
          );
        },
      ]),
      "map",
      <dynamic>[
        (dynamic self, List argv) {
          final temp9 = arg(argv, 0);
          dynamic $wealth = get(temp9, "wealth");
          return $wealth;
        },
      ],
    ),
    () => <dynamic>[],
  );
  dynamic $zhengNativeSeals = fallback(
    maybeInvoke(maybeGet($zhengOfficer, "protectingSeals"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return both(
          (get($row, "stem") == "己"),
          () => either(
            both(
              (get($row, "kind") == "透干"),
              () => either((get($row, "position") == "month"), () => (get($row, "position") == "hour")),
            ),
            () => both(
              both((get($row, "kind") == "支藏"), () => (get($row, "position") == "day")),
              () => (get($row, "branch") == "未"),
            ),
          ),
        );
      },
    ]),
    () => <dynamic>[],
  );
  dynamic $zhengLuck = ((truth($zhengOfficer) && truth(get($zhengNativeWealth, "length")))
      ? <String, dynamic>{
          "officer": get($zhengOfficer, "officer"),
          "nativeWealth": $zhengNativeWealth,
          "nativeSeals": $zhengNativeSeals,
          "wealth": invoke(get($zhengOfficer, "wealthLuck"), "filter", <dynamic>[
            (dynamic self, List argv) {
              dynamic $row = arg(argv, 0);
              return either((get($row, "kind") == "运干"), () => (get($row, "kind") == "运支本气"));
            },
          ]),
          "southernFireRoots": (truth(invoke("巳午未", "includes", <dynamic>[get($moving, "branch")]))
              ? invoke(invoke($hurtOfficerLuckComponents, "slice", <dynamic>[1]), "filter", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "element") == "火");
                  },
                ])
              : <dynamic>[]),
        }
      : absent);
  dynamic $zhengReviewed = both(
    both(
      both(
        both(
          both(
            $zhengLuck,
            () => (!truth(
              invoke($native, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return (get(get($row, "pillar"), keyOf(1)) == "卯");
                },
              ]),
            )),
          ),
          () => (get($zhengNativeSeals, "length") == 3),
        ),
        () => invoke(
          <dynamic>["month", "hour"],
          "every",
          <dynamic>[
            (dynamic self, List argv) {
              dynamic $position = arg(argv, 0);
              return invoke($zhengNativeWealth, "some", <dynamic>[
                (dynamic self, List argv) {
                  dynamic $row = arg(argv, 0);
                  return both(
                    both((get($row, "position") == $position), () => (get($row, "stem") == "甲")),
                    () => (get($row, "branch") == "亥"),
                  );
                },
              ]);
            },
          ],
        ),
      ),
      () => invoke($zhengNativeWealth, "some", <dynamic>[
        (dynamic self, List argv) {
          dynamic $row = arg(argv, 0);
          return both(
            both((get($row, "position") == "day"), () => (get($row, "stem") == "乙")),
            () => (get($row, "branch") == "未"),
          );
        },
      ]),
    ),
    () => invoke($zhengNativeWealth, "every", <dynamic>[
      (dynamic self, List argv) {
        dynamic $wealth = arg(argv, 0);
        return invoke($zhengNativeSeals, "every", <dynamic>[
          (dynamic self, List argv) {
            dynamic $seal = arg(argv, 0);
            return callFn(v33_bazi_calculation_baziStemControls, <dynamic>[get($wealth, "stem"), get($seal, "stem")]);
          },
        ]);
      },
    ]),
  );
  dynamic $zhengHurtOfficerReviewedRoutes = ((truth($zhengLuck) && truth($zhengReviewed))
      ? invoke(
          <dynamic>[
            both(
              both(
                invoke(<dynamic>["壬寅", "癸卯"], "includes", <dynamic>[$luckPillar]),
                () => invoke(get($zhengLuck, "wealth"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "kind") == "运支本气");
                  },
                ]),
              ),
              () => "branch-wealth",
            ),
            both(
              both(
                invoke(<dynamic>["甲辰", "乙巳"], "includes", <dynamic>[$luckPillar]),
                () => invoke(get($zhengLuck, "wealth"), "some", <dynamic>[
                  (dynamic self, List argv) {
                    dynamic $row = arg(argv, 0);
                    return (get($row, "kind") == "运干");
                  },
                ]),
              ),
              () => "stem-wealth",
            ),
            both(
              both(
                invoke(<dynamic>["乙巳", "丙午", "丁未"], "includes", <dynamic>[$luckPillar]),
                () => get(get($zhengLuck, "southernFireRoots"), "length"),
              ),
              () => "southern-fire",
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
      : (truth($timeKnown) ? <dynamic>[] : absent));
  dynamic $hurtOfficerMatched = (truth($zheng)
      ? callFn(booleanFn, <dynamic>[
          both(
            $zhengLuck,
            () => either(
              get(get($zhengLuck, "wealth"), "length"),
              () => get(get($zhengLuck, "southernFireRoots"), "length"),
            ),
          ),
        ])
      : invoke($hurtOfficerPaths, "some", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return either(
              either(
                either(get(get($path, "wealthLuck"), "length"), () => get(get($path, "sealLuck"), "length")),
                () => get(get($path, "outputLuck"), "length"),
              ),
              () => get($path, "namedWuOfficer"),
            );
          },
        ]));
  dynamic $sourceOfficerPath = (truth($hurtOfficerCase)
      ? invoke($hurtOfficerPaths, "find", <dynamic>[
          (dynamic self, List argv) {
            dynamic $path = arg(argv, 0);
            return both(
              both(
                both(
                  both(
                    (get(get($path, "officer"), "position") == "hour"),
                    () => (get(get($path, "officer"), "stem") == "丁"),
                  ),
                  () => (get(get($path, "output"), "position") == "month"),
                ),
                () => (get(get($path, "output"), "stem") == "癸"),
              ),
              () => get($path, "winterWaterWithFire"),
            );
          },
        ])
      : absent);
  dynamic $sourceOfficerWealth = maybeGet(
    maybeInvoke(maybeGet($sourceOfficerPath, "moneyLinks"), "find", <dynamic>[
      (dynamic self, List argv) {
        final temp11 = arg(argv, 0);
        dynamic $wealth = get(temp11, "wealth");
        return both(
          both((get($wealth, "position") == "month"), () => (get($wealth, "stem") == "甲")),
          () => (get($wealth, "kind") == "透干"),
        );
      },
    ]),
    "wealth",
  );
  dynamic $sourceOfficerSeal = maybeInvoke(maybeGet($sourceOfficerPath, "protectingSeals"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $row = arg(argv, 0);
      return both(
        both((get($row, "position") == "year"), () => (get($row, "stem") == "戊")),
        () => (get($row, "kind") == "透干"),
      );
    },
  ]);
  dynamic $officerRoot = maybeInvoke(maybeGet($sourceOfficerPath, "officerRoots"), "find", <dynamic>[
    (dynamic self, List argv) {
      dynamic $root = arg(argv, 0);
      return both(
        both((get($root, "position") == "day"), () => (get($root, "pillar") == "庚午")),
        () => get($root, "exactStem"),
      );
    },
  ]);
  dynamic $officerTakingRoute = (truth(invoke(<dynamic>["丙寅", "丁卯"], "includes", <dynamic>[$luckPillar]))
      ? "wealth-feeds-officer"
      : (truth(invoke(<dynamic>["戊辰", "己巳"], "includes", <dynamic>[$luckPillar]))
            ? "seal-protects-officer"
            : (truth(($luckPillar == "庚午")) ? "officer-root-in-luck" : absent)));
  dynamic $sourceOfficerComponents = both(
    $sourceOfficerPath,
    () => (truth(($officerTakingRoute == "wealth-feeds-officer"))
        ? get($sourceOfficerPath, "wealthLuck")
        : (truth(($officerTakingRoute == "seal-protects-officer"))
              ? get($sourceOfficerPath, "sealLuck")
              : ((truth(($officerTakingRoute == "officer-root-in-luck")) &&
                        truth(get($sourceOfficerPath, "namedWuOfficer")))
                    ? <dynamic>[get($sourceOfficerPath, "namedWuOfficer")]
                    : <dynamic>[]))),
  );
  dynamic $sourceTakingOfficer =
      ((((((truth($sourceOfficerPath) && truth($sourceOfficerWealth)) && truth($sourceOfficerSeal)) &&
                  truth($officerRoot)) &&
              truth($officerTakingRoute)) &&
          truth(maybeGet($sourceOfficerComponents, "length")))
      ? <String, dynamic>{
          "route": $officerTakingRoute,
          "officer": get($sourceOfficerPath, "officer"),
          "output": get($sourceOfficerPath, "output"),
          "officerRoot": $officerRoot,
          "wealth": $sourceOfficerWealth,
          "seal": $sourceOfficerSeal,
          "moving": $sourceOfficerComponents,
        }
      : absent);
  return <String, dynamic>{
    "profile": get(v108_bazi_zpqz_killer_order_zpqzKillerOrderPolicy, "profile"),
    "timeKnown": $timeKnown,
    "dayMaster": get($base, "dayMaster"),
    "natalPillars": get($base, "natalPillars"),
    "natalPillarSequence": get($base, "natalPillarSequence"),
    "monthHiddenGods": get($base, "monthHiddenGods"),
    "monthKillerCandidate": invoke(get($base, "monthHiddenGods"), "includes", <dynamic>["七杀"]),
    "monthHurtCandidate": invoke(get($base, "monthHiddenGods"), "includes", <dynamic>["伤官"]),
    "gods": get($base, "gods"),
    "foodPresent": callFn($seen, <dynamic>[relation(get($food, "length"), ">", 0)]),
    "foodAbsent": callFn($not, <dynamic>[
      callFn($seen, <dynamic>[relation(get($food, "length"), ">", 0)]),
    ]),
    "hurtAbsent": callFn($not, <dynamic>[
      callFn($seen, <dynamic>[relation(get($hurt, "length"), ">", 0)]),
    ]),
    "wealthPresent": get($base, "wealthPresent"),
    "wealthExposed": get($base, "wealthExposed"),
    "sealsPresent": get($base, "sealsPresent"),
    "sealsExposed": get($base, "sealsExposed"),
    "officerPresent": callFn($seen, <dynamic>[relation(get($officers, "length"), ">", 0)]),
    "killerPresent": callFn($seen, <dynamic>[relation(get($killers, "length"), ">", 0)]),
    "hasWealthOrSeal": callFn($present, <dynamic>[
      <dynamic>["正财", "偏财", "正印", "偏印"],
    ]),
    "officerExposed": get($base, "officerExposed"),
    "hurtExposed": get($base, "hurtExposed"),
    "officerAndKillerExposed": get($base, "officerAndKillerExposed"),
    "foodKillerContacts": callFn($contacts, <dynamic>[
      <dynamic>[...valuesOf($food), ...valuesOf($hurt)],
      $killers,
    ]),
    "outputOfficerContacts": callFn($contacts, <dynamic>[
      <dynamic>[...valuesOf($food), ...valuesOf($hurt)],
      $officers,
    ]),
    "killerSealContacts": callFn($contacts, <dynamic>[$killers, $seals]),
    "wealthSealContacts": callFn($contacts, <dynamic>[$wealth, $seals]),
    "wealthOfficerKillerContacts": callFn($contacts, <dynamic>[
      $wealth,
      <dynamic>[...valuesOf($officers), ...valuesOf($killers)],
    ]),
    "sealOutputContacts": callFn($contacts, <dynamic>[
      $seals,
      <dynamic>[...valuesOf($food), ...valuesOf($hurt)],
    ]),
    "sealDayMasterContacts": callFn($contacts, <dynamic>[
      $seals,
      <dynamic>[$dayWitness],
    ]),
    "roots": get($order, "roots"),
    "wealthSealPairs": get($order, "wealthSealPairs"),
    "natalFivePairs": get($order, "natalFivePairs"),
    "clearingPairs": $clearingPairs,
    "movingFivePairs": get($order, "movingFivePairs"),
    "movingAttacksClearingHelpers": $movingAttacksClearingHelpers,
    "natalRelationPairs": invoke(get($relations, "pairs"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return (!truth(invoke(get($pair, "members"), "includes", <dynamic>["decadal"])));
      },
    ]),
    "movingRelationPairs": invoke(get($relations, "pairs"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $pair = arg(argv, 0);
        return invoke(get($pair, "members"), "includes", <dynamic>["decadal"]);
      },
    ]),
    "generationChainPairs": invoke(invoke($visible, "slice", <dynamic>[0, (-1)]), "map", <dynamic>[
      (dynamic self, List argv) {
        dynamic $from = arg(argv, 0);
        dynamic $i = arg(argv, 1);
        return <String, dynamic>{
          "from": $from,
          "to": get($visible, keyOf(plus($i, 1))),
          "generates":
              (remainder(
                plus(invoke(v108_bazi_zpqz_killer_order_elements, "indexOf", <dynamic>[get($from, "stemElement")]), 1),
                5,
              ) ==
              invoke(v108_bazi_zpqz_killer_order_elements, "indexOf", <dynamic>[
                get(get($visible, keyOf(plus($i, 1))), "stemElement"),
              ])),
        };
      },
    ]),
    "luPlusOneBranch": get($coordinates, "bladeBranch"),
    "luPlusOnePositions": invoke(get($base, "natalPillars"), "filter", <dynamic>[
      (dynamic self, List argv) {
        dynamic $row = arg(argv, 0);
        return (get(get($row, "pillar"), keyOf(1)) == get($coordinates, "bladeBranch"));
      },
    ]),
    "monthYangBlade": get($coordinates, "atYangBlade"),
    "killerFoodMatched": $killerFoodMatched,
    "hasRootedFoodPeerSupport": $hasRootedFoodPeerSupport,
    "nobleSourceFoodKillerWarning": $nobleSourceFoodKillerWarning,
    "hasNobleSourceSouthernFoodRoot": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$nobleSouthernFoodRoot]),
    ]),
    "killerSealMatched": $killerSealMatched,
    "printedTuoSealMatched": $printedTuoSealMatched,
    "printedHeSealMatched": $printedHeSealMatched,
    "killerWealthMatched": $killerWealthMatched,
    "hasZhouSourceWealthRemedy": $hasZhouSourceWealthRemedy,
    "liuSourceKillerNotTaken": callFn($seen, <dynamic>[
      callFn($matches, <dynamic>["liu-previous"]),
    ]),
    "killerClearingMatched": $killerClearingMatched,
    "hasYueSourceRegulatorSupport": $hasYueSourceRegulatorSupport,
    "hasYueSourceRegulatorUnharmedInWood": $hasYueSourceRegulatorUnharmedInWood,
    "hasYueSourceRegulatorPressureFromLuckStem": $hasYueSourceRegulatorPressureFromLuckStem,
    "hasYueSourceGuiChouRegulatorRoot": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$yueGuiChouRegulatorRoot]),
    ]),
    "hasShenSourceBodySupport": callFn($seen, <dynamic>[
      callFn(booleanFn, <dynamic>[$shenSourceBodySupport]),
    ]),
    "hasShenSourceFoodKillerSupport": $hasShenSourceFoodKillerSupport,
    "killerBladeMatched": $killerBladeMatched,
    "zhaoSourceBladeAuthorityRoute": $zhaoSourceBladeAuthorityRoute,
    "hasMonthBladeKillerSealCountercheck": relation(get($monthBladeKillerSealCounterchecks, "length"), ">", 0),
    "hasKillerSealHurtCommentary": relation(get($killerSealHurtCommentary, "length"), ">", 0),
    "killerFoodLuck": (truth(get($foodKiller, "length"))
        ? <String, dynamic>{
            "paths": $foodKiller,
            "day": $dayWitness,
            "dayRoots": $dayRoots,
            "luckSupport": $luckSupport,
            "foodBodySupport": $foodBodySupport,
            "incomingOfficer": $incomingOfficer,
            "nobleFoodLuck": $nobleFoodLuck,
            "nobleSouthernFoodRoot": $nobleSouthernFoodRoot,
          }
        : absent),
    "killerSealLuck": (truth(get($killerSeal, "length"))
        ? <String, dynamic>{
            "paths": $killerSeal,
            "day": $dayWitness,
            "heSealContext": $heSealContext,
            "tuoSealContext": $tuoSealContext,
            "killerSealHurtCommentary": $killerSealHurtCommentary,
          }
        : absent),
    "killerWealthLuck": ((truth(get($wealthRemedies, "length")) || truth(get($wealthNourishes, "length")))
        ? <String, dynamic>{
            "wealthRemedies": $wealthRemedies,
            "wealthNourishes": $wealthNourishes,
            "zhouDayRoots": (truth($zhou) ? $dayRoots : absent),
          }
        : absent),
    "killerClearingLuck":
        (((truth(get($clearingPaths, "length")) || truth($namedClearing)) || truth(get($clashClearing, "length")))
        ? <String, dynamic>{
            "paths": $clearingPaths,
            "namedClearing": $namedClearing,
            "clashClearing": $clashClearing,
            "luckSupport": $luckSupport,
            "shenSourceBodySupport": $shenSourceBodySupport,
            "yueGuiChouRegulatorRoot": $yueGuiChouRegulatorRoot,
          }
        : absent),
    "killerBladeLuck": (truth(get($bladeKillerPaths, "length"))
        ? <String, dynamic>{
            "paths": $bladeKillerPaths,
            "bladePosition": $bladePosition,
            "monthYangBlade": get($coordinates, "atYangBlade"),
            "bladePeers": $bladePeers,
            "movingBladePeers": $movingBladePeers,
            "authorityChecksBlade": $authorityChecksBlade,
            "zhao": $zhao,
            "zhaoMetalControlsKiller": $zhaoMetalControlsKiller,
            "luckSupport": $luckSupport,
            "arrivingKiller": $arrivingKiller,
            "incomingOfficer": $incomingOfficer,
            "nativeOfficers": $officers,
            "monthBladeKillerSealCounterchecks": $monthBladeKillerSealCounterchecks,
          }
        : absent),
    "hurtDualMatched": $hurtDualMatched,
    "hasHurtDualSourceAuthority": callFn(booleanFn, <dynamic>[$sourceAuthority]),
    "hasHurtDualSourceRelief": $hasHurtDualSourceRelief,
    "hurtDualLuck": (truth(get($hurtDualPaths, "length"))
        ? <String, dynamic>{
            "paths": $hurtDualPaths,
            "dualCase": $dualCase,
            "dualRoots": $dualRoots,
            "sourceAuthority": $sourceAuthority,
          }
        : absent),
    "hurtOfficerMatched": $hurtOfficerMatched,
    "hasHurtOfficerSourceTakingOfficer": callFn(booleanFn, <dynamic>[$sourceTakingOfficer]),
    "zhengHurtOfficerReviewedRoutes": $zhengHurtOfficerReviewedRoutes,
    "hurtOfficerLuck": ((truth(get($hurtOfficerPaths, "length")) || truth($convertedWealthMembers))
        ? <String, dynamic>{
            "paths": $hurtOfficerPaths,
            "convertedWealthMembers": $convertedWealthMembers,
            "sourceTakingOfficer": $sourceTakingOfficer,
            "zhengLuck": $zhengLuck,
          }
        : absent),
    "printedCases": $printedCases,
    "convertedWealthPrintedExample": $convertedWealthPrintedExample,
    "sourceVariants": v108_bazi_zpqz_killer_order_zpqzKillerOrderVariants,
    "luckPillar": $luckPillar,
    "luckTenGod": get($base, "luckTenGod"),
    "luckBranchMainQiGod": get($base, "luckBranchMainQiGod"),
    "strengthVerified": false,
    "clearingVerified": false,
    "remedyVerified": false,
    "climateVerified": false,
  };
  return absent;
}
